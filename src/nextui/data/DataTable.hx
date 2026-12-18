package nextui.data;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.collections.SelectionOps;
import nextui.css.UiCss;
import nextui.internal.DragScroll;
import nextui.internal.VirtualWindow;
import nextui.nav.Pagination;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

/**
 Typed data grid over a DataSource: sort/search/filter/paging, selection,
 inline editing, cell navigation/selection, column resize/layout, row detail
 and summary footer. Remote loading/error states come from the DataSource.
**/
class DataTable<T> extends View {
	static final css = UiCss.load("nextui/css/components/data.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var source:DataSource<T>;
	@:attribute var selectionMode:SelectionMode = SelectionMode.Single;
	/** Show the leading checkbox column (and header select-all) in Multiple mode. */
	@:attribute var checkboxSelection:Bool = true;
	/** Keep selection across search/filter/sort/paging and row-set changes; false clears it on view changes. */
	@:attribute var keepSelection:Bool = false;
	@:attribute var editable:Bool = false;
	@:attribute var reorderable:Bool = false;
	@:attribute var searchable:Bool = true;
	@:attribute var filterable:Bool = true;
	@:attribute var paging:Bool = true;
	@:attribute var virtual:Bool = false;
	@:attribute var virtualHeight:Float = 360;
	@:attribute var rowHeight:Float = 36;
	@:attribute var overscan:Int = 4;
	@:attribute var movable:Bool = true;
	@:attribute var rowDetail:Null<T->RenderResult> = null;
	@:attribute var ariaLabel:String = "Data table";
	@:attribute var emptyText:String = "No records";
	@:attribute var loadingText:String = "Loading…";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:ref var scrollWrap:Element;
	@:ref var tbodyRef:Element;
	@:ref var selectAllInput:Element = null;
	@:state var scrollTop:Float = 0;
	@:state var scrollLeft:Float = 0;
	@:state var virtualRev:Int = 0;
	@:state var headerHeight:Float = 0;
	@:state var headerRowHeight:Float = 0;
	@:state var dragColumn:String = "";
	@:state var dropColumn:String = "";
	var resizeColumnId:Null<String> = null;
	var resizeStartX:Float = 0;
	var resizeStartWidth:Float = 0;
	var pendingEditFocus = false;
	var pendingFocusRow:Null<String> = null;
	var pendingFocusCol:Null<String> = null;
	var rowAnchorKey:Null<String> = null;
	var scrollUnsub:Null<Void->Void> = null;
	var sizeUnsub:Null<Void->Void> = null;
	var win = new VirtualWindow();
	var resetVirtualScroll:Bool = false;
	var lastVirtualVersion:Int = -1;
	var suppressScrollClick:Bool = false;

	function baseId():String
		return id ?? "grid";

	function rowKey(row:T):String
		return source.keyOf(row);

	function showCheckboxes():Bool
		return selectionMode == SelectionMode.Multiple && checkboxSelection;

	function visibleRowKeys():Array<String>
		return [for (row in navigationRows()) rowKey(row)];

	function syncHeaderIndeterminate() {
		if (selectAllInput == null) return;
		var visible = visibleRowKeys();
		var current = source.selectedKeys();
		Platform.setIndeterminate(selectAllInput, SelectionOps.someSelected(current, visible) && !SelectionOps.allSelected(current, visible));
	}

	function anchorKeyFor(visible:Array<String>, fallbackKey:String):String {
		if (rowAnchorKey != null && visible.indexOf(rowAnchorKey) >= 0) return rowAnchorKey;
		var anchor = source.rangeAnchor();
		if (anchor != null && visible.indexOf(anchor.rowKey) >= 0) return anchor.rowKey;
		return fallbackKey;
	}

	/** Applies the shared click/Ctrl/Shift/Ctrl+Shift rules to one row. */
	function applyRowPointerSelection(row:T, key:String, event:MouseEvent, fromCheckbox:Bool) {
		if (selectionMode == SelectionMode.None) return;
		if (selectionMode == SelectionMode.Single) {
			source.selectRow(row, false);
			rowAnchorKey = key;
			return;
		}
		var visible = visibleRowKeys();
		var current = source.selectedKeys();
		var ctrl = event.ctrlKey || event.metaKey;
		var shift = event.shiftKey;
		var anchor = shift ? anchorKeyFor(visible, key) : key;
		var next:Array<String>;
		if (shift) {
			next = ctrl ? SelectionOps.deltaRange(current, visible, anchor, key) : SelectionOps.shiftRange(visible, anchor, key);
			rowAnchorKey = anchor;
		} else if (ctrl) {
			next = SelectionOps.toggle(current, key);
			rowAnchorKey = key;
		} else if (checkboxSelection) {
			// Model B: in checkbox mode any row/checkbox click toggles and keeps the selection.
			next = SelectionOps.toggle(current, key);
			rowAnchorKey = key;
		} else {
			next = SelectionOps.selectOnly(key);
			rowAnchorKey = key;
		}
		source.setSelected(next);
	}

	function columnCount():Int {
		var count = source.visibleColumns().length;
		if (showCheckboxes()) count++;
		if (reorderable) count++;
		if (rowDetail != null) count++;
		return count;
	}

	function cellElementId(rowKey:String, columnId:String):String
		return baseId() + "-cell-" + rowKey + "-" + columnId;

	function editInputId(rowKey:String, columnId:String):String
		return baseId() + "-edit-" + rowKey + "-" + columnId;

	function focusCell(rowKey:String, columnId:String) {
		var el = Platform.byId(root, cellElementId(rowKey, columnId));
		if (el != null) Platform.focus(el);
	}

	function resetScroll() {
		if (!virtual) return;
		if (scrollWrap != null) Platform.setScrollTop(scrollWrap, 0);
		if (scrollTop != 0) scrollTop = 0;
	}

	function searchChanged(event:Event) {
		var input:InputElement = cast event.currentTarget;
		source.setSearch(input.value);
		resetScroll();
	}

	function filterValue(column:Column<T>):String
		return source.filterValue(column.id);

	function operatorSymbol(op:FilterOperator):String {
		return switch op {
			case Contains: "~";
			case Equals: "=";
			case StartsWith: "^";
			case GreaterThan: ">";
			case LessThan: "<";
			case IsEmpty: "0";
			case NotEmpty: "!";
			default: "?";
		}
	}

	function filterHandler(column:Column<T>):Event->Void {
		return event -> {
			var input:InputElement = cast event.currentTarget;
			source.setFilter(column.id, input.value);
			resetScroll();
		};
	}

	function cycleOperator(column:Column<T>):Event->Void
		return _ -> {
			source.cycleFilterOperator(column.id);
			resetScroll();
		};

	function sortIcon(column:Column<T>):Null<IconName> {
		var direction = source.sortDirection(column.id);
		if (direction == null) return null;
		return direction == SortDirection.Asc ? ChevronUp : ChevronDown;
	}

	function sortAria(column:Column<T>):String {
		var direction = source.sortDirection(column.id);
		if (direction == null) return "none";
		return direction == SortDirection.Asc ? "ascending" : "descending";
	}

	function sortHandler(column:Column<T>):MouseEvent->Void {
		return event -> {
			if (!column.sortable) return;
			source.toggleSort(column.id, event.shiftKey);
			resetScroll();
		};
	}

	// ---- column drag moving

	function columnAtX(x:Float):Null<String> {
		var columns = source.visibleColumns();
		var first:Null<String> = null;
		var last:Null<String> = null;
		for (column in columns) {
			var el = Platform.byId(root, baseId() + "-th-" + column.id);
			if (el == null) continue;
			var rect = Platform.rect(el);
			if (rect == null) continue;
			if (first == null) first = column.id;
			last = column.id;
			if (x >= rect.x && x <= rect.x + rect.width) return column.id;
		}
		if (first == null) return null;
		var firstEl = Platform.byId(root, baseId() + "-th-" + first);
		var firstRect = firstEl == null ? null : Platform.rect(firstEl);
		if (firstRect != null && x < firstRect.x) return first;
		return last;
	}

	function dragStart(column:Column<T>):MouseEvent->Void {
		return event -> {
			if (event.button != 0) return;
			event.preventDefault();
			event.stopPropagation();
			var columns = source.visibleColumns();
			if (columns.length < 2) return;
			dragColumn = column.id;
			dropColumn = column.id;
			Platform.startPointerDrag(root, (x, _) -> {
				var target = columnAtX(x);
				if (target != null && target != dropColumn) dropColumn = target;
			}, (x, _) -> {
				var target = columnAtX(x);
				var from = dragColumn;
				dragColumn = "";
				dropColumn = "";
				if (target != null && target != from) source.moveColumnTo(from, target);
			});
		};
	}

	function moveKeyHandler(column:Column<T>):KeyboardEvent->Void {
		return event -> {
			var delta = switch event.key {
				case "ArrowLeft": -1;
				case "ArrowRight": 1;
				default: 0;
			};
			if (delta == 0) return;
			event.preventDefault();
			event.stopPropagation();
			source.moveColumn(column.id, delta);
		};
	}

	function resizeStart(column:Column<T>):MouseEvent->Void {
		return event -> {
			event.preventDefault();
			event.stopPropagation();
			resizeColumnId = column.id;
			resizeStartX = event.clientX;
			resizeStartWidth = source.columnWidth(column.id);
		};
	}

	function tableMouseMove(event:MouseEvent) {
		if (resizeColumnId == null) return;
		source.resizeColumn(resizeColumnId, resizeStartWidth + (event.clientX - resizeStartX));
	}

	function tableMouseUp(event:MouseEvent) {
		resizeColumnId = null;
	}

	function selectAllHandler(event:MouseEvent) {
		event.stopPropagation();
		var visible = visibleRowKeys();
		var current = source.selectedKeys();
		if (SelectionOps.allSelected(current, visible)) source.setSelected(SelectionOps.deselectVisible(current, visible))
		else source.setSelected(SelectionOps.selectVisible(current, visible));
		rowAnchorKey = null;
	}

	function rowCheckHandler(row:T):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			applyRowPointerSelection(row, rowKey(row), event, true);
		};
	}

	function consumeDragClick():Bool {
		if (!suppressScrollClick) return false;
		suppressScrollClick = false;
		return true;
	}

	function dragScrollMouseDown(event:MouseEvent) {
		if (scrollWrap == null) return;
		var target:Element = cast event.target;
		if (DragScroll.isInteractiveTarget(target, scrollWrap)) return;
		DragScroll.begin(event, scrollWrap, true, () -> {
			suppressScrollClick = true;
			haxe.Timer.delay(() -> { suppressScrollClick = false; }, 0);
		});
	}

	function rowClickHandler(row:T):MouseEvent->Void {
		return event -> {
			if (consumeDragClick()) return;
			applyRowPointerSelection(row, rowKey(row), event, false);
		};
	}

	function expandHandler(row:T):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			source.toggleExpanded(row);
		};
	}

	function reorderHandler(row:T, delta:Int):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			source.moveRow(rowKey(row), delta);
		};
	}

	function isActiveCell(rowKey:String, columnId:String):Bool {
		var cell = source.activeCell();
		return cell != null && cell.rowKey == rowKey && cell.columnId == columnId;
	}

	function cellTabIndex(row:T, column:Column<T>):Int {
		if (isActiveCell(rowKey(row), column.id)) return 0;
		if (source.activeCell() == null) {
			var rows = navigationRows();
			var columns = source.visibleColumns();
			if (rows.length > 0 && columns.length > 0 && rowKey(rows[0]) == rowKey(row) && columns[0].id == column.id) return 0;
		}
		return -1;
	}

	function cellClickHandler(row:T, column:Column<T>):MouseEvent->Void {
		return event -> {
			if (consumeDragClick()) return;
			var target:Element = cast event.target;
			if (target != null && (target.localName == "input" || target.localName == "textarea")) return;
			var key = rowKey(row);
			var ctrl = event.ctrlKey || event.metaKey;
			if (editable && column.editable && isActiveCell(key, column.id) && !event.shiftKey && !ctrl) {
				source.startEdit(row, column.id);
				pendingEditFocus = true;
				pendingFocusRow = null;
				pendingFocusCol = null;
				event.stopPropagation();
				return;
			}
			if (event.shiftKey) {
				source.ensureRangeAnchor();
				applyRowPointerSelection(row, key, event, false);
				source.selectCell(row, column.id, true);
			} else {
				applyRowPointerSelection(row, key, event, false);
				source.selectCell(row, column.id, false);
			}
			pendingFocusRow = null;
			pendingFocusCol = null;
			focusCell(key, column.id);
			event.stopPropagation();
		};
	}

	function editText(row:T, column:Column<T>):String {
		var value = source.cellValue(row, column);
		return value == null ? "" : Std.string(value);
	}

	function coerceEdit(row:T, column:Column<T>, raw:String):Dynamic {
		var original = column.accessor(row);
		if (Std.isOfType(original, Float) || Std.isOfType(original, Int)) {
			var parsed = Std.parseFloat(raw);
			return Math.isNaN(parsed) ? raw : parsed;
		}
		if (Std.isOfType(original, Bool)) {
			var normalized = raw.toLowerCase();
			return normalized == "true" || normalized == "1";
		}
		return raw;
	}

	function editInputHandler(row:T, column:Column<T>):Event->Void {
		return event -> {
			var input:InputElement = cast event.currentTarget;
			source.setEditValue(row, column.id, coerceEdit(row, column, input.value));
		};
	}

	function editKeyHandler(row:T, column:Column<T>):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter") {
				event.preventDefault();
				event.stopPropagation();
				source.commitEdit();
			} else if (event.key == "Escape") {
				event.preventDefault();
				event.stopPropagation();
				source.cancelEdit();
			} else if (event.key == "Tab") {
				event.stopPropagation();
				source.commitEdit();
				pendingEditFocus = false;
			}
		};
	}

	function editBlurHandler(row:T, column:Column<T>):Event->Void {
		return _ -> {
			if (source.isEditing(row, column.id)) source.commitEdit();
		};
	}

	function stopClick(event:MouseEvent) {
		event.stopPropagation();
	}

	function activeColumn(row:T, column:Column<T>):Bool
		return isActiveCell(rowKey(row), column.id);

	function rowElementId(key:String):String
		return baseId() + "-row-" + key;

	function detailElementId(key:String):String
		return baseId() + "-detailrow-" + key;

	function subscribeScroll() {
		if (!needsScrollTracking() || scrollUnsub != null || scrollWrap == null) return;
		if (virtual) {
			// (a changing top spacer would otherwise make the browser's scroll anchoring chase it)
			Platform.disableScrollAnchoring(scrollWrap);
		}
		scrollUnsub = Platform.onScroll(scrollWrap, () -> {
			var top = Platform.scrollTop(scrollWrap);
			var left = Platform.scrollLeft(scrollWrap);
			if (Math.abs(top - scrollTop) > 0.01 || Math.abs(left - scrollLeft) > 0.01) {
				tink.state.Scheduler.atomically(() -> {
					if (Math.abs(top - scrollTop) > 0.01) scrollTop = top;
					if (Math.abs(left - scrollLeft) > 0.01) scrollLeft = left;
				});
			}
		});
	}

	function unsubscribeScroll() {
		if (scrollUnsub != null) {
			scrollUnsub();
			scrollUnsub = null;
		}
	}

	function bindSize() {
		if (!(virtual && rowDetail != null) || tbodyRef == null) {
			if (sizeUnsub != null) {
				sizeUnsub();
				sizeUnsub = null;
			}
			return;
		}
		if (sizeUnsub != null) return;
		sizeUnsub = Platform.observeSize(tbodyRef, () -> measureVirtualRows());
	}

	function unbindSize() {
		if (sizeUnsub != null) {
			sizeUnsub();
			sizeUnsub = null;
		}
	}

	/** Measures rendered virtual rows (main row plus expanded detail) and updates the shared window. **/
	function measureVirtualRows() {
		if (!(virtual && rowDetail != null) || scrollWrap == null) return;
		var allRows = source.filteredRows();
		if (allRows.length != win.itemCount()) return;
		var range = win.range(scrollTop, viewportHeight(), headerHeight, overscan);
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
					if (scrollWrap != null) Platform.setScrollTop(scrollWrap, next);
				}
			}
			lastVirtualVersion = win.version;
			tink.state.Scheduler.atomically(() -> { virtualRev = virtualRev + 1; });
		}
	}

	function measureHeader() {
		if (scrollWrap == null || tbodyRef == null) return;
		var wrapRect = Platform.rect(scrollWrap);
		var bodyRect = Platform.rect(tbodyRef);
		if (wrapRect == null || bodyRect == null) return;
		var offset = bodyRect.y - wrapRect.y + Platform.scrollTop(scrollWrap);
		if (offset < 0) offset = 0;
		if (Math.abs(offset - headerHeight) > 0.5) {
			tink.state.Scheduler.atomically(() -> { headerHeight = offset; });
		}
		var headRow = root == null ? null : Platform.byId(root, baseId() + "-head-row");
		var rowRect = headRow == null ? null : Platform.rect(headRow);
		if (rowRect != null && rowRect.height > 0 && Math.abs(rowRect.height - headerRowHeight) > 0.5) {
			tink.state.Scheduler.atomically(() -> { headerRowHeight = rowRect.height; });
		}
	}

	override function viewDidMount() {
		lastVirtualVersion = win.version;
		source.setKeepSelection(keepSelection);
		if (needsScrollTracking()) subscribeScroll();
		bindSize();
		syncHeaderIndeterminate();
	}

	override function viewDidUpdate() {
		source.setKeepSelection(keepSelection);
		syncHeaderIndeterminate();
		if (pendingFocusRow != null && pendingFocusCol != null) {
			var cell = Platform.byId(root, cellElementId(pendingFocusRow, pendingFocusCol));
			if (cell != null) {
				var targetColumn = source.columnById(pendingFocusCol);
				if (targetColumn != null) ensureHorizontal(cell, targetColumn);
				Platform.focus(cell);
				if (Platform.activeElement(root) == cell) {
					pendingFocusRow = null;
					pendingFocusCol = null;
				}
			}
		}
		if (pendingEditFocus) {
			var editing = source.editing();
			if (editing == null) pendingEditFocus = false;
			else {
				var input = Platform.byId(root, editInputId(editing.rowKey, editing.columnId));
				if (input != null) {
					Platform.focus(input);
					if (Platform.activeElement(root) == input) pendingEditFocus = false;
				}
			}
		}
		if (needsScrollTracking()) {
			subscribeScroll();
			bindSize();
			if (virtual) {
				measureHeader();
				if (rowDetail != null) measureVirtualRows();
			}
		} else {
			unsubscribeScroll();
			bindSize();
		}
		if (resetVirtualScroll && scrollWrap != null) {
			resetVirtualScroll = false;
			if (scrollTop != 0) {
				tink.state.Scheduler.atomically(() -> { scrollTop = 0; });
				Platform.setScrollTop(scrollWrap, 0);
			}
		}
		if (win.version != lastVirtualVersion) {
			lastVirtualVersion = win.version;
			tink.state.Scheduler.atomically(() -> { virtualRev = virtualRev + 1; });
		}
	}

	override function viewWillUnmount() {
		unsubscribeScroll();
		unbindSize();
	}

	function navigationRows():Array<T>
		return virtual ? source.filteredRows() : source.visibleRows();

	function rowIndexByKey(rows:Array<T>, key:String):Int {
		for (i in 0...rows.length) if (rowKey(rows[i]) == key) return i;
		return -1;
	}

	function columnIndexById(columns:Array<Column<T>>, id:String):Int {
		for (i in 0...columns.length) if (columns[i].id == id) return i;
		return -1;
	}

	function viewportHeight():Float {
		if (virtual && scrollWrap != null) {
			var h = Platform.clientHeight(scrollWrap);
			if (h > 0) return Math.min(h, virtualHeight);
		}
		return virtualHeight;
	}

	function viewportWidth():Float {
		if (scrollWrap != null) {
			var w = Platform.clientWidth(scrollWrap);
			if (w > 0) return w;
		}
		return 0;
	}

	function visibleRowCount():Int {
		if (virtual) {
			var step = win.pageStep(scrollTop, viewportHeight(), headerHeight);
			return step + 1;
		}
		var rows = source.visibleRows();
		return rows.length < 1 ? 1 : rows.length;
	}

	function actionColumnCount():Int {
		var n = 0;
		if (showCheckboxes()) n++;
		if (reorderable) n++;
		if (rowDetail != null) n++;
		return n;
	}

	function pinnedInset():Float {
		var frozenWidth = 0.0;
		var firstFrozen:Null<Column<T>> = null;
		for (column in source.visibleColumns()) {
			if (column.frozen) {
				if (firstFrozen == null) firstFrozen = column;
				frozenWidth += source.columnWidth(column.id);
			}
		}
		if (firstFrozen != null) {
			var th = Platform.byId(root, baseId() + "-th-" + firstFrozen.id);
			var wr = scrollWrap == null ? null : Platform.rect(scrollWrap);
			var tr = th == null ? null : Platform.rect(th);
			if (wr != null && tr != null) {
				var action = tr.x - wr.x - frozenLeft(firstFrozen.id);
				if (action < 0) action = 0;
				return action + frozenWidth;
			}
		}
		return actionColumnCount() * 32.0 + frozenWidth;
	}

	function ensureHorizontal(cell:Element, column:Column<T>) {
		if (scrollWrap == null || cell == null || column.frozen) return;
		var cr = Platform.rect(cell);
		var wr = Platform.rect(scrollWrap);
		if (cr == null || wr == null) return;
		var visibleWidth = viewportWidth();
		var rightEdge = visibleWidth > 0 ? wr.x + visibleWidth + 1 : wr.x + wr.width;
		var leftEdge = wr.x + pinnedInset();
		var next = scrollLeft;
		if (cr.x < leftEdge - 0.5) next = scrollLeft + (cr.x - leftEdge);
		else if (cr.x + cr.width > rightEdge - 0.5) next = scrollLeft + (cr.x + cr.width - (rightEdge - 0.5));
		if (next < 0) next = 0;
		if (Math.abs(next - scrollLeft) > 0.5) {
			scrollLeft = next;
			Platform.setScrollLeft(scrollWrap, next);
		}
	}

	function ensureCellVisible(row:T, column:Column<T>) {
		var key = rowKey(row);
		if (scrollWrap == null) return;
		if (virtual) {
			var rows = source.filteredRows();
			var index = rowIndexByKey(rows, key);
			if (index < 0) index = win.indexOfKey(key);
			if (index >= 0) {
				var next = win.ensureVisible(index, scrollTop, viewportHeight(), headerHeight);
				if (Math.abs(next - scrollTop) > 0.5) {
					scrollTop = next;
					Platform.setScrollTop(scrollWrap, next);
				}
			}
		} else {
			var cell = Platform.byId(root, cellElementId(key, column.id));
			if (cell != null) Platform.scrollIntoView(cell);
		}
		var rendered = Platform.byId(root, cellElementId(key, column.id));
		if (rendered != null) ensureHorizontal(rendered, column);
	}

	function columnPageTarget(columns:Array<Column<T>>, currentIndex:Int, delta:Int):Int {
		if (scrollWrap == null) {
			var index = currentIndex + delta;
			if (index < 0) index = 0;
			if (index >= columns.length) index = columns.length - 1;
			return index;
		}
		var wr = Platform.rect(scrollWrap);
		if (wr == null) return currentIndex;
		if (delta > 0) {
			for (i in currentIndex + 1...columns.length) {
				var el = Platform.byId(root, baseId() + "-th-" + columns[i].id);
				var r = el == null ? null : Platform.rect(el);
				if (r != null && r.x + r.width > wr.x + wr.width - 0.5) return i;
			}
			return columns.length - 1;
		} else {
			var i = currentIndex - 1;
			while (i >= 0) {
				var el = Platform.byId(root, baseId() + "-th-" + columns[i].id);
				var r = el == null ? null : Platform.rect(el);
				if (r != null && r.x < wr.x + 0.5) return i;
				i--;
			}
			return 0;
		}
	}

	function keyDown(event:KeyboardEvent) {
		var target:Element = cast event.target;
		if (target != null) {
			var tag = target.localName;
			if (tag == "input" || tag == "textarea" || tag == "select") return;
			if (target != root && target.getAttribute("role") != "gridcell") return;
		}
		var key = event.key;
		var ctrl = event.ctrlKey || event.metaKey;
		if (key == "Escape" && selectionMode == SelectionMode.Multiple) {
			if (source.selectedKeys().length > 0) {
				source.setSelected([]);
				rowAnchorKey = null;
				event.preventDefault();
			}
			return;
		}
		if (ctrl && key.toLowerCase() == "c") {
			var text = source.selectedCellText();
			Platform.clipboardWrite(root, text);
			event.preventDefault();
			return;
		}
		if (ctrl && key.toLowerCase() == "v") {
			Platform.clipboardRead(root, text -> { if (text != null) source.pasteText(text); });
			event.preventDefault();
			return;
		}
		if (ctrl && key.toLowerCase() == "a") {
			if (selectionMode == SelectionMode.Multiple) {
				source.selectAllFiltered();
				rowAnchorKey = null;
				event.preventDefault();
			}
			return;
		}
		var rows = navigationRows();
		var columns = source.visibleColumns();
		if (rows.length == 0 || columns.length == 0) return;
		var active = source.activeCell();
		if (active == null) {
			var firstRow = rows[0];
			var firstCol = columns[0];
			source.selectCell(firstRow, firstCol.id, false);
			if (selectionMode == SelectionMode.Single) source.selectRow(firstRow, false);
			rowAnchorKey = rowKey(firstRow);
			pendingFocusRow = rowKey(firstRow);
			pendingFocusCol = firstCol.id;
			ensureCellVisible(firstRow, firstCol);
			event.preventDefault();
			return;
		}
		var rowIndex = rowIndexByKey(rows, active.rowKey);
		var colIndex = columnIndexById(columns, active.columnId);
		if (rowIndex < 0) rowIndex = 0;
		if (colIndex < 0) colIndex = 0;
		var currentRow = rows[rowIndex];
		var currentCol = columns[colIndex];
		if (key == " " || key == "Spacebar") {
			event.preventDefault();
			var activeKey = rowKey(currentRow);
			if (selectionMode == SelectionMode.Multiple) {
				var visible = visibleRowKeys();
				var current = source.selectedKeys();
				if (event.shiftKey) {
					source.ensureRangeAnchor();
					var anchor = anchorKeyFor(visible, activeKey);
					source.setSelected(ctrl ? SelectionOps.deltaRange(current, visible, anchor, activeKey) : SelectionOps.shiftRange(visible, anchor, activeKey));
					rowAnchorKey = anchor;
				} else {
					var next = ctrl ? SelectionOps.toggle(current, activeKey) : (checkboxSelection ? SelectionOps.toggle(current, activeKey) : SelectionOps.selectOnly(activeKey));
					source.setSelected(next);
					rowAnchorKey = activeKey;
					source.selectCell(currentRow, currentCol.id, false);
				}
			} else if (selectionMode == SelectionMode.Single) {
				source.selectRow(currentRow, false);
				rowAnchorKey = activeKey;
			}
			return;
		}
		if (key == "Enter" || key == "F2") {
			if (editable && currentCol.editable) {
				source.startEdit(currentRow, currentCol.id);
				pendingEditFocus = true;
				event.preventDefault();
			}
			return;
		}
		var extend = event.shiftKey;
		var pageDown = key == "PageDown";
		var pageUp = key == "PageUp";
		if ((pageDown || pageUp) && !virtual && paging && source.pageCount() > 1 && !extend) {
			var newPage = source.page() + (pageDown ? 1 : -1);
			if (newPage >= 1 && newPage <= source.pageCount()) {
				source.setPage(newPage);
				var nextRows = source.visibleRows();
				if (nextRows.length > 0) {
					var row = nextRows[0];
					var col = columns[colIndex];
					source.selectCell(row, col.id, false);
					if (selectionMode == SelectionMode.Single) source.selectRow(row, false);
					rowAnchorKey = rowKey(row);
					pendingFocusRow = rowKey(row);
					pendingFocusCol = col.id;
					ensureCellVisible(row, col);
				}
				event.preventDefault();
			}
			return;
		}
		var nextRow = rowIndex;
		var nextCol = colIndex;
		var pageStep = visibleRowCount() - 1;
		if (pageStep < 1) pageStep = 1;
		var handled = true;
		switch key {
			case "ArrowUp": if (ctrl) nextRow = 0 else nextRow--;
			case "ArrowDown": if (ctrl) nextRow = rows.length - 1 else nextRow++;
			case "ArrowLeft":
				if (ctrl) nextCol = columnPageTarget(columns, colIndex, -1) else nextCol--;
			case "ArrowRight":
				if (ctrl) nextCol = columnPageTarget(columns, colIndex, 1) else nextCol++;
			case "Home":
				if (ctrl) { nextRow = 0; nextCol = 0; } else nextCol = 0;
			case "End":
				if (ctrl) { nextRow = rows.length - 1; nextCol = columns.length - 1; } else nextCol = columns.length - 1;
			case "PageUp": nextRow = rowIndex - pageStep;
			case "PageDown": nextRow = rowIndex + pageStep;
			default: handled = false;
		}
		if (!handled) return;
		event.preventDefault();
		// On a paged grid, ArrowDown on the last row opens the next page at its first row;
		// ArrowUp on the first row opens the previous page at its last row. Shift/Ctrl arrows
		// keep their in-page range/edge behavior.
		if (!extend && !ctrl && !virtual && paging && source.pageCount() > 1) {
			var pageDelta = 0;
			if (key == "ArrowDown" && nextRow >= rows.length && source.page() < source.pageCount()) pageDelta = 1;
			else if (key == "ArrowUp" && nextRow < 0 && source.page() > 1) pageDelta = -1;
			if (pageDelta != 0) {
				source.setPage(source.page() + pageDelta);
				var pageRows = source.visibleRows();
				if (pageRows.length > 0) {
					var row = pageDelta > 0 ? pageRows[0] : pageRows[pageRows.length - 1];
					var column = columns[colIndex];
					source.selectCell(row, column.id, false);
					if (selectionMode == SelectionMode.Single) source.selectRow(row, false);
					rowAnchorKey = rowKey(row);
					pendingFocusRow = rowKey(row);
					pendingFocusCol = column.id;
					ensureCellVisible(row, column);
				}
				return;
			}
		}
		if (nextRow < 0) nextRow = 0;
		if (nextRow >= rows.length) nextRow = rows.length - 1;
		if (nextCol < 0) nextCol = 0;
		if (nextCol >= columns.length) nextCol = columns.length - 1;
		var row = rows[nextRow];
		var column = columns[nextCol];
		var targetKey = rowKey(row);
		if (extend) {
			source.ensureRangeAnchor();
			if (selectionMode == SelectionMode.Multiple) {
				var visible = visibleRowKeys();
				var anchor = anchorKeyFor(visible, targetKey);
				var current = source.selectedKeys();
				// Ctrl/Cmd+Shift+Arrow toggles the range (delta); plain Shift replaces with the range.
				source.setSelected(ctrl ? SelectionOps.deltaRange(current, visible, anchor, targetKey) : SelectionOps.shiftRange(visible, anchor, targetKey));
				rowAnchorKey = anchor;
			} else if (selectionMode == SelectionMode.Single) source.selectRow(row, false);
			source.selectCell(row, column.id, true);
		} else {
			source.selectCell(row, column.id, false);
			if (selectionMode == SelectionMode.Single) source.selectRow(row, false);
			rowAnchorKey = targetKey;
		}
		pendingFocusRow = targetKey;
		pendingFocusCol = column.id;
		ensureCellVisible(row, column);
	}

	function hasSummary():Bool {
		for (column in source.visibleColumns()) if (column.summary != null) return true;
		return false;
	}

	function hasFrozenColumns():Bool {
		for (column in source.visibleColumns()) if (column.frozen) return true;
		return false;
	}

	function needsScrollTracking():Bool
		return virtual || hasFrozenColumns();

	function pinTransform(withX:Bool, withY:Bool):String {
		var tx = withX ? scrollLeft : 0.0;
		var ty = withY && virtual ? scrollTop : 0.0;
		return "translate(" + Std.string(tx) + "px, " + Std.string(ty) + "px)";
	}

	function stickyHeaders():Bool
		return virtual && Platform.supportsStickyTableHeaders();

	function headerStyle(column:Column<T>):Dynamic {
		var style:Dynamic = {width: Std.string(source.columnWidth(column.id)) + "px", textAlign: Std.string(column.align)};
		var withY = virtual && !stickyHeaders();
		if (withY) style.zIndex = "5";
		if (column.frozen || withY) style.transform = pinTransform(column.frozen, withY);
		if (column.frozen) style.zIndex = "6";
		return style;
	}

	function filterHeaderStyle(column:Column<T>):Dynamic {
		var style:Dynamic = {};
		var withY = virtual && !stickyHeaders();
		if (stickyHeaders()) style.top = Std.string(headerRowHeight) + "px";
		if (withY) style.zIndex = "4";
		if (column.frozen || withY) style.transform = pinTransform(column.frozen, withY);
		if (column.frozen) style.zIndex = "5";
		return style;
	}

	function actionHeaderStyle():Dynamic {
		var style:Dynamic = {};
		var withY = virtual && !stickyHeaders();
		if (withY) style.zIndex = "5";
		style.transform = pinTransform(true, withY);
		return style;
	}

	function actionCellStyle():Dynamic {
		if (scrollLeft == 0 && !virtual) return null;
		return {transform: pinTransform(true, false), zIndex: "2"};
	}

	function cellStyle(column:Column<T>):Dynamic {
		var style:Dynamic = {};
		var any = false;
		if (virtual && rowDetail == null) {
			style.height = Std.string(rowHeight) + "px";
			any = true;
		}
		if (column.frozen) {
			style.transform = pinTransform(true, false);
			style.zIndex = "2";
			any = true;
		}
		return any ? style : null;
	}

	function summaryStyle(column:Column<T>):Dynamic {
		if (!column.frozen) return null;
		return {transform: pinTransform(true, false), zIndex: "3"};
	}

	function summaryActionStyle():Dynamic {
		if (scrollLeft == 0) return null;
		return {transform: pinTransform(true, false), zIndex: "3"};
	}

	function frozenLeft(columnId:String):Float {
		var offset = 0.0;
		for (column in source.visibleColumns()) {
			if (column.id == columnId) return offset;
			if (column.frozen) offset += source.columnWidth(column.id);
		}
		return 0.0;
	}

	function render() {
		var base = baseId();
		var columns = source.visibleColumns();
		var loading = source.loading();
		var error = source.error();
		var useVirtual = virtual && !loading && error == null;
		var allRows = useVirtual ? source.filteredRows() : [];
		var rows = useVirtual ? [] : source.visibleRows();
		var totalRows = useVirtual ? allRows.length : source.totalCount();
		var startIndex = 0;
		var endIndex = rows.length;
		var topSpacer = 0.0;
		var bottomSpacer = 0.0;
		if (virtual) {
			var virtualKeys = [for (row in allRows) rowKey(row)];
			win.configure(virtualKeys, rowDetail == null ? rowHeight : null, rowHeight);
			if (win.keysChanged && scrollTop != 0) resetVirtualScroll = true;
		}
		if (loading || error != null) rows = [];
		if (useVirtual) {
			var range = win.range(scrollTop, viewportHeight(), headerHeight, overscan);
			startIndex = range.startIndex;
			endIndex = range.endIndex;
			rows = allRows.slice(startIndex, endIndex);
			topSpacer = range.topSpacer;
			bottomSpacer = range.bottomSpacer;
			totalRows = allRows.length;
		}
		var count = columnCount();
		var selectedKeys = source.selectedKeys();
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.grid, className)}
			data-loading={loading ? "true" : "false"}
			onkeydown={keyDown}
			onmousemove={tableMouseMove}
			onmouseup={tableMouseUp}
		>
			<if {searchable}>
				<div class={css.searchRow}>
					<input
						id={base + "-search"}
						type="search"
						class={css.searchInput}
						value={source.search()}
						placeholder="Search…"
						aria-label="Search table"
						oninput={searchChanged}
					/>
				</div>
			</if>
			<div
				id={base + "-wrap"}
				ref={scrollWrap}
				class={Classes.join(css.tableWrap, useVirtual ? css.tableWrapVirtual : "")}
				style={useVirtual ? {height: Std.string(virtualHeight) + "px"} : null}
				onmousedown={dragScrollMouseDown}
			>
				<table
					id={base + "-table"}
					class={css.table}
					role="grid"
					aria-label={ariaLabel}
					aria-rowcount={Std.string(totalRows)}
					aria-colcount={Std.string(columns.length)}
					data-virtual={useVirtual ? "true" : "false"}
				>
					<thead>
						<tr id={base + "-head-row"} role="row">
							<if {rowDetail != null}>
								<th class={css.expandHeader} data-pinned="true" style={actionHeaderStyle()} aria-hidden="true"></th>
							</if>
							<if {showCheckboxes()}>
								<th class={css.checkHeader} data-pinned="true" style={actionHeaderStyle()}>
									<input
										id={base + "-select-all"}
										type="checkbox"
										class={css.rowCheckbox}
										ref={selectAllInput}
										checked={SelectionOps.allSelected(source.selectedKeys(), visibleRowKeys())}
										aria-label="Select all rows"
										onclick={selectAllHandler}
									/>
								</th>
							</if>
							<if {reorderable}>
								<th class={css.reorderHeader} data-pinned="true" style={actionHeaderStyle()} aria-hidden="true"></th>
							</if>
							<for {column in columns}>
								<th
									id={base + "-th-" + column.id}
									class={css.th}
									scope="col"
									data-column-id={column.id}
									data-frozen={column.frozen ? "true" : "false"}
									data-dragging={dragColumn == column.id ? "true" : "false"}
									data-drop={dropColumn == column.id && dragColumn != "" && dragColumn != column.id ? "true" : "false"}
									style={headerStyle(column)}
									aria-sort={sortAria(column)}
								>
									<div class={css.thInner}>
										<if {movable}>
											<button
												id={base + "-move-" + column.id}
												type="button"
												class={css.dragHandle}
												aria-label={"Move column " + column.label}
												title="Drag or use arrow keys to move column"
												onmousedown={dragStart(column)}
												onkeydown={moveKeyHandler(column)}
											><Icon name={More} size={Size.Sm} /></button>
										</if>
										<button
											id={base + "-sort-" + column.id}
											type="button"
											class={css.sortButton}
											disabled={!column.sortable}
											aria-label={"Sort " + column.label}
											onclick={sortHandler(column)}
										>
											<span>{column.label}</span>
											<if {sortIcon(column) != null}>
												<Icon name={sortIcon(column)} size={Size.Sm} />
											</if>
										</button>
										<span
											id={base + "-resize-" + column.id}
											class={css.resizeHandle}
											role="separator"
											aria-orientation="vertical"
											aria-label={"Resize " + column.label}
											onmousedown={resizeStart(column)}
										></span>
									</div>
								</th>
							</for>
						</tr>
						<if {filterable}>
							<tr class={css.filterRow}>
								<if {rowDetail != null}><th data-pinned="true" style={actionHeaderStyle()}></th></if>
								<if {showCheckboxes()}><th data-pinned="true" style={actionHeaderStyle()}></th></if>
								<if {reorderable}><th data-pinned="true" style={actionHeaderStyle()}></th></if>
								<for {column in columns}>
									<th id={base + "-filter-th-" + column.id} class={css.filterCell} style={filterHeaderStyle(column)}>
										<if {column.filterable}>
											<div class={css.filterBox}>
												<button
													id={base + "-op-" + column.id}
													type="button"
													class={css.opButton}
													aria-label={"Filter operator for " + column.label}
													title={Std.string(source.filterOperator(column.id))}
													onclick={cycleOperator(column)}
												>{operatorSymbol(source.filterOperator(column.id))}</button>
												<input
													id={base + "-filter-" + column.id}
													type="text"
													class={css.filterInput}
													value={filterValue(column)}
													placeholder="Filter"
													aria-label={"Filter " + column.label}
													oninput={filterHandler(column)}
												/>
											</div>
										</if>
									</th>
								</for>
							</tr>
						</if>
					</thead>
					<tbody ref={tbodyRef}>
						<if {useVirtual && startIndex > 0}>
							<tr key="top-spacer" class={css.spacerRow} aria-hidden="true"><td colSpan={count} style={{height: Std.string(topSpacer) + "px", padding: "0", border: "none"}}></td></tr>
						</if>
						<if {loading}>
							<tr role="row" data-row-key={null} data-status="loading"><td class={css.statusCell} colSpan={count} role="status">{loadingText}</td></tr>
						</if>
						<if {!loading && error != null}>
							<tr role="row" data-row-key={null} data-status="error"><td class={Classes.join(css.statusCell, css.statusError)} colSpan={count} role="alert">{error}</td></tr>
						</if>
						<if {!loading && error == null && rows.length == 0}>
							<tr role="row" data-row-key={null} data-status="empty"><td class={css.statusCell} colSpan={count}>{emptyText}</td></tr>
						</if>
						<for {row in rows}>
								<tr
									key={"row-" + rowKey(row)}
									id={rowElementId(rowKey(row))}
									class={css.row}
									role="row"
									data-row-key={rowKey(row)}
									data-selected={selectedKeys.indexOf(rowKey(row)) >= 0 ? "true" : "false"}
									aria-selected={selectionMode != SelectionMode.None ? (selectedKeys.indexOf(rowKey(row)) >= 0 ? "true" : "false") : null}
									onclick={rowClickHandler(row)}
								>
									<if {rowDetail != null}>
										<td class={css.expandCell}>
											<button
												id={base + "-expand-" + rowKey(row)}
												type="button"
												class={css.expandButton}
												aria-label={source.isExpanded(row) ? "Collapse row" : "Expand row"}
												aria-expanded={source.isExpanded(row) ? "true" : "false"}
												onclick={expandHandler(row)}
											>
												<Icon name={source.isExpanded(row) ? ChevronDown : ChevronRight} size={Size.Sm} />
											</button>
										</td>
									</if>
									<if {showCheckboxes()}>
										<td class={css.checkCell}>
											<input
												id={base + "-select-" + rowKey(row)}
												type="checkbox"
												class={css.rowCheckbox}
												checked={selectedKeys.indexOf(rowKey(row)) >= 0}
												aria-label={"Select row " + rowKey(row)}
												onclick={rowCheckHandler(row)}
											/>
										</td>
									</if>
									<if {reorderable}>
										<td class={css.reorderCell}>
											<button
												id={base + "-up-" + rowKey(row)}
												type="button"
												class={css.reorderButton}
												aria-label="Move row up"
												onclick={reorderHandler(row, -1)}
											>
												<Icon name={ChevronUp} size={Size.Sm} />
											</button>
											<button
												id={base + "-down-" + rowKey(row)}
												type="button"
												class={css.reorderButton}
												aria-label="Move row down"
												onclick={reorderHandler(row, 1)}
											>
												<Icon name={ChevronDown} size={Size.Sm} />
											</button>
										</td>
									</if>
									<for {column in columns}>
										<td
											id={cellElementId(rowKey(row), column.id)}
											class={css.td}
											role="gridcell"
											data-row-key={rowKey(row)}
											data-column-id={column.id}
											data-selected={source.isCellSelected(rowKey(row), column.id) ? "true" : "false"}
											data-active={isActiveCell(rowKey(row), column.id) ? "true" : "false"}
											data-editable={(editable && column.editable) ? "true" : "false"}
											data-frozen={column.frozen ? "true" : "false"}
											data-pinned={column.frozen ? "true" : "false"}
											style={cellStyle(column)}
											tabIndex={cellTabIndex(row, column)}
											onclick={cellClickHandler(row, column)}
										>
											<if {editable && source.isEditing(row, column.id)}>
												<input
													id={editInputId(rowKey(row), column.id)}
													type="text"
													class={css.editInput}
													value={editText(row, column)}
													aria-label={"Edit " + column.label}
													onclick={stopClick}
													oninput={editInputHandler(row, column)}
													onkeydown={editKeyHandler(row, column)}
													onblur={editBlurHandler(row, column)}
												/>
											<else>
												<if {column.renderer != null}>
													{column.renderer(source.cellValue(row, column), row)}
												<else>
													{source.cellText(row, column)}
												</if>
											</if>
										</td>
									</for>
								</tr>
								<if {rowDetail != null && source.isExpanded(row)}>
									<tr key={"detail-" + rowKey(row)} id={detailElementId(rowKey(row))} class={css.detailRow} role="row">
										<td colSpan={count}>{rowDetail(row)}</td>
									</tr>
								</if>
							</for>
						<if {useVirtual && endIndex < allRows.length}>
							<tr key="bottom-spacer" class={css.spacerRow} aria-hidden="true"><td colSpan={count} style={{height: Std.string(bottomSpacer) + "px", padding: "0", border: "none"}}></td></tr>
						</if>
					</tbody>
					<if {hasSummary() && !loading && error == null && rows.length > 0}>
						<tfoot>
							<tr class={css.summaryRow}>
								<if {rowDetail != null}><td data-pinned="true" style={summaryActionStyle()}></td></if>
								<if {showCheckboxes()}><td data-pinned="true" style={summaryActionStyle()}></td></if>
								<if {reorderable}><td data-pinned="true" style={summaryActionStyle()}></td></if>
								<for {column in columns}>
									<td id={base + "-summary-" + column.id} class={css.summaryCell} style={summaryStyle(column)}>{column.summary != null ? column.summary(source.filteredRows()) : ""}</td>
								</for>
							</tr>
						</tfoot>
					</if>
				</table>
			</div>
			<if {paging && !useVirtual}>
				<div class={css.pagerRow}>
					<Pagination id={base + "-pagination"} page={source.page()} pageCount={source.pageCount()} onChange={p -> source.setPage(p)} />
					<span id={base + "-page-info"} class={css.pageInfo}>{"Page " + source.page() + " of " + source.pageCount() + " · " + source.totalCount() + " rows"}</span>
				</div>
			</if>
			<if {useVirtual}>
				<div class={css.pagerRow}>
					<span id={base + "-page-info"} class={css.pageInfo}>{"Virtual scroll · " + totalRows + " rows"}</span>
				</div>
			</if>
		</div>;
	}
}
