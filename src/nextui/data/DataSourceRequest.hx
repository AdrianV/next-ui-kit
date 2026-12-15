package nextui.data;

/** Query sent to a remote DataSource loader. */
class DataSourceRequest<T> {
	public var sort:Array<SortSpec>;
	public var search:String;
	public var filters:Map<String, ColumnFilter>;
	public var page:Int;
	public var pageSize:Int;

	public function new(sort:Array<SortSpec>, search:String, filters:Map<String, ColumnFilter>, page:Int, pageSize:Int) {
		this.sort = sort.copy();
		this.search = search;
		this.filters = filters;
		this.page = page;
		this.pageSize = pageSize;
	}
}
