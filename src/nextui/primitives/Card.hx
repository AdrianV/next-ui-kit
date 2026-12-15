package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** A surface with named header, body and footer slots. */
class Card extends View {
	static final css = UiCss.load("nextui/css/components/card.module.css");

	@:attribute var id:String = null;
	@:attribute var header:Children = null;
	@:attribute var body:Children = null;
	@:attribute var footer:Children = null;
	@:attribute var className:String = "";

	function render()
		<Surface id={id} className={Classes.join(css.root, className)}>
			<if {header != null && header.length > 0}>
				<div class={css.header}>{...header}</div>
			</if>
			<if {body != null && body.length > 0}>
				<div class={css.body}>{...body}</div>
			</if>
			<if {footer != null && footer.length > 0}>
				<div class={css.footer}>{...footer}</div>
			</if>
		</Surface>;
}
