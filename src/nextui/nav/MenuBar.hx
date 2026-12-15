package nextui.nav;

import nextui.css.UiCss;
import nextui.overlays.Menu;
import nextui.overlays.MenuItem;
import nextui.overlays.Popover;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Horizontal menu bar with popup menus and arrow-key navigation. */
class MenuBar extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var menus:Array<MenuBarMenu> = [];
	@:attribute var ariaLabel:String = "Main menu";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:state var openId:Null<String> = null;
	var pendingFocus = false;

	function baseId():String
		return id ?? "menubar";

	function triggerId(menu:MenuBarMenu):String
		return baseId() + "-" + menu.id;

	function panelId(menu:MenuBarMenu):String
		return baseId() + "-" + menu.id + "-panel";

	function menuFor(id:String):Null<MenuBarMenu> {
		for (menu in menus) if (menu.id == id) return menu;
		return null;
	}

	function triggerHandler(menu:MenuBarMenu):Event->Void {
		return _ -> {
			if (menu.disabled) return;
			if (openId == menu.id) openId = null
			else {
				openId = menu.id;
				pendingFocus = true;
			}
		};
	}

	function closeMenu() {
		if (openId == null) {
			pendingFocus = false;
			return;
		}
		var menu = menuFor(openId);
		openId = null;
		pendingFocus = false;
		if (menu != null && root != null) {
			var trigger = Platform.byId(root, triggerId(menu));
			if (trigger != null) Platform.focus(trigger);
		}
	}

	function triggerButtons():Array<Element> {
		var out:Array<Element> = [];
		for (menu in menus) {
			if (menu.disabled) continue;
			var el = Platform.byId(root, triggerId(menu));
			if (el != null) out.push(el);
		}
		return out;
	}

	function keyDown(event:KeyboardEvent) {
		var key = event.key;
		if (key == "Escape" && openId != null) {
			event.preventDefault();
			closeMenu();
			return;
		}
		var active = Platform.activeElement(root);
		if (active == null) return;
		var triggers = triggerButtons();
		var index = triggers.indexOf(active);
		if (index < 0) return;
		if (key == "ArrowLeft" || key == "ArrowRight") {
			event.preventDefault();
			var next = (index + (key == "ArrowLeft" ? -1 : 1) + triggers.length) % triggers.length;
			Platform.focus(triggers[next]);
			if (openId != null) {
				for (menu in menus) {
					var el = Platform.byId(root, triggerId(menu));
					if (el == triggers[next]) {
						openId = menu.id;
						pendingFocus = true;
						break;
					}
				}
			}
		} else if (key == "ArrowDown" || key == "Enter" || key == " ") {
			event.preventDefault();
			for (menu in menus) {
				var el = Platform.byId(root, triggerId(menu));
				if (el == active) {
					openId = menu.id;
					pendingFocus = true;
					break;
				}
			}
		}
	}

	override function viewDidUpdate() {
		if (openId != null && pendingFocus) {
			var menu = menuFor(openId);
			if (menu != null) {
				var panel = Platform.byId(root, panelId(menu));
				if (panel != null) {
					var buttons = Platform.focusables(panel);
					if (buttons.length > 0) {
						Platform.focus(buttons[0]);
						if (Platform.activeElement(root) == buttons[0]) pendingFocus = false;
					}
				}
			}
		}
	}

	function render() {
		var open = openId;
		return <div id={id} ref={root} class={Classes.join(css.menubar, className)} role="menubar" aria-label={ariaLabel} data-open={open == null ? "" : open} onkeydown={keyDown}>
			<for {menu in menus}>
				<Popover panelId={panelId(menu)} open={open == menu.id} onClose={closeMenu}>
					<trigger>
						<button
							id={triggerId(menu)}
							type="button"
							role="menuitem"
							class={css.menubarItem}
							aria-haspopup="menu"
							aria-expanded={open == menu.id ? "true" : "false"}
							disabled={menu.disabled}
							onclick={triggerHandler(menu)}
						>
							{menu.label}
						</button>
					</trigger>
					<content>
						<Menu items={menu.items} onSelect={_ -> closeMenu()} />
					</content>
				</Popover>
			</for>
		</div>;
	}
}
