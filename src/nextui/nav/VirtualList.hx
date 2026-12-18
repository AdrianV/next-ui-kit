package nextui.nav;

import coconut.ui.Ref;
import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.collections.ListAction;
import nextui.collections.ListSection;
import nextui.collections.SelectionOps;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.data.SelectionMode;
import nextui.internal.DragScroll;
import nextui.internal.VirtualWindow;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

private typedef ListEntry<T> = {
	var key:String;
	var item:T;
	var itemIndex:Int;
	var sectionId:String;
	var sectionLabel:String;
	var isHeader:Bool;
}

private typedef EntrySet<T> = {
	var entries:Array<ListEntry<T>>;
	var keys:Array<String>;
	var itemEntries:Array<Int>;
	var itemKeys:Array<String>;
	var itemItems:Array<T>;
	var headerBySection:Map<String, Int>;
	var headerIndexByEntry:Array<Int>;
}

/**
 Scroll-driven virtual list with custom item markup, measured variable item
 heights, sections with pinned sticky headers, swipe actions with an
 always-available actions toggle, optional drag/keyboard reorder, an
 end-reached callback, controlled active/selection state and a CollectionHandle.
 Only the visible window (plus overscan) is rendered; the scroll offset drives
 top/bottom spacers.
**/
class VirtualList<T> extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");
	static inline var ACTION_WIDTH = 64.0;

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<T> = [];
	@:attribute var itemKey:Null<T->String> = null;
	@:attribute var renderItem:Null<(T, ItemState)->RenderResult> = null;
	/** Optional sections; when set, `items` is ignored and headers/rows are rendered in order. */
	@:skipCheck @:attribute var sections:Null<Array<ListSection<T>>> = null;
	/** Height of the scrollport in pixels. */
	@:attribute var height:Float = 320;
	/** Row height in fixed mode; the initial estimate in variable mode. */
	@:attribute var itemHeight:Float = 48;
	@:attribute var variableHeights:Bool = false;
	@:attribute var stickyHeaders:Bool = true;
	@:attribute var overscan:Int = 4;
	@:attribute var activeKey:String = null;
	@:attribute var onActiveChange:String->Void = null;
	@:attribute var selectionMode:SelectionMode = SelectionMode.None;
	/** Show a leading checkbox per row in Multiple mode (Model B: any click toggles and keeps the selection). */
	@:attribute var checkboxSelection:Bool = false;
	/** Keep selection across item/filter/sort changes; false clears it when visible keys change. */
	@:attribute var keepSelection:Bool = false;
	@:skipCheck @:attribute var selectedKeys:Array<String> = [];
	@:attribute var onSelectedChange:Array<String>->Void = null;
	@:attribute var onActivate:T->Void = null;
	@:attribute var activateOnClick:Bool = false;
	@:attribute var swipeActions:Null<T->Array<ListAction>> = null;
	@:attribute var onAction:Null<(T, String)->Void> = null;
	@:attribute var reorderable:Bool = false;
	@:attribute var onReorder:Null<Array<T>->Void> = null;
	@:attribute var onEndReached:Null<Void->Void> = null;
	@:attribute var endReachedThreshold:Float = 2.0;
	/** Accessible role of the scroll container: list (default) or listbox. */
	@:attribute var role:String = "list";
	@:attribute var focusable:Bool = true;
	@:skipCheck @:attribute var handle:Ref<CollectionHandle> = null;
	@:attribute var ariaLabel:String = "Virtual list";
	@:attribute var emptyText:String = "No items";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:ref var contentEl:Element;
	@:state var scrollTop:Float = 0;
	@:state var localActive:String = null;
	@:state var geometryRev:Int = 0;
	@:state var openActionsKey:String = null;
	@:state var swipeDragKey:String = null;
	@:state var swipeDragOffset:Float = 0;
	var win = new VirtualWindow();
	var scrollUnsub:Null<Void->Void> = null;
	var sizeUnsub:Null<Void->Void> = null;
	var handleImpl:CollectionHandle = null;
	var lastVersion:Int = -1;
	var pendingTarget:Null<String> = null;
	var pendingTries:Int = 0;
	var resetScroll:Bool = false;
	var swipeKey:Null<String> = null;
	var selectionAnchor:Null<String> = null;
	var lastVisibleSig:Null<String> = null;
	var lastSelectedSig:Null<String> = null;
	var suppressClickKey:Null<String> = null;
	var suppressScrollClick:Bool = false;
	var pendingFocusReorder:Null<String> = null;
	var endReachedArmed:Bool = true;
	var lastEndCount:Int = -1;

	function baseId():String
		return id == null ? "virtual-list" : id;

	function itemElementId(key:String):String
		return id + "-item-" + key;

	function sectionElementId(sectionId:String):String
		return id + "-section-" + sectionId;

	function reorderHandleId(key:String):String
		return baseId() + "-reorder-" + key;

	function actionsToggleId(key:String):String
		return baseId() + "-actions-" + key;

	function actionButtonId(key:String, actionId:String):String
		return baseId() + "-action-" + key + "-" + actionId;

	function hasSections():Bool
		return sections != null && sections.length > 0;

	function fixedMode():Bool
		return !variableHeights && !hasSections();

	function keyFor(item:T, index:Int):String
		return itemKey != null ? itemKey(item) : Std.string(index);

	function buildEntrySet():EntrySet<T> {
		var entries:Array<ListEntry<T>> = [];
		var itemEntries:Array<Int> = [];
		var itemKeys:Array<String> = [];
		var itemItems:Array<T> = [];
		var headerBySection:Map<String, Int> = new Map();
		var headerIndexByEntry:Array<Int> = [];
		var flatIndex = 0;
		if (hasSections()) {
			for (section in sections) {
				var headerIndex = entries.length;
				headerBySection.set(section.id, headerIndex);
				entries.push({key: "section:" + section.id, item: null, itemIndex: -1, sectionId: section.id, sectionLabel: section.label, isHeader: true});
				headerIndexByEntry.push(headerIndex);
				for (item in section.items) {
					var key = keyFor(item, flatIndex);
					itemEntries.push(entries.length);
					itemKeys.push(key);
					itemItems.push(item);
					entries.push({key: key, item: item, itemIndex: flatIndex, sectionId: section.id, sectionLabel: section.label, isHeader: false});
					headerIndexByEntry.push(headerIndex);
					flatIndex++;
				}
			}
		} else {
			for (item in items) {
				var key = keyFor(item, flatIndex);
				itemEntries.push(entries.length);
				itemKeys.push(key);
				itemItems.push(item);
				entries.push({key: key, item: item, itemIndex: flatIndex, sectionId: null, sectionLabel: null, isHeader: false});
				headerIndexByEntry.push(-1);
				flatIndex++;
			}
		}
		return {
			entries: entries,
			keys: [for (e in entries) e.key],
			itemEntries: itemEntries,
			itemKeys: itemKeys,
			itemItems: itemItems,
			headerBySection: headerBySection,
			headerIndexByEntry: headerIndexByEntry
		};
	}

	function effectiveActive():Null<String>
		return activeKey != null ? activeKey : localActive;

	function hasActive(key:String):Bool {
		var active = effectiveActive();
		return active != null && active == key;
	}

	function isSelected(key:String):Bool
		return selectedKeys.indexOf(key) >= 0;

	function itemRole():String
		return role == "listbox" ? "option" : "listitem";

	function viewportHeight():Float {
		if (root != null) {
			var h = Platform.clientHeight(root);
			if (h > 0) return h;
		}
		return height;
	}

	function stickyEnabled():Bool
		return hasSections() && stickyHeaders;

	function currentStickyHeader(set:EntrySet<T>):Int {
		if (!stickyEnabled()) return -1;
		var best = -1;
		for (i in 0...set.entries.length) {
			if (!set.entries[i].isHeader) continue;
			if (win.prefixAt(i) <= scrollTop + 0.5) best = i;
			else break;
		}
		return best;
	}

	function currentStickyHeight(set:EntrySet<T>):Float {
		var h = currentStickyHeader(set);
		return h >= 0 ? win.heightAt(h) : 0;
	}

	function stickyOffsetForEntry(set:EntrySet<T>, entryIndex:Int):Float {
		if (!stickyEnabled()) return 0;
		if (entryIndex < 0 || entryIndex >= set.headerIndexByEntry.length) return 0;
		var headerIndex = set.headerIndexByEntry[entryIndex];
		if (headerIndex < 0 || headerIndex == entryIndex) return 0;
		return win.heightAt(headerIndex);
	}

	function currentRange(set:EntrySet<T>) {
		if (stickyEnabled()) {
			var h = currentStickyHeight(set);
			return win.range(scrollTop + h, viewportHeight() - h, 0, overscan);
		}
		return win.range(scrollTop, viewportHeight(), 0, overscan);
	}

	function itemState(set:EntrySet<T>, entryIndex:Int):ItemState {
		var entry = set.entries[entryIndex];
		return new ItemState(entry.key, entry.itemIndex, set.itemKeys.length, hasActive(entry.key), isSelected(entry.key));
	}

	function setActive(key:String) {
		if (key == null || key == effectiveActive()) return;
		if (activeKey == null) localActive = key;
		if (onActiveChange != null) onActiveChange(key);
	}

	function showCheckboxes():Bool
		return selectionMode == SelectionMode.Multiple && checkboxSelection;

	function visibleKeys():Array<String>
		return buildEntrySet().itemKeys;

	function applySelected(next:Array<String>) {
		lastSelectedSig = SelectionOps.signature(next);
		if (onSelectedChange != null) onSelectedChange(next);
	}

	/** Shared click/Ctrl/Shift/Ctrl+Shift rules for a row or its checkbox in Multiple mode. */
	function applyPointerSelection(key:String, event:MouseEvent, fromCheckbox:Bool) {
		if (selectionMode == SelectionMode.None) return;
		if (selectionMode == SelectionMode.Single) {
			applySelected([key]);
			selectionAnchor = key;
			return;
		}
		var visible = visibleKeys();
		var current = selectedKeys;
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
		var current = selectedKeys;
		var next = ctrl ? SelectionOps.deltaRange(current, visible, anchor, nextKey) : SelectionOps.shiftRange(visible, anchor, nextKey);
		selectionAnchor = anchor;
		applySelected(next);
	}

	function selectAllVisible() {
		applySelected(SelectionOps.selectVisible(selectedKeys, visibleKeys()));
		selectionAnchor = null;
	}

	function clearVisibleSelection() {
		applySelected(SelectionOps.deselectVisible(selectedKeys, visibleKeys()));
		selectionAnchor = null;
	}

	function clearSelection() {
		applySelected([]);
		selectionAnchor = null;
	}

	function syncSelectionView(initial:Bool) {
		var visibleSig = SelectionOps.signature(visibleKeys());
		var selected = selectedKeys == null ? [] : selectedKeys;
		var selectedSig = SelectionOps.signature(selected);
		if (initial || keepSelection || selectionMode != SelectionMode.Multiple || onSelectedChange == null) {
			lastVisibleSig = visibleSig;
			lastSelectedSig = selectedSig;
			return;
		}
		if (lastVisibleSig != null && visibleSig != lastVisibleSig) {
			var external = lastSelectedSig != null && selectedSig != lastSelectedSig;
			selectionAnchor = null;
			if (!external && selected.length > 0) {
				lastSelectedSig = "";
				tink.state.Scheduler.atomically(() -> applySelected([]));
				selectedSig = "";
			}
		}
		lastVisibleSig = visibleSig;
		lastSelectedSig = selectedSig;
	}

	function activateEntry(set:EntrySet<T>, entryIndex:Int, fromPointer:Bool) {
		if (entryIndex < 0 || entryIndex >= set.entries.length) return;
		var entry = set.entries[entryIndex];
		if (entry.isHeader) return;
		setActive(entry.key);
		if (activateOnClick || !fromPointer) {
			if (onActivate != null) onActivate(entry.item);
		}
	}

	function isInteractiveTarget(target:Element):Bool {
		if (target == null) return false;
		if (target == root) return false;
		var tag = target.localName;
		if (tag == "button" || tag == "a" || tag == "input" || tag == "textarea" || tag == "select") return true;
		if (target.getAttribute("contenteditable") == "true") return true;
		return false;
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
		DragScroll.begin(event, root, false, () -> {
			suppressScrollClick = true;
			haxe.Timer.delay(() -> { suppressScrollClick = false; }, 0);
		});
	}

	function rowClickHandler(set:EntrySet<T>, entryIndex:Int):MouseEvent->Void {
		return event -> {
			if (consumeDragClick()) return;
			var entry = set.entries[entryIndex];
			if (entry.isHeader) return;
			if (suppressClickKey == entry.key) {
				suppressClickKey = null;
				return;
			}
			var target:Element = cast event.target;
			if (isInteractiveTarget(target)) return;
			pendingTarget = null;
			setActive(entry.key);
			if (selectionMode != SelectionMode.None) applyPointerSelection(entry.key, event, false);
			if (activateOnClick && onActivate != null) onActivate(entry.item);
		};
	}

	function rowCheckHandler(key:String):MouseEvent->Void {
		return event -> {
			event.stopPropagation();
			applyPointerSelection(key, event, true);
		};
	}

	function actionsFor(item:T):Array<ListAction> {
		if (swipeActions == null) return [];
		var actions = swipeActions(item);
		return actions == null ? [] : actions;
	}

	function setOpenActions(key:Null<String>) {
		if (key == null) {
			openActionsKey = null;
			return;
		}
		var set = buildEntrySet();
		var index = set.itemKeys.indexOf(key);
		if (index < 0) return;
		var actions = actionsFor(set.itemItems[index]);
		if (actions.length == 0) return;
		openActionsKey = key;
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

	function swipeStartHandler(item:T, key:String):MouseEvent->Void {
		return event -> {
			if (event.button != 0 || swipeActions == null) return;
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
					var shouldOpen = wasOpen ? offset <= -width * 0.5 : offset <= -width + 0.5;
					setOpenActions(shouldOpen ? key : null);
					suppressClickKey = key;
				}
			});
		};
	}

	function reorderTargetIndex(y:Float):Int {
		var set = buildEntrySet();
		var best = -1;
		var bestDist = 1e9;
		for (i in 0...set.itemKeys.length) {
			var el = Platform.byId(root, itemElementId(set.itemKeys[i]));
			if (el == null) continue;
			var rect = Platform.rect(el);
			if (rect == null) continue;
			var dist = Math.abs(y - (rect.y + rect.height / 2));
			if (dist < bestDist) {
				bestDist = dist;
				best = i;
			}
		}
		return best;
	}

	function finishReorder(key:String, targetIndex:Int) {
		if (hasSections() || onReorder == null || targetIndex < 0) return;
		var set = buildEntrySet();
		var sourceIndex = set.itemKeys.indexOf(key);
		if (sourceIndex < 0 || targetIndex == sourceIndex) return;
		if (targetIndex >= set.itemItems.length) targetIndex = set.itemItems.length - 1;
		var next = set.itemItems.copy();
		var moved = next[sourceIndex];
		next.splice(sourceIndex, 1);
		next.insert(targetIndex, moved);
		pendingFocusReorder = key;
		onReorder(next);
	}

	function reorderDragStart(key:String):MouseEvent->Void {
		return event -> {
			if (event.button != 0 || hasSections() || onReorder == null) return;
			event.preventDefault();
			event.stopPropagation();
			Platform.startPointerDrag(root, (x, y) -> {
				reorderTargetIndex(y);
			}, (x, y) -> {
				finishReorder(key, reorderTargetIndex(y));
			});
		};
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
			var set = buildEntrySet();
			var sourceIndex = set.itemKeys.indexOf(key);
			if (sourceIndex < 0) return;
			var target = sourceIndex + delta;
			if (target < 0 || target >= set.itemKeys.length) return;
			finishReorder(key, target);
		};
	}

	function bindScroll() {
		if (root == null || scrollUnsub != null) return;
		Platform.disableScrollAnchoring(root);
		scrollUnsub = Platform.onScroll(root, () -> {
			var top = Platform.scrollTop(root);
			if (Math.abs(top - scrollTop) > 0.01) {
				tink.state.Scheduler.atomically(() -> {
					scrollTop = top;
				});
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
		if (fixedMode() || contentEl == null) {
			if (sizeUnsub != null) {
				sizeUnsub();
				sizeUnsub = null;
			}
			return;
		}
		if (sizeUnsub != null) return;
		sizeUnsub = Platform.observeSize(contentEl, () -> measureRendered());
	}

	function unbindSize() {
		if (sizeUnsub != null) {
			sizeUnsub();
			sizeUnsub = null;
		}
	}

	function measureRendered() {
		if (fixedMode() || root == null) return;
		var set = buildEntrySet();
		if (win.itemCount() != set.entries.length) return;
		var range = currentRange(set);
		var heights = new Map<String, Float>();
		for (i in range.startIndex...range.endIndex) {
			var entry = set.entries[i];
			var el = Platform.byId(root, entry.isHeader ? sectionElementId(entry.sectionId) : itemElementId(entry.key));
			if (el == null) continue;
			var rect = Platform.rect(el);
			if (rect != null && rect.height > 0) heights.set(entry.key, rect.height);
		}
		if (!heights.keys().hasNext()) return;
		var before = win.version;
		var adjust = win.measure(heights, scrollTop, 0);
		if (win.version != before) {
			var next = scrollTop;
			if (Math.abs(adjust) > 0.5) {
				next = scrollTop + adjust;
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
		var set = buildEntrySet();
		var index = win.indexOfKey(pendingTarget);
		if (index < 0) {
			pendingTarget = null;
			return;
		}
		var target = win.scrollTopForIndex(index) - stickyOffsetForEntry(set, index);
		if (target < 0) target = 0;
		if (Math.abs(target - scrollTop) > 0.5 && pendingTries < 6) {
			pendingTries++;
			tink.state.Scheduler.atomically(() -> { scrollTop = target; });
			Platform.setScrollTop(root, target);
		} else {
			pendingTarget = null;
			pendingTries = 0;
		}
	}

	function jumpToEntry(set:EntrySet<T>, entryIndex:Int) {
		if (root == null || set.entries.length == 0) return;
		if (entryIndex < 0) entryIndex = 0;
		if (entryIndex >= set.entries.length) entryIndex = set.entries.length - 1;
		pendingTarget = set.entries[entryIndex].key;
		pendingTries = 0;
		var target = win.scrollTopForIndex(entryIndex) - stickyOffsetForEntry(set, entryIndex);
		if (target < 0) target = 0;
		if (Math.abs(target - scrollTop) > 0.5) {
			tink.state.Scheduler.atomically(() -> { scrollTop = target; });
			Platform.setScrollTop(root, target);
		}
		if (!fixedMode()) measureRendered();
	}

	function jumpToIndex(index:Int) {
		var set = buildEntrySet();
		if (set.itemKeys.length == 0) return;
		if (index < 0) index = 0;
		if (index >= set.itemKeys.length) index = set.itemKeys.length - 1;
		jumpToEntry(set, set.itemEntries[index]);
	}

	function jumpToKey(key:String) {
		var set = buildEntrySet();
		var headerIndex = set.headerBySection.get(key);
		if (headerIndex != null) {
			jumpToEntry(set, headerIndex);
			return;
		}
		var entryIndex = win.indexOfKey(key);
		if (entryIndex >= 0) jumpToEntry(set, entryIndex);
	}

	function ensureActiveVisible() {
		var key = effectiveActive();
		var set = buildEntrySet();
		if (key == null || root == null) return;
		var itemIndex = set.itemKeys.indexOf(key);
		if (itemIndex < 0) return;
		var entryIndex = set.itemEntries[itemIndex];
		var offset = stickyOffsetForEntry(set, entryIndex);
		var viewTop = scrollTop + offset;
		var viewBottom = scrollTop + viewportHeight();
		var top = win.prefixAt(entryIndex);
		var bottom = top + win.heightAt(entryIndex);
		var next = scrollTop;
		if (top < viewTop) next = top - offset;
		else if (bottom > viewBottom) next = bottom - viewportHeight();
		if (next < 0) next = 0;
		if (Math.abs(next - scrollTop) > 0.5) {
			tink.state.Scheduler.atomically(() -> { scrollTop = next; });
			Platform.setScrollTop(root, next);
		}
	}

	function pageStep(set:EntrySet<T>):Int {
		if (stickyEnabled()) {
			var h = currentStickyHeight(set);
			return win.pageStep(scrollTop + h, viewportHeight() - h, 0);
		}
		return win.pageStep(scrollTop, viewportHeight(), 0);
	}

	function moveActiveIndex(delta:Int, page:Bool):Bool {
		var set = buildEntrySet();
		var count = set.itemKeys.length;
		if (count == 0) return false;
		var active = effectiveActive();
		var index = active == null ? -1 : set.itemKeys.indexOf(active);
		var step = page ? pageStep(set) : 1;
		if (index < 0) index = delta >= 0 ? 0 : count - 1;
		else {
			index += delta * step;
			if (index < 0) index = 0;
			if (index >= count) index = count - 1;
		}
		pendingTarget = null;
		setActive(set.itemKeys[index]);
		ensureActiveVisible();
		return true;
	}

	function moveActiveEdge(first:Bool):Bool {
		var set = buildEntrySet();
		if (set.itemKeys.length == 0) return false;
		pendingTarget = null;
		setActive(set.itemKeys[first ? 0 : set.itemKeys.length - 1]);
		ensureActiveVisible();
		return true;
	}

	function activateActive():Bool {
		var active = effectiveActive();
		if (active == null) return false;
		var set = buildEntrySet();
		var itemIndex = set.itemKeys.indexOf(active);
		if (itemIndex < 0) return false;
		activateEntry(set, set.itemEntries[itemIndex], false);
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
			return itemElementId(active);
		};
		h.focus = () -> { if (root != null) Platform.focus(root); };
		h.selectedKeys = () -> selectedKeys == null ? [] : selectedKeys.copy();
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
		}
		var key = event.key;
		var ctrl = event.ctrlKey || event.metaKey;
		if (ctrl && key.toLowerCase() == "a" && selectionMode == SelectionMode.Multiple) {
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
			} else if (selectionMode == SelectionMode.Multiple && selectedKeys.length > 0) {
				event.preventDefault();
				event.stopPropagation();
				clearSelection();
			}
			return;
		}
		if (target != null && (target.localName == "button" || target.localName == "a") && (key == "Enter" || key == " ")) return;
		var handled = true;
		var set = buildEntrySet();
		var previous = effectiveActive();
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
				if (active == null && set.itemKeys.length > 0) {
					setActive(set.itemKeys[0]);
					active = effectiveActive();
				}
				if (active != null && selectionMode != SelectionMode.None) {
					if (selectionMode == SelectionMode.Multiple) {
						var visible = set.itemKeys;
						var current = selectedKeys;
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

	function checkEndReached() {
		if (onEndReached == null) return;
		var count = win.itemCount();
		if (count == 0) return;
		var total = win.totalHeight();
		var viewBottom = scrollTop + viewportHeight();
		var unit = itemHeight > 0 ? itemHeight : 40;
		var threshold = Math.max(endReachedThreshold * unit, 64);
		if (viewBottom >= total - threshold) {
			if (endReachedArmed) {
				endReachedArmed = false;
				tink.state.Scheduler.atomically(() -> onEndReached());
			}
		} else if (viewBottom < total - threshold * 2) endReachedArmed = true;
	}

	override function viewDidMount() {
		lastVersion = win.version;
		bindScroll();
		bindSize();
		if (handle != null) handle(makeHandle());
		syncSelectionView(true);
	}

	override function viewDidUpdate() {
		bindScroll();
		bindSize();
		syncSelectionView(false);
		if (resetScroll && root != null) {
			resetScroll = false;
			pendingTarget = null;
			if (scrollTop != 0) {
				tink.state.Scheduler.atomically(() -> { scrollTop = 0; });
				Platform.setScrollTop(root, 0);
			}
		}
		if (!fixedMode()) measureRendered();
		applyPendingScroll();
		if (pendingFocusReorder != null) {
			var el = Platform.byId(root, reorderHandleId(pendingFocusReorder));
			if (el != null) {
				Platform.focus(el);
				if (Platform.activeElement(root) == el) pendingFocusReorder = null;
			} else pendingFocusReorder = null;
		}
		if (win.version != lastVersion) {
			lastVersion = win.version;
			tink.state.Scheduler.atomically(() -> { geometryRev = geometryRev + 1; });
		}
		if (win.itemCount() != lastEndCount) {
			lastEndCount = win.itemCount();
			endReachedArmed = true;
		}
		checkEndReached();
	}

	override function viewWillUnmount() {
		unbindScroll();
		unbindSize();
		if (handle != null) handle(null);
	}

	function renderRow(set:EntrySet<T>, entryIndex:Int, total:Int):RenderResult {
		var entry = set.entries[entryIndex];
		var key = entry.key;
		var item = entry.item;
		var actions = actionsFor(item);
		var open = openActionsKey == key && actions.length > 0;
		var selected = isSelected(key);
		var active = hasActive(key);
		var actionWidth = actions.length * ACTION_WIDTH;
		var dragging = swipeDragKey == key;
		var offset = dragging ? swipeDragOffset : (open ? -actionWidth : 0.0);
		var variable = !fixedMode();
		return <div
			key={"row-" + key}
			id={id == null ? null : itemElementId(key)}
			class={Classes.join(css.listRow, css.virtualRow)}
			role={itemRole()}
			aria-posinset={Std.string(entry.itemIndex + 1)}
			aria-setsize={Std.string(total)}
			aria-selected={role == "listbox" ? (active || selected ? "true" : "false") : null}
			data-key={key}
			data-index={Std.string(entry.itemIndex)}
			data-active={active ? "true" : "false"}
			data-selected={selected ? "true" : "false"}
			data-actions-open={open ? "true" : "false"}
			data-swipeable={actions.length > 0 ? "true" : "false"}
			data-swiping={dragging ? "true" : "false"}
			style={variable ? null : {height: Std.string(itemHeight) + "px"}}
			onclick={rowClickHandler(set, entryIndex)}
			onmousedown={swipeStartHandler(item, key)}
		>
			<div id={baseId() + "-content-" + key} class={css.listRowContent} data-dragging={dragging ? "true" : "false"} style={offset != 0 ? {transform: "translateX(" + Std.string(offset) + "px)"} : null}>
				<if {showCheckboxes()}>
					<input
						id={baseId() + "-select-" + key}
						type="checkbox"
						class={css.listCheckbox}
						checked={selected}
						aria-label={"Select " + key}
						onclick={rowCheckHandler(key)}
					/>
				</if>
				<if {reorderable && !hasSections()}>
					<button
						id={reorderHandleId(key)}
						type="button"
						class={css.listReorderHandle}
						aria-label={"Reorder " + key}
						title="Drag or use ArrowUp/ArrowDown to reorder"
						onmousedown={reorderDragStart(key)}
						onkeydown={reorderKeyHandler(key)}
					>⋮⋮</button>
				</if>
				<if {renderItem != null}>
					{renderItem(item, itemState(set, entryIndex))}
				<else>
					<span>{Std.string(item)}</span>
				</if>
				<if {actions.length > 0}>
					<button
						id={actionsToggleId(key)}
						type="button"
						class={css.listRowActionsToggle}
						aria-label={"Actions for " + key}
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

	function renderEntry(set:EntrySet<T>, entryIndex:Int, total:Int):RenderResult {
		var entry = set.entries[entryIndex];
		if (entry.isHeader) {
			return <div
				key={"header-" + entry.sectionId}
				id={id == null ? null : sectionElementId(entry.sectionId)}
				class={css.virtualSectionHeader}
				data-section-id={entry.sectionId}
				role="presentation"
			>{entry.sectionLabel}</div>;
		}
		return renderRow(set, entryIndex, total);
	}

	function render() {
		var set = buildEntrySet();
		var fixed = fixedMode();
		var prevKeys = win.keys.copy();
		win.configure(set.keys, fixed ? itemHeight : null, itemHeight);
		if (win.keysChanged && scrollTop != 0) {
			var appendOnly = prevKeys.length > 0 && set.keys.length > prevKeys.length;
			if (appendOnly) {
				for (i in 0...prevKeys.length) if (prevKeys[i] != set.keys[i]) {
					appendOnly = false;
					break;
				}
			}
			if (!appendOnly) resetScroll = true;
		}
		var range = currentRange(set);
		var indices = [for (i in range.startIndex...range.endIndex) i];
		var active = effectiveActive();
		var activeId = active != null && id != null ? itemElementId(active) : null;
		var listRole = role;
		var stickyEntry = stickyEnabled() ? currentStickyHeader(set) : -1;
		var stickyHeight = stickyEntry >= 0 ? win.heightAt(stickyEntry) : 0;
		var stickyLabel = stickyEntry >= 0 ? set.entries[stickyEntry].sectionLabel : null;
		var stickySectionId = stickyEntry >= 0 ? set.entries[stickyEntry].sectionId : null;
		var visibleTop = stickyEnabled() ? scrollTop + stickyHeight : scrollTop;
		var firstVisible = win.firstVisibleIndex(visibleTop);
		var total = set.itemKeys.length;
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.virtualList, className)}
			role={listRole}
			aria-label={ariaLabel}
			aria-activedescendant={activeId}
			tabIndex={focusable ? 0 : -1}
			onkeydown={keyDown}
			onmousedown={dragScrollMouseDown}
			data-total={Std.string(total)}
			data-first={Std.string(firstVisible)}
			data-window-start={Std.string(range.startIndex)}
			data-last={Std.string(range.endIndex)}
			data-variable={fixed ? "false" : "true"}
			data-sections={hasSections() ? "true" : "false"}
			style={{height: Std.string(height) + "px"}}
		>
			<div ref={contentEl} class={css.virtualContent}>
				<if {range.topSpacer > 0}>
					<div key="top-spacer" class={css.virtualSpacer} aria-hidden="true" style={{height: Std.string(range.topSpacer) + "px"}}></div>
				</if>
				<if {total == 0}>
					<div class={css.virtualEmpty} role="status">{emptyText}</div>
				</if>
				<for {index in indices}>
					{renderEntry(set, index, total)}
				</for>
				<if {range.bottomSpacer > 0}>
					<div key="bottom-spacer" class={css.virtualSpacer} aria-hidden="true" style={{height: Std.string(range.bottomSpacer) + "px"}}></div>
				</if>
			</div>
			<if {stickyEntry >= 0}>
				<div
					id={id == null ? null : id + "-sticky-header"}
					class={css.virtualStickyHeader}
					aria-hidden="true"
					data-section-id={stickySectionId}
					style={{transform: "translateY(" + Std.string(scrollTop) + "px)"}}
				>{stickyLabel}</div>
			</if>
		</div>;
	}
}
