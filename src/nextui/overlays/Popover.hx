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
	@:attribute var className:String = "";
	@:attribute var trigger:Children;
	@:attribute var content:Children;

	@:ref var anchor:Element;
	@:ref var panel:Element;
	@:state var top:Float = 0;
	@:state var left:Float = 0;
	@:state var activePlacement:PopoverPlacement = PopoverPlacement.Bottom;
	@:state var measured:Bool = false;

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
		if (!measured || Math.abs(top - placed.y) > 0.01 || Math.abs(left - placed.x) > 0.01 || activePlacement != placed.placement) {
			tink.state.Scheduler.atomically(() -> {
				top = placed.y;
				left = placed.x;
				activePlacement = placed.placement;
				measured = true;
			});
		}
	}

	override function viewDidMount() {
		if (open) measure();
	}

	override function viewDidUpdate() {
		if (open) measure();
		else if (measured) tink.state.Scheduler.atomically(() -> { measured = false; });
	}

	function render()
		<div id={id} class={Classes.join(css.anchor, className)} onkeydown={keyDown}>
			<div class={css.trigger} ref={anchor}>{...trigger}</div>
			<if {open}>
				<div
					id={panelId}
					ref={panel}
					class={css.popover}
					data-placement={Std.string(activePlacement)}
					data-ready={measured ? "true" : "false"}
					style={{top: Std.string(top) + "px", left: Std.string(left) + "px"}}
				>{...content}</div>
			</if>
		</div>;
}
