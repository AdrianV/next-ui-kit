package nextui.forms;

import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Controlled single-select segmented control (radiogroup) with arrow/Home/End keys. */
class SegmentedControl extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var options:Array<SelectOption> = [];
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var name:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var className:String = "";

	@:ref var root:Element;

	function optionId(option:SelectOption):Null<String>
		return id == null ? null : id + "-option-" + option.value;

	function enabledIndices():Array<Int> {
		var out:Array<Int> = [];
		if (disabled) return out;
		for (i in 0...options.length) if (!options[i].disabled) out.push(i);
		return out;
	}

	function select(option:SelectOption) {
		if (disabled || option.disabled) return;
		if (option.value != value && onChange != null) onChange(option.value);
	}

	function optionHandler(option:SelectOption):Event->Void
		return _ -> select(option);

	function keyDown(event:KeyboardEvent) {
		if (disabled) return;
		var key = event.key;
		if (key == "Enter" || key == " ") {
			var target:Element = cast event.target;
			if (target != null) {
				for (i in 0...options.length) {
					if (optionId(options[i]) == target.id) {
						event.preventDefault();
						event.stopPropagation();
						select(options[i]);
						return;
					}
				}
			}
			return;
		}
		if (key != "ArrowLeft" && key != "ArrowRight" && key != "ArrowUp" && key != "ArrowDown" && key != "Home" && key != "End") return;
		var indices = enabledIndices();
		if (indices.length == 0) return;
		var current = -1;
		for (i in 0...options.length) if (options[i].value == value) current = i;
		var position = indices.indexOf(current);
		var nextPosition = switch key {
			case "Home": 0;
			case "End": indices.length - 1;
			case "ArrowLeft" | "ArrowUp": position < 0 ? indices.length - 1 : (position - 1 + indices.length) % indices.length;
			default: position < 0 ? 0 : (position + 1) % indices.length;
		};
		var next = options[indices[nextPosition]];
		event.preventDefault();
		event.stopPropagation();
		select(next);
		if (root != null) {
			var el = Platform.byId(root, optionId(next));
			if (el != null) Platform.focus(el);
		}
	}

	function tabIndexFor(option:SelectOption, index:Int):Int {
		if (disabled || option.disabled) return -1;
		var selectedIndex = -1;
		for (i in 0...options.length) if (options[i].value == value) selectedIndex = i;
		if (selectedIndex >= 0) return selectedIndex == index ? 0 : -1;
		for (i in 0...options.length) if (!options[i].disabled) return i == index ? 0 : -1;
		return -1;
	}

	function render()
		<div
			id={id}
			ref={root}
			class={Classes.join(css.segmented, className)}
			role="radiogroup"
			aria-label={ariaLabel}
			data-disabled={disabled ? "true" : "false"}
			data-size={Std.string(size)}
			onkeydown={keyDown}
		>
			<if {name != null}><input type="hidden" name={name} value={value} /></if>
			<for {index in 0...options.length}>
				<button
					id={optionId(options[index])}
					type="button"
					role="radio"
					aria-checked={options[index].value == value ? "true" : "false"}
					class={css.segmentedOption}
					tabIndex={tabIndexFor(options[index], index)}
					disabled={disabled || options[index].disabled}
					onclick={optionHandler(options[index])}
				>{options[index].label}</button>
			</for>
		</div>;
}
