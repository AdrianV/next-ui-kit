package nextui.overlays;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/** Hover tooltip positioned like `Popover`; hides on Escape. */
class Tooltip extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:attribute var content:String;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Top;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	@:ref var anchor:Element;
	@:ref var panel:Element;
	@:state var visible:Bool = false;
	@:state var top:Float = 0;
	@:state var left:Float = 0;
	@:state var activePlacement:PopoverPlacement = PopoverPlacement.Top;
	@:state var measured:Bool = false;

	function show(event:Event) {
		if (!visible) visible = true;
	}

	function hide(event:Event) {
		if (visible) visible = false;
	}

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Escape" && visible) visible = false;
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
		if (visible) measure();
	}

	override function viewDidUpdate() {
		if (visible) measure();
		else if (measured) tink.state.Scheduler.atomically(() -> { measured = false; });
	}

	function render()
		<div
			id={id}
			class={Classes.join(css.anchor, className)}
			onmouseenter={show}
			onmouseleave={hide}
			onkeydown={keyDown}
		>
			<div class={css.trigger} ref={anchor}>{...children}</div>
			<if {visible}>
				<div
					id={panelId}
					ref={panel}
					class={css.tooltip}
					role="tooltip"
					data-placement={Std.string(activePlacement)}
					data-ready={measured ? "true" : "false"}
					style={{top: Std.string(top) + "px", left: Std.string(left) + "px"}}
				>{content}</div>
			</if>
		</div>;
}
