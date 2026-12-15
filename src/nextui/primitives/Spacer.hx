package nextui.primitives;

import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Flexible space inside a flex container. */
class Spacer extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var className:String = "";

	function render()
		<div id={id} class={Classes.join(css.spacer, className)} />;
}
