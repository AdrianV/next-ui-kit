package nextui.nav;

import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;

import coconut.ui.View;

/** Breadcrumb navigation; the last item is marked as the current page. */
class Breadcrumbs extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<BreadcrumbItem> = [];
	@:attribute var className:String = "";

	function isFirst(item:BreadcrumbItem):Bool
		return items.length > 0 && item == items[0];

	function isLast(item:BreadcrumbItem):Bool
		return items.length > 0 && item == items[items.length - 1];

	function clickHandler(item:BreadcrumbItem):Event->Void {
		return event -> {
			if (item.onClick != null) {
				if (item.href != null) event.preventDefault();
				item.onClick();
			}
		};
	}

	function render()
		<nav id={id} class={Classes.join(css.breadcrumbs, className)} aria-label="Breadcrumb">
			<ol class={css.breadcrumbs} style={{margin: "0", padding: "0", listStyle: "none"}}>
				<for {item in items}>
					<li class={css.crumb}>
						<if {!isFirst(item)}>
							<span class={css.crumbSeparator} aria-hidden="true">/</span>
						</if>
						<if {isLast(item)}>
							<span id={item.id} class={css.crumbCurrent} aria-current="page">{item.label}</span>
						<else>
							<if {item.href != null}>
								<a id={item.id} href={item.href} class={css.crumbLink} onclick={clickHandler(item)}>{item.label}</a>
							<else>
								<if {item.onClick != null}>
									<button id={item.id} type="button" class={css.crumbLink} onclick={clickHandler(item)}>{item.label}</button>
								<else>
									<span id={item.id} class={css.crumbCurrent}>{item.label}</span>
								</if>
							</if>
						</if>
					</li>
				</for>
			</ol>
		</nav>;
}
