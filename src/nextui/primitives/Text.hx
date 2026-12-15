package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.TextVariant;
import nextui.Tone;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Inline text with typography variant and semantic tone. */
class Text extends View {
	static final css = UiCss.load("nextui/css/components/text.module.css");

	@:attribute var id:String = null;
	@:attribute var variant:TextVariant = Body;
	@:attribute var tone:Tone = Default;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<span
			id={id}
			class={Classes.join(css.root, className)}
			data-variant={Std.string(variant)}
			data-tone={Std.string(tone)}
		>{...children}</span>;
}
