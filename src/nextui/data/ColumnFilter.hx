package nextui.data;

/** Active filter for one column. */
class ColumnFilter {
	public var column:String;
	public var op:FilterOperator;
	public var value:String;

	public function new(column:String, op:FilterOperator, value:String) {
		this.column = column;
		this.op = op;
		this.value = value;
	}
}
