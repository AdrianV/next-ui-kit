package nextui.primitives;

import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Horizontal rule. */
class Divider extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var className:String = "";

	function render()
		<hr id={id} class={Classes.join(css.divider, className)} />;
}
