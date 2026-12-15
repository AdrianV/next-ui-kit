package nextui.data;

/** An inline edit recorded by DataSource. */
class CellChange {
	public var rowKey:String;
	public var columnId:String;
	public var value:Dynamic;

	public function new(rowKey:String, columnId:String, value:Dynamic) {
		this.rowKey = rowKey;
		this.columnId = columnId;
		this.value = value;
	}
}
