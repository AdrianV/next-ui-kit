package nextui.forms;
import portable.Dom.Event;
import portable.Dom.InputElement;

import coconut.ui.View;
import nextui.Size;
import nextui.TextInputType;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Controlled single-line text input. */
class TextField extends View {
	static final css = UiCss.load("nextui/css/components/input.module.css");

	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var type:TextInputType = Text;
	@:attribute var placeholder:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function inputChanged(event:Event) {
		var input:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(input.value);
	}

	function render()
		<input
			id={id}
			name={name}
			type={Std.string(type)}
			value={value}
			placeholder={placeholder}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			aria-label={ariaLabel}
			aria-describedby={ariaDescribedBy}
			aria-invalid={invalid ? "true" : "false"}
			class={Classes.join(css.root, className)}
			data-size={Std.string(size)}
			data-invalid={invalid ? "true" : "false"}
			oninput={inputChanged}
		/>;
}
