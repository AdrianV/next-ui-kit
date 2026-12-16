package nextui.primitives;

import nextui.FabPosition;
import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;

import coconut.ui.View;

/** Floating action button (circular icon button, optionally extended with a label and fixed to a corner). */
class Fab extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var icon:IconName = Plus;
	@:attribute var label:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var onPress:Void->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var position:FabPosition = Inline;
	@:attribute var className:String = "";

	function press(event:Event) {
		if (disabled) return;
		if (onPress != null) onPress();
	}

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Enter" || event.key == " ") {
			event.preventDefault();
			event.stopPropagation();
			if (!disabled && onPress != null) onPress();
		}
	}

	function render()
		<button
			id={id}
			type="button"
			class={Classes.join(css.fab, className)}
			aria-label={ariaLabel != null ? ariaLabel : (label != null ? label : "Action")}
			data-size={Std.string(size)}
			data-position={Std.string(position)}
			disabled={disabled}
			onclick={press}
			onkeydown={keyDown}
		>
			<Icon name={icon} size={size == Lg ? Size.Md : Size.Sm} />
			<if {label != null}><span class={css.fabLabel}>{label}</span></if>
		</button>;
}
