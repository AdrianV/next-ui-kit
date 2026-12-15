package nextui.forms;
import portable.Dom.Event;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Controlled switch rendered as an accessible button with role="switch". */
class Toggle extends View {
	static final css = UiCss.load("nextui/css/components/toggle.module.css");

	@:attribute var id:String = null;
	@:attribute var checked:Bool = false;
	@:attribute var onChange:Bool->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var label:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var name:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children = null;

	function toggled(event:Event) {
		if (disabled) return;
		if (onChange != null) onChange(!checked);
	}

	function render()
		<button
			id={id}
			type="button"
			role="switch"
			aria-checked={checked ? "true" : "false"}
			aria-label={label}
			aria-describedby={ariaDescribedBy}
			name={name}
			class={Classes.join(css.root, className)}
			data-checked={checked ? "true" : "false"}
			data-disabled={disabled ? "true" : "false"}
			disabled={disabled}
			onclick={toggled}
		>
			<span class={css.track}>
				<span class={css.thumb}></span>
			</span>
			<if {children.length > 0}>
				<span class={css.label}>{...children}</span>
			</if>
		</button>;
}
