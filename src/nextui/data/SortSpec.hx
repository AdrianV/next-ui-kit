package nextui.data;

/** One level of a multi-column sort. */
class SortSpec {
	public var column:String;
	public var direction:SortDirection;

	public function new(column:String, ?direction:SortDirection) {
		this.column = column;
		this.direction = direction ?? SortDirection.Asc;
	}
}
