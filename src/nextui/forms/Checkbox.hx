package nextui.forms;
import portable.Dom.Event;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Controlled checkbox with an optional label as children. */
class Checkbox extends View {
	static final css = UiCss.load("nextui/css/components/checkbox.module.css");

	@:attribute var id:String = null;
	@:attribute var checked:Bool = false;
	@:attribute var onChange:Bool->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var name:String = null;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children = null;

	function toggled(event:Event) {
		if (disabled) return;
		if (onChange != null) onChange(!checked);
	}

	function render()
		<label
			class={Classes.join(css.root, className)}
			data-disabled={disabled ? "true" : "false"}
		>
			<input
				id={id}
				name={name}
				type="checkbox"
				class={css.input}
				checked={checked}
				disabled={disabled}
				required={required}
				aria-label={ariaLabel}
				aria-describedby={ariaDescribedBy}
				onclick={toggled}
			/>
			<if {children.length > 0}>
				<span class={css.label}>{...children}</span>
			</if>
		</label>;
}
