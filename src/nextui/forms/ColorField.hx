package nextui.forms;

import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.InputElement;

import coconut.ui.View;

/** Controlled color input (hex value) with a visible value label. */
class ColorField extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "#000000";
	@:attribute var onChange:String->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function changed(event:Event) {
		var input:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(input.value);
	}

	function render()
		<div class={Classes.join(css.colorRoot, className)}>
			<input
				id={id}
				name={name}
				type="color"
				value={value}
				disabled={disabled}
				required={required}
				aria-label={ariaLabel}
				aria-describedby={ariaDescribedBy}
				aria-invalid={invalid ? "true" : "false"}
				class={css.colorInput}
				oninput={changed}
				onchange={changed}
			/>
			<span class={css.colorValue}>{value}</span>
		</div>;
}
