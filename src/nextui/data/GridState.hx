package nextui.data;

/** Serializable snapshot of DataSource query, selection, edits and column layout. */
class GridState {
	public var sort:Array<SortSpec> = [];
	public var search:String = "";
	public var filters:Array<ColumnFilter> = [];
	public var page:Int = 1;
	public var pageSize:Int = 10;
	public var selected:Array<String> = [];
	public var edits:Array<CellChange> = [];
	public var hiddenColumns:Array<String> = [];
	public var columnOrder:Array<String> = [];
	public var columnWidths:Array<ColumnWidth> = [];

	public function new() {}
}
