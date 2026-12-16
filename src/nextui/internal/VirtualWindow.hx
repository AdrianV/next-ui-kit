package nextui.internal;

/** Visible window returned by VirtualWindow.range (indices are [startIndex, endIndex)). **/
typedef WindowRange = {
	var startIndex:Int;
	var endIndex:Int;
	var topSpacer:Float;
	var bottomSpacer:Float;
}

/**
 Layout math shared by VirtualList, VirtualGrid and DataTable. It keeps item
 heights (fixed or measured per key), prefix offsets, the visible range around
 a scroll offset, scroll-to-index offsets and keyboard page steps. It owns no
 DOM state and no reactive state; components render from its getters and call
 measure() after rendering.

 Rows occupy content coordinates [prefix(i), prefix(i+1)). With a pinned header
 of height H, the header covers the first H pixels of the viewport; the caller
 subtracts H from the viewport height and passes scrollTop as the row-relative
 offset.
**/
class VirtualWindow {
	public var keys:Array<String> = [];
	public var heights:Array<Float> = [];
	public var fixedHeight:Null<Float> = null;
	public var estimate:Float = 40;
	/** Incremented whenever the measured geometry changes. **/
	public var version:Int = 0;
	/** Set by configure() when the key list changed since the previous call. **/
	public var keysChanged:Bool = false;

	var keyIndex:Map<String, Int> = new Map();
	var prefixCache:Array<Float> = [];
	var prefixDirty:Bool = true;
	var count:Int = 0;

	public function new() {}

	/**
	 Configure the item keys and height mode. Keys are compared by value/order;
	 a changed key list resets cached measurements so a new query starts from
	 the estimate. Calling it every render with the same keys is cheap.
	**/
	public function configure(keys:Array<String>, fixedHeight:Null<Float>, estimate:Float):Void {
		var nextEstimate = estimate < 1 ? 1 : estimate;
		this.keysChanged = false;
		var sameKeys = this.count == keys.length;
		if (sameKeys) {
			for (i in 0...keys.length) {
				if (this.keys[i] != keys[i]) {
					sameKeys = false;
					break;
				}
			}
		}
		var wasFixed = this.fixedHeight != null;
		var isFixed = fixedHeight != null;
		var sameMode = wasFixed == isFixed;
		var sameFixed = !isFixed || (this.fixedHeight != null && Math.abs(this.fixedHeight - fixedHeight) < 0.001);
		if (sameKeys && sameMode && sameFixed) {
			this.estimate = nextEstimate;
			return;
		}
		if (!sameKeys) this.keysChanged = true;
		this.keys = keys.copy();
		this.fixedHeight = fixedHeight;
		this.estimate = nextEstimate;
		this.count = this.keys.length;
		this.heights = [];
		this.keyIndex = new Map();
		for (i in 0...this.count) {
			this.keyIndex.set(this.keys[i], i);
			this.heights.push(isFixed ? fixedHeight : this.estimate);
		}
		this.prefixDirty = true;
		this.version++;
	}

	/** The current height of item i (estimate until measured). **/
	public function heightAt(i:Int):Float {
		if (i < 0 || i >= count) return 0;
		return heights[i];
	}

	function ensurePrefix():Void {
		if (!prefixDirty) return;
		prefixCache = [];
		var total = 0.0;
		for (i in 0...count) {
			prefixCache.push(total);
			total += heights[i];
		}
		prefixCache.push(total);
		prefixDirty = false;
	}

	/** Content offset (sum of heights) before item i. **/
	public function prefixAt(i:Int):Float {
		ensurePrefix();
		if (i <= 0) return 0;
		if (i >= count) return prefixCache[count];
		return prefixCache[i];
	}

	public function totalHeight():Float {
		ensurePrefix();
		return prefixCache[count];
	}

	public function indexOfKey(key:String):Int {
		var index = keyIndex.get(key);
		return index == null ? -1 : index;
	}

	public function keyAt(i:Int):String
		return i >= 0 && i < count ? keys[i] : null;

	public function itemCount():Int
		return count;

	/** Smallest j in [0..count] with prefix(j) >= value (count when none). **/
	function prefixLowerBound(value:Float):Int {
		ensurePrefix();
		var lo = 0;
		var hi = count;
		var ans = count;
		while (lo <= hi) {
			var mid = (lo + hi) >> 1;
			if (prefixCache[mid] >= value) {
				ans = mid;
				hi = mid - 1;
			} else lo = mid + 1;
		}
		return ans;
	}

