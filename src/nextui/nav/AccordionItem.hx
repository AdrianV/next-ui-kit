package nextui.nav;

import coconut.ui.RenderResult;

/**
 Descriptor for an Accordion section. `content` is the plain-text fallback;
 set `render` (or pass it to the constructor) to place arbitrary markup in
 the panel and `renderTitle` to customise the trigger's title content.
**/
class AccordionItem {
	public var id:String;
	public var title:String;
	public var content:String;
	public var disabled:Bool;
	/** Arbitrary body markup; when set it replaces `content`. */
	public var render:Null<AccordionItem->RenderResult> = null;
	/** Optional trigger-title markup; content should be text/inline, not interactive. */
	public var renderTitle:Null<AccordionItem->RenderResult> = null;

	public function new(id:String, title:String, ?content:String, ?disabled:Bool = false, ?render:Null<AccordionItem->RenderResult> = null, ?renderTitle:Null<AccordionItem->RenderResult> = null) {
		this.id = id;
		this.title = title;
		this.content = content;
		this.disabled = disabled == true;
		this.render = render;
		this.renderTitle = renderTitle;
	}
}
