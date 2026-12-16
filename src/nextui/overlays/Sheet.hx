package nextui.overlays;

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
import portable.Dom.MouseEvent;
import portable.Platform;

/**
 Bottom sheet overlay with detents (fractions of the viewport height), a
 draggable grabber/header that follows the pointer and snaps to the nearest
 detent (or dismisses when dragged below half of the lowest detent), focus
 trap/return, scroll lock, backdrop/Escape/back dismissal and safe-area
 padding. `autoHeight` measures the content height instead of using detents
 (used by ActionSheet and Picker).
**/
class Sheet extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var open:Bool = false;
	@:attribute var onClose:Void->Void = null;
	@:attribute var title:String = null;
	@:attribute var ariaLabel:String = null;
	@:skipCheck @:attribute var detents:Array<Float> = [0.5, 0.9];
	/** Controlled detent index; without onDetentChange the sheet tracks it locally. */
	@:attribute var detent:Int = 0;
	@:attribute var onDetentChange:Int->Void = null;
	@:attribute var autoHeight:Bool = false;
	@:attribute var dismissOnBackdrop:Bool = true;
	@:attribute var dismissOnEscape:Bool = true;
	@:attribute var dismissOnDrag:Bool = true;
	@:attribute var showHandle:Bool = true;
	@:attribute var className:String = "";
	@:attribute var body:Children = null;
	@:attribute var footer:Children = null;

	@:ref var panel:Element;
	@:ref var bodyEl:Element;
	@:ref var footerEl:Element;
	@:state var vpHeight:Float = 0;
	@:state var autoHeightPx:Float = 0;
	@:state var dragging:Bool = false;
	@:state var dragHeight:Float = 0;
	@:state var localDetent:Int = -1;
	@:state var settled:Bool = false;
	@:state var animating:Bool = false;
	var wasOpen = false;
	var returnFocus:Element = null;
	var lockEl:Element = null;
	var backUnsub:Null<Void->Void> = null;
	var dragStartY:Float = 0;
	var dragStartH:Float = 0;
	var sawPress:Bool = false;
	var pressOnBackdrop:Bool = false;

	function close() {
		if (onClose != null) onClose();
	}

	function backdropDown(event:Event) {
		sawPress = true;
		pressOnBackdrop = event.target == event.currentTarget;
	}

	function backdropClick(event:Event) {
		var wasPress = sawPress;
		var fromBackdrop = pressOnBackdrop;
		sawPress = false;
		pressOnBackdrop = false;
		if (!dismissOnBackdrop || event.target != event.currentTarget) return;
		// A gesture that started inside the sheet (picker wheel drag, column drag, sheet
		// drag) may end over the backdrop and still synthesize a click on this root;
		// only a press that both started and ended on the backdrop dismisses.
		if (wasPress && !fromBackdrop) return;
		close();
	}

	function isInteractive(target:Element):Bool {
		if (target == null) return false;
		var tag = target.localName;
		if (tag == "button" || tag == "a" || tag == "input" || tag == "textarea" || tag == "select") return true;
		return target.getAttribute("contenteditable") == "true";
	}

	function baseVp():Float
		return vpHeight > 0 ? vpHeight : 600.0;

	function detentCount():Int
		return detents == null || detents.length == 0 ? 1 : detents.length;

	function effectiveDetent():Int {
		var d = onDetentChange != null ? detent : (localDetent >= 0 ? localDetent : detent);
		var n = detentCount();
		if (d < 0) d = 0;
		if (d >= n) d = n - 1;
		return d;
	}

	function detentHeights():Array<Float> {
		var vp = baseVp();
		var out:Array<Float> = [];
		var list = detents == null || detents.length == 0 ? [0.5] : detents;
		for (fraction in list) {
			var h = fraction * vp;
			if (h < 80) h = 80;
			if (h > vp - 16) h = vp - 16;
			out.push(h);
		}
		return out;
	}

	function minDetentHeight():Float {
		if (autoHeight) return autoHeightPx > 0 ? autoHeightPx : 0;
		var hs = detentHeights();
		var min = hs[0];
		for (h in hs) if (h < min) min = h;
		return min;
	}

	function maxDetentHeight():Float {
		if (autoHeight) return baseVp() - 16;
		var hs = detentHeights();
		var max = hs[0];
		for (h in hs) if (h > max) max = h;
		return max;
	}

	function targetHeight():Float {
		if (dragging) return dragHeight;
		if (autoHeight) return autoHeightPx;
		return detentHeights()[effectiveDetent()];
	}

	function panelStyle():Dynamic {
		if (dragging) return {height: Std.string(dragHeight) + "px"};
		if (autoHeight) return null;
		return {height: Std.string(targetHeight()) + "px"};
	}

	function setDetent(next:Int) {
		var n = detentCount();
		if (next < 0) next = 0;
		if (next >= n) next = n - 1;
		if (next == effectiveDetent()) return;
		animating = true;
		if (onDetentChange != null) onDetentChange(next)
		else localDetent = next;
	}

	function measure() {
		if (panel == null) return;
		var vp = Platform.viewport(panel);
		var nextVp = vp.height;
		var nextAuto = autoHeightPx;
		if (autoHeight && !dragging) {
			var rect = Platform.rect(panel);
			if (rect != null && rect.height > 0) nextAuto = rect.height;
		}
		if (Math.abs(nextVp - vpHeight) > 0.5 || Math.abs(nextAuto - autoHeightPx) > 0.5 || !settled) {
			tink.state.Scheduler.atomically(() -> {
				vpHeight = nextVp;
				autoHeightPx = nextAuto;
				settled = true;
			});
		}
	}

	function dragStart(event:MouseEvent) {
		if (event.button != 0 || panel == null) return;
		var target:Element = cast event.target;
		if (isInteractive(target)) return;
		event.preventDefault();
		var startH = targetHeight();
		if (startH <= 0) {
			var rect = Platform.rect(panel);
			startH = rect == null ? 0 : rect.height;
		}
		if (startH <= 0) return;
		dragStartY = event.clientY;
		dragStartH = startH;
		animating = false;
		dragging = true;
		dragHeight = startH;
		Platform.startPointerDrag(panel, (x, y) -> {
			if (!dragging) return;
			var next = dragStartH - (y - dragStartY);
			var maxH = maxDetentHeight();
			if (next < 0) next = 0;
			if (next > maxH) next = maxH;
			dragHeight = next;
		}, (x, y) -> {
			if (!dragging) return;
			var raw = dragHeight;
			dragging = false;
			dragHeight = 0;
			if (dismissOnDrag && raw < minDetentHeight() * 0.5) {
				close();
				return;
			}
			animating = true;
			if (!autoHeight) {
				var hs = detentHeights();
				var best = 0;
				var bestDist = 1e9;
				for (i in 0...hs.length) {
					var dist = Math.abs(hs[i] - raw);
					if (dist < bestDist) {
						bestDist = dist;
						best = i;
					}
				}
				setDetent(best);
			}
		});
	}

	function grabberKeyDown(event:KeyboardEvent) {
		if (autoHeight) return;
		var key = event.key;
		if (key != "ArrowUp" && key != "ArrowDown" && key != "Home" && key != "End") return;
		var next = switch key {
			case "Home": 0;
			case "End": detentCount() - 1;
			case "ArrowUp": effectiveDetent() + 1;
			default: effectiveDetent() - 1;
		};
		event.preventDefault();
		event.stopPropagation();
		setDetent(next);
	}

	function keyDown(event:KeyboardEvent) {
		if (panel != null) OverlaySupport.keyDown(event, panel, dismissOnEscape, onClose == null ? null : close);
	}

	function backPressed():Bool {
		if (onClose == null) return false;
		close();
		return true;
	}

	function focusIn() {
		if (panel == null) return;
		returnFocus = Platform.activeElement(panel);
		var target = OverlaySupport.firstFocusable(bodyEl);
		if (target == null) target = OverlaySupport.firstFocusable(footerEl);
		if (target != null) Platform.focus(target) else Platform.focus(panel);
		lockEl = panel;
		Platform.lockScroll(panel, true);
		if (onClose != null && backUnsub == null) backUnsub = Platform.onBack(backPressed);
	}

	function focusOut() {
		if (backUnsub != null) {
			backUnsub();
			backUnsub = null;
		}
		if (lockEl != null) {
			Platform.lockScroll(lockEl, false);
			lockEl = null;
		}
		if (returnFocus != null) {
			Platform.focus(returnFocus);
			returnFocus = null;
		}
	}

	override function viewDidMount() {
		wasOpen = open;
		if (open) {
			focusIn();
			measure();
		}
	}

	override function viewDidUpdate() {
		if (open && !wasOpen) {
			focusIn();
			if (animating) tink.state.Scheduler.atomically(() -> { animating = false; });
		} else if (!open && wasOpen) {
			focusOut();
		}
		if (open) measure();
		wasOpen = open;
	}

	override function viewWillUnmount() {
		if (wasOpen) focusOut();
	}

	function label():String
		return ariaLabel != null ? ariaLabel : (title != null ? title : "Sheet");

	function render()
		<if {open}>
			<div id={id == null ? null : id + "-backdrop"} class={css.sheetRoot} onmousedown={backdropDown} onclick={backdropClick}>
				<div
					id={id}
					ref={panel}
					class={Classes.join(css.sheetPanel, className)}
					role="dialog"
					aria-modal="true"
					aria-label={label()}
					tabIndex={-1}
					data-detent={Std.string(effectiveDetent())}
					data-dragging={dragging ? "true" : "false"}
					data-animating={animating ? "true" : "false"}
					data-settled={settled ? "true" : "false"}
					data-auto-height={autoHeight ? "true" : "false"}
					style={panelStyle()}
					onkeydown={keyDown}
				>
					<if {showHandle}>
						<div id={id == null ? null : id + "-grabber"} class={css.sheetGrabber} role="button" tabIndex={0} aria-label="Resize sheet" onmousedown={dragStart} onkeydown={grabberKeyDown}>
							<span class={css.sheetHandle} aria-hidden="true"></span>
						</div>
					</if>
					<if {title != null || onClose != null}>
						<div class={css.sheetHeader} onmousedown={dragStart}>
							<div class={css.sheetTitle}>{title == null ? "" : title}</div>
							<if {onClose != null}>
								<button type="button" class={css.overlayClose} aria-label="Close" onclick={close}>
									<Icon name={IconName.Close} size={Size.Sm} />
								</button>
							</if>
						</div>
					</if>
					<if {body != null && body.length > 0}>
						<div class={css.sheetBody} ref={bodyEl}>{...body}</div>
					</if>
					<if {footer != null && footer.length > 0}>
						<div class={css.sheetFooter} ref={footerEl}>{...footer}</div>
					</if>
				</div>
			</div>
		</if>;
}
