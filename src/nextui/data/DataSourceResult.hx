package nextui.data;

/** Result returned by a remote DataSource loader. */
class DataSourceResult<T> {
	public var rows:Array<T>;
	public var total:Int;

	public function new(rows:Array<T>, total:Int) {
		this.rows = rows;
		this.total = total;
	}
}
