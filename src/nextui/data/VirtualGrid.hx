package nextui.data;

import coconut.ui.Ref;
import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.Align;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.collections.SelectionOps;
import nextui.css.UiCss;
import nextui.internal.DragScroll;
import nextui.internal.VirtualWindow;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;
import tink.state.State;

/**
 Embeddable virtual grid: typed columns and formatters/renderers, a pinned
 header, horizontal overflow, scroll-driven virtual rows with fixed or
 measured heights, optional row detail, controlled active/selection state and
 a CollectionHandle. It deliberately has no query/filter/paging chrome, inline
 editing or column resize/moving; DataTable remains the complete data widget.
**/
class VirtualGrid<T> extends View {
	static final css = UiCss.load("nextui/css/components/data.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var columns:Array<Column<T>> = [];
	@:skipCheck @:attribute var rows:Array<T> = [];
	@:attribute var rowKey:Null<T->String> = null;
	@:attribute var height:Float = 320;
	/** Row height in fixed mode; the initial estimate when heights are measured. */
	@:attribute var rowHeight:Float = 36;
	@:attribute var variableHeights:Bool = false;
	@:attribute var overscan:Int = 4;
	@:attribute var activeKey:String = null;
	@:attribute var onActiveChange:String->Void = null;
	@:attribute var selectionMode:SelectionMode = SelectionMode.None;
	/** Show the leading checkbox column (and header select-all) in Multiple mode. */
	@:attribute var checkboxSelection:Bool = true;
	/** Keep selection across row-set/filter/sort changes; false clears it when visible keys change. */
	@:attribute var keepSelection:Bool = false;
	@:skipCheck @:attribute var selectedKeys:Array<String> = [];
	@:attribute var onSelectedChange:Array<String>->Void = null;
	@:attribute var onActivate:T->Void = null;
	@:attribute var activateOnClick:Bool = false;
	@:attribute var rowDetail:Null<T->RenderResult> = null;
	@:skipCheck @:attribute var expandedKeys:Array<String> = [];
	@:attribute var onExpandedChange:Array<String>->Void = null;
	@:attribute var focusable:Bool = true;
	@:skipCheck @:attribute var handle:Ref<CollectionHandle> = null;
	@:attribute var ariaLabel:String = "Virtual grid";
	@:attribute var emptyText:String = "No rows";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:ref var tableEl:Element;
	@:ref var selectAllInput:Element = null;
	@:state var scrollTop:Float = 0;
	@:state var headerHeight:Float = 0;
	@:state var localActive:String = null;
	@:state var geometryRev:Int = 0;
	var localSelected:State<Array<String>> = new State([]);
	var localExpanded:State<Array<String>> = new State([]);
	var win = new VirtualWindow();
	var selectionAnchor:Null<String> = null;
	var lastVisibleSig:Null<String> = null;
	var lastSelectedSig:Null<String> = null;
	var scrollUnsub:Null<Void->Void> = null;
	var sizeUnsub:Null<Void->Void> = null;
	var handleImpl:CollectionHandle = null;
	var lastVersion:Int = -1;
	var pendingTarget:Null<String> = null;
	var pendingTries:Int = 0;
	var resetScroll:Bool = false;
	var suppressScrollClick:Bool = false;

	function baseId():String
		return id == null ? "vgrid" : id;

	function rowElementId(key:String):String
		return baseId() + "-row-" + key;

	function detailElementId(key:String):String
		return baseId() + "-detail-" + key;

	function cellElementId(key:String, columnId:String):String
		return baseId() + "-cell-" + key + "-" + columnId;

	function keyFor(row:T, index:Int):String
		return rowKey != null ? rowKey(row) : Std.string(index);

	function visibleColumns():Array<Column<T>>
		return [for (column in columns) if (column.visible) column];

	function effectiveActive():Null<String>
		return activeKey != null ? activeKey : localActive;

	function hasActive(key:String):Bool {
		var active = effectiveActive();
		return active != null && active == key;
	}

	function effectiveSelected():Array<String>
		return onSelectedChange != null ? selectedKeys : localSelected.value;

	function isSelected(key:String):Bool
		return effectiveSelected().indexOf(key) >= 0;

	function effectiveExpanded():Array<String>
		return onExpandedChange != null ? expandedKeys : localExpanded.value;

	function isExpanded(key:String):Bool
		return effectiveExpanded().indexOf(key) >= 0;

	function isVariable():Bool
		return variableHeights || rowDetail != null;

	function viewportHeight():Float {
		if (root != null) {
			var h = Platform.clientHeight(root);
			if (h > 0) return h;
		}
		return height;
	}

	function currentRange()
		return win.range(scrollTop, viewportHeight(), headerHeight, overscan);

	function columnCount():Int {
		var n = visibleColumns().length;
		if (showCheckboxes()) n++;
		if (rowDetail != null) n++;
		return n;
	}

	function setActive(key:String) {
		if (key == null || key == effectiveActive()) return;
		if (activeKey == null) localActive = key;
		if (onActiveChange != null) onActiveChange(key);
	}

	function setSelected(keys:Array<String>) {
		if (onSelectedChange != null) onSelectedChange(keys);
		else localSelected.set(keys);
	}

	function setExpanded(keys:Array<String>) {
		if (onExpandedChange != null) onExpandedChange(keys);
		else localExpanded.set(keys);
	}

	function showCheckboxes():Bool
		return selectionMode == SelectionMode.Multiple && checkboxSelection;

	function visibleKeys():Array<String>
		return [for (i in 0...rows.length) keyFor(rows[i], i)];

	function applySelected(next:Array<String>) {
		lastSelectedSig = SelectionOps.signature(next);
		setSelected(next);
	}

	/** Shared click/Ctrl/Shift/Ctrl+Shift rules for a row or its checkbox. */
	function applyPointerSelection(key:String, event:MouseEvent, fromCheckbox:Bool) {
		if (selectionMode == SelectionMode.None) return;
		if (selectionMode == SelectionMode.Single) {
			applySelected([key]);
			selectionAnchor = key;
			return;
		}
		var visible = visibleKeys();
		var current = effectiveSelected();
		var ctrl = event.ctrlKey || event.metaKey;
		var shift = event.shiftKey;
		var next:Array<String>;
		if (shift) {
			var anchor = selectionAnchor != null && visible.indexOf(selectionAnchor) >= 0 ? selectionAnchor : key;
			next = ctrl ? SelectionOps.deltaRange(current, visible, anchor, key) : SelectionOps.shiftRange(visible, anchor, key);
			selectionAnchor = anchor;
		} else if (ctrl) {
			next = SelectionOps.toggle(current, key);
			selectionAnchor = key;
		} else if (checkboxSelection) {
			// Model B: in checkbox mode any row/checkbox click toggles and keeps the selection.
			next = SelectionOps.toggle(current, key);
			selectionAnchor = key;
		} else {
			next = SelectionOps.selectOnly(key);
			selectionAnchor = key;
		}
		applySelected(next);
	}

	function applyKeyboardRange(previousKey:String, nextKey:String, ctrl:Bool) {
		if (selectionMode != SelectionMode.Multiple || nextKey == null) return;
		var visible = visibleKeys();
		var anchor = selectionAnchor != null && visible.indexOf(selectionAnchor) >= 0 ? selectionAnchor
			: (previousKey != null && visible.indexOf(previousKey) >= 0 ? previousKey : nextKey);
		var current = effectiveSelected();
		var next = ctrl ? SelectionOps.deltaRange(current, visible, anchor, nextKey) : SelectionOps.shiftRange(visible, anchor, nextKey);
		selectionAnchor = anchor;
		applySelected(next);
	}

	function toggleExpand(key:String) {
		var next = effectiveExpanded().copy();
		var index = next.indexOf(key);
		if (index >= 0) next.splice(index, 1);
		else next.push(key);
		setExpanded(next);
	}

	function allSelected():Bool
		return SelectionOps.allSelected(effectiveSelected(), visibleKeys());

	function someSelected():Bool
		return SelectionOps.someSelected(effectiveSelected(), visibleKeys());

	function syncHeaderIndeterminate() {
		if (selectAllInput == null) return;
		var visible = visibleKeys();
		var current = effectiveSelected();
		Platform.setIndeterminate(selectAllInput, SelectionOps.someSelected(current, visible) && !SelectionOps.allSelected(current, visible));
	}

	function selectAllHandler(event:MouseEvent) {
		event.stopPropagation();
		var visible = visibleKeys();
		var current = effectiveSelected();
		if (SelectionOps.allSelected(current, visible)) applySelected(SelectionOps.deselectVisible(current, visible))
		else applySelected(SelectionOps.selectVisible(current, visible));
		selectionAnchor = null;
	}

	function selectAllVisible() {
		applySelected(SelectionOps.selectVisible(effectiveSelected(), visibleKeys()));
		selectionAnchor = null;
	}

	function clearVisibleSelection() {
		applySelected(SelectionOps.deselectVisible(effectiveSelected(), visibleKeys()));
		selectionAnchor = null;
	}

	function clearSelection() {
		applySelected([]);
		selectionAnchor = null;
	}

	function rowCheckHandler(key:String):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			applyPointerSelection(key, event, true);
		};
	}

	function expandHandler(key:String):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			toggleExpand(key);
		};
	}

	function activateRow(index:Int, key:String, fromPointer:Bool) {
		var row = rows[index];
		setActive(key);
		if (activateOnClick || !fromPointer) {
			if (onActivate != null) onActivate(row);
		}
	}

	function consumeDragClick():Bool {
		if (!suppressScrollClick) return false;
		suppressScrollClick = false;
		return true;
	}

	function dragScrollMouseDown(event:MouseEvent) {
		if (root == null) return;
		var target:Element = cast event.target;
		if (DragScroll.isInteractiveTarget(target, root)) return;
		DragScroll.begin(event, root, true, () -> {
			suppressScrollClick = true;
			haxe.Timer.delay(() -> { suppressScrollClick = false; }, 0);
		});
	}

	function rowClickHandler(index:Int, key:String):MouseEvent->Void {
		return event -> {
			if (consumeDragClick()) return;
			var target:Element = cast event.target;
			if (target != null) {
				var tag = target.localName;
				if (tag == "input" || tag == "textarea" || tag == "select" || tag == "button" || tag == "a") return;
			}
			pendingTarget = null;
			setActive(key);
			if (selectionMode != SelectionMode.None) applyPointerSelection(key, event, false);
			if (activateOnClick && onActivate != null) onActivate(rows[index]);
		};
	}

	function cellText(row:T, column:Column<T>):String {
		var value = column.accessor(row);
		if (column.formatter != null) return column.formatter(value, row);
		return value == null ? "" : Std.string(value);
	}

	function bindScroll() {
		if (root == null || scrollUnsub != null) return;
		Platform.disableScrollAnchoring(root);
		scrollUnsub = Platform.onScroll(root, () -> {
			var top = Platform.scrollTop(root);
			if (Math.abs(top - scrollTop) > 0.01) {
				tink.state.Scheduler.atomically(() -> { scrollTop = top; });
			}
		});
	}

	function unbindScroll() {
		if (scrollUnsub != null) {
			scrollUnsub();
			scrollUnsub = null;
		}
	}

	function bindSize() {
		if (!isVariable() || tableEl == null) {
			if (sizeUnsub != null) {
				sizeUnsub();
				sizeUnsub = null;
			}
			return;
		}
		if (sizeUnsub != null) return;
		sizeUnsub = Platform.observeSize(tableEl, () -> measureRendered());
	}

	function unbindSize() {
		if (sizeUnsub != null) {
			sizeUnsub();
			sizeUnsub = null;
		}
	}

	function measureHeader() {
		if (root == null) return;
		var el = Platform.byId(root, baseId() + "-head");
		if (el == null) return;
		var rect = Platform.rect(el);
		if (rect == null || rect.height <= 0) return;
		if (Math.abs(rect.height - headerHeight) > 0.5) {
			tink.state.Scheduler.atomically(() -> { headerHeight = rect.height; });
		}
	}

	function measureRendered() {
		if (!isVariable() || root == null) return;
		var range = currentRange();
		var heights = new Map<String, Float>();
		for (i in range.startIndex...range.endIndex) {
			var key = win.keyAt(i);
			if (key == null) continue;
			var rowEl = Platform.byId(root, rowElementId(key));
			if (rowEl == null) continue;
			var rowRect = Platform.rect(rowEl);
			if (rowRect == null) continue;
			var h = rowRect.height;
			var detailEl = Platform.byId(root, detailElementId(key));
			if (detailEl != null) {
				var detailRect = Platform.rect(detailEl);
				if (detailRect != null) h += detailRect.height;
			}
			if (h > 0) heights.set(key, h);
		}
		if (!heights.keys().hasNext()) return;
		var before = win.version;
		var adjust = win.measure(heights, scrollTop, headerHeight);
		if (win.version != before) {
			if (Math.abs(adjust) > 0.5) {
				var next = scrollTop + adjust;
				if (next < 0) next = 0;
				if (Math.abs(next - scrollTop) > 0.5) {
					tink.state.Scheduler.atomically(() -> { scrollTop = next; });
					if (root != null) Platform.setScrollTop(root, next);
				}
			}
			lastVersion = win.version;
			tink.state.Scheduler.atomically(() -> { geometryRev = geometryRev + 1; });
		}
	}

	function applyPendingScroll() {
		if (pendingTarget == null || root == null) return;
		var index = win.indexOfKey(pendingTarget);
		if (index < 0) {
			pendingTarget = null;
			return;
		}
		var target = win.scrollTopForIndex(index);
		if (Math.abs(target - scrollTop) > 0.5 && pendingTries < 6) {
			pendingTries++;
			tink.state.Scheduler.atomically(() -> { scrollTop = target; });
			Platform.setScrollTop(root, target);
		} else {
			pendingTarget = null;
			pendingTries = 0;
		}
	}

	function jumpToIndex(index:Int) {
		if (win.itemCount() == 0 || root == null) return;
		if (index < 0) index = 0;
		if (index >= win.itemCount()) index = win.itemCount() - 1;
		pendingTarget = win.keyAt(index);
		pendingTries = 0;
		var target = win.scrollTopForIndex(index);
		if (Math.abs(target - scrollTop) > 0.5) {
			tink.state.Scheduler.atomically(() -> { scrollTop = target; });
			Platform.setScrollTop(root, target);
		}
		if (isVariable()) measureRendered();
	}

	function jumpToKey(key:String) {
		var index = win.indexOfKey(key);
		if (index >= 0) jumpToIndex(index);
	}

	function ensureActiveVisible() {
		var key = effectiveActive();
		if (key == null || root == null) return;
		var index = win.indexOfKey(key);
		if (index < 0) return;
		var next = win.ensureVisible(index, scrollTop, viewportHeight(), headerHeight);
		if (Math.abs(next - scrollTop) > 0.5) {
			tink.state.Scheduler.atomically(() -> { scrollTop = next; });
			Platform.setScrollTop(root, next);
		}
	}

	function moveActiveIndex(delta:Int, page:Bool):Bool {
		var count = win.itemCount();
		if (count == 0) return false;
		var active = effectiveActive();
		var index = active == null ? -1 : win.indexOfKey(active);
		var step = page ? win.pageStep(scrollTop, viewportHeight(), headerHeight) : 1;
		if (index < 0) index = delta >= 0 ? 0 : count - 1;
		else {
			index += delta * step;
			if (index < 0) index = 0;
			if (index >= count) index = count - 1;
		}
		pendingTarget = null;
		setActive(win.keyAt(index));
		ensureActiveVisible();
		return true;
	}

	function moveActiveEdge(first:Bool):Bool {
		var count = win.itemCount();
		if (count == 0) return false;
		pendingTarget = null;
		setActive(win.keyAt(first ? 0 : count - 1));
		ensureActiveVisible();
		return true;
	}

	function activateActive():Bool {
		var active = effectiveActive();
		if (active == null) return false;
		var index = win.indexOfKey(active);
		if (index < 0) return false;
		activateRow(index, active, false);
		return true;
	}

	function makeHandle():CollectionHandle {
		if (handleImpl != null) return handleImpl;
		var h = new CollectionHandle();
		h.scrollToIndex = index -> jumpToIndex(index);
		h.scrollToKey = key -> jumpToKey(key);
		h.moveActive = delta -> moveActiveIndex(delta, false);
		h.moveActivePage = delta -> moveActiveIndex(delta, true);
		h.moveActiveEdge = first -> moveActiveEdge(first);
		h.activateActive = () -> activateActive();
		h.activeId = () -> {
			var active = effectiveActive();
			if (active == null || id == null) return null;
			return rowElementId(active);
		};
		h.focus = () -> { if (root != null) Platform.focus(root); };
		h.selectedKeys = () -> effectiveSelected().copy();
		h.selectAllVisible = () -> selectAllVisible();
		h.clearVisibleSelection = () -> clearVisibleSelection();
		h.clearSelection = () -> clearSelection();
		handleImpl = h;
		return h;
	}

	function keyDown(event:KeyboardEvent) {
		var target:Element = cast event.target;
		if (target != null) {
			var tag = target.localName;
			if (tag == "input" || tag == "textarea" || tag == "select") return;
			if (target.getAttribute("contenteditable") == "true") return;
			if ((tag == "button" || tag == "a") && (event.key == "Enter" || event.key == " ")) return;
		}
		var key = event.key;
		var ctrl = event.ctrlKey || event.metaKey;
		var ctrlA = ctrl && key.toLowerCase() == "a";
		if (key == "Escape" && selectionMode == SelectionMode.Multiple) {
			if (effectiveSelected().length > 0) {
				clearSelection();
				event.preventDefault();
			}
			return;
		}
		if (ctrlA && selectionMode == SelectionMode.Multiple) {
			selectAllVisible();
			event.preventDefault();
			event.stopPropagation();
			return;
		}
		var previous = effectiveActive();
		var handled = true;
		var rangeKey = false;
		switch key {
			case "ArrowDown": handled = moveActiveIndex(1, false); rangeKey = true;
			case "ArrowUp": handled = moveActiveIndex(-1, false); rangeKey = true;
			case "PageDown": handled = moveActiveIndex(1, true); rangeKey = true;
			case "PageUp": handled = moveActiveIndex(-1, true); rangeKey = true;
			case "Home": handled = moveActiveEdge(true); rangeKey = true;
			case "End": handled = moveActiveEdge(false); rangeKey = true;
			case "Enter":
				handled = activateActive();
			case " " | "Spacebar":
				var active = effectiveActive();
				if (active == null && win.itemCount() > 0) {
					setActive(win.keyAt(0));
					active = effectiveActive();
				}
				if (active != null && selectionMode != SelectionMode.None) {
					if (selectionMode == SelectionMode.Multiple) {
						var visible = visibleKeys();
						var current = effectiveSelected();
						if (event.shiftKey) {
							var anchor = selectionAnchor != null && visible.indexOf(selectionAnchor) >= 0 ? selectionAnchor : active;
							applySelected(ctrl ? SelectionOps.deltaRange(current, visible, anchor, active) : SelectionOps.shiftRange(visible, anchor, active));
							selectionAnchor = anchor;
						} else {
							applySelected(ctrl ? SelectionOps.toggle(current, active) : (checkboxSelection ? SelectionOps.toggle(current, active) : SelectionOps.selectOnly(active)));
							selectionAnchor = active;
						}
					} else {
						applySelected([active]);
						selectionAnchor = active;
					}
					handled = true;
				} else handled = false;
			default:
				handled = false;
		}
		if (handled && rangeKey && selectionMode == SelectionMode.Multiple) {
			var next = effectiveActive();
			if (event.shiftKey) applyKeyboardRange(previous, next, ctrl);
			else if (next != null) selectionAnchor = next;
		}
		if (handled) {
			event.preventDefault();
			event.stopPropagation();
		}
	}

	function syncSelectionView(initial:Bool) {
		var visibleSig = SelectionOps.signature(visibleKeys());
		var selected = effectiveSelected();
		var selectedSig = SelectionOps.signature(selected);
		if (initial || keepSelection || selectionMode != SelectionMode.Multiple) {
			lastVisibleSig = visibleSig;
			lastSelectedSig = selectedSig;
			return;
		}
		if (lastVisibleSig != null && visibleSig != lastVisibleSig) {
			var external = lastSelectedSig != null && selectedSig != lastSelectedSig;
			selectionAnchor = null;
			if (!external && selected.length > 0) {
				lastSelectedSig = "";
				tink.state.Scheduler.atomically(() -> setSelected([]));
				selectedSig = "";
			}
		}
		lastVisibleSig = visibleSig;
		lastSelectedSig = selectedSig;
	}

	override function viewDidMount() {
		lastVersion = win.version;
		bindScroll();
		bindSize();
		if (handle != null) handle(makeHandle());
		syncSelectionView(true);
		syncHeaderIndeterminate();
	}

	override function viewDidUpdate() {
		bindScroll();
		bindSize();
		measureHeader();
		syncSelectionView(false);
		syncHeaderIndeterminate();
		if (resetScroll && root != null) {
			resetScroll = false;
			pendingTarget = null;
			if (scrollTop != 0) {
				tink.state.Scheduler.atomically(() -> { scrollTop = 0; });
				Platform.setScrollTop(root, 0);
			}
		}
		if (isVariable()) measureRendered();
		applyPendingScroll();
		if (win.version != lastVersion) {
			lastVersion = win.version;
			tink.state.Scheduler.atomically(() -> { geometryRev = geometryRev + 1; });
		}
	}

	override function viewWillUnmount() {
		unbindScroll();
		unbindSize();
		if (handle != null) handle(null);
	}

	function headerStyle(column:Column<T>):Dynamic {
		return {width: Std.string(column.width) + "px", textAlign: Std.string(column.align)};
	}

	function actionHeaderStyle():Dynamic {
		return {width: "32px"};
	}

	function cellStyle(column:Column<T>):Dynamic {
		return {width: Std.string(column.width) + "px", textAlign: Std.string(column.align)};
	}

	function rowState(index:Int, key:String):ItemState
		return new ItemState(key, index, win.itemCount(), hasActive(key), isSelected(key));

	function render() {
		var base = baseId();
		var cols = visibleColumns();
		var total = rows.length;
		var keys = [for (i in 0...total) keyFor(rows[i], i)];
		var variable = isVariable();
		win.configure(keys, variable ? null : rowHeight, rowHeight);
		if (win.keysChanged && scrollTop != 0) resetScroll = true;
		var range = currentRange();
		var indices = [for (i in range.startIndex...range.endIndex) i];
		var colsCount = columnCount();
		var active = effectiveActive();
		var activeId = active != null && id != null ? rowElementId(active) : null;
		var tableWidth = 0.0;
		for (column in cols) tableWidth += column.width;
		var extra = (showCheckboxes() ? 32.0 : 0.0) + (rowDetail != null ? 32.0 : 0.0);
		tableWidth += extra;
		var selected = effectiveSelected();
		var expanded = effectiveExpanded();
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.vgrid, className)}
			role="grid"
			aria-label={ariaLabel}
			aria-activedescendant={activeId}
			aria-rowcount={Std.string(total)}
			aria-colcount={Std.string(cols.length)}
			tabIndex={focusable ? 0 : -1}
			onkeydown={keyDown}
			onmousedown={dragScrollMouseDown}
			data-total={Std.string(total)}
			data-first={Std.string(win.firstVisibleIndex(scrollTop))}
			data-window-start={Std.string(range.startIndex)}
			data-last={Std.string(range.endIndex)}
			data-variable={variable ? "true" : "false"}
			style={{height: Std.string(height) + "px"}}
		>
			<div id={base + "-content"} class={css.vgridContent}>
			<div id={base + "-head-wrap"} class={css.vgridHeaderWrap}>
				<table
					id={base + "-head-table"}
					class={css.vgridTable}
					role="presentation"
					style={{width: Std.string(tableWidth) + "px"}}
				>
					<thead>
						<tr id={base + "-head"} role="row">
							<if {rowDetail != null}>
								<th class={css.vgridTh} role="columnheader" aria-label="Expand" style={actionHeaderStyle()}></th>
							</if>
							<if {showCheckboxes()}>
								<th class={css.vgridTh} role="columnheader" aria-label="Select" style={actionHeaderStyle()}>
									<input
										id={base + "-select-all"}
										type="checkbox"
										class={css.vgridCheckbox}
										ref={selectAllInput}
										checked={allSelected()}
										aria-label="Select all rows"
										onclick={selectAllHandler}
									/>
								</th>
							</if>
							<for {column in cols}>
								<th
									id={base + "-th-" + column.id}
									class={css.vgridTh}
									role="columnheader"
									data-column-id={column.id}
									style={headerStyle(column)}
								>{column.label}</th>
							</for>
						</tr>
					</thead>
				</table>
			</div>
			<table
				id={base + "-table"}
				ref={tableEl}
				class={css.vgridTable}
				role="grid"
				aria-label={ariaLabel}
				aria-rowcount={Std.string(total)}
				aria-colcount={Std.string(cols.length)}
				style={{width: Std.string(tableWidth) + "px"}}
			>
				<tbody>
					<tr key="width-row" class={css.vgridWidthRow} aria-hidden="true">
						<if {rowDetail != null}><td style={{width: "32px"}}></td></if>
						<if {showCheckboxes()}><td style={{width: "32px"}}></td></if>
						<for {column in cols}><td style={{width: Std.string(column.width) + "px"}}></td></for>
					</tr>
					<if {range.topSpacer > 0}>
						<tr key="top-spacer" class={css.vgridSpacerRow} aria-hidden="true"><td colSpan={colsCount} style={{height: Std.string(range.topSpacer) + "px", padding: "0", border: "none"}}></td></tr>
					</if>
					<if {total == 0}>
						<tr role="row" data-status="empty"><td class={css.vgridStatus} colSpan={colsCount} role="status">{emptyText}</td></tr>
					</if>
					<for {index in indices}>
						<tr
							key={"row-" + keys[index]}
							id={rowElementId(keys[index])}
							class={css.vgridRow}
							role="row"
							data-row-key={keys[index]}
							data-active={hasActive(keys[index]) ? "true" : "false"}
							data-selected={isSelected(keys[index]) ? "true" : "false"}
							aria-selected={selectionMode != SelectionMode.None ? (isSelected(keys[index]) ? "true" : "false") : null}
							style={variable ? null : {height: Std.string(rowHeight) + "px"}}
							onclick={rowClickHandler(index, keys[index])}
						>
							<if {rowDetail != null}>
								<td class={css.vgridActionCell} role="gridcell">
									<button
										id={base + "-expand-" + keys[index]}
										type="button"
										class={css.vgridExpandButton}
										aria-label={isExpanded(keys[index]) ? "Collapse row" : "Expand row"}
										aria-expanded={isExpanded(keys[index]) ? "true" : "false"}
										onclick={expandHandler(keys[index])}
									>{isExpanded(keys[index]) ? "−" : "+"}</button>
								</td>
							</if>
							<if {showCheckboxes()}>
								<td class={css.vgridActionCell} role="gridcell">
									<input
										id={base + "-select-" + keys[index]}
										type="checkbox"
										class={css.vgridCheckbox}
										checked={isSelected(keys[index])}
										aria-label={"Select row " + keys[index]}
										onclick={rowCheckHandler(keys[index])}
									/>
								</td>
							</if>
							<for {column in cols}>
								<td
									id={cellElementId(keys[index], column.id)}
									class={css.vgridCell}
									role="gridcell"
									data-row-key={keys[index]}
									data-column-id={column.id}
									style={cellStyle(column)}
								>
									<if {column.renderer != null}>
										{column.renderer(column.accessor(rows[index]), rows[index])}
									<else>
										{cellText(rows[index], column)}
									</if>
								</td>
							</for>
						</tr>
						<if {rowDetail != null && isExpanded(keys[index])}>
							<tr key={"detail-" + keys[index]} id={detailElementId(keys[index])} class={css.vgridDetailRow} role="row">
								<td colSpan={colsCount} role="gridcell">{rowDetail(rows[index])}</td>
							</tr>
						</if>
					</for>
					<if {range.bottomSpacer > 0}>
						<tr key="bottom-spacer" class={css.vgridSpacerRow} aria-hidden="true"><td colSpan={colsCount} style={{height: Std.string(range.bottomSpacer) + "px", padding: "0", border: "none"}}></td></tr>
					</if>
				</tbody>
			</table>
			</div>
		</div>;
	}
}
