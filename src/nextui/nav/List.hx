package nextui.nav;

import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Single-selection listbox with description/icon/badge items and keyboard navigation. */
class List extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<ListItem> = [];
	@:attribute var selected:String = "";
	@:attribute var onSelect:String->Void = null;
	@:attribute var ariaLabel:String = "List";
	@:attribute var className:String = "";

	@:ref var root:Element;

	function selectItem(item:ListItem) {
		if (item.disabled) return;
		if (onSelect != null) onSelect(item.id);
	}

	function itemHandler(item:ListItem):Event->Void
		return _ -> selectItem(item);

	function itemKeyHandler(item:ListItem):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				selectItem(item);
			}
		};
	}

	function optionButtons():Array<Element>
		return [for (el in Platform.focusables(root)) if (el.getAttribute("role") == "option") el];

	function keyDown(event:KeyboardEvent) {
		var key = event.key;
		if (key != "ArrowDown" && key != "ArrowUp" && key != "Home" && key != "End") return;
		var buttons = optionButtons();
		if (buttons.length == 0) return;
		var active = Platform.activeElement(root);
		var index = active == null ? -1 : buttons.indexOf(active);
		var next = switch key {
			case "Home": 0;
			case "End": buttons.length - 1;
			case "ArrowUp": index < 0 ? buttons.length - 1 : (index - 1 + buttons.length) % buttons.length;
			default: index < 0 ? 0 : (index + 1) % buttons.length;
		};
		event.preventDefault();
		Platform.focus(buttons[next]);
	}

	function render()
		<div id={id} ref={root} class={Classes.join(css.list, className)} role="listbox" aria-label={ariaLabel} onkeydown={keyDown}>
			<for {item in items}>
				<button
					id={item.id}
					type="button"
					role="option"
					aria-selected={selected == item.id ? "true" : "false"}
					class={css.listItem}
					disabled={item.disabled}
					onclick={itemHandler(item)}
					onkeydown={itemKeyHandler(item)}
				>
					<if {item.icon != null}><Icon name={item.icon} size={Size.Sm} /></if>
					<span class={css.listItemMain}>
						<span class={css.listLabel}>{item.label}</span>
						<if {item.description != null}><span class={css.listDescription}>{item.description}</span></if>
					</span>
					<if {item.badge != null}><span class={css.listBadge}>{item.badge}</span></if>
				</button>
			</for>
		</div>;
}
