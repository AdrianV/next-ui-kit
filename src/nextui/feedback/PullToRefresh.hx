package nextui.feedback;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

/**
 Pull-to-refresh scroll region. Pulling down at the top moves the content and
 shows an indicator/status; releasing past threshold calls onRefresh and keeps
 the content shifted while the controlled refreshing flag is true. A visible
 Refresh button (Enter/Space) is the keyboard/touch-safe alternative.
**/
class PullToRefresh extends View {
	static final css = UiCss.load("nextui/css/components/feedback.module.css");

	@:attribute var id:String = null;
	@:attribute var onRefresh:Void->Void = null;
	@:attribute var refreshing:Bool = false;
	@:attribute var disabled:Bool = false;
	@:attribute var threshold:Float = 64;
	@:attribute var height:Float = 180;
	@:attribute var hintText:String = "Pull down to refresh";
	@:attribute var pullText:String = "Keep pulling…";
	@:attribute var releaseText:String = "Release to refresh";
	@:attribute var refreshingText:String = "Refreshing…";
	@:attribute var ariaLabel:String = "Refreshable content";
	@:attribute var className:String = "";
	@:attribute var body:Children = null;

	@:ref var viewportEl:Element;
	@:state var pulling:Bool = false;
	@:state var pullOffset:Float = 0;
	var dragStartY:Float = 0;
	var dragActive:Bool = false;

	function baseId():String
		return id == null ? "pull-to-refresh" : id;

	function isInteractive(target:Element):Bool {
		if (target == null) return false;
		var tag = target.localName;
		return tag == "button" || tag == "a" || tag == "input" || tag == "textarea" || tag == "select";
	}

	function shift():Float {
		if (pulling) return pullOffset;
		if (refreshing) return threshold;
		return 0;
	}

	function indicatorHeight():Float {
		if (pulling) return pullOffset;
		if (refreshing) return threshold;
		return 0;
	}

	function statusText():String {
		if (refreshing) return refreshingText;
		if (pulling) return pullOffset >= threshold ? releaseText : pullText;
		return hintText;
	}

	function trigger() {
		if (disabled || refreshing) return;
		pulling = false;
		pullOffset = 0;
		if (onRefresh != null) onRefresh();
	}

	function refreshClick(event:Event) {
		event.stopPropagation();
		trigger();
	}

	function refreshKeyDown(event:KeyboardEvent) {
		if (event.key == "Enter" || event.key == " ") {
			event.preventDefault();
			event.stopPropagation();
			trigger();
		}
	}

	function dragStart(event:MouseEvent) {
		if (event.button != 0 || disabled || refreshing || viewportEl == null) return;
		if (Platform.scrollTop(viewportEl) > 0.5) return;
		var target:Element = cast event.target;
		if (isInteractive(target)) return;
		// Avoid text selection/native drag while the content is being pulled.
		event.preventDefault();
		dragStartY = event.clientY;
		dragActive = false;
		Platform.startPointerDrag(viewportEl, (x, y) -> {
			if (viewportEl == null || Platform.scrollTop(viewportEl) > 0.5) return;
			var dy = y - dragStartY;
			if (!dragActive) {
				if (dy < 6) return;
				dragActive = true;
				pulling = true;
			}
			if (dy < 0) dy = 0;
			var maxPull = threshold * 2;
			if (dy > maxPull) dy = maxPull;
			pullOffset = dy;
		}, (x, y) -> {
			if (!dragActive) {
				pulling = false;
				pullOffset = 0;
				return;
			}
			dragActive = false;
			var offset = pullOffset;
			pulling = false;
			pullOffset = 0;
			if (offset >= threshold) {
				if (onRefresh != null) onRefresh();
			}
		});
	}

	function render()
		<div
			id={id}
			class={Classes.join(css.ptrRoot, className)}
			data-pulling={pulling ? "true" : "false"}
			data-refreshing={refreshing ? "true" : "false"}
		>
			<div class={css.ptrBar}>
				<span id={id == null ? null : id + "-status"} class={css.ptrStatus} role="status" aria-live="polite">{statusText()}</span>
				<button
					id={id == null ? null : id + "-refresh"}
					type="button"
					class={css.ptrButton}
					aria-label="Refresh"
					disabled={disabled || refreshing}
					onclick={refreshClick}
					onkeydown={refreshKeyDown}
				>Refresh</button>
			</div>
			<div
				id={id == null ? null : id + "-viewport"}
				class={css.ptrViewport}
				ref={viewportEl}
				style={{height: Std.string(height) + "px"}}
				role="region"
				tabIndex={0}
				aria-label={ariaLabel}
				onmousedown={dragStart}
			>
				<div
					id={id == null ? null : id + "-indicator"}
					class={css.ptrIndicator}
					style={indicatorHeight() > 0 ? {height: Std.string(indicatorHeight()) + "px"} : null}
					aria-hidden="true"
				>
					<if {refreshing}><Spinner size={Size.Sm} label="Refreshing" /></if>
				</div>
				<div
					id={id == null ? null : id + "-content"}
					class={css.ptrContent}
					data-pulling={pulling ? "true" : "false"}
					style={shift() > 0 ? {transform: "translateY(" + Std.string(shift()) + "px)"} : null}
				>{...body}</div>
			</div>
		</div>;
}
