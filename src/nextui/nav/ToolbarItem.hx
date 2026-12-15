package nextui.nav;

import nextui.IconName;
import nextui.overlays.MenuItem;

/** Descriptor for a Toolbar entry. */
class ToolbarItem {
	public var id:String;
	public var label:String;
	public var icon:IconName;
	public var kind:ToolbarItemKind;
	public var disabled:Bool;
	public var active:Bool;
	public var items:Array<MenuItem>;

	public function new(id:String, label:String, ?kind:ToolbarItemKind, ?icon:IconName, ?disabled:Bool = false, ?active:Bool = false, ?items:Array<MenuItem>) {
		this.id = id;
		this.label = label;
		this.kind = kind ?? ToolbarItemKind.Button;
		this.icon = icon;
		this.disabled = disabled == true;
		this.active = active == true;
		this.items = items;
	}

	public static function separator():ToolbarItem
		return new ToolbarItem(null, null, ToolbarItemKind.Separator);

	public static function spacer():ToolbarItem
		return new ToolbarItem(null, null, ToolbarItemKind.Spacer);
}
