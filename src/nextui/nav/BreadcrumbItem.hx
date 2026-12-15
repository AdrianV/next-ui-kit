package nextui.nav;

/** Descriptor for a Breadcrumbs entry. */
class BreadcrumbItem {
	public var label:String;
	public var href:Null<String>;
	public var onClick:Null<Void->Void>;
	public var id:Null<String>;

	public function new(label:String, ?href:String, ?onClick:Void->Void, ?id:String) {
		this.label = label;
		this.href = href;
		this.onClick = onClick;
		this.id = id;
	}
}
