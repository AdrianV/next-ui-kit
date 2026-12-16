package nextui.overlays;

import coconut.ui.View;
import nextui.css.UiCss;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Dom.WheelEvent;
import portable.Platform;
import tink.state.State;

/** Multi-column wheel picker in an auto-height Sheet (drag or arrow keys, snap to nearest row). */
class Picker extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");
	static inline var ROW_HEIGHT = 40.0;
	static inline var VIEWPORT_HEIGHT = 200.0;

	@:attribute var id:String = null;
	@:attribute var open:Bool = false;
	@:attribute var onClose:Void->Void = null;
	@:attribute var title:String = "Select";
	@:skipCheck @:attribute var columns:Array<PickerColumn> = [];
	@:skipCheck @:attribute var selected:Array<Int> = [];
	@:attribute var onChange:Array<Int>->Void = null;
	@:attribute var doneLabel:String = "Done";
	@:attribute var ariaLabel:String = null;
	@:attribute var className:String = "";

	@:state var dragCol:Int = -1;
	@:state var dragDy:Float = 0;
	var localSelected:State<Array<Int>> = new State([]);
	var wheelAccum:Float = 0;
	var wheelCol:Int = -1;

	function baseId():String
		return id == null ? "picker" : id;

	function columnElementId(col:Int):String
		return baseId() + "-col-" + col;

	function optionElementId(col:Int, index:Int):String
		return baseId() + "-col-" + col + "-option-" + index;

	function columnLength(col:Int):Int
		return columns == null || col < 0 || col >= columns.length ? 0 : columns[col].items.length;

	function clampIndex(col:Int, index:Int):Int {
		var len = columnLength(col);
		if (len <= 0) return 0;
		if (index < 0) return 0;
		if (index >= len) return len - 1;
		return index;
	}

	function effective():Array<Int> {
		var source = onChange != null ? selected : localSelected.value;
		var out:Array<Int> = [];
		var count = columns == null ? 0 : columns.length;
		for (i in 0...count) {
			var v = source != null && i < source.length ? source[i] : 0;
			out.push(clampIndex(i, v));
		}
		return out;
	}

	function selectedAt(col:Int):Int
		return effective()[col];

	function setColumn(col:Int, index:Int) {
		var next = effective();
		if (col < 0 || col >= next.length) return;
		var clamped = clampIndex(col, index);
		if (next[col] == clamped) return;
		next[col] = clamped;
		if (onChange != null) onChange(next)
		else localSelected.set(next);
	}

	function contentStyle(col:Int):Dynamic {
		var sel = selectedAt(col);
		var base = (VIEWPORT_HEIGHT - ROW_HEIGHT) / 2 - sel * ROW_HEIGHT;
		var y = base + (dragCol == col ? dragDy : 0.0);
		return {transform: "translateY(" + Std.string(y) + "px)"};
	}

	function dragStart(col:Int):MouseEvent->Void {
		return event -> {
			if (event.button != 0) return;
			var len = columnLength(col);
			if (len <= 0) return;
			event.preventDefault();
			wheelAccum = 0;
			wheelCol = -1;
			var el:Element = cast event.currentTarget;
			var startY = event.clientY;
			var startIndex = selectedAt(col);
			var minDy = -(len - 1) * ROW_HEIGHT;
			dragCol = col;
			dragDy = 0;
			Platform.startPointerDrag(el, (x, y) -> {
				if (dragCol != col) return;
				var dy = y - startY;
				if (dy < minDy) dy = minDy;
				if (dy > 0) dy = 0;
				dragDy = dy;
			}, (x, y) -> {
				if (dragCol != col) return;
				var dy = y - startY;
				var next = startIndex + Math.round(-dy / ROW_HEIGHT);
				dragCol = -1;
				dragDy = 0;
				setColumn(col, next);
			});
		};
	}

	function columnWheel(col:Int):WheelEvent->Void {
		return event -> {
			if (dragCol >= 0) return;
			var len = columnLength(col);
			if (len <= 0) return;
			var raw = event.deltaY;
			if (event.deltaMode == 1) raw *= 16.0
			else if (event.deltaMode == 2) raw *= 200.0;
			if (raw == 0) return;
			event.preventDefault();
			event.stopPropagation();
			if (wheelCol != col) {
				wheelCol = col;
				wheelAccum = 0;
			}
			var direction = 0;
			// A conventional wheel notch (~100-120px) moves exactly one row; smooth
			// trackpad deltas accumulate until they cross the same threshold.
			if (Math.abs(raw) >= 50) {
				direction = raw > 0 ? 1 : -1;
				wheelAccum = 0;
			} else {
				wheelAccum += raw;
				if (Math.abs(wheelAccum) >= 40) {
					direction = wheelAccum > 0 ? 1 : -1;
					wheelAccum = 0;
				}
			}
			if (direction != 0) setColumn(col, selectedAt(col) + direction);
		};
	}

	function columnKeyDown(col:Int):KeyboardEvent->Void {
		return event -> {
			var len = columnLength(col);
			if (len <= 0) return;
			var key = event.key;
			if (key != "ArrowUp" && key != "ArrowDown" && key != "Home" && key != "End") return;
			var current = selectedAt(col);
			var next = switch key {
				case "Home": 0;
				case "End": len - 1;
				case "ArrowUp": current - 1;
				default: current + 1;
			};
			event.preventDefault();
			event.stopPropagation();
			setColumn(col, next);
		};
	}

	function render()
		<Sheet id={baseId()} open={open} onClose={onClose} title={title} ariaLabel={ariaLabel == null ? title : ariaLabel} autoHeight={true} showHandle={true} className={className}>
			<body>
				<div class={css.pickerColumns}>
					<for {col in 0...columns.length}>
						<div
							id={columnElementId(col)}
							class={css.pickerColumn}
							role="listbox"
							aria-label={columns[col].label}
							tabIndex={0}
							data-dragging={dragCol == col ? "true" : "false"}
							onmousedown={dragStart(col)}
							onwheel={columnWheel(col)}
							onkeydown={columnKeyDown(col)}
						>
							<div id={baseId() + "-col-" + col + "-content"} class={css.pickerContent} style={contentStyle(col)}>
								<for {itemIndex in 0...columns[col].items.length}>
									<div
										id={optionElementId(col, itemIndex)}
										class={css.pickerOption}
										role="option"
										aria-selected={selectedAt(col) == itemIndex ? "true" : "false"}
									>{columns[col].items[itemIndex]}</div>
								</for>
							</div>
						</div>
					</for>
				</div>
			</body>
			<footer>
				<button id={baseId() + "-done"} type="button" class={css.pickerDone} onclick={_ -> if (onClose != null) onClose()}>{doneLabel}</button>
			</footer>
		</Sheet>;
}

