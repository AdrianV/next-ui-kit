package nextui.forms;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;

/** Form layout and root attachment for focus-first-error. */
class Form extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:skipCheck @:attribute var state:FormState = null;
	@:attribute var id:String = null;
	@:attribute var className:String = "";
	@:attribute var onSubmit:Void->Void = null;
	@:attribute var children:Children;

	@:ref var root:Element;

	override function viewDidMount() {
		if (state != null && root != null) state.attach(root);
	}

	override function viewWillUnmount() {
		if (state != null) state.detach();
	}

	function submitted(event:Event) {
		event.preventDefault();
		if (onSubmit != null) onSubmit();
	}

	function render()
		<form id={id} ref={root} class={Classes.join(css.form, className)} onsubmit={submitted}>
			{...children}
		</form>;
}
