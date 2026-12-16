package nextui.overlays;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/**
 Anchored popup. Put the trigger in the named `trigger` slot and the panel
 content in the default children slot. The popup is positioned from measured
 rectangles (flip/shift inside the viewport), and closes on Escape when
 `onClose` is provided. The parent controls `open`.
**/
class Popover extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var open:Bool = false;
	@:attribute var onClose:Void->Void = null;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Bottom;
	@:attribute var dismissOnEscape:Bool = true;
	@:attribute var panelRole:String = null;
	@:attribute var panelAriaMultiselectable:Bool = false;
	@:attribute var fullWidth:Bool = false;
	@:attribute var className:String = "";
	@:attribute var trigger:Children;
	@:attribute var content:Children;

	@:ref var root:Element;
	@:ref var anchor:Element;
	@:ref var panel:Element;
	@:state var top:Float = 0;
	@:state var left:Float = 0;
	@:state var activePlacement:PopoverPlacement = PopoverPlacement.Bottom;
	@:state var measured:Bool = false;
	@:state var maxWidth:Float = 0;
	var backUnsub:Null<Void->Void> = null;
	var resizeUnsub:Null<Void->Void> = null;
	var outsideUnsub:Null<Void->Void> = null;

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Escape" && dismissOnEscape && onClose != null) {
			event.preventDefault();
			event.stopPropagation();
			onClose();
		}
	}

	function measure() {
		if (anchor == null || panel == null) return;
		var a = Platform.rect(anchor);
		var p = Platform.rect(panel);
		var vp = Platform.viewport(panel);
		if (a == null || p == null || vp.width <= 0 || vp.height <= 0) return;
		var placed = OverlaySupport.place(
			{x: a.x, y: a.y, width: a.width, height: a.height},
			{x: p.x, y: p.y, width: p.width, height: p.height},
			{width: vp.width, height: vp.height},
			placement
		);
		var limit = vp.width - 16;
		if (limit < 160) limit = 160;
		if (!measured || Math.abs(top - placed.y) > 0.01 || Math.abs(left - placed.x) > 0.01 || activePlacement != placed.placement || Math.abs(maxWidth - limit) > 0.5) {
			tink.state.Scheduler.atomically(() -> {
				top = placed.y;
				left = placed.x;
				activePlacement = placed.placement;
				maxWidth = limit;
				measured = true;
			});
		}
	}

	function backPressed():Bool {
		if (!open || onClose == null) return false;
		onClose();
		return true;
	}

	function subscribe() {
		if (onClose != null && backUnsub == null) backUnsub = Platform.onBack(backPressed);
		if (onClose != null && outsideUnsub == null && root != null) outsideUnsub = Platform.onOutsideClick(root, [root], () -> {
			if (open) onClose();
		});
		var target = panel != null ? panel : anchor;
		if (resizeUnsub == null && target != null) resizeUnsub = Platform.onResize(target, measure);
	}

	function unsubscribe() {
		if (backUnsub != null) {
			backUnsub();
			backUnsub = null;
		}
		if (outsideUnsub != null) {
			outsideUnsub();
			outsideUnsub = null;
		}
		if (resizeUnsub != null) {
			resizeUnsub();
			resizeUnsub = null;
		}
	}

	override function viewDidMount() {
		if (open) {
			subscribe();
			measure();
		}
	}

	override function viewDidUpdate() {
		if (open) {
			subscribe();
			measure();
		} else {
			unsubscribe();
			if (measured) tink.state.Scheduler.atomically(() -> { measured = false; });
		}
	}

	override function viewWillUnmount() {
		unsubscribe();
	}

	function render()
		<div id={id} ref={root} class={Classes.many([css.anchor, fullWidth ? css.anchorFull : "", className])} onkeydown={keyDown}>
			<div class={css.trigger} ref={anchor}>{...trigger}</div>
			<if {open}>
				<div
					id={panelId}
					ref={panel}
					class={css.popover}
					role={panelRole}
					aria-multiselectable={panelAriaMultiselectable ? "true" : null}
					data-placement={Std.string(activePlacement)}
					data-ready={measured ? "true" : "false"}
					style={{top: Std.string(top) + "px", left: Std.string(left) + "px", maxWidth: maxWidth > 0 ? Std.string(maxWidth) + "px" : null}}
				>{...content}</div>
			</if>
		</div>;
}
