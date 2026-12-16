package nextui.nav;

import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/** Bottom navigation bar with icon/label/badge destinations, roving tabindex and arrow keys. */
class Tabbar extends View {
	static final css = UiCss.load("nextui/css/components/layout.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<TabbarItem> = [];
	@:attribute var active:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var ariaLabel:String = "Primary";
	@:attribute var className:String = "";

	@:ref var root:Element;

	function baseId():String
		return id == null ? "tabbar" : id;

	function itemId(item:TabbarItem):String
		return baseId() + "-item-" + item.id;

	function enabledIndices():Array<Int> {
		var out:Array<Int> = [];
		for (i in 0...items.length) if (!items[i].disabled) out.push(i);
		return out;
	}

	function select(item:TabbarItem) {
		if (item.disabled) return;
		if (item.id != active && onChange != null) onChange(item.id);
	}

	function itemClick(item:TabbarItem):Event->Void
		return _ -> select(item);

	function keyDown(event:KeyboardEvent) {
		var key = event.key;
		var target:Element = cast event.target;
		if (key == "Enter" || key == " ") {
			if (target != null) {
				for (item in items) {
					if (itemId(item) == target.id) {
						event.preventDefault();
						event.stopPropagation();
						select(item);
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
		for (i in 0...items.length) if (items[i].id == active) current = i;
		var position = indices.indexOf(current);
		var nextPosition = switch key {
			case "Home": 0;
			case "End": indices.length - 1;
			case "ArrowLeft" | "ArrowUp": position < 0 ? indices.length - 1 : (position - 1 + indices.length) % indices.length;
			default: position < 0 ? 0 : (position + 1) % indices.length;
		};
		var next = items[indices[nextPosition]];
		event.preventDefault();
		event.stopPropagation();
		select(next);
		var el = root == null ? null : Platform.byId(root, itemId(next));
		if (el != null) Platform.focus(el);
	}

	function tabIndexFor(item:TabbarItem, index:Int):Int {
		if (item.disabled) return -1;
		var selectedIndex = -1;
		for (i in 0...items.length) if (items[i].id == active) selectedIndex = i;
		if (selectedIndex >= 0) return selectedIndex == index ? 0 : -1;
		for (i in 0...items.length) if (!items[i].disabled) return i == index ? 0 : -1;
		return -1;
	}

	function render()
		<nav id={id} ref={root} class={Classes.join(css.tabbar, className)} aria-label={ariaLabel} onkeydown={keyDown}>
			<for {index in 0...items.length}>
				<button
					id={itemId(items[index])}
					type="button"
					class={css.tabbarItem}
					aria-current={items[index].id == active ? "page" : null}
					aria-label={items[index].badge == null ? null : items[index].label + ", " + items[index].badge + " notifications"}
					tabIndex={tabIndexFor(items[index], index)}
					disabled={items[index].disabled}
					onclick={itemClick(items[index])}
				>
					<if {items[index].icon != null}>
						<span class={css.tabbarIcon}><Icon name={items[index].icon} size={Size.Md} /></span>
					</if>
					<span class={css.tabbarLabel}>{items[index].label}</span>
					<if {items[index].badge != null}>
						<span class={css.tabbarBadge} aria-hidden="true">{items[index].badge}</span>
					</if>
				</button>
			</for>
		</nav>;
}
