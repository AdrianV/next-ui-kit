package nextui.overlays;

import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/**
 Mobile action sheet built on Sheet: optional title/message, action buttons
 (icon, destructive, disabled) with arrow/Home/End navigation, and a cancel
 button in the footer. Selecting an item calls onSelect and closes.
**/
class ActionSheet extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var open:Bool = false;
	@:attribute var onClose:Void->Void = null;
	@:attribute var title:String = null;
	@:attribute var message:String = null;
	@:skipCheck @:attribute var items:Array<ActionSheetItem> = [];
	@:attribute var cancelLabel:String = "Cancel";
	@:attribute var showCancel:Bool = true;
	@:attribute var dismissOnBackdrop:Bool = true;
	@:attribute var dismissOnEscape:Bool = true;
	@:attribute var onSelect:String->Void = null;
	@:attribute var ariaLabel:String = "Actions";
	@:attribute var className:String = "";

	@:ref var menuEl:Element;

	function baseId():String
		return id == null ? "action-sheet" : id;

	function close() {
		if (onClose != null) onClose();
	}

	function choose(item:ActionSheetItem) {
		if (item.disabled) return;
		if (onSelect != null) onSelect(item.id);
		close();
	}

	function itemHandler(item:ActionSheetItem):Event->Void
		return _ -> choose(item);

	function itemKeyHandler(item:ActionSheetItem):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				choose(item);
			}
		};
	}

	function menuKeyDown(event:KeyboardEvent) {
		var key = event.key;
		if (key != "ArrowDown" && key != "ArrowUp" && key != "Home" && key != "End") return;
		if (menuEl == null) return;
		var buttons = [for (el in Platform.focusables(menuEl)) if (el.getAttribute("role") == "menuitem") el];
		if (buttons.length == 0) return;
		var active = Platform.activeElement(menuEl);
		var index = active == null ? -1 : buttons.indexOf(active);
		var next = switch key {
			case "Home": 0;
			case "End": buttons.length - 1;
			case "ArrowUp": index < 0 ? buttons.length - 1 : (index - 1 + buttons.length) % buttons.length;
			default: index < 0 ? 0 : (index + 1) % buttons.length;
		};
		event.preventDefault();
		event.stopPropagation();
		Platform.focus(buttons[next]);
	}

	function render()
		<Sheet id={baseId()} open={open} onClose={close} title={title} ariaLabel={ariaLabel} autoHeight={true} showHandle={true} dismissOnBackdrop={dismissOnBackdrop} dismissOnEscape={dismissOnEscape} className={className}>
			<body>
				<if {message != null}>
					<div id={baseId() + "-message"} class={css.actionSheetMessage}>{message}</div>
				</if>
				<div id={baseId() + "-menu"} ref={menuEl} class={css.actionSheetMenu} role="menu" aria-label={ariaLabel} onkeydown={menuKeyDown}>
					<for {item in items}>
						<button
							id={baseId() + "-item-" + item.id}
							type="button"
							role="menuitem"
							class={Classes.join(css.actionSheetItem, item.destructive ? css.actionSheetDanger : "")}
							disabled={item.disabled}
							onclick={itemHandler(item)}
							onkeydown={itemKeyHandler(item)}
						>
							<if {item.icon != null}><Icon name={item.icon} size={Size.Sm} /></if>
							<span>{item.label}</span>
						</button>
					</for>
				</div>
			</body>
			<footer>
				<if {showCancel && onClose != null}>
					<button id={baseId() + "-cancel"} type="button" class={css.actionSheetCancel} onclick={close}>{cancelLabel}</button>
				</if>
			</footer>
		</Sheet>;
}
