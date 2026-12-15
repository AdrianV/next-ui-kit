package nextui.forms;

import coconut.ui.View;

/** Hidden form value. */
class HiddenField extends View {
	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "";

	function render()
		<input id={id} name={name} type="hidden" value={value} />;
}
