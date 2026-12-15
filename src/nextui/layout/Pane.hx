package nextui.layout;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Scrollable pane region. */
class Pane extends View {
	static final css = UiCss.load("nextui/css/components/layout.module.css");

	@:attribute var id:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<div id={id} class={Classes.join(css.pane, className)}>{...children}</div>;
}
