package nextui.primitives;
import portable.Dom.Event;

import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.Variant;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Icon-only button; `label` is its accessible name and tooltip. */
class IconButton extends View {
	static final css = UiCss.load("nextui/css/components/button.module.css");

	@:attribute var id:String = null;
	@:attribute var icon:IconName;
	@:attribute var label:String;
	@:attribute var variant:Variant = Ghost;
	@:attribute var size:Size = Md;
	@:attribute var disabled:Bool = false;
	@:attribute var onPress:Void->Void = null;
	@:attribute var className:String = "";

	function pressed(event:Event) {
		if (disabled) return;
		if (onPress != null) onPress();
	}

	function render()
		<button
			id={id}
			type="button"
			class={Classes.many([css.root, css.iconOnly, className])}
			data-variant={Std.string(variant)}
			data-size={Std.string(size)}
			data-disabled={disabled ? "true" : "false"}
			aria-label={label}
			title={label}
			disabled={disabled}
			onclick={pressed}
		>
			<Icon name={icon} size={size} />
		</button>;
}
