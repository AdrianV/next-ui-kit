package nextui.forms;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.collections.ItemState;
import nextui.collections.ListSection;
import nextui.css.UiCss;
import nextui.data.SelectionMode;
import nextui.nav.List;
import nextui.overlays.Popover;
import nextui.overlays.PopoverPlacement;
import nextui.overlays.Sheet;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/**
 Mobile-friendly select built on List: single or multiple selection, optional
 search, grouped sections, disabled options, a desktop Popover panel and a
 narrow-viewport Sheet (Presentation.Auto picks by viewport width). Selection
 is controlled through value/onChange (single) or values/onValuesChange
 (multiple).
**/
class SmartSelect extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var multiple:Bool = false;
	@:skipCheck @:attribute var values:Array<String> = [];
	@:attribute var onValuesChange:Array<String>->Void = null;
	@:skipCheck @:attribute var options:Array<SelectOption> = [];
	@:skipCheck @:attribute var sections:Null<Array<ListSection<SelectOption>>> = null;
	@:attribute var placeholder:String = "Select…";
	@:attribute var searchable:Bool = false;
	@:attribute var searchPlaceholder:String = "Search…";
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var name:String = null;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Bottom;
	@:attribute var presentation:Presentation = Presentation.Auto;
	@:attribute var sheetBelow:Float = 720.0;
	@:attribute var sheetTitle:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	@:state var open:Bool = false;
	@:state var query:String = "";
	@:state var narrow:Bool = false;
	@:ref var root:Element;
	var wasOpen = false;
	var pendingFocus = false;
	var sizeUnsub:Null<Void->Void> = null;

	function baseId():String
		return id == null ? "smart-select" : id;

	function resolvedPanelId():String
		return panelId ?? (baseId() + "-panel");

	function sheetId():String
		return baseId() + "-sheet";

	function baseOptionId(option:SelectOption):String
		return baseId() + "-option-" + option.value;

	function allOptions():Array<SelectOption> {
		var out:Array<SelectOption> = [];
		if (sections != null && sections.length > 0) {
			for (section in sections) for (option in section.items) out.push(option);
		} else {
			for (option in options) out.push(option);
		}
		return out;
	}

	function matches(option:SelectOption, needle:String):Bool {
		if (needle == "") return true;
		return option.label.toLowerCase().indexOf(needle) >= 0 || option.value.toLowerCase().indexOf(needle) >= 0;
	}

	function filteredFlat():Array<SelectOption> {
		if (sections != null && sections.length > 0) return [];
		var needle = StringTools.trim(query == null ? "" : query).toLowerCase();
		return [for (option in options) if (matches(option, needle)) option];
	}

	function filteredSections():Array<ListSection<SelectOption>> {
		if (sections == null || sections.length == 0) return [];
		var needle = StringTools.trim(query == null ? "" : query).toLowerCase();
		var out:Array<ListSection<SelectOption>> = [];
		for (section in sections) {
			var items = [for (option in section.items) if (matches(option, needle)) option];
			if (items.length > 0) out.push(new ListSection(section.id, section.label, items));
		}
		return out;
	}

	function firstVisibleOption():Null<SelectOption> {
		var grouped = filteredSections();
		if (grouped.length > 0) return grouped[0].items.length > 0 ? grouped[0].items[0] : null;
		var flat = filteredFlat();
		return flat.length > 0 ? flat[0] : null;
	}

	function effectiveValues():Array<String> {
		if (multiple) return values == null ? [] : values;
		return value == null || value == "" ? [] : [value];
	}

	function selectedKeys():Array<String>
		return [for (v in effectiveValues()) baseId() + "-option-" + v];

	function valueForOptionId(optionId:String):Null<String> {
		for (option in allOptions()) if (baseOptionId(option) == optionId) return option.value;
		return null;
	}

	function displayText():String {
		if (multiple) {
			var labels:Array<String> = [];
			for (option in allOptions()) if (effectiveValues().indexOf(option.value) >= 0) labels.push(option.label);
			return labels.length == 0 ? placeholder : labels.join(", ");
		}
		for (option in allOptions()) if (option.value == value) return option.label;
		return placeholder;
	}

	function hasSelection():Bool
		return effectiveValues().length > 0;

	function narrowMode():Bool {
		if (presentation == Presentation.Sheet) return true;
		if (presentation == Presentation.Popover) return false;
		if (root != null) return Platform.viewport(root).width < sheetBelow;
		return narrow;
	}

	function close() {
		if (open) {
			open = false;
			query = "";
		}
	}

	function toggle() {
		if (disabled) return;
		if (open) {
			close();
		} else {
			open = true;
			query = "";
			pendingFocus = true;
		}
	}

	function handleSelectedChange(ids:Array<String>) {
		var vals:Array<String> = [];
		for (id in ids) {
			var v = valueForOptionId(id);
			if (v != null) vals.push(v);
		}
		if (multiple) {
			if (onValuesChange != null) onValuesChange(vals);
		} else {
			var next = vals.length == 0 ? "" : vals[vals.length - 1];
			if (onChange != null) onChange(next);
			close();
		}
	}

	function triggerKeyDown(event:KeyboardEvent) {
		if (disabled) return;
		var key = event.key;
		if (open) {
			if (key == "Escape") {
				event.preventDefault();
				event.stopPropagation();
				close();
			}
			return;
		}
		if (key == "ArrowDown" || key == "ArrowUp" || key == "Enter" || key == " ") {
			event.preventDefault();
			event.stopPropagation();
			toggle();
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

	function triggerElement():Null<Element>
		return root == null ? null : Platform.byId(root, baseId());

	function smartOptionRow(option:SelectOption, state:ItemState):RenderResult
		return <span class={css.smartOption}>
			<span id={baseOptionId(option) + "-label"} class={css.smartOptionLabel}>{option.label}</span>
			<if {multiple}>
				<span class={css.smartCheck} aria-hidden="true">{state.selected ? "✓" : ""}</span>
			</if>
		</span>;

	function renderDone():RenderResult
		return <button id={baseId() + "-done"} type="button" class={css.smartDone} onclick={_ -> close()}>Done</button>;

	function renderPanel(inSheet:Bool):RenderResult {
		return <div class={css.smartPanel}>
			<if {searchable}>
				<SearchBar
					id={baseId() + "-search"}
					value={query}
					onChange={q -> query = q}
					placeholder={searchPlaceholder}
					ariaLabel={searchPlaceholder}
					ariaControls={baseId() + "-list"}
				/>
			</if>
			<List
				id={baseId() + "-list"}
				items={filteredFlat()}
				sections={filteredSections()}
				itemKey={option -> baseOptionId(option)}
				renderItem={smartOptionRow}
				isItemDisabled={option -> option.disabled}
				selectionMode={multiple ? SelectionMode.Multiple : SelectionMode.Single}
				selectedKeys={selectedKeys()}
				onSelectedChange={handleSelectedChange}
				emptyText="No matches"
				ariaLabel={ariaLabel == null ? placeholder : ariaLabel}
			/>
			<if {multiple}>
				<div class={css.smartPanelFooter}>{renderDone()}</div>
			</if>
		</div>;
	}

	function updateNarrow() {
		if (root == null) return;
		var vp = Platform.viewport(root);
		var nextNarrow = presentation == Presentation.Sheet || (presentation == Presentation.Auto && vp.width < sheetBelow);
		if (nextNarrow != narrow) {
			tink.state.Scheduler.atomically(() -> { narrow = nextNarrow; });
		}
	}

	override function viewDidMount() {
		wasOpen = open;
		updateNarrow();
		if (root != null && sizeUnsub == null) sizeUnsub = Platform.onResize(root, () -> updateNarrow());
	}

	override function viewWillUnmount() {
		if (sizeUnsub != null) {
			sizeUnsub();
			sizeUnsub = null;
		}
	}

	override function viewDidUpdate() {
		updateNarrow();
		var isSheet = narrowMode();
		if (open && !wasOpen) {
			if (!isSheet && pendingFocus) {
				pendingFocus = false;
				var target = searchable ? Platform.byId(root, baseId() + "-search") : null;
				if (target == null) {
					var first = firstVisibleOption();
					if (first != null) target = Platform.byId(root, baseOptionId(first));
				}
				if (target != null) Platform.focus(target);
			}
		} else if (!open && wasOpen) {
			if (!focusIsElsewhere()) {
				var trigger = triggerElement();
				if (trigger != null) Platform.focus(trigger);
			}
		}
		wasOpen = open;
	}

	function render() {
		var isSheet = narrowMode();
		var isOpen = open;
		var activePanelId = isSheet ? sheetId() : resolvedPanelId();
		var selected = hasSelection();
		return <div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.selectRoot, className)} data-open={isOpen ? "true" : "false"} data-presentation={isSheet ? "sheet" : "popover"}>
			<if {name != null}>
				<input type="hidden" name={name} value={multiple ? effectiveValues().join(",") : value} />
			</if>
			<Popover panelId={resolvedPanelId()} open={isOpen && !isSheet} onClose={close} placement={placement} fullWidth={true}>
				<trigger>
					<button
						id={baseId()}
						type="button"
						role="combobox"
						aria-haspopup={isSheet ? "dialog" : "listbox"}
						aria-expanded={isOpen ? "true" : "false"}
						aria-controls={activePanelId}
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
						onkeydown={triggerKeyDown}
					>
						<span class={selected ? css.selectValue : css.selectPlaceholder}>{displayText()}</span>
						<span class={css.selectChevron}><Icon name={ChevronDown} size={Size.Sm} /></span>
					</button>
				</trigger>
				<content>
					{renderPanel(false)}
				</content>
			</Popover>
			<if {isOpen && isSheet}>
				<Sheet
					id={sheetId()}
					open={true}
					onClose={close}
					title={sheetTitle != null ? sheetTitle : (ariaLabel != null ? ariaLabel : placeholder)}
					ariaLabel={ariaLabel}
					detents={[0.6, 0.92]}
					showHandle={true}
				>
					<body>{renderPanel(true)}</body>
				</Sheet>
			</if>
		</div>;
	}
}
