package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** A themed surface: background, text colour, border and radius from tokens. */
class Surface extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<div id={id} class={Classes.join(css.surface, className)}>{...children}</div>;
}
