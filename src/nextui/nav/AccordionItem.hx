package nextui.nav;

/** Descriptor for an Accordion section. */
class AccordionItem {
	public var id:String;
	public var title:String;
	public var content:String;
	public var disabled:Bool;

	public function new(id:String, title:String, content:String, ?disabled:Bool = false) {
		this.id = id;
		this.title = title;
		this.content = content;
		this.disabled = disabled == true;
	}
}
