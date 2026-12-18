package nextui.internal;

import portable.Dom.Element;
import portable.Dom.MouseEvent;
import portable.Platform;

/**
 Pointer-drag scrolling for scrollable surfaces. It locks to the first axis
 beyond a small threshold, never starts on interactive controls, and reports
 only when a scroll actually happened so components can suppress the trailing
 click. Horizontal scrolling is opt-in for lists that own horizontal swipe
 gestures.
**/
class DragScroll {
	public static function isInteractiveTarget(target:Element, boundary:Element):Bool {
		var el = target;
		while (el != null && el != boundary) {
			var tag = el.localName;
			if (tag == "button" || tag == "a" || tag == "input" || tag == "textarea" || tag == "select" || tag == "option" || tag == "label") return true;
			if (el.getAttribute("contenteditable") == "true") return true;
			var role = el.getAttribute("role");
			if (role == "separator" || role == "slider" || role == "checkbox" || role == "switch" || role == "combobox") return true;
			el = el.parentElement;
		}
		return false;
	}

	public static function begin(event:MouseEvent, scroll:Element, allowHorizontal:Bool, onEnded:Void->Void):Void {
		if (event.button != 0 || scroll == null) return;
		// Keep a drag from selecting row/cell text; clicks still fire.
		event.preventDefault();
		var startX = event.clientX, startY = event.clientY;
		var startLeft = Platform.scrollLeft(scroll), startTop = Platform.scrollTop(scroll);
		var axis = 0; // 0 undecided, 1 vertical, 2 horizontal, -1 locked out
		var active = false;
		Platform.startPointerDrag(scroll, (x, y) -> {
			var dx = x - startX, dy = y - startY;
			if (axis == -1) return;
			if (axis == 0) {
				if (Math.abs(dx) < 5 && Math.abs(dy) < 5) return;
				if (Math.abs(dy) >= Math.abs(dx)) axis = 1;
				else if (allowHorizontal) axis = 2;
				else {
					axis = -1;
					return;
				}
				active = true;
			}
			if (axis == 1) Platform.setScrollTop(scroll, startTop - dy);
			else if (axis == 2) Platform.setScrollLeft(scroll, startLeft - dx);
		}, (x, y) -> {
			if (active) onEnded();
		});
	}
}
