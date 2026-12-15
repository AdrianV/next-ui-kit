package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.HeadingLevel;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Ui;

/** Semantic heading (h1-h4) using the kit's heading scale. */
class Heading extends View {
	static final css = UiCss.load("nextui/css/components/text.module.css");

	@:attribute var id:String = null;
	@:attribute var level:HeadingLevel = H2;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render() {
		var tag = switch level {
			case H1: "h1";
			case H2: "h2";
			case H3: "h3";
			case H4: "h4";
		};
		return Ui.element(tag, {
			id: id,
			className: Classes.join(css.heading, className),
			attributes: {"data-level": Std.string(level)}
		}, cast children);
	}
}
