package nextui.forms;

import coconut.ui.Children;
import coconut.ui.RenderResult;
import coconut.ui.View;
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

/**
 Controlled text input with a popup panel. Without a `panel` slot it renders
 the built-in filtered listbox (the original options API); with a `panel`
 slot it hosts arbitrary collection content (VirtualList, VirtualGrid, ...)
 and relays navigation keys to the composer's callbacks. Focus stays in the
 input and the active item is exposed through `aria-activedescendant`.
**/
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
	/** Controlled open state. When null the combobox owns its open state. */
	@:attribute var open:Null<Bool> = null;
	@:attribute var onOpenChange:Null<Bool->Void> = null;
	/** Optional custom option renderer for the built-in option list. */
	@:attribute var renderOption:Null<SelectOption->RenderResult> = null;
	/** Optional content rendered beside the input inside the trigger (for example a clear button). */
	@:attribute var trailing:Children = null;
	/** Custom panel content; replaces the default option list. */
	@:attribute var panel:Children = null;
	/** Set false when an outer component presents the panel elsewhere (for example in a Sheet). */
	@:attribute var popover:Bool = true;
	/** ARIA role for the popup panel; defaults to listbox for the built-in list. */
	@:attribute var panelRole:String = null;
	/** aria-haspopup value; use "grid" when the panel hosts a VirtualGrid. */
	@:attribute var hasPopup:String = "listbox";
	/** Element id of the active item when a custom panel is used. */
	@:attribute var activeDescendantId:String = null;
	/** Keyboard relay for a custom panel (usually a CollectionHandle): item/page/edge movement and activation. */
	@:attribute var onPanelNavigate:Null<Int->Bool> = null;
	@:attribute var onPanelNavigatePage:Null<Int->Bool> = null;
	@:attribute var onPanelNavigateEdge:Null<Bool->Bool> = null;
	@:attribute var onPanelActivate:Null<Void->Bool> = null;

	@:state var localOpen:Bool = false;
	@:state var activeValue:String = null;
	@:ref var root:Element;
	var wasOpen = false;

	function resolvedPanelId():Null<String>
		return panelId ?? (id == null ? null : id + "-panel");

	function hasCustomPanel():Bool
		return panel != null && panel.length > 0;

	function isOpen():Bool
		return open != null ? open : localOpen;

	function setOpen(next:Bool) {
		var current = isOpen();
		if (current == next) return;
		if (open == null) localOpen = next;
		if (onOpenChange != null) onOpenChange(next);
		if (!next) activeValue = null;
	}

	function close() {
		if (isOpen()) setOpen(false);
	}

	function show() {
		if (!disabled && !isOpen()) setOpen(true);
	}

	function optionId(option:SelectOption):Null<String>
		return id == null ? null : id + "-option-" + option.value;

	function inputElement():Null<Element>
		return root == null || id == null ? null : Platform.byId(root, id);

	function filtered():Array<SelectOption> {
		var query = StringTools.trim(value ?? "").toLowerCase();
		if (query.length == 0) return options;
		return [for (option in options) if (option.label.toLowerCase().indexOf(query) >= 0 || option.value.toLowerCase().indexOf(query) >= 0) option];
	}

	function activeOptionIndex(list:Array<SelectOption>):Int {
		if (activeValue == null) return -1;
		for (i in 0...list.length) if (list[i].value == activeValue) return i;
		return -1;
	}

	function activeOptionId():Null<String> {
		if (hasCustomPanel()) return activeDescendantId;
		var list = filtered();
		var index = activeOptionIndex(list);
		return index >= 0 ? optionId(list[index]) : null;
	}

	function effectivePanelRole():Null<String> {
		if (panelRole != null) return panelRole;
		if (hasCustomPanel()) return null;
		return "listbox";
	}

	function inputChanged(event:Event) {
		var field:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(field.value);
		activeValue = null;
		if (!disabled) setOpen(true);
	}

	function choose(option:SelectOption) {
		if (option.disabled) return;
		activeValue = null;
		setOpen(false);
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

	function moveDefaultActive(list:Array<SelectOption>, delta:Int, edge:Bool) {
		if (list.length == 0) {
			activeValue = null;
			return;
		}
		var index = activeOptionIndex(list);
		if (edge) index = delta >= 0 ? 0 : list.length - 1;
		else if (index < 0) index = delta >= 0 ? 0 : list.length - 1;
		else index = (index + delta + list.length) % list.length;
		activeValue = list[index].value;
	}

	function keyDown(event:KeyboardEvent) {
		if (disabled) return;
		var key = event.key;
		var openNow = isOpen();
		if (key == "Escape") {
			if (openNow) {
				event.preventDefault();
				event.stopPropagation();
				close();
				return;
			}
			return;
		}
		if (key == "Tab") {
			if (openNow) close();
			return;
		}
		var list = hasCustomPanel() ? [] : filtered();
		if (!openNow) {
			if (key == "ArrowDown" || key == "ArrowUp") {
				event.preventDefault();
				setOpen(true);
				if (hasCustomPanel()) {
					if (key == "ArrowDown" && onPanelNavigate != null) onPanelNavigate(1)
					else if (key == "ArrowUp" && onPanelNavigate != null) onPanelNavigate(-1);
				} else moveDefaultActive(list, key == "ArrowDown" ? 1 : -1, false);
			}
			return;
		}
		if (key == "ArrowDown" || key == "ArrowUp") {
			event.preventDefault();
			if (hasCustomPanel()) {
				if (onPanelNavigate != null) onPanelNavigate(key == "ArrowDown" ? 1 : -1);
			} else moveDefaultActive(list, key == "ArrowDown" ? 1 : -1, false);
			return;
		}
		if (key == "Home" || key == "End") {
			event.preventDefault();
			if (hasCustomPanel()) {
				if (onPanelNavigateEdge != null) onPanelNavigateEdge(key == "Home");
			} else moveDefaultActive(list, key == "Home" ? -1 : 1, true);
			return;
		}
		if (key == "PageDown" || key == "PageUp") {
			event.preventDefault();
			if (hasCustomPanel()) {
				if (onPanelNavigatePage != null) onPanelNavigatePage(key == "PageDown" ? 1 : -1);
			} else moveDefaultActive(list, key == "PageDown" ? 5 : -5, false);
			return;
		}
		if (key == "Enter") {
			if (hasCustomPanel()) {
				if (onPanelActivate != null) {
					event.preventDefault();
					event.stopPropagation();
					onPanelActivate();
				}
			} else {
				var index = activeOptionIndex(list);
				if (index >= 0) {
					event.preventDefault();
					event.stopPropagation();
					choose(list[index]);
				}
			}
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
		wasOpen = isOpen();
	}

	override function viewDidUpdate() {
		var openNow = isOpen();
		if (!openNow && wasOpen && !focusIsElsewhere()) {
			var field = inputElement();
			if (field != null) Platform.focus(field);
		}
		wasOpen = openNow;
	}

	function render() {
		var openNow = isOpen();
		var panelIdentifier = resolvedPanelId();
		var visible = filtered();
		var custom = hasCustomPanel();
		var activeId = activeOptionId();
		return <div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.comboRoot, className)} data-open={openNow ? "true" : "false"} onkeydown={keyDown}>
			<Popover panelId={panelIdentifier} open={openNow && popover} onClose={close} placement={placement} fullWidth={true} panelRole={effectivePanelRole()}>
				<trigger>
					<div class={css.comboTrigger}>
						<input
							id={id}
							name={name}
							type="text"
							role="combobox"
							aria-autocomplete="list"
							aria-expanded={openNow ? "true" : "false"}
							aria-controls={panelIdentifier}
							aria-haspopup={hasPopup}
							aria-activedescendant={activeId}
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
						<if {trailing != null && trailing.length > 0}>
							<div class={css.comboTrailing}>{...trailing}</div>
						</if>
					</div>
				</trigger>
				<content>
					<if {custom}>
						<div class={css.comboPanelCustom}>{...panel}</div>
					<else>
						<div class={css.comboPanel}>
							<for {option in visible}>
								<button
									id={optionId(option)}
									type="button"
									role="option"
									aria-selected={option.value == value ? "true" : "false"}
									data-active={option.value == activeValue ? "true" : "false"}
									class={css.selectOption}
									disabled={option.disabled}
									onclick={optionHandler(option)}
									onkeydown={optionKeyHandler(option)}
								>
									<if {renderOption != null}>
										{renderOption(option)}
									<else>
										<span>{option.label}</span>
									</if>
								</button>
							</for>
							<if {visible.length == 0}>
								<div class={css.hint}>No matches</div>
							</if>
						</div>
					</if>
				</content>
			</Popover>
		</div>;
	}
}
