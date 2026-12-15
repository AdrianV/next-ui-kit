package nextui.forms;

/** Option descriptor for Select, MultiSelect and ComboBox. */
class SelectOption {
	public var value:String;
	public var label:String;
	public var disabled:Bool;

	public function new(label:String, value:String, ?disabled:Bool = false) {
		this.label = label;
		this.value = value;
		this.disabled = disabled == true;
	}
}
