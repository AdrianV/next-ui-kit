package nextui.nav;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Sidebar container; compose TreeNav or other navigation inside. */
class Sidebar extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:attribute var ariaLabel:String = "Sidebar";
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<aside id={id} class={Classes.join(css.sidebar, className)} aria-label={ariaLabel}>{...children}</aside>;
}
