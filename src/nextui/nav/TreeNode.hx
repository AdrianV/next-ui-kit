package nextui.nav;

import nextui.IconName;

/** Descriptor for a TreeNav node. */
class TreeNode {
	public var id:String;
	public var label:String;
	public var children:Array<TreeNode>;
	public var icon:IconName;
	public var disabled:Bool;
	public var badge:String;

	public function new(id:String, label:String, ?children:Array<TreeNode>, ?icon:IconName, ?disabled:Bool = false, ?badge:String = null) {
		this.id = id;
		this.label = label;
		this.children = children == null ? [] : children;
		this.icon = icon;
		this.disabled = disabled == true;
		this.badge = badge;
	}
}
