package nextui.layout;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.Align;
import nextui.Direction;
import nextui.Justify;
import nextui.Space;
import nextui.primitives.Stack;

/** Page-level flex layout container (a named alias of the Stack primitive). */
class Layout extends View {
	@:attribute var id:String = null;
	@:attribute var direction:Direction = Row;
	@:attribute var gap:Space = Md;
	@:attribute var align:Align = Stretch;
	@:attribute var justify:Justify = Start;
	@:attribute var wrap:Bool = false;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function render()
		<Stack id={id} direction={direction} gap={gap} align={align} justify={justify} wrap={wrap} className={className}>{...children}</Stack>;
}
