package nextui.feedback;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.Tone;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Small status pill. */
class Badge extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var tone:Tone = Default;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<span
			id={id}
			class={Classes.join(css.badge, className)}
			data-tone={Std.string(tone)}
		>{...children}</span>;
}
