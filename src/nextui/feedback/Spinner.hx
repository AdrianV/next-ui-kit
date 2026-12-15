package nextui.feedback;

import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;

/** An accessible loading indicator. */
class Spinner extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var size:Size = Md;
	@:attribute var label:String = "Loading";
	@:attribute var className:String = "";

	function render()
		<span
			id={id}
			role="status"
			aria-label={label}
			class={Classes.join(css.spinner, className)}
			data-size={Std.string(size)}
		></span>;
}
