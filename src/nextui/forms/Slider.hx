package nextui.forms;

import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.InputElement;

import coconut.ui.View;

/** Controlled range slider. */
class Slider extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:Float = 0;
	@:attribute var onChange:Float->Void = null;
	@:attribute var min:Float = 0;
	@:attribute var max:Float = 100;
	@:attribute var step:Float = 1;
	@:attribute var disabled:Bool = false;
	@:attribute var showValue:Bool = true;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function changed(event:Event) {
		var input:InputElement = cast event.currentTarget;
		var parsed = Std.parseFloat(input.value);
		if (Math.isNaN(parsed)) parsed = min;
		if (onChange != null) onChange(parsed);
	}

	function render()
		<div class={Classes.join(css.sliderRoot, className)}>
			<input
				id={id}
				name={name}
				type="range"
				min={Std.string(min)}
				max={Std.string(max)}
				step={Std.string(step)}
				value={Std.string(value)}
				disabled={disabled}
				aria-label={ariaLabel}
				aria-describedby={ariaDescribedBy}
				class={css.slider}
				oninput={changed}
				onchange={changed}
			/>
			<if {showValue}>
				<span class={css.sliderValue} aria-hidden="true">{Std.string(value)}</span>
			</if>
		</div>;
}
