package nextui.data;

import nextui.collections.SelectionOps;
import tink.core.Outcome;
import tink.core.Promise;
import tink.core.Promise.PromiseTrigger;
import tink.state.State;

private typedef DataSourceSnapshot<T> = {
	rows:Array<T>,
	total:Int,
	loading:Bool,
	error:Null<String>,
	sort:Array<SortSpec>,
	search:String,
	filters:Map<String, ColumnFilter>,
	page:Int,
	pageSize:Int,
	selected:Array<String>,
	editing:Null<CellAddress>,
	edits:Map<String, Dynamic>,
	hiddenColumns:Array<String>,
	columnOrder:Array<String>,
	columnWidths:Map<String, Float>,
	activeCell:Null<CellAddress>,
	rangeAnchor:Null<CellAddress>,
	expanded:Array<String>
}

/**
 Observable data source for DataTable: local filter/sort/page, optional remote
 loader with stale-response protection, selection, inline edit tracking, column
 layout state and serializable GridState.
**/
class DataSource<T> {
	public final columns:Array<Column<T>>;
	final rowKeyFn:Null<T->String>;
	final loader:Null<DataSourceRequest<T>->Promise<DataSourceResult<T>>>;
	final data:State<DataSourceSnapshot<T>>;
	var requestSeq = 0;
	var keepSelection:Bool = false;
	var pendingTrigger:Null<PromiseTrigger<Bool>> = null;
	var cachedSnapshot:DataSourceSnapshot<T> = null;
	var cachedFiltered:Array<T> = null;
	var cachedVisible:Array<T> = null;

	public function new(rows:Array<T>, columns:Array<Column<T>>, ?options:DataSourceOptions<T>) {
		this.columns = columns.copy();
		rowKeyFn = options?.rowKey;
		loader = options?.loader;
		var pageSize = options?.pageSize ?? 10;
		var widths = new Map<String, Float>();
		var hidden:Array<String> = [];
		var order:Array<String> = [];
		for (column in this.columns) {
			widths.set(column.id, column.width);
			order.push(column.id);
			if (!column.visible) hidden.push(column.id);
		}
		data = new State({
			rows: rows.copy(),
			total: rows.length,
			loading: false,
			error: null,
			sort: [],
			search: "",
			filters: new Map(),
			page: 1,
			pageSize: pageSize < 1 ? 1 : pageSize,
			selected: [],
			editing: null,
			edits: new Map(),
			hiddenColumns: hidden,
			columnOrder: order,
			columnWidths: widths,
			activeCell: null,
			rangeAnchor: null,
			expanded: []
		});
	}

	public function isRemote():Bool
		return loader != null;

	/**
	 When true, selection persists across search/filter/sort/paging and row-set
	 changes (hidden selections are retained; removed rows are dropped). When
	 false (default), changing the query/view or row set clears the selection.
	**/
	public function setKeepSelection(value:Bool):Void
		keepSelection = value;

	public function keepSelectionEnabled():Bool
		return keepSelection;

	function copySnapshot(source:DataSourceSnapshot<T>):DataSourceSnapshot<T> {
		return {
			rows: source.rows.copy(),
			total: source.total,
			loading: source.loading,
			error: source.error,
			sort: [for (spec in source.sort) new SortSpec(spec.column, spec.direction)],
			search: source.search,
			filters: copyFilterMap(source.filters),
			page: source.page,
			pageSize: source.pageSize,
			selected: source.selected.copy(),
			editing: source.editing == null ? null : new CellAddress(source.editing.rowKey, source.editing.columnId),
			edits: copyEdits(source.edits),
			hiddenColumns: source.hiddenColumns.copy(),
			columnOrder: source.columnOrder.copy(),
			columnWidths: copyWidths(source.columnWidths),
			activeCell: source.activeCell == null ? null : new CellAddress(source.activeCell.rowKey, source.activeCell.columnId),
			rangeAnchor: source.rangeAnchor == null ? null : new CellAddress(source.rangeAnchor.rowKey, source.rangeAnchor.columnId),
			expanded: source.expanded.copy()
		};
	}

	static function copyFilterMap(source:Map<String, ColumnFilter>):Map<String, ColumnFilter> {
		var out = new Map();
		for (key => value in source) out.set(key, new ColumnFilter(value.column, value.op, value.value));
		return out;
	}

