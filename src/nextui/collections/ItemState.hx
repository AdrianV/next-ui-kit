package nextui.collections;

/** Per-item state passed to collection render callbacks. */
class ItemState {
	public var key:String;
	public var index:Int;
	public var total:Int;
	public var active:Bool;
	public var selected:Bool;
	public var disabled:Bool;

	public function new(key:String, index:Int, total:Int, active:Bool, selected:Bool, ?disabled:Bool = false) {
		this.key = key;
		this.index = index;
		this.total = total;
		this.active = active;
		this.selected = selected;
		this.disabled = disabled == true;
	}
}
