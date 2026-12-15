package nextui.nav;

import nextui.overlays.MenuItem;

/** Top-level menu descriptor for MenuBar. */
class MenuBarMenu {
	public var id:String;
	public var label:String;
	public var items:Array<MenuItem>;
	public var disabled:Bool;

	public function new(label:String, items:Array<MenuItem>, ?id:String, ?disabled:Bool = false) {
		this.label = label;
		this.items = items;
		this.id = id ?? label;
		this.disabled = disabled == true;
	}
}
