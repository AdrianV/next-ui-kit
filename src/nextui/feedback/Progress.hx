package nextui.feedback;

import coconut.ui.View;
import nextui.Tone;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Determinate linear progress bar. */
class Progress extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var value:Float = 0;
	@:attribute var max:Float = 1;
	@:attribute var tone:Tone = Accent;
	@:attribute var className:String = "";

	function render() {
		var total = max <= 0 ? 1.0 : max;
		var ratio = value / total;
		if (ratio < 0) ratio = 0;
		if (ratio > 1) ratio = 1;
		var percent = Std.int(ratio * 100);
		return
			<div
				id={id}
				role="progressbar"
				aria-valuemin="0"
				aria-valuemax={Std.string(total)}
				aria-valuenow={Std.string(value)}
				class={Classes.join(css.progress, className)}
				data-tone={Std.string(tone)}
			>
				<div class={css.progressFill} style={{width: Std.string(percent) + "%"}}></div>
			</div>;
	}
}
