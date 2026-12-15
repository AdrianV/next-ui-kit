package nextui.forms;

import nextui.Size;
import nextui.TemporalKind;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.InputElement;

import coconut.ui.View;

/** Shared input for DateField, TimeField and DateTimeField. */
class TemporalInput extends View {
	static final css = UiCss.load("nextui/css/components/input.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var kind:TemporalKind = Date;
	@:attribute var min:String = null;
	@:attribute var max:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function changed(event:Event) {
		var input:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(input.value);
	}

	function render()
		<input
			id={id}
			name={name}
			type={Std.string(kind)}
			value={value}
			min={min}
			max={max}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			aria-label={ariaLabel}
			aria-describedby={ariaDescribedBy}
			aria-invalid={invalid ? "true" : "false"}
			class={Classes.join(css.root, className)}
			data-size={Std.string(size)}
			data-invalid={invalid ? "true" : "false"}
			oninput={changed}
			onchange={changed}
		/>;
}
