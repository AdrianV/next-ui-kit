package nextui.nav;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;

/** Vertical event timeline with time, title, tone-coloured dots, active step and optional custom content. */
class Timeline extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<TimelineItem> = [];
	@:attribute var renderContent:Null<TimelineItem->RenderResult> = null;
	@:attribute var ariaLabel:String = "Timeline";
	@:attribute var className:String = "";

	function itemElementId(item:TimelineItem):Null<String>
		return id == null ? null : id + "-item-" + item.id;

	function dotElementId(item:TimelineItem):Null<String>
		return id == null ? null : id + "-dot-" + item.id;

	function render()
		<ol id={id} class={Classes.join(css.timeline, className)} aria-label={ariaLabel}>
			<for {index in 0...items.length}>
				<li
					id={itemElementId(items[index])}
					class={css.timelineItem}
					data-active={items[index].active ? "true" : "false"}
					data-tone={Std.string(items[index].tone)}
					aria-current={items[index].active ? "step" : null}
				>
					<span class={css.timelineRail} aria-hidden="true">
						<span id={dotElementId(items[index])} class={css.timelineDot}>
							<if {items[index].icon != null}><Icon name={items[index].icon} size={Size.Sm} /></if>
						</span>
						<if {index < items.length - 1}><span class={css.timelineConnector}></span></if>
					</span>
					<div class={css.timelineBody}>
						<div class={css.timelineHead}>
							<if {items[index].time != null}><span class={css.timelineTime}>{items[index].time}</span></if>
							<span class={css.timelineTitle}>{items[index].title}</span>
						</div>
						<if {items[index].content != null || renderContent != null}>
							<div class={css.timelineContent}>
								<if {renderContent != null}>{renderContent(items[index])}<else>{items[index].content}</if>
							</div>
						</if>
					</div>
				</li>
			</for>
		</ol>;
}