	static function copyEdits(source:Map<String, Dynamic>):Map<String, Dynamic> {
		var out = new Map();
		for (key => value in source) out.set(key, value);
		return out;
	}

	static function copyWidths(source:Map<String, Float>):Map<String, Float> {
		var out = new Map();
		for (key => value in source) out.set(key, value);
		return out;
	}

	function update(change:DataSourceSnapshot<T>->Void) {
		var next = copySnapshot(data.value);
		change(next);
		data.set(next);
	}

	function snapshot():DataSourceSnapshot<T>
		return data.value;

	public function keyOf(row:T):String {
		var snap = data.value;
		return keyIn(row, snap.rows);
	}

	function keyIn(row:T, rows:Array<T>):String {
		if (rowKeyFn != null) return rowKeyFn(row);
		for (i in 0...rows.length) if (rows[i] == row) return Std.string(i);
		return "row";
	}

	function editKey(rowKey:String, columnId:String):String
		return rowKey + "|" + columnId;

	function valueFor(row:T, column:Column<T>, snap:DataSourceSnapshot<T>):Dynamic {
		var key = editKey(keyIn(row, snap.rows), column.id);
		if (snap.edits.exists(key)) return snap.edits.get(key);
		return column.accessor(row);
	}

	public function cellValue(row:T, column:Column<T>):Dynamic {
		var snap = data.value;
		return valueFor(row, column, snap);
	}

	public function cellText(row:T, column:Column<T>):String {
		var snap = data.value;
		var value = valueFor(row, column, snap);
		if (column.formatter != null) return column.formatter(value, row);
		return value == null ? "" : Std.string(value);
	}

	public function columnById(id:String):Null<Column<T>> {
		for (column in columns) if (column.id == id) return column;
		return null;
	}

	function ensureCache() {
		var snap = data.value;
		if (cachedSnapshot == snap && cachedFiltered != null) return;
		cachedSnapshot = snap;
		if (loader != null) {
			cachedFiltered = snap.rows.copy();
			cachedVisible = snap.rows.copy();
		} else {
			var filtered = [for (row in snap.rows) if (matches(row, snap)) row];
			filtered.sort((a, b) -> compareRows(a, b, snap));
			cachedFiltered = filtered;
			cachedVisible = pageSlice(filtered, snap.page, snap.pageSize);
		}
	}

	public function filteredRows():Array<T> {
		ensureCache();
		return cachedFiltered.copy();
	}

	/** Every row currently held by the source (a copy; ignores search/filter/paging). **/
	public function allRows():Array<T>
		return data.value.rows.copy();

	public function visibleRows():Array<T> {
		ensureCache();
		return cachedVisible.copy();
	}

	public function visibleRowKeys():Array<String> {
		ensureCache();
		var snap = data.value;
		return [for (row in cachedVisible) keyIn(row, snap.rows)];
	}

	function pageSlice(rows:Array<T>, page:Int, pageSize:Int):Array<T> {
		var start = (page - 1) * pageSize;
		if (start < 0) start = 0;
		var end = start + pageSize;
		if (end > rows.length) end = rows.length;
		var out:Array<T> = [];
		for (i in start...end) out.push(rows[i]);
		return out;
	}

	public function totalCount():Int {
		var snap = data.value;
		if (loader != null) return snap.total;
		ensureCache();
		return cachedFiltered.length;
	}

	public function pageCount():Int {
		var snap = data.value;
		var total = totalCount();
		if (total <= 0) return 1;
		var count = Std.int(Math.ceil(total / snap.pageSize));
		return count < 1 ? 1 : count;
	}

	public function page():Int
		return data.value.page;

	public function pageSize():Int
		return data.value.pageSize;

	public function loading():Bool
		return data.value.loading;

	public function error():Null<String>
		return data.value.error;

	public function setLoading(loading:Bool) update(s -> { s.loading = loading; });

	public function setError(error:Null<String>) update(s -> { s.error = error; });

	/** Appends (or inserts) a row on a local source and refreshes the query cache. */
	public function addRow(row:T, ?index:Int) {
		var snap = data.value;
		var rows = snap.rows.copy();
		var at = index ?? rows.length;
		if (at < 0) at = 0;
		if (at > rows.length) at = rows.length;
		rows.insert(at, row);
		update(s -> {
			s.rows = rows;
			s.total = rows.length;
			if (!keepSelection) s.selected = [];
		});
		queryChanged();
	}

