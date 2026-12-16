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
	/** Optional avatar text (initials) for media lists; renders a leading avatar instead of an icon. */
	public var avatar:String;

	public function new(id:String, label:String, ?description:String, ?icon:IconName, ?disabled:Bool = false, ?badge:String = null, ?avatar:String = null) {
		this.id = id;
		this.label = label;
		this.description = description;
		this.icon = icon;
		this.disabled = disabled == true;
		this.badge = badge;
		this.avatar = avatar;
	}
}
