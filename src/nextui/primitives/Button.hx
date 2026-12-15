package nextui.primitives;
import portable.Dom.Event;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.ButtonType;
import nextui.Size;
import nextui.Variant;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Themed button. Controlled interaction through `onPress`; content is children. */
class Button extends View {
	static final css = UiCss.load("nextui/css/components/button.module.css");

	@:attribute var id:String = null;
	@:attribute var variant:Variant = Primary;
	@:attribute var size:Size = Md;
	@:attribute var type:ButtonType = ButtonType.Button;
	@:attribute var disabled:Bool = false;
	@:attribute var onPress:Void->Void = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function pressed(event:Event) {
		if (disabled) return;
		if (onPress != null) onPress();
	}

	function render()
		<button
			id={id}
			type={Std.string(type)}
			class={Classes.join(css.root, className)}
			data-variant={Std.string(variant)}
			data-size={Std.string(size)}
			data-disabled={disabled ? "true" : "false"}
			disabled={disabled}
			onclick={pressed}
		>{...children}</button>;
}
