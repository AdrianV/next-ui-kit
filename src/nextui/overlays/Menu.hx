package nextui.overlays;

import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Event;

/** Vertical menu list; compose it inside a `Popover`, `Dropdown` or a fixed layer. */
class Menu extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<MenuItem>;
	@:attribute var onSelect:MenuItem->Void = null;
	@:attribute var className:String = "";

	function handlerFor(item:MenuItem):Event->Void {
		return function(event:Event) chosen(item, event);
	}

	function chosen(item:MenuItem, event:Event) {
		if (item.disabled || item.separator) return;
		if (item.onPress != null) item.onPress();
		if (onSelect != null) onSelect(item);
	}

	function render()
		<div id={id} class={Classes.join(css.menu, className)} role="menu">
			<for {item in items}>
				<if {item.separator}>
					<div class={css.menuSeparator} role="separator"></div>
				<else>
					<button
						id={item.id}
						type="button"
						role="menuitem"
						class={css.menuItem}
						data-tone={Std.string(item.tone)}
						disabled={item.disabled}
						onclick={handlerFor(item)}
					>
						<if {item.icon != null}>
							<span class={css.menuIcon}>
								<Icon name={item.icon} size={Size.Sm} />
							</span>
						</if>
						<span class={css.menuLabel}>{item.label}</span>
					</button>
				</if>
			</for>
		</div>;
}
