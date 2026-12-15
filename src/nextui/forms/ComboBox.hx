package nextui.forms;

import nextui.Size;
import nextui.css.UiCss;
import nextui.overlays.Popover;
import nextui.overlays.PopoverPlacement;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Controlled text input with a filtered suggestion listbox. */
class ComboBox extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");
	static final inputCss = UiCss.load("nextui/css/components/input.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var onSelect:String->Void = null;
	@:skipCheck @:attribute var options:Array<SelectOption> = [];
	@:attribute var placeholder:String = null;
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

	function optionId(option:SelectOption):Null<String>
		return id == null ? null : id + "-option-" + option.value;

	function inputElement():Null<Element>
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

	function filtered():Array<SelectOption> {
		var query = StringTools.trim(value ?? "").toLowerCase();
		if (query.length == 0) return options;
		return [for (option in options) if (option.label.toLowerCase().indexOf(query) >= 0 || option.value.toLowerCase().indexOf(query) >= 0) option];
	}

	function close() {
		if (open) open = false;
	}

	function show() {
		if (!disabled) open = true;
	}

	function inputChanged(event:Event) {
		var field:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(field.value);
		if (!disabled) open = true;
	}

	function choose(option:SelectOption) {
		if (option.disabled) return;
		open = false;
		if (onChange != null) onChange(option.value);
		if (onSelect != null) onSelect(option.value);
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
			if (key == "ArrowDown" || key == "ArrowUp") {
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
				Platform.focus(target);
				if (Platform.activeElement(root) == target) pendingFocus = false;
			}
		}
		if (!open && wasOpen && !focusIsElsewhere()) {
			var field = inputElement();
			if (field != null) Platform.focus(field);
		}
		wasOpen = open;
	}

	function render() {
		var isOpen = open;
		var panelIdentifier = resolvedPanelId();
		var visible = filtered();
		return <div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.comboRoot, className)} data-open={isOpen ? "true" : "false"} onkeydown={keyDown}>
			<Popover panelId={panelIdentifier} open={isOpen} onClose={close} placement={placement} fullWidth={true} panelRole="listbox">
				<trigger>
					<input
						id={id}
						name={name}
						type="text"
						role="combobox"
						aria-autocomplete="list"
						aria-expanded={isOpen ? "true" : "false"}
						aria-controls={panelIdentifier}
						aria-haspopup="listbox"
						aria-label={ariaLabel}
						aria-describedby={ariaDescribedBy}
						aria-invalid={invalid ? "true" : "false"}
						aria-required={required ? "true" : "false"}
						value={value}
						placeholder={placeholder}
						disabled={disabled}
						required={required}
						class={Classes.join(inputCss.root, className)}
						data-size={Std.string(size)}
						data-invalid={invalid ? "true" : "false"}
						oninput={inputChanged}
						onclick={_ -> show()}
					/>
				</trigger>
				<content>
					<div class={css.comboPanel}>
						<for {option in visible}>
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
								<span>{option.label}</span>
							</button>
						</for>
						<if {visible.length == 0}>
							<div class={css.hint}>No matches</div>
						</if>
					</div>
				</content>
			</Popover>
		</div>;
	}
}
