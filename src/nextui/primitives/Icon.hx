package nextui.primitives;

import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Ui;

/** Inline SVG icon from the kit registry. */
class Icon extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var name:IconName;
	@:attribute var size:Size = Md;
	@:attribute var title:String = null;
	@:attribute var className:String = "";

	function render() {
		var attrs:Dynamic = {
			id: id,
			className: Classes.join(css.icon, className),
			viewBox: "0 0 24 24",
			attributes: {
				"data-size": Std.string(size),
				"aria-hidden": title == null ? "true" : "false"
			}
		};
		if (title != null) attrs.title = title;
		return Ui.element("svg:svg", attrs, [
			Ui.element("svg:path", {d: Icons.path(name), fill: "currentColor"}, [])
		]);
	}
}
