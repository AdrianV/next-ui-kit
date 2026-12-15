package nextui.feedback;

import coconut.ui.View;
import nextui.SkeletonVariant;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Placeholder block for loading content. */
class Skeleton extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var variant:SkeletonVariant = Text;
	@:attribute var width:String = "100%";
	@:attribute var height:String = "1em";
	@:attribute var className:String = "";

	function render()
		<div
			id={id}
			aria-hidden="true"
			class={Classes.join(css.skeleton, className)}
			data-variant={Std.string(variant)}
			style={{width: width, height: height}}
		></div>;
}
