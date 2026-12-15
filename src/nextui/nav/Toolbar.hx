package nextui.nav;

import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.overlays.Menu;
import nextui.overlays.MenuItem;
import nextui.overlays.Popover;
import nextui.overlays.PopoverPlacement;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Action toolbar with toggles, menus, separators, spacers and responsive overflow. */
class Toolbar extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<ToolbarItem> = [];
	@:attribute var onAction:ToolbarItem->Void = null;
	@:attribute var overflow:Bool = true;
	@:attribute var overflowBelow:Float = 480.0;
	@:attribute var ariaLabel:String = "Toolbar";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:state var narrow:Bool = false;
	@:state var overflowOpen:Bool = false;
	@:state var openMenuId:Null<String> = null;
	var resizeUnsub:Null<Void->Void> = null;

	function baseId():String
		return id ?? "toolbar";

	function measure() {
		if (root == null || !overflow) return;
		var rect = Platform.rect(root);
		var isNarrow = rect != null && rect.width > 0 && rect.width < overflowBelow;
		if (isNarrow != narrow) {
			tink.state.Scheduler.atomically(() -> {
				narrow = isNarrow;
				overflowOpen = false;
				openMenuId = null;
			});
		}
	}

	override function viewDidMount() {
		measure();
		if (root != null) resizeUnsub = Platform.onResize(root, measure);
	}

	override function viewDidUpdate() {
		measure();
	}

	override function viewWillUnmount() {
		if (resizeUnsub != null) {
			resizeUnsub();
			resizeUnsub = null;
		}
	}

	function activate(item:ToolbarItem) {
		if (item == null || item.disabled) return;
		if (onAction != null) onAction(item);
	}

	function itemHandler(item:ToolbarItem):Event->Void
		return _ -> activate(item);

	function toggleMenu(item:ToolbarItem) {
		if (item.disabled) return;
		openMenuId = openMenuId == item.id ? null : item.id;
	}

	function menuToggleHandler(item:ToolbarItem):Event->Void
		return _ -> toggleMenu(item);

	function closeMenu() {
		openMenuId = null;
	}

	function toggleOverflow() {
		overflowOpen = !overflowOpen;
	}

	function closeOverflow() {
		overflowOpen = false;
	}

	function overflowEntries():Array<MenuItem> {
		var out:Array<MenuItem> = [];
		for (item in items) {
			switch item.kind {
				case Separator | Spacer:
				case Menu:
					if (item.items != null) for (entry in item.items) out.push(entry);
				default:
					if (item.disabled) continue;
					out.push(new MenuItem(item.label, () -> activate(item), item.id, item.icon));
			}
		}
		return out;
	}

	function keyDown(event:KeyboardEvent) {
		if (openMenuId != null || overflowOpen) return;
		var key = event.key;
		if (key != "ArrowLeft" && key != "ArrowRight" && key != "Home" && key != "End") return;
		var buttons = [for (el in Platform.focusables(root)) if (el.getAttribute("role") != "option" && el.getAttribute("role") != "menuitem") el];
		if (buttons.length == 0) return;
		var active = Platform.activeElement(root);
		var index = active == null ? -1 : buttons.indexOf(active);
		var next = switch key {
			case "Home": 0;
			case "End": buttons.length - 1;
			case "ArrowLeft": index < 0 ? 0 : (index - 1 + buttons.length) % buttons.length;
			default: index < 0 ? 0 : (index + 1) % buttons.length;
		};
		event.preventDefault();
		Platform.focus(buttons[next]);
	}

	function renderButton(item:ToolbarItem, inMenu:Bool = false) {
		return <button
			id={inMenu ? id + "-overflow-" + item.id : item.id}
			type="button"
			class={css.toolbarButton}
			data-active={item.active ? "true" : "false"}
			aria-pressed={item.kind == Toggle ? (item.active ? "true" : "false") : null}
			disabled={item.disabled}
			onclick={itemHandler(item)}
		>
			<if {item.icon != null}><Icon name={item.icon} size={Size.Sm} /></if>
			<if {item.label != null}><span>{item.label}</span></if>
		</button>;
	}

	function render() {
		var base = baseId();
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.toolbar, className)}
			role="toolbar"
			aria-label={ariaLabel}
			data-narrow={narrow ? "true" : "false"}
			onkeydown={keyDown}
		>
			<if {narrow}>
				<Popover panelId={base + "-overflow-panel"} open={overflowOpen} onClose={closeOverflow}>
					<trigger>
						<button
							id={base + "-overflow"}
							type="button"
							class={css.toolbarButton}
							aria-haspopup="menu"
							aria-expanded={overflowOpen ? "true" : "false"}
							onclick={toggleOverflow}
						>
							<Icon name={More} size={Size.Sm} />
							<span>More</span>
						</button>
					</trigger>
					<content>
						<Menu items={overflowEntries()} onSelect={_ -> closeOverflow()} />
					</content>
				</Popover>
			<else>
				<for {item in items}>
					<if {item.kind == Separator}>
						<div class={css.toolbarSeparator} role="separator"></div>
					<else>
						<if {item.kind == Spacer}>
							<div class={css.toolbarSpacer}></div>
						<else>
							<if {item.kind == Menu && item.items != null}>
								<Popover
									panelId={base + "-" + item.id + "-panel"}
									open={openMenuId == item.id}
									onClose={closeMenu}
									placement={PopoverPlacement.Bottom}
								>
									<trigger>
										<button
											id={item.id}
											type="button"
											class={css.toolbarButton}
											aria-haspopup="menu"
											aria-expanded={openMenuId == item.id ? "true" : "false"}
											disabled={item.disabled}
											onclick={menuToggleHandler(item)}
										>
											<if {item.icon != null}><Icon name={item.icon} size={Size.Sm} /></if>
											<if {item.label != null}><span>{item.label}</span></if>
										</button>
									</trigger>
									<content>
										<Menu items={item.items} onSelect={_ -> closeMenu()} />
									</content>
								</Popover>
							<else>
								{renderButton(item)}
							</if>
						</if>
					</if>
				</for>
			</if>
		</div>;
	}
}