	/** Removes rows by key on a local source; returns how many were removed. */
	public function removeRows(keys:Array<String>):Int {
		if (keys.length == 0) return 0;
		var snap = data.value;
		var rows:Array<T> = [];
		var removed = 0;
		for (row in snap.rows) {
			if (keys.indexOf(keyOf(row)) >= 0) removed++ else rows.push(row);
		}
		if (removed == 0) return 0;
		update(s -> {
			s.rows = rows;
			s.total = rows.length;
			s.selected = keepSelection ? [for (key in s.selected) if (keys.indexOf(key) < 0) key] : [];
			s.editing = null;
		});
		queryChanged();
		return removed;
	}

	public function removeSelected():Int
		return removeRows(selectedKeys());

	public function setRows(rows:Array<T>, ?total:Int) {
		update(s -> {
			s.rows = rows.copy();
			s.total = total == null ? rows.length : total;
			if (s.page > 1 && (s.page - 1) * s.pageSize >= s.total) s.page = 1;
			if (!keepSelection) s.selected = [];
		});
	}

	function matches(row:T, snap:DataSourceSnapshot<T>):Bool {
		var query = StringTools.trim(snap.search).toLowerCase();
		if (query.length > 0) {
			var found = false;
			for (column in columns) {
				var value = valueFor(row, column, snap);
				var text = (column.formatter != null ? column.formatter(value, row) : (value == null ? "" : Std.string(value))).toLowerCase();
				if (text.indexOf(query) >= 0) {
					found = true;
					break;
				}
			}
			if (!found) return false;
		}
		for (columnId => filter in snap.filters) {
			var column = columnById(columnId);
			if (column == null) continue;
			if (!matchesFilter(valueFor(row, column, snap), filter)) return false;
		}
		return true;
	}

	function matchesFilter(value:Dynamic, filter:ColumnFilter):Bool {
		var text = value == null ? "" : Std.string(value);
		var wanted = filter.value == null ? "" : filter.value;
		var lower = text.toLowerCase();
		var wantedLower = wanted.toLowerCase();
		switch filter.op {
			case Contains: return lower.indexOf(wantedLower) >= 0;
			case Equals: return lower == wantedLower;
			case StartsWith: return lower.indexOf(wantedLower) == 0;
			case IsEmpty: return StringTools.trim(text).length == 0;
			case NotEmpty: return StringTools.trim(text).length > 0;
			case GreaterThan:
				return compareFilterValues(lower, wantedLower) > 0;
			case LessThan:
				return compareFilterValues(lower, wantedLower) < 0;
			default: return true;
		}
	}

	function compareFilterValues(left:String, right:String):Int {
		var leftNumber = Std.parseFloat(left);
		var rightNumber = Std.parseFloat(right);
		if (!Math.isNaN(leftNumber) && !Math.isNaN(rightNumber)) return leftNumber < rightNumber ? -1 : leftNumber > rightNumber ? 1 : 0;
		return left < right ? -1 : left > right ? 1 : 0;
	}

	function compareRows(a:T, b:T, snap:DataSourceSnapshot<T>):Int {
		for (spec in snap.sort) {
			var column = columnById(spec.column);
			if (column == null) continue;
			var va = valueFor(a, column, snap);
			var vb = valueFor(b, column, snap);
			var cmp = compareValues(va, vb);
			if (cmp != 0) return spec.direction == SortDirection.Asc ? cmp : -cmp;
		}
		return 0;
	}

	function compareValues(a:Dynamic, b:Dynamic):Int {
		if (a == null && b == null) return 0;
		if (a == null) return 1;
		if (b == null) return -1;
		var aNumber = numeric(a);
		var bNumber = numeric(b);
		if (aNumber != null && bNumber != null) return aNumber < bNumber ? -1 : aNumber > bNumber ? 1 : 0;
		var aText = Std.string(a).toLowerCase();
		var bText = Std.string(b).toLowerCase();
		return aText < bText ? -1 : aText > bText ? 1 : 0;
	}

	static function numeric(value:Dynamic):Null<Float> {
		if (Std.isOfType(value, Float) || Std.isOfType(value, Int)) return cast value;
		return null;
	}

	public function sort():Array<SortSpec>
		return [for (spec in data.value.sort) new SortSpec(spec.column, spec.direction)];

