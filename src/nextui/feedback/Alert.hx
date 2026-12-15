package nextui.feedback;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.Tone;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Event;

/** Inline status message with optional title and dismiss action. */
class Alert extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var tone:Tone = Default;
	@:attribute var title:String = null;
	@:attribute var onClose:Void->Void = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	function closed(event:Event) {
		if (onClose != null) onClose();
	}

	function render()
		<div
			id={id}
			role="alert"
			class={Classes.join(css.alert, className)}
			data-tone={Std.string(tone)}
		>
			<div class={css.alertBody}>
				<if {title != null}>
					<div class={css.alertTitle}>{title}</div>
				</if>
				<div class={css.alertContent}>{...children}</div>
			</div>
			<if {onClose != null}>
				<button type="button" class={css.alertClose} aria-label="Close" onclick={closed}>
					<Icon name={Close} size={Sm} />
				</button>
			</if>
		</div>;
}
