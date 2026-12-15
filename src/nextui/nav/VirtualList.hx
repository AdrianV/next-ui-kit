package nextui.nav;

import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.KeyboardEvent;

import coconut.ui.View;

/** Windowed list rendering only `windowSize` rows around the controlled `start`. */
class VirtualList extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:attribute var itemCount:Int = 0;
	@:attribute var start:Int = 0;
	@:attribute var windowSize:Int = 8;
	@:attribute var itemHeight:Float = 32;
	@:attribute var onStartChange:Int->Void = null;
	@:attribute var renderItem:Int->String = null;
	@:attribute var ariaLabel:String = "Virtual list";
	@:attribute var className:String = "";

	function maxStart():Int
		return itemCount > windowSize ? itemCount - windowSize : 0;

	function clampedStart():Int {
		if (start < 0) return 0;
		var last = maxStart();
		return start > last ? last : start;
	}

	function visibleIndices():Array<Int> {
		var first = clampedStart();
		var end = Std.int(Math.min(itemCount, first + windowSize));
		return [for (index in first...end) index];
	}

	function label(index:Int):String
		return renderItem != null ? renderItem(index) : "Item " + (index + 1);

	function changeStart(target:Int) {
		if (target < 0) target = 0;
		var last = maxStart();
		if (target > last) target = last;
		if (target != start && onStartChange != null) onStartChange(target);
	}

	function keyDown(event:KeyboardEvent) {
		if (onStartChange == null) return;
		var current = clampedStart();
		var key = event.key;
		var target = switch key {
			case "ArrowDown": current + 1;
			case "ArrowUp": current - 1;
			case "PageDown": current + windowSize;
			case "PageUp": current - windowSize;
			case "Home": 0;
			case "End": maxStart();
			default: -1;
		};
		if (target < 0 && key != "Home") return;
		if (key != "ArrowDown" && key != "ArrowUp" && key != "PageDown" && key != "PageUp" && key != "Home" && key != "End") return;
		event.preventDefault();
		changeStart(target);
	}

	function render() {
		var indices = visibleIndices();
		var first = clampedStart();
		return <div
			id={id}
			class={Classes.join(css.virtualList, className)}
			role="list"
			aria-label={ariaLabel}
			tabIndex={0}
			data-start={Std.string(first)}
			data-window={Std.string(windowSize)}
			data-total={Std.string(itemCount)}
			style={{height: Std.string(itemHeight * windowSize) + "px"}}
			onkeydown={keyDown}
		>
			<for {index in indices}>
				<div
					id={id == null ? null : id + "-item-" + index}
					class={css.virtualItem}
					role="listitem"
					aria-posinset={Std.string(index + 1)}
					aria-setsize={Std.string(itemCount)}
					style={{height: Std.string(itemHeight) + "px"}}
				>{label(index)}</div>
			</for>
		</div>;
	}
}
