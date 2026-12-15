package nextui.forms;

import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.overlays.Popover;
import nextui.overlays.PopoverPlacement;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Controlled single-select combobox built on Popover. */
class Select extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:skipCheck @:attribute var options:Array<SelectOption> = [];
	@:attribute var placeholder:String = "Select…";
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var name:String = null;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Bottom;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	@:state var open:Bool = false;
	@:ref var root:Element;
	var wasOpen = false;
	var pendingFocus = false;

	function resolvedPanelId():Null<String>
		return panelId ?? (id == null ? null : id + "-panel");

	function selectedOption():Null<SelectOption> {
		for (option in options) if (option.value == value) return option;
		return null;
	}

	function optionId(option:SelectOption):Null<String>
		return id == null ? null : id + "-option-" + option.value;

	function triggerButton():Null<Element> {
		if (root == null || id == null) return null;
		return Platform.byId(root, id);
	}

	function popupPanel():Null<Element> {
		if (root == null) return null;
		var pid = resolvedPanelId();
		return pid == null ? null : Platform.byId(root, pid);
	}

	function optionButtons():Array<Element> {
		var p = popupPanel();
		return p == null ? [] : Platform.focusables(p);
	}

	function close() {
		if (open) open = false;
	}

	function toggle() {
		if (disabled) return;
		if (open) open = false;
		else {
			open = true;
			pendingFocus = false;
		}
	}

	function choose(option:SelectOption) {
		if (option.disabled) return;
		open = false;
		if (onChange != null) onChange(option.value);
	}

	function optionHandler(option:SelectOption):Event->Void
		return _ -> choose(option);

	function optionKeyHandler(option:SelectOption):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				choose(option);
			}
		};
	}

	function keyDown(event:KeyboardEvent) {
		if (disabled) return;
		var key = event.key;
		if (key == "Escape" && open) {
			event.preventDefault();
			event.stopPropagation();
			open = false;
			return;
		}
		if (!open) {
			if (key == "ArrowDown" || key == "ArrowUp" || key == "Enter" || key == " ") {
				event.preventDefault();
				open = true;
				pendingFocus = true;
			}
			return;
		}
		if (key == "ArrowDown" || key == "ArrowUp" || key == "Home" || key == "End") {
			event.preventDefault();
			var buttons = optionButtons();
			if (buttons.length == 0) return;
			var active = Platform.activeElement(root);
			var index = active == null ? -1 : buttons.indexOf(active);
			var next = switch key {
				case "Home": 0;
				case "End": buttons.length - 1;
				case "ArrowDown": index < 0 ? 0 : (index + 1) % buttons.length;
				default: index < 0 ? buttons.length - 1 : (index - 1 + buttons.length) % buttons.length;
			};
			Platform.focus(buttons[next]);
		}
	}

	function focusIsElsewhere():Bool {
		if (root == null) return false;
		var active = Platform.activeElement(root);
		if (active == null) return false;
		if (active == root || root.contains(cast active)) return false;
		var doc = root.ownerDocument;
		if (doc != null && (active == doc.body || active == doc.documentElement)) return false;
		return true;
	}

	override function viewDidMount() {
		wasOpen = open;
	}

	override function viewDidUpdate() {
		if (open && pendingFocus) {
			var buttons = optionButtons();
			if (buttons.length > 0) {
				var target = buttons[0];
				var current = selectedOption();
				if (current != null) {
					var oid = optionId(current);
					var optionEl = oid == null ? null : Platform.byId(root, oid);
					if (optionEl != null) target = optionEl;
				}
				Platform.focus(target);
				if (Platform.activeElement(root) == target) pendingFocus = false;
			}
		}
		if (!open && wasOpen && !focusIsElsewhere()) {
			var t = triggerButton();
			if (t != null) Platform.focus(t);
		}
		wasOpen = open;
	}

	function render() {
		var isOpen = open;
		var panelIdentifier = resolvedPanelId();
		var current = selectedOption();
		var display = current == null ? placeholder : current.label;
		return <div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.selectRoot, className)} data-open={isOpen ? "true" : "false"} onkeydown={keyDown}>
			<Popover panelId={panelIdentifier} open={isOpen} onClose={close} placement={placement} fullWidth={true} panelRole="listbox">
				<trigger>
					<button
						id={id}
						type="button"
						role="combobox"
						aria-haspopup="listbox"
						aria-expanded={isOpen ? "true" : "false"}
						aria-controls={panelIdentifier}
						aria-disabled={disabled ? "true" : "false"}
						aria-required={required ? "true" : "false"}
						aria-label={ariaLabel}
						aria-describedby={ariaDescribedBy}
						aria-invalid={invalid ? "true" : "false"}
						class={css.selectTrigger}
						data-invalid={invalid ? "true" : "false"}
						data-size={Std.string(size)}
						disabled={disabled}
						onclick={toggle}
					>
						<span class={current == null ? css.selectPlaceholder : css.selectValue}>{display}</span>
						<span class={css.selectChevron}><Icon name={ChevronDown} size={Sm} /></span>
					</button>
				</trigger>
				<content>
					<div class={css.selectList}>
						<for {option in options}>
							<button
								id={optionId(option)}
								type="button"
								role="option"
								aria-selected={option.value == value ? "true" : "false"}
								class={css.selectOption}
								disabled={option.disabled}
								onclick={optionHandler(option)}
								onkeydown={optionKeyHandler(option)}
							>
								<span class={css.selectCheck}>
									<if {option.value == value}><Icon name={Check} size={Sm} /></if>
								</span>
								<span>{option.label}</span>
							</button>
						</for>
					</div>
				</content>
			</Popover>
		</div>;
	}
}
