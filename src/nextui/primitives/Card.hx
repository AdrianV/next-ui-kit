package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** A surface with optional header and footer slots around its body. */
class Card extends View {
	static final css = UiCss.load("nextui/css/components/card.module.css");

	@:attribute var id:String = null;
	@:attribute var header:Children = null;
	@:attribute var footer:Children = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<Surface id={id} className={Classes.join(css.root, className)}>
			<if {header != null && header.length > 0}>
				<div class={css.header}>{...header}</div>
			</if>
			<div class={css.body}>{...children}</div>
			<if {footer != null && footer.length > 0}>
				<div class={css.footer}>{...footer}</div>
			</if>
		</Surface>;
}
