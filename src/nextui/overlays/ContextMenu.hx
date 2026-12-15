package nextui.overlays;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Dom.MouseEvent;
import portable.Platform;

/** Right-click trigger that opens a `Menu` at the pointer, clamped to the viewport. */
class ContextMenu extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var panelId:String = null;
	@:skipCheck @:attribute var items:Array<MenuItem>;
	@:attribute var onSelect:MenuItem->Void = null;
	@:attribute var className:String = "";
	@:attribute var children:Children;

	@:ref var anchor:Element;
	@:ref var panel:Element;
	@:state var open:Bool = false;
	@:state var pointerX:Float = 0;
	@:state var pointerY:Float = 0;
	@:state var top:Float = 0;
	@:state var left:Float = 0;
	@:state var measured:Bool = false;
	var wasOpen = false;
	var backUnsub:Null<Void->Void> = null;
	var resizeUnsub:Null<Void->Void> = null;
	var returnFocus:Element = null;
	var panelFocused = false;

	function contextClicked(event:MouseEvent) {
		event.preventDefault();
		event.stopPropagation();
		if (anchor != null) returnFocus = Platform.activeElement(anchor);
		pointerX = event.clientX;
		pointerY = event.clientY;
		open = true;
		measured = false;
	}

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Escape" && open) {
			event.preventDefault();
			event.stopPropagation();
			open = false;
		}
	}

	function backdropClicked(event:Event) {
		if (event.target == event.currentTarget) open = false;
	}

	function selected(item:MenuItem) {
		open = false;
	}

	function backPressed():Bool {
		if (!open) return false;
		open = false;
		return true;
	}

	function measure() {
		if (!open || panel == null) return;
		var p = Platform.rect(panel);
		var vp = Platform.viewport(panel);
		if (p == null || vp.width <= 0 || vp.height <= 0) return;
		var placed = OverlaySupport.atPoint(pointerX, pointerY, {width: p.width, height: p.height}, {width: vp.width, height: vp.height});
		if (!measured || Math.abs(top - placed.y) > 0.01 || Math.abs(left - placed.x) > 0.01) {
			tink.state.Scheduler.atomically(() -> {
				top = placed.y;
				left = placed.x;
				measured = true;
			});
		}
	}

	function activate() {
		panelFocused = false;
		if (backUnsub == null) backUnsub = Platform.onBack(backPressed);
		var target = panel != null ? panel : anchor;
		if (resizeUnsub == null && target != null) resizeUnsub = Platform.onResize(target, measure);
	}

	function deactivate() {
		if (backUnsub != null) {
			backUnsub();
			backUnsub = null;
		}
		if (resizeUnsub != null) {
			resizeUnsub();
			resizeUnsub = null;
		}
		if (returnFocus != null) {
			Platform.focus(returnFocus);
			returnFocus = null;
		}
	}

	override function viewDidMount() {
		wasOpen = open;
		if (open) activate();
	}

	override function viewDidUpdate() {
		if (open && !wasOpen) activate();
		else if (!open && wasOpen) deactivate();
		if (open) {
			measure();
			if (measured && !panelFocused && panel != null) {
				Platform.focus(panel);
				if (Platform.activeElement(panel) == panel) panelFocused = true;
			}
		} else {
			panelFocused = false;
			if (measured) tink.state.Scheduler.atomically(() -> { measured = false; });
		}
		wasOpen = open;
	}

	override function viewWillUnmount() {
		if (wasOpen) deactivate();
		if (resizeUnsub != null) {
			resizeUnsub();
			resizeUnsub = null;
		}
	}

	function render()
		<div id={id} ref={anchor} class={Classes.join(css.anchor, className)} oncontextmenu={contextClicked} onkeydown={keyDown}>
			<div class={css.trigger}>{...children}</div>
			<if {open}>
				<div class={css.contextRoot} onclick={backdropClicked}>
					<div
						id={panelId}
						ref={panel}
						class={css.contextPanel}
						data-ready={measured ? "true" : "false"}
						style={{top: Std.string(top) + "px", left: Std.string(left) + "px"}}
						tabIndex={-1}
					>
						<Menu items={items} onSelect={selected} />
					</div>
				</div>
			</if>
		</div>;
}
