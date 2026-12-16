package nextui.collections;

import nextui.IconName;

/** Action button revealed by a list row's swipe/actions toggle. */
class ListAction {
	public var id:String;
	public var label:String;
	public var icon:Null<IconName>;
	public var destructive:Bool;
	public var disabled:Bool;

	public function new(id:String, label:String, ?icon:Null<IconName>, ?destructive:Bool = false, ?disabled:Bool = false) {
		this.id = id;
		this.label = label;
		this.icon = icon;
		this.destructive = destructive == true;
		this.disabled = disabled == true;
	}
}
