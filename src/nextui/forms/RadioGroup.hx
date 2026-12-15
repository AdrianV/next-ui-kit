package nextui.forms;

import nextui.Direction;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;

import coconut.ui.View;

/** Controlled radio group. */
class RadioGroup extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:skipCheck @:attribute var options:Array<RadioOption> = [];
	@:attribute var direction:Direction = Column;
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaLabelledBy:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function inputId(option:RadioOption):String
		return (id ?? name ?? "radio") + "-" + option.value;

	function handler(option:RadioOption):Event->Void {
		return _ -> {
			if (disabled || option.disabled) return;
			if (onChange != null) onChange(option.value);
		};
	}

	function render()
		<div
			id={id}
			role="radiogroup"
			class={Classes.join(css.radioGroup, className)}
			aria-label={ariaLabel}
			aria-labelledby={ariaLabelledBy}
			aria-describedby={ariaDescribedBy}
			aria-required={required ? "true" : "false"}
			aria-invalid={invalid ? "true" : "false"}
			data-direction={Std.string(direction)}
		>
			<for {option in options}>
				<label class={css.radioOption} data-disabled={(disabled || option.disabled) ? "true" : "false"}>
					<input
						id={inputId(option)}
						name={name ?? id}
						type="radio"
						value={option.value}
						checked={value == option.value}
						disabled={disabled || option.disabled}
						required={required}
						class={css.radioInput}
						onclick={handler(option)}
					/>
					<span>{option.label}</span>
				</label>
			</for>
		</div>;
}
