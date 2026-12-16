package nextui.forms;

import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Controlled search input with an icon, clear button, Enter submit and Escape clear. */
class SearchBar extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var onSubmit:String->Void = null;
	@:attribute var placeholder:String = "Search…";
	@:attribute var disabled:Bool = false;
	@:attribute var clearable:Bool = true;
	@:attribute var ariaLabel:String = "Search";
	@:attribute var ariaControls:String = null;
	@:attribute var ariaActivedescendant:String = null;
	@:attribute var className:String = "";

	@:ref var inputEl:Element;

	function inputChanged(event:Event) {
		var field:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(field.value);
	}

	function clear(event:Event) {
		event.stopPropagation();
		if (onChange != null) onChange("");
		if (inputEl != null) Platform.focus(inputEl);
	}

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Enter") {
			if (onSubmit != null) {
				event.preventDefault();
				event.stopPropagation();
				onSubmit(value == null ? "" : value);
			}
		} else if (event.key == "Escape" && clearable && value != null && value != "") {
			event.preventDefault();
			event.stopPropagation();
			if (onChange != null) onChange("");
		}
	}

	function render()
		<div class={Classes.join(css.searchBar, className)} data-disabled={disabled ? "true" : "false"}>
			<span class={css.searchIcon} aria-hidden="true"><Icon name={Search} size={Size.Sm} /></span>
			<input
				id={id}
				ref={inputEl}
				type="search"
				role="searchbox"
				class={css.searchInput}
				value={value}
				placeholder={placeholder}
				disabled={disabled}
				aria-label={ariaLabel}
				aria-controls={ariaControls}
				aria-activedescendant={ariaActivedescendant}
				oninput={inputChanged}
				onkeydown={keyDown}
			/>
			<if {clearable && value != null && value != "" && !disabled}>
				<button id={id == null ? null : id + "-clear"} type="button" class={css.searchClear} aria-label="Clear search" onclick={clear}>
					<Icon name={Close} size={Size.Sm} />
				</button>
			</if>
		</div>;
}
