package nextui.primitives;
import portable.Dom.Event;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Inline link with an optional press callback. */
class Link extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var href:String = null;
	@:attribute var onPress:Void->Void = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function pressed(event:Event) {
		if (onPress != null) onPress();
	}

	function render()
		<a
			id={id}
			href={href}
			class={Classes.join(css.link, className)}
			onclick={pressed}
		>{...children}</a>;
}
