package nextui.nav;

import nextui.IconName;

/** Descriptor for a bottom Tabbar destination. */
class TabbarItem {
	public var id:String;
	public var label:String;
	public var icon:Null<IconName>;
	public var badge:String;
	public var disabled:Bool;

	public function new(id:String, label:String, ?icon:Null<IconName>, ?badge:String = null, ?disabled:Bool = false) {
		this.id = id;
		this.label = label;
		this.icon = icon;
		this.badge = badge;
		this.disabled = disabled == true;
	}
}
