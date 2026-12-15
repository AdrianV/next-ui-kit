package nextui.feedback;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;

/** Empty-list placeholder with an optional description and action slot. */
class EmptyState extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var title:String;
	@:attribute var description:String = null;
	@:attribute var className:String = "";
	@:attribute var children:Children = null;

	function render()
		<div id={id} class={Classes.join(css.empty, className)}>
			<div class={css.emptyTitle}>{title}</div>
			<if {description != null}>
				<div class={css.emptyDescription}>{description}</div>
			</if>
			<if {children.length > 0}>
				<div class={css.emptyActions}>{...children}</div>
			</if>
		</div>;
}
