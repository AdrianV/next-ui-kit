package nextui.forms;

import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;

import coconut.ui.View;

/** Numeric stepper with decrement/increment buttons, bounds and keyboard steps. */
class Stepper extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var value:Float = 0;
	@:attribute var onChange:Float->Void = null;
	@:attribute var min:Float = 0;
	@:attribute var max:Float = 100;
	@:attribute var step:Float = 1;
	@:attribute var disabled:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var name:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var className:String = "";

	function clamp(v:Float):Float {
		if (v < min) return min;
		if (v > max) return max;
		return v;
	}

	function setValue(next:Float) {
		var clamped = clamp(next);
		if (Math.abs(clamped - value) > 0.00001 && onChange != null) onChange(clamped);
	}

	function decrement() {
		if (disabled) return;
		setValue(value - step);
	}

	function increment() {
		if (disabled) return;
		setValue(value + step);
	}

	function inputChanged(event:Event) {
		var field:InputElement = cast event.currentTarget;
		var parsed = Std.parseFloat(field.value);
		if (Math.isNaN(parsed)) return;
		var clamped = clamp(parsed);
		if (Math.abs(clamped - parsed) > 0.00001) field.value = format(clamped);
		if (Math.abs(clamped - value) > 0.00001 && onChange != null) onChange(clamped);
	}

	function keyDown(event:KeyboardEvent) {
		if (disabled) return;
		var key = event.key;
		if (key == "ArrowUp" || key == "ArrowDown") {
			event.preventDefault();
			event.stopPropagation();
			setValue(key == "ArrowUp" ? value + step : value - step);
		} else if (key == "Home") {
			event.preventDefault();
			event.stopPropagation();
			setValue(min);
		} else if (key == "End") {
			event.preventDefault();
			event.stopPropagation();
			setValue(max);
		}
	}

	function format(v:Float):String {
		if (Math.abs(v - Math.round(v)) < 0.00001) return Std.string(Math.round(v));
		return Std.string(v);
	}

	function render()
		<div
			class={Classes.join(css.stepper, className)}
			data-disabled={disabled ? "true" : "false"}
			data-invalid={invalid ? "true" : "false"}
			data-size={Std.string(size)}
		>
			<button id={id == null ? null : id + "-dec"} type="button" class={css.stepperButton} aria-label="Decrease" disabled={disabled || value <= min} onclick={_ -> decrement()}>−</button>
			<input
				id={id}
				type="number"
				name={name}
				class={css.stepperInput}
				value={format(value)}
				min={Std.string(min)}
				max={Std.string(max)}
				step={Std.string(step)}
				disabled={disabled}
				aria-label={ariaLabel}
				aria-invalid={invalid ? "true" : "false"}
				oninput={inputChanged}
				onkeydown={keyDown}
			/>
			<button id={id == null ? null : id + "-inc"} type="button" class={css.stepperButton} aria-label="Increase" disabled={disabled || value >= max} onclick={_ -> increment()}>+</button>
		</div>;
}