	public function sortDirection(columnId:String):Null<SortDirection> {
		for (spec in data.value.sort) if (spec.column == columnId) return spec.direction;
		return null;
	}

	function queryChanged() {
		if (loader != null) load();
	}

	/** Query (search/filter/sort/page) changed: clear view-bound selection unless kept, then reload. */
	function viewChanged() {
		if (!keepSelection && data.value.selected.length > 0) update(s -> { s.selected = []; });
		queryChanged();
	}

	public function toggleSort(columnId:String, additive:Bool = false) {
		var snap = data.value;
		var found = -1;
		for (i in 0...snap.sort.length) if (snap.sort[i].column == columnId) found = i;
		var next:Array<SortSpec> = [];
		if (additive) {
			next = [for (spec in snap.sort) new SortSpec(spec.column, spec.direction)];
			if (found >= 0) {
				if (next[found].direction == SortDirection.Asc) next[found].direction = SortDirection.Desc
				else next.splice(found, 1);
			} else next.push(new SortSpec(columnId, SortDirection.Asc));
		} else if (found >= 0 && snap.sort.length == 1) {
			if (snap.sort[found].direction == SortDirection.Asc) next = [new SortSpec(columnId, SortDirection.Desc)]
			else next = [];
		} else {
			next = [new SortSpec(columnId, SortDirection.Asc)];
		}
		update(s -> {
			s.sort = next;
			s.page = 1;
		});
		viewChanged();
	}

	public function setSort(specs:Array<SortSpec>) {
		update(s -> {
			s.sort = [for (spec in specs) new SortSpec(spec.column, spec.direction)];
			s.page = 1;
		});
		viewChanged();
	}

	public function search():String
		return data.value.search;

	/**
	 Sets the search text. `reload` (default true) triggers the remote loader
	 for query changes; pass false when the caller debounces or batches the
	 reload itself (LookupField).
	**/
	public function setSearch(value:String, reload:Bool = true) {
		update(s -> {
			s.search = value == null ? "" : value;
			s.page = 1;
		});
		if (reload) viewChanged();
	}

	public function filterValue(columnId:String):String {
		var filter = data.value.filters.get(columnId);
		return filter == null ? "" : filter.value;
	}

	public function filterOperator(columnId:String):FilterOperator {
		var filter = data.value.filters.get(columnId);
		if (filter != null) return filter.op;
		var column = columnById(columnId);
		return column == null || column.operators.length == 0 ? FilterOperator.Contains : column.operators[0];
	}

	public function filters():Map<String, ColumnFilter> {
		var out = new Map();
		for (key => value in data.value.filters) out.set(key, new ColumnFilter(value.column, value.op, value.value));
		return out;
	}

	public function setFilter(columnId:String, value:String, ?opType:FilterOperator) {
		var column = columnById(columnId);
		if (column == null) return;
		var current = data.value.filters.get(columnId);
		var op = opType ?? (current != null ? current.op : (column.operators.length > 0 ? column.operators[0] : FilterOperator.Contains));
		update(s -> {
			var next = copyFilterMap(s.filters);
			if (value == null || value.length == 0) {
				if (op == FilterOperator.IsEmpty || op == FilterOperator.NotEmpty) next.set(columnId, new ColumnFilter(columnId, op, ""))
				else next.remove(columnId);
			} else next.set(columnId, new ColumnFilter(columnId, op, value));
			s.filters = next;
			s.page = 1;
		});
		viewChanged();
	}

	public function cycleFilterOperator(columnId:String) {
		var column = columnById(columnId);
		if (column == null || column.operators.length == 0) return;
		var current = data.value.filters.get(columnId);
		var currentOp = current != null ? current.op : column.operators[0];
		var index = column.operators.indexOf(currentOp);
		var nextOp = column.operators[(index + 1) % column.operators.length];
		var value = current == null ? "" : current.value;
		update(s -> {
			var next = copyFilterMap(s.filters);
			if (value.length == 0 && nextOp != FilterOperator.IsEmpty && nextOp != FilterOperator.NotEmpty) next.remove(columnId)
			else next.set(columnId, new ColumnFilter(columnId, nextOp, value));
			s.filters = next;
			s.page = 1;
		});
		viewChanged();
	}

	public function clearFilters() {
		update(s -> {
			s.filters = new Map();
			s.page = 1;
		});
		viewChanged();
	}

