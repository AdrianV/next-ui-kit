package nextui.collections;

/**
 Shared multi-selection operations over an ordered list of visible/selectable
 keys. Kept pure so List, VirtualList, VirtualGrid and DataTable share the same
 click/Ctrl/Shift/Ctrl+Shift, select-all and persistence rules.

 Conventions:
 - plain click without checkbox mode: select only the clicked key;
 - checkbox mode: any row/checkbox click toggles and preserves the selection;
 - Ctrl/Cmd click: toggle one key;
 - Shift click: replace selection with the visible range from the anchor;
 - Ctrl/Cmd+Shift click: delta range — remove the range when the clicked key is
   selected, otherwise add the range;
 - select-all/deselect-all act on the visible keys only and leave hidden
   (filtered-out/paged) selections alone.
**/
class SelectionOps {
	public static function has(keys:Array<String>, key:String):Bool
		return keys != null && key != null && keys.indexOf(key) >= 0;

	public static function toggle(current:Array<String>, key:String):Array<String> {
		var next = current == null ? [] : current.copy();
		if (key == null) return next;
		var index = next.indexOf(key);
		if (index >= 0) next.splice(index, 1) else next.push(key);
		return next;
	}

	public static function selectOnly(key:String):Array<String>
		return key == null ? [] : [key];

	/** Visible keys from anchor to target inclusive, in visible order. Missing anchor falls back to target. */
	public static function visibleRange(visible:Array<String>, anchor:String, target:String):Array<String> {
		if (visible == null || target == null) return [];
		var to = visible.indexOf(target);
		if (to < 0) return [];
		var from = anchor == null ? -1 : visible.indexOf(anchor);
		if (from < 0) from = to;
		if (from > to) {
			var swap = from;
			from = to;
			to = swap;
		}
		return visible.slice(from, to + 1);
	}

	/** Shift click: replace the selection with the range. */
	public static function shiftRange(visible:Array<String>, anchor:String, target:String):Array<String>
		return visibleRange(visible, anchor, target);

	/**
	 Ctrl/Cmd+Shift click: if the clicked key is currently selected, remove the
	 range from the selection; otherwise add the range. Missing/stale anchor
	 falls back to the clicked key (a single toggle).
	**/
	public static function deltaRange(current:Array<String>, visible:Array<String>, anchor:String, target:String):Array<String> {
		var base = current == null ? [] : current.copy();
		if (visible == null || target == null || visible.indexOf(target) < 0) return base;
		var range = visibleRange(visible, anchor, target);
		if (base.indexOf(target) >= 0) {
			for (key in range) {
				var index = base.indexOf(key);
				if (index >= 0) base.splice(index, 1);
			}
		} else {
			for (key in range) if (base.indexOf(key) < 0) base.push(key);
		}
		return base;
	}

	/** Add every visible key that is not already selected; existing/hidden selections are kept. */
	public static function selectVisible(current:Array<String>, visible:Array<String>):Array<String> {
		var next = current == null ? [] : current.copy();
		if (visible != null) for (key in visible) if (next.indexOf(key) < 0) next.push(key);
		return next;
	}

	/** Remove the visible keys; selections of hidden rows are kept. */
	public static function deselectVisible(current:Array<String>, visible:Array<String>):Array<String> {
		if (current == null) return [];
		if (visible == null || visible.length == 0) return current.copy();
		return [for (key in current) if (visible.indexOf(key) < 0) key];
	}

	public static function allSelected(current:Array<String>, visible:Array<String>):Bool {
		if (visible == null || visible.length == 0 || current == null) return false;
		for (key in visible) if (current.indexOf(key) < 0) return false;
		return true;
	}

	public static function someSelected(current:Array<String>, visible:Array<String>):Bool {
		if (visible == null || visible.length == 0 || current == null) return false;
		for (key in visible) if (current.indexOf(key) >= 0) return true;
		return false;
	}

	/** Stable signature of an ordered key list for detecting view changes and external selection updates. */
	public static function signature(keys:Array<String>):String {
		if (keys == null || keys.length == 0) return "";
		return keys.join(String.fromCharCode(1));
	}
}
