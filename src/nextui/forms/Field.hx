package nextui.forms;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/**
 Form field chrome: label, hint/error messages and required marker. The caller
 uses `id` as the field prefix (message ids are `<id>-hint` / `<id>-error`) and
 passes the matching control id to `htmlFor`. Controls can reference both
 message ids through `ariaDescribedBy` (a missing id is harmless).
**/
class Field extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var htmlFor:String = null;
	@:attribute var label:String = null;
	@:attribute var hint:String = null;
	@:attribute var error:String = null;
	@:attribute var required:Bool = false;
	@:attribute var disabled:Bool = false;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function prefix():String
		return id ?? htmlFor ?? "field";

	function render() {
		var base = prefix();
		var labelId = base + "-label";
		var hintId = base + "-hint";
		var errorId = base + "-error";
		return <div id={id} class={Classes.join(css.field, className)} data-invalid={error != null ? "true" : "false"} data-disabled={disabled ? "true" : "false"}>
			<if {label != null}>
				<if {htmlFor != null}>
					<label id={labelId} for={htmlFor} class={css.label}>
						{label}<if {required}><span class={css.required} aria-hidden="true">*</span></if>
					</label>
				<else>
					<span id={labelId} class={css.label}>
						{label}<if {required}><span class={css.required} aria-hidden="true">*</span></if>
					</span>
				</if>
			</if>
			<div class={css.control}>{...children}</div>
			<if {error != null}>
				<div id={errorId} class={css.error} role="alert">{error}</div>
			</if>
			<if {hint != null}>
				<div id={hintId} class={css.hint}>{hint}</div>
			</if>
		</div>;
	}
}