	public function setPage(page:Int) {
		var count = pageCount();
		if (page < 1) page = 1;
		if (page > count) page = count;
		if (page == data.value.page) return;
		update(s -> { s.page = page; });
		viewChanged();
	}

	public function setPageSize(size:Int) {
		if (size < 1) size = 1;
		update(s -> {
			s.pageSize = size;
			s.page = 1;
		});
		viewChanged();
	}

	public function currentRequest():DataSourceRequest<T> {
		var snap = data.value;
		return new DataSourceRequest(snap.sort, snap.search, copyFilterMap(snap.filters), snap.page, snap.pageSize);
	}

	/** Loads the current query through the remote loader; local sources resolve true immediately. */
	public function load():Promise<Bool> {
		if (loader == null) return Promise.resolve(true);
		var seq = ++requestSeq;
		if (pendingTrigger != null) {
			var previous = pendingTrigger;
			pendingTrigger = null;
			previous.resolve(false);
		}
		var trigger:PromiseTrigger<Bool> = Promise.trigger();
		pendingTrigger = trigger;
		update(s -> {
			s.loading = true;
			s.error = null;
		});
		loader(currentRequest()).handle(outcome -> {
			if (seq != requestSeq) {
				trigger.resolve(false);
				return;
			}
			pendingTrigger = null;
			switch outcome {
				case Success(result):
					update(s -> {
						s.loading = false;
						s.error = null;
						s.rows = result.rows.copy();
						s.total = result.total;
						if (!keepSelection) s.selected = [];
					});
					trigger.resolve(true);
				case Failure(_):
					update(s -> {
						s.loading = false;
						s.error = "Failed to load data";
					});
					trigger.resolve(false);
			}
		});
		return trigger.asPromise();
	}

	// ---- selection

	public function selectedKeys():Array<String>
		return data.value.selected.copy();

	public function isSelected(row:T):Bool
		return data.value.selected.indexOf(keyOf(row)) >= 0;

	public function selectRow(row:T, additive:Bool = false) {
		var key = keyOf(row);
		update(s -> {
			var next = s.selected.copy();
			if (additive) {
				var index = next.indexOf(key);
				if (index >= 0) next.splice(index, 1) else next.push(key);
			} else next = [key];
			s.selected = next;
		});
	}

	public function toggleSelect(row:T) {
		var key = keyOf(row);
		update(s -> {
			var next = s.selected.copy();
			var index = next.indexOf(key);
			if (index >= 0) next.splice(index, 1) else next.push(key);
			s.selected = next;
		});
	}

	public function setSelected(keys:Array<String>) update(s -> { s.selected = keys.copy(); });

	public function clearSelection() update(s -> { s.selected = []; });

	/** Selects a contiguous range of rows in filtered order; `additive` unions it with the current selection. */
	public function selectRowRange(fromKey:String, toKey:String, additive:Bool = false) {
		var rows = filteredRows();
		var from = -1, to = -1;
		for (i in 0...rows.length) {
			var key = keyOf(rows[i]);
			if (key == fromKey) from = i;
			if (key == toKey) to = i;
		}
		if (from < 0 || to < 0) return;
		if (from > to) { var t = from; from = to; to = t; }
		var range = [for (i in from...to + 1) keyOf(rows[i])];
		update(s -> {
			if (additive) {
				var next = s.selected.copy();
				for (key in range) if (next.indexOf(key) < 0) next.push(key);
				s.selected = next;
			} else s.selected = range;
		});
	}

	/** Deselects the currently visible rows only; hidden selections are kept. */
	public function deselectVisible() {
		var visible = visibleRowKeys();
		var current = data.value.selected;
		var next = SelectionOps.deselectVisible(current, visible);
		if (next.length != current.length) update(s -> { s.selected = next; });
	}

	/** Selects every row in the current filtered result (Ctrl/Cmd+A). */
	public function selectAllFiltered() {
		var keys = [for (row in filteredRows()) keyOf(row)];
		update(s -> { s.selected = keys; });
	}

	/** Ensures a range operation has an anchor: the active cell becomes the anchor when none is set. */
	public function ensureRangeAnchor() {
		var snap = data.value;
		if (snap.activeCell != null && snap.rangeAnchor == null) {
			var active = snap.activeCell;
			update(s -> { if (s.rangeAnchor == null) s.rangeAnchor = new CellAddress(active.rowKey, active.columnId); });
		}
	}

