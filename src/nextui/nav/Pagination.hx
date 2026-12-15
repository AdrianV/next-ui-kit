package nextui.nav;

import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Event;

import coconut.ui.View;

/** Page navigation with previous/next and ellipsis windowing. */
class Pagination extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:attribute var page:Int = 1;
	@:attribute var pageCount:Int = 1;
	@:attribute var onChange:Int->Void = null;
	@:attribute var ariaLabel:String = "Pagination";
	@:attribute var className:String = "";

	function baseId():String
		return id ?? "pagination";

	function clampedPage():Int {
		if (page < 1) return 1;
		if (page > pageCount) return pageCount;
		return page;
	}

	function pageEntries():Array<Null<Int>> {
		var out:Array<Null<Int>> = [];
		if (pageCount <= 0) return out;
		if (pageCount <= 7) {
			for (i in 1...pageCount + 1) out.push(i);
			return out;
		}
		var current = clampedPage();
		out.push(1);
		if (current > 3) out.push(null);
		var start = Std.int(Math.max(2, current - 1));
		var end = Std.int(Math.min(pageCount - 1, current + 1));
		for (i in start...end + 1) out.push(i);
		if (current < pageCount - 2) out.push(null);
		out.push(pageCount);
		return out;
	}

	function go(target:Int) {
		if (target < 1 || target > pageCount || target == page) return;
		if (onChange != null) onChange(target);
	}

	function prevHandler(event:Event) go(page - 1);
	function nextHandler(event:Event) go(page + 1);

	function pageHandler(target:Int):Event->Void
		return _ -> go(target);

	function render() {
		var base = baseId();
		var current = clampedPage();
		return <nav id={id} class={className} aria-label={ariaLabel}>
			<div class={css.pagination}>
				<button id={base + "-prev"} type="button" class={css.paginationButton} aria-label="Previous page" disabled={current <= 1} onclick={prevHandler}>
					<Icon name={ChevronLeft} size={Size.Sm} />
				</button>
				<for {entry in pageEntries()}>
					<if {entry == null}>
						<span class={css.paginationEllipsis} aria-hidden="true">…</span>
					<else>
						<button
							id={base + "-page-" + entry}
							type="button"
							class={css.paginationButton}
							aria-label={"Page " + entry}
							aria-current={entry == current ? "page" : null}
							onclick={pageHandler(entry)}
						>{Std.string(entry)}</button>
					</if>
				</for>
				<button id={base + "-next"} type="button" class={css.paginationButton} aria-label="Next page" disabled={current >= pageCount} onclick={nextHandler}>
					<Icon name={ChevronRight} size={Size.Sm} />
				</button>
			</div>
		</nav>;
	}
}
