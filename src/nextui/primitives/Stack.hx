package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.Align;
import nextui.Direction;
import nextui.Justify;
import nextui.Space;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Flex layout primitive: direction, gap, alignment, justification and wrapping. */
class Stack extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var direction:Direction = Row;
	@:attribute var gap:Space = Md;
	@:attribute var align:Align = Stretch;
	@:attribute var justify:Justify = Start;
	@:attribute var wrap:Bool = false;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<div
			id={id}
			class={Classes.join(css.stack, className)}
			data-direction={Std.string(direction)}
			data-gap={Std.string(gap)}
			data-align={Std.string(align)}
			data-justify={Std.string(justify)}
			data-wrap={wrap ? "true" : "false"}
		>
			{...children}
		</div>;
}