	public function selectAllVisible() {
		var keys = visibleRowKeys();
		update(s -> {
			var next = s.selected.copy();
			for (key in keys) if (next.indexOf(key) < 0) next.push(key);
			s.selected = next;
		});
	}

	public function allVisibleSelected():Bool {
		var keys = visibleRowKeys();
		if (keys.length == 0) return false;
		var selected = data.value.selected;
		for (key in keys) if (selected.indexOf(key) < 0) return false;
		return true;
	}

	public function selectedRows():Array<T> {
		var snap = data.value;
		return [for (row in snap.rows) if (snap.selected.indexOf(keyIn(row, snap.rows)) >= 0) row];
	}

	// ---- inline editing and change tracking

	public function editing():Null<CellAddress> {
		var cell = data.value.editing;
		return cell == null ? null : new CellAddress(cell.rowKey, cell.columnId);
	}

	public function isEditing(row:T, columnId:String):Bool {
		var cell = data.value.editing;
		return cell != null && cell.rowKey == keyOf(row) && cell.columnId == columnId;
	}

	public function startEdit(row:T, columnId:String) {
		var column = columnById(columnId);
		if (column == null || !column.editable) return;
		var key = keyOf(row);
		update(s -> {
			var cell = new CellAddress(key, columnId);
			s.editing = cell;
			s.activeCell = new CellAddress(key, columnId);
			s.rangeAnchor = new CellAddress(key, columnId);
		});
	}

	public function setEditValue(row:T, columnId:String, value:Dynamic) {
		var key = editKey(keyOf(row), columnId);
		update(s -> {
			var next = copyEdits(s.edits);
			next.set(key, value);
			s.edits = next;
		});
	}

	public function commitEdit() update(s -> { s.editing = null; });

	public function cancelEdit() {
		var snap = data.value;
		if (snap.editing == null) return;
		var key = editKey(snap.editing.rowKey, snap.editing.columnId);
		update(s -> {
			var next = copyEdits(s.edits);
			next.remove(key);
			s.edits = next;
			s.editing = null;
		});
	}

	public function getChanges():Array<CellChange> {
		var out:Array<CellChange> = [];
		for (key => value in data.value.edits) {
			var parts = key.split("|");
			if (parts.length >= 2) out.push(new CellChange(parts[0], parts[1], value));
		}
		return out;
	}

	public function clearChanges() update(s -> { s.edits = new Map(); });

