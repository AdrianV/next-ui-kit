package nextui.overlays;

/** One wheel column for Picker. */
class PickerColumn {
	public var id:String;
	public var label:String;
	public var items:Array<String>;

	public function new(id:String, label:String, items:Array<String>) {
		this.id = id;
		this.label = label;
		this.items = items;
	}
}
