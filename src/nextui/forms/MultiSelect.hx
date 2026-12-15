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

/** Controlled multi-select listbox in a Popover. */
class MultiSelect extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:skipCheck @:attribute var values:Array<String> = [];
	@:attribute var onChange:Array<String>->Void = null;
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

	function isSelected(value:String):Bool
		return values.indexOf(value) >= 0;

	function summary():Array<String> {
		var labels:Array<String> = [];
		for (option in options) if (isSelected(option.value)) labels.push(option.label);
		return labels;
	}

	function optionId(option:SelectOption):Null<String>
		return id == null ? null : id + "-option-" + option.value;

	function triggerButton():Null<Element>
		return root == null || id == null ? null : Platform.byId(root, id);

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
		open = !open;
		pendingFocus = false;
	}

	function toggleOption(option:SelectOption) {
		if (option.disabled) return;
		var next = values.copy();
		var index = next.indexOf(option.value);
		if (index < 0) next.push(option.value) else next.splice(index, 1);
		if (onChange != null) onChange(next);
	}

	function optionHandler(option:SelectOption):Event->Void
		return _ -> toggleOption(option);

	function optionKeyHandler(option:SelectOption):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				toggleOption(option);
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
				for (option in options) {
					if (isSelected(option.value)) {
						var oid = optionId(option);
						var optionEl = oid == null ? null : Platform.byId(root, oid);
						if (optionEl != null) {
							target = optionEl;
							break;
						}
					}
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
		var selectedLabels = summary();
		return <div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.selectRoot, className)} data-open={isOpen ? "true" : "false"} onkeydown={keyDown}>
			<Popover panelId={panelIdentifier} open={isOpen} onClose={close} placement={placement} fullWidth={true} panelRole="listbox" panelAriaMultiselectable={true}>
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
						<span class={selectedLabels.length == 0 ? css.selectPlaceholder : css.selectValue}>{selectedLabels.length == 0 ? placeholder : selectedLabels.join(", ")}</span>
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
								aria-selected={isSelected(option.value) ? "true" : "false"}
								class={css.selectOption}
								disabled={option.disabled}
								onclick={optionHandler(option)}
								onkeydown={optionKeyHandler(option)}
							>
								<span class={css.selectCheck}>
									<if {isSelected(option.value)}><Icon name={Check} size={Sm} /></if>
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