	static function coerce(original:Dynamic, raw:String):Dynamic {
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

	/** Applies tab-separated text starting at the active cell across editable columns. */
	public function pasteText(text:String):Bool {
		var cell = data.value.activeCell;
		if (cell == null || text == null) return false;
		var rows = visibleRows();
		var columns = visibleColumns();
		var rowIndex = -1;
		var columnIndex = -1;
		for (i in 0...rows.length) if (keyOf(rows[i]) == cell.rowKey) rowIndex = i;
		for (i in 0...columns.length) if (columns[i].id == cell.columnId) columnIndex = i;
		if (rowIndex < 0 || columnIndex < 0) return false;
		var lines = text.split("\n");
		update(s -> {
			var edits = copyEdits(s.edits);
			for (r in 0...lines.length) {
				var row = rowIndex + r;
				if (row >= rows.length) break;
				var line = lines[r];
				if (line.length > 0 && line.charAt(line.length - 1) == "\r") line = line.substr(0, line.length - 1);
				var cells = line.split("\t");
				for (c in 0...cells.length) {
					var col = columnIndex + c;
					if (col >= columns.length) break;
					var column = columns[col];
					if (!column.editable) continue;
					var original = valueFor(rows[row], column, s);
					edits.set(editKey(keyOf(rows[row]), column.id), coerce(original, cells[c]));
				}
			}
			s.edits = edits;
			s.editing = null;
		});
		return true;
	}

	// ---- cell selection and range

	public function activeCell():Null<CellAddress> {
		var cell = data.value.activeCell;
		return cell == null ? null : new CellAddress(cell.rowKey, cell.columnId);
	}

	public function rangeAnchor():Null<CellAddress> {
		var cell = data.value.rangeAnchor;
		return cell == null ? null : new CellAddress(cell.rowKey, cell.columnId);
	}

	public function selectCell(row:T, columnId:String, extend:Bool = false) {
		var key = keyOf(row);
		update(s -> {
			var cell = new CellAddress(key, columnId);
			s.activeCell = cell;
			if (!extend || s.rangeAnchor == null) s.rangeAnchor = new CellAddress(key, columnId);
		});
	}

	public function setActiveCell(rowKey:String, columnId:String, extend:Bool = false) {
		update(s -> {
			var cell = new CellAddress(rowKey, columnId);
			s.activeCell = cell;
			if (!extend || s.rangeAnchor == null) s.rangeAnchor = new CellAddress(rowKey, columnId);
		});
	}

	public function clearCellSelection() update(s -> {
		s.activeCell = null;
		s.rangeAnchor = null;
	});

	function cellRangeIndices():Null<{row0:Int, row1:Int, col0:Int, col1:Int}> {
		var snap = data.value;
		var anchor = snap.rangeAnchor;
		var active = snap.activeCell;
		if (anchor == null || active == null) return null;
		var rows = visibleRows();
		var cols = visibleColumns();
		var r0 = -1, r1 = -1, c0 = -1, c1 = -1;
		for (i in 0...rows.length) {
			var key = keyOf(rows[i]);
			if (key == anchor.rowKey) r0 = i;
			if (key == active.rowKey) r1 = i;
		}
		for (i in 0...cols.length) {
			if (cols[i].id == anchor.columnId) c0 = i;
			if (cols[i].id == active.columnId) c1 = i;
		}
		if (r0 < 0 || r1 < 0 || c0 < 0 || c1 < 0) return null;
		return {row0: r0 < r1 ? r0 : r1, row1: r0 > r1 ? r0 : r1, col0: c0 < c1 ? c0 : c1, col1: c0 > c1 ? c0 : c1};
	}

	public function isCellSelected(rowKey:String, columnId:String):Bool {
		var range = cellRangeIndices();
		if (range == null) return false;
		var rows = visibleRows();
		var cols = visibleColumns();
		var rowIndex = -1;
		for (i in 0...rows.length) if (keyOf(rows[i]) == rowKey) rowIndex = i;
		var colIndex = -1;
		for (i in 0...cols.length) if (cols[i].id == columnId) colIndex = i;
		if (rowIndex < 0 || colIndex < 0) return false;
		return rowIndex >= range.row0 && rowIndex <= range.row1 && colIndex >= range.col0 && colIndex <= range.col1;
	}

	public function selectedCellText():String {
		var range = cellRangeIndices();
		if (range == null) return "";
		var rows = visibleRows();
		var cols = visibleColumns();
		var lines:Array<String> = [];
		for (r in range.row0...range.row1 + 1) {
			var cells:Array<String> = [];
			for (c in range.col0...range.col1 + 1) cells.push(cellText(rows[r], cols[c]));
			lines.push(cells.join("\t"));
		}
		return lines.join("\n");
	}

	// ---- row expansion and ordering

	public function isExpanded(row:T):Bool
		return data.value.expanded.indexOf(keyOf(row)) >= 0;

	public function toggleExpanded(row:T) {
		var key = keyOf(row);
		update(s -> {
			var next = s.expanded.copy();
			var index = next.indexOf(key);
			if (index >= 0) next.splice(index, 1) else next.push(key);
			s.expanded = next;
		});
	}

	public function moveRow(rowKey:String, delta:Int):Bool {
		var snap = data.value;
		if (loader != null) return false;
		var rows = snap.rows;
		var from = -1;
		for (i in 0...rows.length) if (keyIn(rows[i], rows) == rowKey) from = i;
		if (from < 0) return false;
		var target = from + delta;
		if (target < 0 || target >= rows.length) return false;
		var reordered = rows.copy();
		var tmp = reordered[from];
		reordered[from] = reordered[target];
		reordered[target] = tmp;
		update(s -> { s.rows = reordered; });
		return true;
	}

	// ---- column layout

	public function visibleColumns():Array<Column<T>> {
		var snap = data.value;
		var out:Array<Column<T>> = [];
		for (id in snap.columnOrder) {
			if (snap.hiddenColumns.indexOf(id) >= 0) continue;
			var column = columnById(id);
			if (column != null) out.push(column);
		}
		return out;
	}

	public function isColumnVisible(columnId:String):Bool
		return data.value.hiddenColumns.indexOf(columnId) < 0;

	public function setColumnVisible(columnId:String, visible:Bool) {
		update(s -> {
			var next = s.hiddenColumns.copy();
			var index = next.indexOf(columnId);
			if (visible) {
				if (index >= 0) next.splice(index, 1);
			} else if (index < 0) next.push(columnId);
			s.hiddenColumns = next;
		});
	}

	public function columnWidth(columnId:String):Float {
		var width = data.value.columnWidths.get(columnId);
		if (width != null) return width;
		var column = columnById(columnId);
		return column == null ? 120 : column.width;
	}

	public function resizeColumn(columnId:String, width:Float) {
		var column = columnById(columnId);
		if (column == null) return;
		if (width < column.minWidth) width = column.minWidth;
		update(s -> {
			var next = copyWidths(s.columnWidths);
			next.set(columnId, width);
			s.columnWidths = next;
		});
	}

	public function moveColumn(columnId:String, delta:Int) {
		var snap = data.value;
		var order = snap.columnOrder.copy();
		var index = order.indexOf(columnId);
		if (index < 0) return;
		var target = index + delta;
		if (target < 0 || target >= order.length) return;
		order.splice(index, 1);
		order.insert(target, columnId);
		update(s -> { s.columnOrder = order; });
	}

	/** Moves a column to the position currently held by `targetId` (insert before/after as w2ui's drag does). */
	public function moveColumnTo(columnId:String, targetId:String) {
		if (columnId == targetId) return;
		var snap = data.value;
		var order = snap.columnOrder.copy();
		var from = order.indexOf(columnId);
		var target = order.indexOf(targetId);
		if (from < 0 || target < 0) return;
		order.splice(from, 1);
		var insertAt = target > from ? target : target;
		order.insert(insertAt, columnId);
		update(s -> { s.columnOrder = order; });
	}

	public function setColumnOrder(order:Array<String>)
		update(s -> { s.columnOrder = order.copy(); });

	public function columnOrder():Array<String>
		return data.value.columnOrder.copy();

	// ---- state save/restore and export

	public function saveState():GridState {
		var snap = data.value;
		var state = new GridState();
		state.sort = [for (spec in snap.sort) new SortSpec(spec.column, spec.direction)];
		state.search = snap.search;
		state.filters = [for (filter in snap.filters) new ColumnFilter(filter.column, filter.op, filter.value)];
		state.page = snap.page;
		state.pageSize = snap.pageSize;
		state.selected = snap.selected.copy();
		state.edits = [for (change in getChanges()) new CellChange(change.rowKey, change.columnId, change.value)];
		state.hiddenColumns = snap.hiddenColumns.copy();
		state.columnOrder = snap.columnOrder.copy();
		state.columnWidths = [for (id => width in snap.columnWidths) new ColumnWidth(id, width)];
		return state;
	}

	public function restoreState(state:GridState) {
		var filters = new Map();
		for (filter in state.filters) filters.set(filter.column, new ColumnFilter(filter.column, filter.op, filter.value));
		var edits = new Map();
		for (change in state.edits) edits.set(editKey(change.rowKey, change.columnId), change.value);
		var widths = new Map();
		for (width in state.columnWidths) widths.set(width.id, width.width);
		update(s -> {
			s.sort = [for (spec in state.sort) new SortSpec(spec.column, spec.direction)];
			s.search = state.search;
			s.filters = filters;
			s.page = state.page < 1 ? 1 : state.page;
			s.pageSize = state.pageSize < 1 ? 1 : state.pageSize;
			s.selected = state.selected.copy();
			s.edits = edits;
			s.hiddenColumns = state.hiddenColumns.copy();
			s.columnOrder = state.columnOrder.copy();
			s.columnWidths = widths;
			s.editing = null;
		});
		queryChanged();
	}

	static function csvEscape(text:String):String {
		if (text.indexOf("\"") < 0 && text.indexOf(",") < 0 && text.indexOf("\n") < 0 && text.indexOf("\r") < 0) return text;
		return "\"" + StringTools.replace(text, "\"", "\"\"") + "\"";
	}

	/** Exports all filtered/sorted rows (not only the current page) as CSV. */
	public function toCsv(?includeHeader:Bool = true):String {
		var columns = visibleColumns();
		var rows = filteredRows();
		var lines:Array<String> = [];
		if (includeHeader) {
			lines.push([for (column in columns) csvEscape(column.label)].join(","));
		}
		for (row in rows) {
			lines.push([for (column in columns) csvEscape(cellText(row, column))].join(","));
		}
		return lines.join("\n");
	}
}
