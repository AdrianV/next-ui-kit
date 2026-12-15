package nextui.nav;

import nextui.IconName;

/** Descriptor for a List entry. */
class ListItem {
	public var id:String;
	public var label:String;
	public var description:String;
	public var icon:IconName;
	public var disabled:Bool;
	public var badge:String;

	public function new(id:String, label:String, ?description:String, ?icon:IconName, ?disabled:Bool = false, ?badge:String = null) {
		this.id = id;
		this.label = label;
		this.description = description;
		this.icon = icon;
		this.disabled = disabled == true;
		this.badge = badge;
	}
}