	/** Smallest j in [1..count] with prefix(j) > value (count when none). **/
	function prefixUpperBound(value:Float):Int {
		ensurePrefix();
		var lo = 1;
		var hi = count;
		var ans = count;
		while (lo <= hi) {
			var mid = (lo + hi) >> 1;
			if (prefixCache[mid] > value) {
				ans = mid;
				hi = mid - 1;
			} else lo = mid + 1;
		}
		return ans;
	}

	/** First row intersecting a row-relative scroll offset. **/
	public function firstVisibleIndex(scrollTop:Float):Int {
		if (count == 0) return 0;
		if (scrollTop <= 0) return 0;
		var j = prefixUpperBound(scrollTop);
		var index = j - 1;
		if (index < 0) index = 0;
		if (index >= count) index = count - 1;
		return index;
	}

	/**
	 Visible range for the row area. viewportHeight is the scrollport height;
	 headerHeight is the pinned header height (0 when there is none).
	**/
	public function range(scrollTop:Float, viewportHeight:Float, headerHeight:Float, overscan:Int):WindowRange {
		if (count == 0) return {startIndex: 0, endIndex: 0, topSpacer: 0.0, bottomSpacer: 0.0};
		var view = viewportHeight - headerHeight;
		if (view < 1) view = 1;
		var top = scrollTop < 0 ? 0 : scrollTop;
		var bottom = top + view;
		var first = firstVisibleIndex(top);
		var endExclusive = prefixLowerBound(bottom);
		if (endExclusive <= first && first < count) endExclusive = first + 1;
		var start = first - overscan;
		if (start < 0) start = 0;
		if (start > count) start = count;
		var end = endExclusive + overscan;
		if (end < start) end = start;
		if (end > count) end = count;
		if (start > count) start = count;
		return {
			startIndex: start,
			endIndex: end,
			topSpacer: prefixAt(start),
			bottomSpacer: totalHeight() - prefixAt(end)
		};
	}

	/**
	 Apply heights measured from rendered elements. Returns the amount to add
	 to the scroll offset to keep the first visible row anchored when heights
	 above it changed, and bumps version when anything changed.
	**/
	public function measure(heightsByKey:Map<String, Float>, scrollTop:Float, headerHeight:Float):Float {
		if (fixedHeight != null || count == 0) return 0.0;
		var anchorIndex = firstVisibleIndex(scrollTop);
		var anchorKey = anchorIndex >= 0 && anchorIndex < count ? keys[anchorIndex] : null;
		var oldAnchorPrefix = anchorIndex >= 0 && anchorIndex < count ? prefixAt(anchorIndex) : 0.0;
		var changed = false;
		for (key => h in heightsByKey) {
			var index = keyIndex.get(key);
			if (index == null) continue;
			if (h < 0) continue;
			if (Math.abs(heights[index] - h) > 0.5) {
				heights[index] = h;
				changed = true;
			}
		}
		if (!changed) return 0.0;
		prefixDirty = true;
		version++;
		if (anchorKey == null) return 0.0;
		var newIndex = keyIndex.get(anchorKey);
		if (newIndex == null) return 0.0;
		return prefixAt(newIndex) - oldAnchorPrefix;
	}

	/** Scroll offset that puts item i at the top of the row area. **/
	public function scrollTopForIndex(index:Int):Float {
		if (index < 0) index = 0;
		if (index >= count) index = count - 1;
		if (index < 0) return 0;
		return prefixAt(index);
	}

	/** Scroll offset that minimally brings item i fully into the row area. **/
	public function ensureVisible(index:Int, scrollTop:Float, viewportHeight:Float, headerHeight:Float):Float {
		if (count == 0 || index < 0 || index >= count) return scrollTop;
		var view = viewportHeight - headerHeight;
		if (view < 1) view = 1;
		var top = prefixAt(index);
		var bottom = top + heightAt(index);
		var next = scrollTop;
		if (top < scrollTop) next = top;
		else if (bottom > scrollTop + view) next = bottom - view;
		if (next < 0) next = 0;
		return next;
	}

	/** Rows per viewport minus one overlap row, for PageUp/PageDown. **/
	public function pageStep(scrollTop:Float, viewportHeight:Float, headerHeight:Float):Int {
		if (count == 0) return 1;
		var view = viewportHeight - headerHeight;
		if (view < 1) view = 1;
		var first = firstVisibleIndex(scrollTop);
		var acc = 0.0;
		var rows = 0;
		var i = first;
		while (i < count && acc < view - 0.01) {
			acc += heights[i];
			rows++;
			i++;
		}
		if (rows < 1) rows = 1;
		var step = rows - 1;
		return step < 1 ? 1 : step;
	}

	/** Drops measurements so the next render measures from scratch. **/
	public function resetMeasurements():Void {
		for (i in 0...count) heights[i] = estimate;
		prefixDirty = true;
		version++;
	}
}
