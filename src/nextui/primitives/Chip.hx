package nextui.primitives;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.Tone;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;

/** Selectable/removable chip (filter token). */
class Chip extends View {
	static final css = UiCss.load("nextui/css/components/primitives.module.css");

	@:attribute var id:String = null;
	@:attribute var label:String = null;
	@:attribute var children:Children = null;
	@:attribute var selected:Bool = false;
	@:attribute var onSelect:Void->Void = null;
	@:attribute var removable:Bool = false;
	@:attribute var onRemove:Void->Void = null;
	@:attribute var disabled:Bool = false;
	@:attribute var icon:Null<IconName> = null;
	@:attribute var tone:Tone = Default;
	@:attribute var size:Size = Sm;
	@:attribute var ariaLabel:String = null;
	@:attribute var className:String = "";

	function selectHandler(event:Event) {
		if (disabled) return;
		if (onSelect != null) onSelect();
	}

	function removeHandler(event:Event) {
		event.stopPropagation();
		if (disabled) return;
		if (onRemove != null) onRemove();
	}

	function content():Children
		return children != null ? children : (label == null ? [] : [label]);

	function render()
		<span
			id={onSelect == null ? id : null}
			class={Classes.join(css.chip, className)}
			data-tone={Std.string(tone)}
			data-size={Std.string(size)}
			data-selected={selected ? "true" : "false"}
			data-disabled={disabled ? "true" : "false"}
		>
			<if {onSelect != null}>
				<button
					id={id}
					type="button"
					class={css.chipMain}
					aria-pressed={selected ? "true" : "false"}
					aria-label={ariaLabel}
					disabled={disabled}
					onclick={selectHandler}
				>
					<if {icon != null}><Icon name={icon} size={Size.Sm} /></if>
					<if {children != null}><span class={css.chipLabel}>{...children}</span><else><span class={css.chipLabel}>{label}</span></if>
				</button>
			<else>
				<span class={css.chipMain}>
					<if {icon != null}><Icon name={icon} size={Size.Sm} /></if>
					<if {children != null}><span class={css.chipLabel}>{...children}</span><else><span class={css.chipLabel}>{label}</span></if>
				</span>
			</if>
			<if {removable}>
				<button id={id == null ? null : id + "-remove"} type="button" class={css.chipRemove} aria-label={"Remove " + (label == null ? "chip" : label)} disabled={disabled} onclick={removeHandler}>×</button>
			</if>
		</span>;
}
