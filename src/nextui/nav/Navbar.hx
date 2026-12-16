package nextui.nav;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;

/** App bar with optional back button, title/subtitle, left/right slots and safe-area top inset. */
class Navbar extends View {
	static final css = UiCss.load("nextui/css/components/layout.module.css");

	@:attribute var id:String = null;
	@:attribute var title:String = null;
	@:attribute var subtitle:String = null;
	@:attribute var back:Bool = false;
	@:attribute var onBack:Void->Void = null;
	@:attribute var backLabel:String = "Back";
	@:attribute var transparent:Bool = false;
	@:attribute var ariaLabel:String = "Navigation bar";
	@:attribute var className:String = "";
	@:attribute var left:Children = null;
	@:attribute var right:Children = null;

	function goBack() {
		if (onBack != null) onBack();
	}

	function backClick(event:Event) {
		event.stopPropagation();
		goBack();
	}

	function backKeyDown(event:KeyboardEvent) {
		if (event.key == "Enter" || event.key == " ") {
			event.preventDefault();
			event.stopPropagation();
			goBack();
		}
	}

	function render()
		<header id={id} class={Classes.join(css.navbar, className)} data-transparent={transparent ? "true" : "false"} aria-label={ariaLabel}>
			<div class={css.navbarStart}>
				<if {back}>
					<button
						id={id == null ? null : id + "-back"}
						type="button"
						class={css.navbarBack}
						aria-label={backLabel}
						disabled={onBack == null}
						onclick={backClick}
						onkeydown={backKeyDown}
					>
						<Icon name={IconName.ChevronLeft} size={Size.Md} />
						<span>{backLabel}</span>
					</button>
				</if>
				<if {left != null && left.length > 0}>{...left}</if>
			</div>
			<div class={css.navbarCenter}>
				<if {title != null}>
					<div id={id == null ? null : id + "-title"} class={css.navbarTitle}>{title}</div>
				</if>
				<if {subtitle != null}>
					<div id={id == null ? null : id + "-subtitle"} class={css.navbarSubtitle}>{subtitle}</div>
				</if>
			</div>
			<div class={css.navbarEnd}>
				<if {right != null && right.length > 0}>{...right}</if>
			</div>
		</header>;
}
