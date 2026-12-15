package nextui.forms;
import portable.Dom.Event;
import portable.Dom.TextAreaElement;

import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Controlled multi-line text input. */
class TextArea extends View {
	static final css = UiCss.load("nextui/css/components/input.module.css");

	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var placeholder:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var rows:Int = 3;
	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function inputChanged(event:Event) {
		var area:TextAreaElement = cast event.currentTarget;
		if (onChange != null) onChange(area.value);
	}

	function render()
		<textarea
			id={id}
			name={name}
			rows={rows}
			value={value}
			placeholder={placeholder}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			aria-label={ariaLabel}
			aria-describedby={ariaDescribedBy}
			aria-invalid={invalid ? "true" : "false"}
			class={Classes.many([css.root, css.textarea, className])}
			data-size={Std.string(size)}
			data-invalid={invalid ? "true" : "false"}
			oninput={inputChanged}
		></textarea>;
}
