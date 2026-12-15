package nextui.data;

/** Address of a cell by row key and column id. */
class CellAddress {
	public var rowKey:String;
	public var columnId:String;

	public function new(rowKey:String, columnId:String) {
		this.rowKey = rowKey;
		this.columnId = columnId;
	}
}
