package nextui.layout;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.Direction;
import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

/**
 Two-pane resizable splitter. `ratio` is controlled via `onRatioChange`; drag
 the separator, use arrow/Home/End keys, or collapse the first pane with the
 collapse button / Enter on the separator.
**/
class Splitter extends View {
	static final css = UiCss.load("nextui/css/components/layout.module.css");

	@:attribute var id:String = null;
	@:attribute var direction:Direction = Row;
	@:attribute var ratio:Float = 0.5;
	@:attribute var onRatioChange:Float->Void = null;
	@:attribute var collapsed:Bool = false;
	@:attribute var onCollapsedChange:Bool->Void = null;
	@:attribute var collapsible:Bool = true;
	@:attribute var minRatio:Float = 0.1;
	@:attribute var maxRatio:Float = 0.9;
	@:attribute var className:String = "";
	@:attribute var first:Children;
	@:attribute var second:Children;

	@:ref var root:Element;
	@:state var dragging:Bool = false;

	function clampRatio(value:Float):Float {
		if (value < minRatio) return minRatio;
		if (value > maxRatio) return maxRatio;
		return value;
	}

	function applyRatio(value:Float) {
		var clamped = clampRatio(value);
		if (onRatioChange != null) onRatioChange(clamped);
	}

	function mouseDown(event:MouseEvent) {
		event.preventDefault();
		dragging = true;
	}

	function mouseMove(event:MouseEvent) {
		if (!dragging || root == null) return;
		var rect = Platform.rect(root);
		if (rect == null || rect.width <= 0 || rect.height <= 0) return;
		if (direction == Row) applyRatio((event.clientX - rect.x) / rect.width)
		else applyRatio((event.clientY - rect.y) / rect.height);
	}

	function mouseUp(event:MouseEvent) {
		if (dragging) dragging = false;
	}

	function toggleCollapse() {
		if (collapsible && onCollapsedChange != null) onCollapsedChange(!collapsed);
	}

	function collapseButtonMouseDown(event:MouseEvent) {
		event.stopPropagation();
	}

	function collapseButtonClick(event:Event) {
		event.stopPropagation();
		toggleCollapse();
	}

	function keyDown(event:KeyboardEvent) {
		var key = event.key;
		var handled = true;
		if (key == "Enter" || key == " ") {
			if (collapsible) toggleCollapse();
		} else if (key == "Home") {
			applyRatio(minRatio);
		} else if (key == "End") {
			applyRatio(maxRatio);
		} else if ((direction == Row && key == "ArrowLeft") || (direction == Column && key == "ArrowUp")) {
			applyRatio(ratio - 0.05);
		} else if ((direction == Row && key == "ArrowRight") || (direction == Column && key == "ArrowDown")) {
			applyRatio(ratio + 0.05);
		} else handled = false;
		if (handled) {
			event.preventDefault();
			event.stopPropagation();
		}
	}

	function collapseIcon():IconName {
		if (collapsed) return direction == Row ? ChevronRight : ChevronDown;
		return direction == Row ? ChevronLeft : ChevronUp;
	}

	function render() {
		var percent = Math.round(ratio * 100);
		var minPercent = Math.round(minRatio * 100);
		var maxPercent = Math.round(maxRatio * 100);
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.splitter, className)}
			data-direction={Std.string(direction)}
			data-collapsed={collapsed ? "true" : "false"}
			data-dragging={dragging ? "true" : "false"}
			onmousemove={mouseMove}
			onmouseup={mouseUp}
			onmouseleave={mouseUp}
		>
			<if {!collapsed}>
				<div key="first" class={css.splitPane} style={{flex: "0 0 " + Std.string(ratio * 100) + "%"}}>{...first}</div>
			</if>
			<div
				key="separator"
				id={id == null ? null : id + "-separator"}
				class={css.separator}
				role="separator"
				tabIndex={0}
				aria-orientation={direction == Row ? "vertical" : "horizontal"}
				aria-valuenow={Std.string(percent)}
				aria-valuemin={Std.string(minPercent)}
				aria-valuemax={Std.string(maxPercent)}
				aria-expanded={collapsible ? (collapsed ? "false" : "true") : null}
				onmousedown={mouseDown}
				onkeydown={keyDown}
			>
				<if {collapsible}>
					<button
						id={id == null ? null : id + "-collapse"}
						type="button"
						class={css.collapseButton}
						aria-label={collapsed ? "Expand pane" : "Collapse pane"}
						onmousedown={collapseButtonMouseDown}
						onclick={collapseButtonClick}
					>
						<Icon name={collapseIcon()} size={Size.Sm} />
					</button>
				</if>
			</div>
			<div key="second" class={css.splitPane} style={{flex: "1 1 auto"}}>{...second}</div>
		</div>;
	}
}
