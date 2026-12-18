package nextui.nav;

import coconut.ui.Ref;
import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.collections.ListAction;
import nextui.collections.ListSection;
import nextui.collections.SelectionOps;
import nextui.css.UiCss;
import nextui.data.SelectionMode;
import nextui.internal.DragScroll;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

private typedef FlatEntry<T> = {
	item:T,
	key:String,
	index:Int
}

private typedef SectionView<T> = {
	section:ListSection<T>,
	rows:Array<FlatEntry<T>>
}

/**
 Composable listbox. The generic form takes items plus itemKey and a
 renderItem callback; a ListItem array still renders through the built-in
 media/description/badge row. Supports controlled single/multiple selection,
 sections with sticky headers, an index rail, inset/list-group styling,
 swipe actions with an always-available actions toggle, drag/keyboard reorder,
 empty/loading states and a CollectionHandle. Legacy selected/onSelect callers
 keep working.
**/
class List<T> extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");
	static inline var ACTION_WIDTH = 64.0;

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<T> = [];
	@:attribute var itemKey:Null<T->String> = null;
	@:attribute var renderItem:Null<(T, ItemState)->RenderResult> = null;
	/** Optional per-item disabled predicate (ListItem.disabled is used when absent). */
	@:attribute var isItemDisabled:Null<T->Bool> = null;
	@:skipCheck @:attribute var sections:Null<Array<ListSection<T>>> = null;
	/** Legacy single-selection value (with onSelect); new callers use selectedKeys/selectionMode. */
	@:attribute var selected:String = "";
	@:attribute var onSelect:String->Void = null;
	@:attribute var selectionMode:SelectionMode = SelectionMode.None;
	/** Show a leading checkbox per row in Multiple mode (Model B: any click toggles and keeps the selection). */
	@:attribute var checkboxSelection:Bool = false;
	/** Keep selection across item/filter/sort changes; false clears it when visible keys change. */
	@:attribute var keepSelection:Bool = false;
	@:skipCheck @:attribute var selectedKeys:Array<String> = [];
	@:attribute var onSelectedChange:Array<String>->Void = null;
	@:attribute var activeKey:String = null;
	@:attribute var onActiveChange:String->Void = null;
	@:attribute var onActivate:T->Void = null;
	@:attribute var activateOnClick:Bool = false;
	@:attribute var inset:Bool = false;
	@:attribute var showIndex:Bool = false;
	@:attribute var stickyHeaders:Bool = true;
	@:attribute var swipeActions:Null<T->Array<ListAction>> = null;
	@:attribute var onAction:Null<(T, String)->Void> = null;
	@:attribute var reorderable:Bool = false;
	@:attribute var onReorder:Null<Array<T>->Void> = null;
	@:attribute var loading:Bool = false;
	@:attribute var loadingText:String = "Loading…";
	@:attribute var emptyText:String = "No items";
	@:skipCheck @:attribute var handle:Ref<CollectionHandle> = null;
	@:attribute var ariaLabel:String = "List";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:ref var indexScrollEl:Element;
	@:state var localActive:String = null;
	@:state var openActionsKey:String = null;
	@:state var swipeDragKey:String = null;
	@:state var swipeDragOffset:Float = 0;
	@:state var indexMaxHeight:Float = 0;
	@:state var indexCanUp:Bool = false;
	@:state var indexCanDown:Bool = false;
	var indexAncestor:Null<Element> = null;
	var indexSizeUnsub:Null<Void->Void> = null;
	var indexResizeUnsub:Null<Void->Void> = null;
	var indexScrollUnsub:Null<Void->Void> = null;
	var indexSuppressClick:Bool = false;
	var suppressScrollClick:Bool = false;
	var handleImpl:CollectionHandle = null;
	var swipeKey:Null<String> = null;
	var selectionAnchor:Null<String> = null;
	var lastVisibleSig:Null<String> = null;
	var lastSelectedSig:Null<String> = null;
	var suppressClickKey:Null<String> = null;
	var pendingFocusReorder:Null<String> = null;

	function baseId():String
		return id == null ? "list" : id;

	function hasSections():Bool
		return sections != null && sections.length > 0;

	function legacyMode():Bool
		return selectionMode == SelectionMode.None && (selected != "" || onSelect != null);

	function effectiveMode():SelectionMode {
		if (selectionMode != SelectionMode.None) return selectionMode;
		if (legacyMode() || onSelectedChange != null || selectedKeys.length > 0) return SelectionMode.Single;
		return SelectionMode.None;
	}

	function effectiveActive():Null<String>
		return activeKey != null ? activeKey : localActive;

	function hasActive(key:String):Bool {
		var active = effectiveActive();
		return active != null && active == key;
	}

	function effectiveSelected():Array<String> {
		if (selectionMode != SelectionMode.None || onSelectedChange != null || selectedKeys.length > 0) return selectedKeys;
		if (legacyMode()) return selected == "" ? [] : [selected];
		return [];
	}

	function isSelected(key:String):Bool
		return effectiveSelected().indexOf(key) >= 0;

	function showCheckboxes():Bool
		return selectionMode == SelectionMode.Multiple && checkboxSelection;

	function visibleKeys():Array<String>
		return [for (entry in flatEntries()) entry.key];

	function selectableKeys():Array<String>
		return [for (entry in flatEntries()) if (!itemDisabled(entry.item)) entry.key];

	/** Shared click/Ctrl/Shift/Ctrl+Shift rules for a row or its checkbox in Multiple mode. */
	function applyPointerSelection(item:T, key:String, event:MouseEvent, fromCheckbox:Bool) {
		if (selectionMode != SelectionMode.Multiple || itemDisabled(item)) return;
		var visible = selectableKeys();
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
			// Model B: any row/checkbox click toggles and preserves other selections.
			next = SelectionOps.toggle(current, key);
			selectionAnchor = key;
		} else {
			next = SelectionOps.selectOnly(key);
			selectionAnchor = key;
		}
		applySelection(next, key);
	}

	function applyKeyboardRange(previousKey:String, nextKey:String, ctrl:Bool) {
		if (selectionMode != SelectionMode.Multiple || nextKey == null) return;
		var visible = selectableKeys();
		var anchor = selectionAnchor != null && visible.indexOf(selectionAnchor) >= 0 ? selectionAnchor
			: (previousKey != null && visible.indexOf(previousKey) >= 0 ? previousKey : nextKey);
		var current = effectiveSelected();
		var next = ctrl ? SelectionOps.deltaRange(current, visible, anchor, nextKey) : SelectionOps.shiftRange(visible, anchor, nextKey);
		selectionAnchor = anchor;
		applySelection(next, nextKey);
	}

	function selectAllVisible() {
		applySelection(SelectionOps.selectVisible(effectiveSelected(), selectableKeys()), null);
		selectionAnchor = null;
	}

	function clearVisibleSelection() {
		applySelection(SelectionOps.deselectVisible(effectiveSelected(), selectableKeys()), null);
		selectionAnchor = null;
	}

	function clearSelection() {
		applySelection([], null);
		selectionAnchor = null;
	}

	function syncSelectionView(initial:Bool) {
		var visibleSig = SelectionOps.signature(visibleKeys());
		var selected = effectiveSelected();
		var selectedSig = SelectionOps.signature(selected);
		if (initial || keepSelection || effectiveMode() != SelectionMode.Multiple) {
			lastVisibleSig = visibleSig;
			lastSelectedSig = selectedSig;
			return;
		}
		if (lastVisibleSig != null && visibleSig != lastVisibleSig) {
			var external = lastSelectedSig != null && selectedSig != lastSelectedSig;
			selectionAnchor = null;
			if (!external && selected.length > 0) {
				lastSelectedSig = "";
				tink.state.Scheduler.atomically(() -> applySelection([], null));
				selectedSig = "";
			}
		}
		lastVisibleSig = visibleSig;
		lastSelectedSig = selectedSig;
	}

	function asListItem(item:T):ListItem
		return cast item;

	function itemDisabled(item:T):Bool {
		if (isItemDisabled != null) return isItemDisabled(item);
		if (Std.isOfType(item, ListItem)) return asListItem(item).disabled;
		return false;
	}

	function keyOfItem(item:T, index:Int):String {
		if (itemKey != null) return itemKey(item);
		if (Std.isOfType(item, ListItem)) return asListItem(item).id;
		return Std.string(index);
	}

	function labelFor(item:T, key:String):String {
		if (Std.isOfType(item, ListItem)) return asListItem(item).label;
		return key;
	}

	function flatEntries():Array<FlatEntry<T>> {
		var out:Array<FlatEntry<T>> = [];
		var index = 0;
		if (hasSections()) {
			for (section in sections) {
				for (item in section.items) {
					var key = keyOfItem(item, index);
					out.push({item: item, key: key, index: index});
					index++;
				}
			}
		} else {
			for (item in items) {
				var key = keyOfItem(item, index);
				out.push({item: item, key: key, index: index});
				index++;
			}
		}
		return out;
	}

	function buildSectionViews():Array<SectionView<T>> {
		var out:Array<SectionView<T>> = [];
		if (!hasSections()) return out;
		var index = 0;
		for (section in sections) {
			var rows:Array<FlatEntry<T>> = [];
			for (item in section.items) {
				var key = keyOfItem(item, index);
				rows.push({item: item, key: key, index: index});
				index++;
			}
			out.push({section: section, rows: rows});
		}
		return out;
	}

	function itemState(entry:FlatEntry<T>):ItemState
		return new ItemState(entry.key, entry.index, flatEntries().length, hasActive(entry.key), isSelected(entry.key), itemDisabled(entry.item));

	function rowElementId(key:String):String
		return key;

	function sectionHeaderId(sectionId:String):String
		return baseId() + "-section-" + sectionId;

	function indexButtonId(sectionId:String):String
		return baseId() + "-index-" + sectionId;

	function actionButtonId(key:String, actionId:String):String
		return baseId() + "-action-" + key + "-" + actionId;

	function actionsToggleId(key:String):String
		return baseId() + "-actions-" + key;

	function reorderHandleId(key:String):String
		return baseId() + "-reorder-" + key;

	function setActive(key:String) {
		if (key == null || key == effectiveActive()) return;
		if (activeKey == null) localActive = key;
		if (onActiveChange != null) onActiveChange(key);
	}

	function applySelection(next:Array<String>, primaryKey:Null<String>) {
		if (onSelectedChange != null) onSelectedChange(next);
		if (onSelect != null && primaryKey != null && next.indexOf(primaryKey) >= 0) onSelect(primaryKey);
	}

	function selectSingle(key:String) {
		applySelection([key], key);
	}

	function toggleKey(key:String) {
		var current = effectiveSelected();
		var next = current.copy();
		var index = next.indexOf(key);
		if (index >= 0) next.splice(index, 1);
		else next.push(key);
		if (onSelectedChange != null) onSelectedChange(next);
		if (onSelect != null && next.indexOf(key) >= 0) onSelect(key);
	}

	function itemForKey(key:String):Null<T> {
		for (entry in flatEntries()) if (entry.key == key) return entry.item;
		return null;
	}

	function activateKey(key:String) {
		if (onActivate == null) return;
		var item = itemForKey(key);
		if (item != null) onActivate(item);
	}

	function setOpenActions(key:Null<String>) {
		if (key == null) {
			openActionsKey = null;
			return;
		}
		var item = itemForKey(key);
		if (item == null) return;
		var actions = actionsFor(item);
		if (actions == null || actions.length == 0) return;
		openActionsKey = key;
	}

	function actionsFor(item:T):Array<ListAction> {
		if (swipeActions == null) return [];
		var actions = swipeActions(item);
		return actions == null ? [] : actions;
	}

	function isInteractiveTarget(target:Element):Bool {
		if (target == null) return false;
		if (target == root) return false;
		var tag = target.localName;
		if (tag == "button" || tag == "a" || tag == "input" || tag == "textarea" || tag == "select") return true;
		if (target.getAttribute("contenteditable") == "true") return true;
		return false;
	}

	function rowFromTarget(target:Element):Null<Element> {
		var el:Element = target;
		while (el != null && el != root) {
			if (el.getAttribute("role") == "option") return el;
			el = el.parentElement;
		}
		return null;
	}

	function optionRows():Array<Element> {
		if (root == null) return [];
		return [for (el in Platform.focusables(root)) if (el.getAttribute("role") == "option") el];
	}

	function setActiveAndFocus(key:String) {
		setActive(key);
		var el = Platform.byId(root, key);
		if (el != null) Platform.focus(el);
	}

	function clickRow(item:T, key:String, event:MouseEvent) {
		if (itemDisabled(item)) return;
		setActive(key);
		var mode = effectiveMode();
		if (mode == SelectionMode.Multiple) applyPointerSelection(item, key, event, false);
		else if (mode == SelectionMode.Single) selectSingle(key);
		if (activateOnClick) activateKey(key);
	}

	function rowClickHandler(item:T, key:String):MouseEvent->Void {
		return event -> {
			if (consumeDragClick()) return;
			if (suppressClickKey == key) {
				suppressClickKey = null;
				return;
			}
			var target:Element = cast event.target;
			if (isInteractiveTarget(target)) return;
			clickRow(item, key, event);
		};
	}

	function rowCheckHandler(item:T, key:String):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			if (itemDisabled(item)) return;
			applyPointerSelection(item, key, event, true);
		};
	}

	function focusHandler(key:String):Event->Void {
		return _ -> setActive(key);
	}

	function keyDown(event:KeyboardEvent) {
		var target:Element = cast event.target;
		if (target != null) {
			var tag = target.localName;
			if (tag == "input" || tag == "textarea" || tag == "select") return;
			if (target.getAttribute("contenteditable") == "true") return;
		}
		var key = event.key;
		var ctrl = event.ctrlKey || event.metaKey;
		if (ctrl && key.toLowerCase() == "a" && effectiveMode() == SelectionMode.Multiple) {
			event.preventDefault();
			event.stopPropagation();
			selectAllVisible();
			return;
		}
		if (key == "Escape") {
			if (openActionsKey != null) {
				event.preventDefault();
				event.stopPropagation();
				setOpenActions(null);
			} else if (effectiveMode() == SelectionMode.Multiple && effectiveSelected().length > 0) {
				event.preventDefault();
				event.stopPropagation();
				clearSelection();
			}
			return;
		}
		if (key == "ArrowDown" || key == "ArrowUp" || key == "Home" || key == "End") {
			var rows = optionRows();
			if (rows.length == 0) return;
			var active = Platform.activeElement(root);
			var row = active == null ? null : rowFromTarget(active);
			var previousKey = row != null ? row.getAttribute("data-key") : effectiveActive();
			var current = row == null ? -1 : rows.indexOf(row);
			var next = switch key {
				case "Home": 0;
				case "End": rows.length - 1;
				case "ArrowUp": current < 0 ? rows.length - 1 : (current - 1 + rows.length) % rows.length;
				default: current < 0 ? 0 : (current + 1) % rows.length;
			};
			event.preventDefault();
			event.stopPropagation();
			var nextKey = rows[next].getAttribute("data-key");
			if (nextKey != null) setActive(nextKey);
			Platform.focus(rows[next]);
			Platform.scrollIntoView(rows[next]);
			if (effectiveMode() == SelectionMode.Multiple && nextKey != null) {
				if (event.shiftKey) applyKeyboardRange(previousKey, nextKey, ctrl);
				else selectionAnchor = nextKey;
			}
			return;
		}
		if (key == "Enter" || key == " " || key == "Spacebar") {
			var row = target == null ? null : rowFromTarget(target);
			if (row == null) return;
			// Interactive children (action/reorder/toggle buttons) handle their own keys.
			if (target != row && isInteractiveTarget(target)) return;
			var rowKey = row.getAttribute("data-key");
			if (rowKey == null) return;
			var item = itemForKey(rowKey);
			if (item == null || itemDisabled(item)) return;
			event.preventDefault();
			event.stopPropagation();
			var mode = effectiveMode();
			if (key == "Enter") {
				setActive(rowKey);
				if (mode == SelectionMode.Single) selectSingle(rowKey);
				activateKey(rowKey);
			} else {
				setActive(rowKey);
				if (mode == SelectionMode.Multiple) {
					var visible = selectableKeys();
					var current = effectiveSelected();
					if (event.shiftKey) {
						var anchor = selectionAnchor != null && visible.indexOf(selectionAnchor) >= 0 ? selectionAnchor : rowKey;
						applySelection(ctrl ? SelectionOps.deltaRange(current, visible, anchor, rowKey) : SelectionOps.shiftRange(visible, anchor, rowKey), rowKey);
						selectionAnchor = anchor;
					} else {
						applySelection(ctrl ? SelectionOps.toggle(current, rowKey) : (checkboxSelection ? SelectionOps.toggle(current, rowKey) : SelectionOps.selectOnly(rowKey)), rowKey);
						selectionAnchor = rowKey;
					}
				} else if (mode == SelectionMode.Single) selectSingle(rowKey);
			}
		}
	}

	// ---- swipe actions

	function swipeStartHandler(item:T, key:String):MouseEvent->Void {
		return event -> {
			if (event.button != 0) return;
			if (swipeActions == null) return;
			var target:Element = cast event.target;
			if (isInteractiveTarget(target)) return;
			var actions = actionsFor(item);
			if (actions.length == 0) return;
			// Keep the row from starting a text selection or a native drag while swiping.
			event.preventDefault();
			var el:Element = cast event.currentTarget;
			var width = actions.length * ACTION_WIDTH;
			var wasOpen = openActionsKey == key;
			var startOffset = wasOpen ? -width : 0.0;
			var startX = event.clientX;
			var startY = event.clientY;
			var moved = false;
			swipeKey = key;
			suppressClickKey = null;
			Platform.startPointerDrag(el, (x, y) -> {
				if (swipeKey != key) return;
				var dx = x - startX;
				var dy = y - startY;
				if (!moved) {
					if (Math.abs(dx) < 4 || Math.abs(dx) <= Math.abs(dy)) return;
					moved = true;
					if (openActionsKey != null && openActionsKey != key) setOpenActions(null);
				}
				var offset = startOffset + dx;
				if (offset > 0) offset = 0;
				if (offset < -width) offset = -width;
				swipeDragKey = key;
				swipeDragOffset = offset;
			}, (x, y) -> {
				swipeKey = null;
				var dx = x - startX;
				var offset = startOffset + dx;
				if (offset > 0) offset = 0;
				if (offset < -width) offset = -width;
				swipeDragKey = null;
				swipeDragOffset = 0;
				if (moved) {
					// Closed rows only stay open when fully swiped out; an open row
					// closes once dragged back past half of the action width.
					var shouldOpen = wasOpen ? offset <= -width * 0.5 : offset <= -width + 0.5;
					setOpenActions(shouldOpen ? key : null);
					suppressClickKey = key;
				}
			});
		};
	}

	function actionsToggleHandler(key:String):Event->Void {
		return event -> {
			event.stopPropagation();
			if (openActionsKey == key) setOpenActions(null);
			else setOpenActions(key);
		};
	}

	function actionHandler(item:T, action:ListAction):Event->Void {
		return event -> {
			event.stopPropagation();
			if (action.disabled) return;
			openActionsKey = null;
			if (onAction != null) onAction(item, action.id);
		};
	}

	// ---- reorder

	function reorderTargetIndex(y:Float):Int {
		var entries = flatEntries();
		var best = -1;
		var bestDist = 1e9;
		for (entry in entries) {
			var el = Platform.byId(root, rowElementId(entry.key));
			if (el == null) continue;
			var rect = Platform.rect(el);
			if (rect == null) continue;
			var dist = Math.abs(y - (rect.y + rect.height / 2));
			if (dist < bestDist) {
				bestDist = dist;
				best = entry.index;
			}
		}
		return best;
	}

	function reorderDragStart(key:String):MouseEvent->Void {
		return event -> {
			if (event.button != 0 || hasSections() || onReorder == null) return;
			event.preventDefault();
			event.stopPropagation();
			Platform.startPointerDrag(root, (x, y) -> {
				reorderTargetIndex(y);
			}, (x, y) -> {
				var target = reorderTargetIndex(y);
				finishReorder(key, target);
			});
		};
	}

	function finishReorder(key:String, targetIndex:Int) {
		if (hasSections() || onReorder == null || targetIndex < 0) return;
		var entries = flatEntries();
		var sourceIndex = -1;
		for (e in entries) if (e.key == key) sourceIndex = e.index;
		if (sourceIndex < 0 || targetIndex == sourceIndex) return;
		var next:Array<T> = [for (e in entries) e.item];
		var moved = next[sourceIndex];
		next.splice(sourceIndex, 1);
		if (targetIndex > next.length) targetIndex = next.length;
		next.insert(targetIndex, moved);
		pendingFocusReorder = key;
		onReorder(next);
	}

	function reorderKeyHandler(key:String):KeyboardEvent->Void {
		return event -> {
			var delta = switch event.key {
				case "ArrowUp": -1;
				case "ArrowDown": 1;
				default: 0;
			};
			if (delta == 0) return;
			event.preventDefault();
			event.stopPropagation();
			if (hasSections() || onReorder == null) return;
			var entries = flatEntries();
			var sourceIndex = -1;
			for (e in entries) if (e.key == key) sourceIndex = e.index;
			if (sourceIndex < 0) return;
			var target = sourceIndex + delta;
			if (target < 0 || target >= entries.length) return;
			finishReorder(key, target);
		};
	}

	// ---- index rail, handle and lifecycle

	function jumpToSection(sectionId:String) {
		if (root == null) return;
		var el = Platform.byId(root, sectionHeaderId(sectionId));
		if (el != null) Platform.scrollIntoView(el);
	}

	function jumpToKey(key:String) {
		if (root == null) return;
		if (hasSections()) {
			for (section in sections) if (section.id == key) {
				jumpToSection(key);
				return;
			}
		}
		var el = Platform.byId(root, rowElementId(key));
		if (el != null) Platform.scrollIntoView(el);
	}

	function jumpToIndex(index:Int) {
		var entries = flatEntries();
		if (index < 0) index = 0;
		if (index >= entries.length) index = entries.length - 1;
		if (index >= 0) jumpToKey(entries[index].key);
	}

	function moveActiveIndex(delta:Int):Bool {
		var entries = flatEntries();
		if (entries.length == 0) return false;
		var active = effectiveActive();
		var index = -1;
		for (e in entries) if (e.key == active) index = e.index;
		if (index < 0) index = delta >= 0 ? 0 : entries.length - 1;
		else {
			index += delta;
			if (index < 0) index = 0;
			if (index >= entries.length) index = entries.length - 1;
		}
		var key = entries[index].key;
		setActive(key);
		var el = Platform.byId(root, rowElementId(key));
		if (el != null) Platform.scrollIntoView(el);
		return true;
	}

	function activateActive():Bool {
		var active = effectiveActive();
		if (active == null) return false;
		var item = itemForKey(active);
		if (item == null) return false;
		var mode = effectiveMode();
		if (mode == SelectionMode.Single) selectSingle(active);
		activateKey(active);
		return true;
	}

	function makeHandle():CollectionHandle {
		if (handleImpl != null) return handleImpl;
		var h = new CollectionHandle();
		h.scrollToIndex = index -> jumpToIndex(index);
		h.scrollToKey = key -> jumpToKey(key);
		h.moveActive = delta -> moveActiveIndex(delta);
		h.moveActivePage = delta -> moveActiveIndex(delta * 5);
		h.moveActiveEdge = first -> {
			var entries = flatEntries();
			if (entries.length == 0) return false;
			var key = entries[first ? 0 : entries.length - 1].key;
			setActive(key);
			var el = Platform.byId(root, rowElementId(key));
			if (el != null) Platform.focus(el);
			return true;
		};
		h.activateActive = () -> activateActive();
		h.activeId = () -> {
			var active = effectiveActive();
			return active;
		};
		h.focus = () -> {
			var rows = optionRows();
			if (rows.length > 0) Platform.focus(rows[0]);
		};
		h.selectedKeys = () -> effectiveSelected().copy();
		h.selectAllVisible = () -> selectAllVisible();
		h.clearVisibleSelection = () -> clearVisibleSelection();
		h.clearSelection = () -> clearSelection();
		handleImpl = h;
		return h;
	}

	/**
	 Keep the index rail sticky inside its vertical scroll container and cap its
	 height to that container's viewport (or the page viewport), so a long rail
	 scrolls independently instead of scrolling away with the list.
	**/
	function measureIndexRail() {
		if (root == null || !hasSections() || !showIndex) return;
		var h = indexAncestor != null ? Platform.clientHeight(indexAncestor) : Platform.viewport(root).height;
		if (h > 0 && Math.abs(h - indexMaxHeight) > 0.5) {
			tink.state.Scheduler.atomically(() -> { indexMaxHeight = h; });
		}
	}

	function syncIndexRail() {
		if (root == null) return;
		if (!hasSections() || !showIndex) {
			if (indexSizeUnsub != null) {
				indexSizeUnsub();
				indexSizeUnsub = null;
			}
			indexAncestor = null;
			if (indexMaxHeight != 0) tink.state.Scheduler.atomically(() -> { indexMaxHeight = 0; });
			return;
		}
		var ancestor = Platform.scrollParent(root);
		if (ancestor != indexAncestor) {
			if (indexSizeUnsub != null) {
				indexSizeUnsub();
				indexSizeUnsub = null;
			}
			indexAncestor = ancestor;
			if (ancestor != null) indexSizeUnsub = Platform.observeSize(ancestor, () -> measureIndexRail());
		}
		measureIndexRail();
	}

	function syncIndexScroll() {
		var active = hasSections() && showIndex && indexScrollEl != null;
		if (!active) {
			if (indexScrollUnsub != null) {
				indexScrollUnsub();
				indexScrollUnsub = null;
			}
			if (indexCanUp || indexCanDown) {
				tink.state.Scheduler.atomically(() -> {
					indexCanUp = false;
					indexCanDown = false;
				});
			}
			return;
		}
		if (indexScrollUnsub == null) indexScrollUnsub = Platform.onScroll(indexScrollEl, measureIndexScroll);
		measureIndexScroll();
	}

	function measureIndexScroll() {
		if (indexScrollEl == null) return;
		var top = Platform.scrollTop(indexScrollEl);
		var view = Platform.clientHeight(indexScrollEl);
		var total = Platform.scrollHeight(indexScrollEl);
		var up = top > 0.5;
		var down = top + view < total - 0.5;
		if (up != indexCanUp || down != indexCanDown) {
			tink.state.Scheduler.atomically(() -> {
				indexCanUp = up;
				indexCanDown = down;
			});
		}
	}

	function scrollIndexBy(delta:Float) {
		if (indexScrollEl == null) return;
		var top = Platform.scrollTop(indexScrollEl);
		var view = Platform.clientHeight(indexScrollEl);
		var max = Platform.scrollHeight(indexScrollEl) - view;
		if (max < 0) max = 0;
		var next = top + delta;
		if (next < 0) next = 0;
		if (next > max) next = max;
		Platform.setScrollTop(indexScrollEl, next);
		measureIndexScroll();
	}

	function indexPageStep():Float {
		if (indexScrollEl == null) return 40;
		var view = Platform.clientHeight(indexScrollEl);
		return view > 40 ? view * 0.8 : 40;
	}

	function scrollIndexUp(event:Event) {
		event.stopPropagation();
		scrollIndexBy(-indexPageStep());
	}

	function scrollIndexDown(event:Event) {
		event.stopPropagation();
		scrollIndexBy(indexPageStep());
	}

	function indexButtonClick(sectionId:String) {
		if (indexSuppressClick) {
			indexSuppressClick = false;
			return;
		}
		jumpToSection(sectionId);
	}

	function indexRailMouseDown(event:MouseEvent) {
		if (event.button != 0 || indexScrollEl == null) return;
		event.stopPropagation();
		var target:Element = cast event.target;
		var startedOnButton = false;
		var node:Element = target;
		while (node != null && node != indexScrollEl) {
			if (node.localName == "button") {
				startedOnButton = true;
				break;
			}
			node = node.parentElement;
		}
		var startY = event.clientY;
		var startTop = Platform.scrollTop(indexScrollEl);
		var moved = false;
		indexSuppressClick = false;
		Platform.startPointerDrag(indexScrollEl, (x, y) -> {
			var dy = y - startY;
			if (!moved && Math.abs(dy) > 3) moved = true;
			if (moved) {
				Platform.setScrollTop(indexScrollEl, startTop - dy);
				measureIndexScroll();
			}
		}, (x, y) -> {
			if (moved && startedOnButton) {
				indexSuppressClick = true;
				haxe.Timer.delay(() -> { indexSuppressClick = false; }, 0);
			}
		});
	}

	override function viewDidMount() {
		if (handle != null) handle(makeHandle());
		if (root != null) indexResizeUnsub = Platform.onResize(root, () -> measureIndexRail());
		syncIndexRail();
		syncIndexScroll();
		syncSelectionView(true);
	}

	override function viewDidUpdate() {
		syncIndexRail();
		syncIndexScroll();
		syncSelectionView(false);
		if (pendingFocusReorder != null) {
			var el = Platform.byId(root, reorderHandleId(pendingFocusReorder));
			if (el != null) {
				Platform.focus(el);
				if (Platform.activeElement(root) == el) pendingFocusReorder = null;
			} else pendingFocusReorder = null;
		}
	}

	override function viewWillUnmount() {
		if (handle != null) handle(null);
		if (indexSizeUnsub != null) {
			indexSizeUnsub();
			indexSizeUnsub = null;
		}
		if (indexResizeUnsub != null) {
			indexResizeUnsub();
			indexResizeUnsub = null;
		}
		if (indexScrollUnsub != null) {
			indexScrollUnsub();
			indexScrollUnsub = null;
		}
	}

	function consumeDragClick():Bool {
		if (!suppressScrollClick) return false;
		suppressScrollClick = false;
		return true;
	}

	function dragScrollMouseDown(event:MouseEvent) {
		if (root == null) return;
		var scroll = indexAncestor != null ? indexAncestor : Platform.scrollParent(root);
		if (scroll == null) return;
		var target:Element = cast event.target;
		if (DragScroll.isInteractiveTarget(target, root)) return;
		DragScroll.begin(event, scroll, false, () -> {
			suppressScrollClick = true;
			haxe.Timer.delay(() -> { suppressScrollClick = false; }, 0);
		});
	}

	function renderRow(entry:FlatEntry<T>, total:Int):RenderResult {
		var key = entry.key;
		var item = entry.item;
		var actions = actionsFor(item);
		var open = openActionsKey == key && actions.length > 0;
		var disabled = itemDisabled(item);
		var selected = isSelected(key);
		var active = hasActive(key);
		var actionWidth = actions.length * ACTION_WIDTH;
		var dragging = swipeDragKey == key;
		var offset = dragging ? swipeDragOffset : (open ? -actionWidth : 0.0);
		return <div
			id={rowElementId(key)}
			key={"row-" + key}
			class={css.listRow}
			role="option"
			tabIndex={disabled ? -1 : 0}
			aria-selected={selected ? "true" : "false"}
			aria-disabled={disabled ? "true" : null}
			data-key={key}
			data-index={Std.string(entry.index)}
			data-active={active ? "true" : "false"}
			data-selected={selected ? "true" : "false"}
			data-actions-open={open ? "true" : "false"}
			data-swipeable={actions.length > 0 ? "true" : "false"}
			data-swiping={dragging ? "true" : "false"}
			onfocus={focusHandler(key)}
			onclick={rowClickHandler(item, key)}
			onmousedown={swipeStartHandler(item, key)}
		>
			<div id={baseId() + "-content-" + key} class={css.listRowContent} data-dragging={dragging ? "true" : "false"} style={offset != 0 ? {transform: "translateX(" + Std.string(offset) + "px)"} : null}>
				<if {showCheckboxes()}>
					<input
						id={baseId() + "-select-" + key}
						type="checkbox"
						class={css.listCheckbox}
						checked={selected}
						disabled={disabled}
						aria-label={"Select " + labelFor(item, key)}
						onclick={rowCheckHandler(item, key)}
					/>
				</if>
				<if {reorderable && !hasSections() && !disabled}>
					<button
						id={reorderHandleId(key)}
						type="button"
						class={css.listReorderHandle}
						aria-label={"Reorder " + labelFor(item, key)}
						title="Drag or use ArrowUp/ArrowDown to reorder"
						onmousedown={reorderDragStart(key)}
						onkeydown={reorderKeyHandler(key)}
					>⋮⋮</button>
				</if>
				<if {renderItem != null}>
					{renderItem(item, new ItemState(key, entry.index, total, active, selected, disabled))}
				<else>
					<if {Std.isOfType(item, ListItem)}>
						<if {asListItem(item).avatar != null}>
							<span class={css.listAvatar}>{asListItem(item).avatar}</span>
						</if>
						<if {asListItem(item).avatar == null && asListItem(item).icon != null}><Icon name={asListItem(item).icon} size={Size.Sm} /></if>
						<span class={css.listItemMain}>
							<span class={css.listLabel}>{asListItem(item).label}</span>
							<if {asListItem(item).description != null}><span class={css.listDescription}>{asListItem(item).description}</span></if>
						</span>
						<if {asListItem(item).badge != null}><span class={css.listBadge}>{asListItem(item).badge}</span></if>
					<else>
						<span class={css.listItemMain}><span class={css.listLabel}>{Std.string(item)}</span></span>
					</if>
				</if>
				<if {actions.length > 0}>
					<button
						id={actionsToggleId(key)}
						type="button"
						class={css.listRowActionsToggle}
						aria-label={"Actions for " + labelFor(item, key)}
						aria-expanded={open ? "true" : "false"}
						onclick={actionsToggleHandler(key)}
					>⋯</button>
				</if>
			</div>
			<if {actions.length > 0}>
				<div class={css.listRowActions} aria-hidden={open ? null : "true"}>
					<for {action in actions}>
						<button
							id={actionButtonId(key, action.id)}
							type="button"
							class={Classes.join(css.listAction, action.destructive ? css.listActionDanger : "")}
							tabIndex={open ? 0 : -1}
							disabled={action.disabled}
							onclick={actionHandler(item, action)}
						>
							<if {action.icon != null}><Icon name={action.icon} size={Size.Sm} /></if>
							<span>{action.label}</span>
						</button>
					</for>
				</div>
			</if>
		</div>;
	}

	function render() {
		var entries = flatEntries();
		var total = entries.length;
		var sectionViews = buildSectionViews();
		var useIndex = hasSections() && showIndex;
		var status = "";
		var statusRole = "status";
		if (loading) status = loadingText
		else if (total == 0) status = emptyText;
		var listboxClass = Classes.join(css.listBody, inset ? css.listInset : "");
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.listRoot, className)}
			role={useIndex ? null : "listbox"}
			aria-label={useIndex ? null : ariaLabel}
			data-inset={inset ? "true" : "false"}
			data-index-rail={useIndex ? "true" : "false"}
			onkeydown={keyDown}
			onmousedown={dragScrollMouseDown}
		>
			<div
				id={useIndex ? baseId() + "-listbox" : null}
				class={listboxClass}
				role={useIndex ? "listbox" : null}
				aria-label={useIndex ? ariaLabel : null}
			>
				<if {status.length > 0}>
					<div id={baseId() + "-status"} class={css.listStatus} role={statusRole}>{status}</div>
				</if>
				<if {status.length == 0}>
					<if {hasSections()}>
						<for {view in sectionViews}>
							<div class={css.listSection}>
								<div id={sectionHeaderId(view.section.id)} class={stickyHeaders ? css.listSectionHeader : css.listSectionHeaderPlain} data-section-id={view.section.id} role="presentation">{view.section.label}</div>
								<div class={css.listSectionItems} role="group" aria-labelledby={sectionHeaderId(view.section.id)}>
									<for {entry in view.rows}>
										{renderRow(entry, total)}
									</for>
								</div>
							</div>
						</for>
					<else>
						<for {entry in entries}>
							{renderRow(entry, total)}
						</for>
					</if>
				</if>
			</div>
			<if {useIndex}>
				<div id={baseId() + "-index"} class={css.listIndex} style={indexMaxHeight > 0 ? {maxHeight: Std.string(indexMaxHeight) + "px"} : null} role="navigation" aria-label="List sections">
					<if {indexCanUp}>
						<button
							id={baseId() + "-index-up"}
							type="button"
							class={css.listIndexScrollButton}
							aria-label="Scroll sections up"
							onclick={scrollIndexUp}
						><Icon name={ChevronUp} size={Size.Sm} /></button>
					</if>
					<div id={baseId() + "-index-scroll"} ref={indexScrollEl} class={css.listIndexScroll} onmousedown={indexRailMouseDown}>
						<for {section in sections}>
							<button
								id={indexButtonId(section.id)}
								type="button"
								class={css.listIndexButton}
								aria-label={"Jump to " + section.label}
								onclick={_ -> indexButtonClick(section.id)}
							>{section.label}</button>
						</for>
					</div>
					<if {indexCanDown}>
						<button
							id={baseId() + "-index-down"}
							type="button"
							class={css.listIndexScrollButton}
							aria-label="Scroll sections down"
							onclick={scrollIndexDown}
						><Icon name={ChevronDown} size={Size.Sm} /></button>
					</if>
				</div>
			</if>
		</div>;
	}
}
