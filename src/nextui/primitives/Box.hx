package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Structural container: a box-sizing-correct block that accepts app classes. */
class Box extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<div id={id} class={Classes.join(css.box, className)}>{...children}</div>;
}
