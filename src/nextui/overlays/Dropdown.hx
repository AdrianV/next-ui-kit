package nextui.overlays;

import coconut.ui.View;
import nextui.Size;
import nextui.Variant;
import nextui.css.UiCss;
import nextui.primitives.Button;

/** A button that opens a `Menu` in a `Popover` and closes on selection. */
class Dropdown extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var label:String;
	@:skipCheck @:attribute var items:Array<MenuItem>;
	@:attribute var variant:Variant = Variant.Secondary;
	@:attribute var size:Size = Size.Md;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Bottom;
	@:attribute var className:String = "";

	@:state var open:Bool = false;

	function toggle() {
		open = !open;
	}

	function close() {
		open = false;
	}

	function selected(item:MenuItem) {
		open = false;
	}

	function render()
		<Popover open={open} onClose={close} placement={placement} panelId={panelId} className={className}>
			<trigger>
				<Button id={id} variant={variant} size={size} onPress={toggle}>{label}</Button>
			</trigger>
			<content>
				<Menu items={items} onSelect={selected} />
			</content>
		</Popover>;
}
