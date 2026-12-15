package nextui.nav;

import nextui.IconName;

/** Descriptor for a Tabs entry. */
class TabItem {
	public var id:String;
	public var label:String;
	public var icon:IconName;
	public var disabled:Bool;
	public var closable:Bool;
	public var badge:String;

	public function new(id:String, label:String, ?icon:IconName, ?disabled:Bool = false, ?closable:Bool = false, ?badge:String = null) {
		this.id = id;
		this.label = label;
		this.icon = icon;
		this.disabled = disabled == true;
		this.closable = closable == true;
		this.badge = badge;
	}
}
