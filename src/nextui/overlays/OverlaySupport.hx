package nextui.overlays;

import portable.Dom.Element;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/** Focus traps and positioned-popup geometry shared by overlay components. */
class OverlaySupport {
	public static function keyDown(event:KeyboardEvent, root:Element, dismissOnEscape:Bool, onClose:Null<Void->Void>):Void {
		if (event.key == "Escape" && dismissOnEscape && onClose != null) {
			event.preventDefault();
			event.stopPropagation();
			onClose();
			return;
		}
		if (event.key == "Tab") {
			var items = Platform.focusables(root);
			if (items.length == 0) {
				event.preventDefault();
				return;
			}
			var active = Platform.activeElement(root);
			var index = -1;
			for (i in 0...items.length) if (items[i] == active) { index = i; break; }
			var next = if (event.shiftKey) (index <= 0 ? items.length - 1 : index - 1) else (index < 0 || index >= items.length - 1 ? 0 : index + 1);
			event.preventDefault();
			Platform.focus(items[next]);
		}
	}

	public static function firstFocusable(root:Element):Element {
		if (root == null) return null;
		var items = Platform.focusables(root);
		return items.length > 0 ? items[0] : null;
	}

	public static function focusInitial(root:Element, ?preferred:Element):Void {
		if (root == null) return;
		var target = firstFocusable(preferred);
		if (target == null) target = firstFocusable(root);
		if (target == null) Platform.focus(root) else Platform.focus(target);
	}

	/**
	 Computes a viewport-clamped fixed position for a popup next to an anchor.
	 `requested` flips when the preferred side lacks room and the opposite
	 side has it; the result is always shifted inside the viewport margin.
	**/
	public static function place(anchor:{x:Float, y:Float, width:Float, height:Float}, panel:{x:Float, y:Float, width:Float, height:Float},
			viewport:{width:Float, height:Float}, requested:PopoverPlacement, gap:Float = 4.0, margin:Float = 8.0):{x:Float, y:Float, placement:PopoverPlacement} {
		var placement = requested;
		var below = viewport.height - (anchor.y + anchor.height + gap);
		var above = anchor.y - gap;
		var right = viewport.width - (anchor.x + anchor.width + gap);
		var left = anchor.x - gap;
		if (placement == Bottom && below < panel.height && above >= panel.height) placement = Top;
		else if (placement == Top && above < panel.height && below >= panel.height) placement = Bottom;
		else if (placement == Right && right < panel.width && left >= panel.width) placement = Left;
		else if (placement == Left && left < panel.width && right >= panel.width) placement = Right;
		var x = 0.0;
		var y = 0.0;
		switch placement {
			case Bottom:
				x = anchor.x + (anchor.width - panel.width) / 2;
				y = anchor.y + anchor.height + gap;
			case Top:
				x = anchor.x + (anchor.width - panel.width) / 2;
				y = anchor.y - gap - panel.height;
			case Right:
				x = anchor.x + anchor.width + gap;
				y = anchor.y + (anchor.height - panel.height) / 2;
			case Left:
				x = anchor.x - gap - panel.width;
				y = anchor.y + (anchor.height - panel.height) / 2;
		}
		if (x + panel.width > viewport.width - margin) x = viewport.width - margin - panel.width;
		if (x < margin) x = margin;
		if (y + panel.height > viewport.height - margin) y = viewport.height - margin - panel.height;
		if (y < margin) y = margin;
		return {x: x, y: y, placement: placement};
	}
	/** Clamps a fixed-position panel to a viewport starting at a pointer. */
	public static function atPoint(x:Float, y:Float, panel:{width:Float, height:Float}, viewport:{width:Float, height:Float}, margin:Float = 8.0):{x:Float, y:Float} {
		var px = x;
		var py = y;
		if (px + panel.width > viewport.width - margin) px = viewport.width - margin - panel.width;
		if (px < margin) px = margin;
		if (py + panel.height > viewport.height - margin) py = viewport.height - margin - panel.height;
		if (py < margin) py = margin;
		return {x: px, y: py};
	}

}
