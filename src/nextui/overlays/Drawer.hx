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
import portable.Platform;

/** Slide-in panel from the left, right or bottom edge; behaves modally. */
class Drawer extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:attribute var id:String = null;
	@:attribute var open:Bool = false;
	@:attribute var onClose:Void->Void = null;
	@:attribute var title:String = null;
	@:attribute var side:DrawerSide = DrawerSide.Right;
	@:attribute var dismissOnBackdrop:Bool = true;
	@:attribute var dismissOnEscape:Bool = true;
	@:attribute var className:String = "";
	@:attribute var body:Children = null;
	@:attribute var footer:Children = null;

	@:ref var panel:Element;
	@:ref var bodyEl:Element;
	@:ref var footerEl:Element;
	var wasOpen = false;
	var returnFocus:Element = null;
	var lockEl:Element = null;
	var backUnsub:Null<Void->Void> = null;

	function close() {
		if (onClose != null) onClose();
	}

	function backdropClick(event:Event) {
		if (dismissOnBackdrop && event.target == event.currentTarget) close();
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
		if (open) focusIn();
	}

	override function viewDidUpdate() {
		if (open && !wasOpen) focusIn();
		else if (!open && wasOpen) focusOut();
		wasOpen = open;
	}

	override function viewWillUnmount() {
		if (wasOpen) focusOut();
	}

	function render()
		<if {open}>
			<div class={css.drawerRoot} onclick={backdropClick}>
				<div
					id={id}
					ref={panel}
					class={Classes.join(css.drawerPanel, className)}
					data-side={Std.string(side)}
					role="dialog"
					aria-modal="true"
					aria-label={title}
					tabIndex={-1}
					onkeydown={keyDown}
				>
					<if {title != null || onClose != null}>
						<div class={css.drawerHeader}>
							<div class={css.drawerTitle}>{title == null ? "" : title}</div>
							<if {onClose != null}>
								<button type="button" class={css.overlayClose} aria-label="Close" onclick={close}>
									<Icon name={IconName.Close} size={Size.Sm} />
								</button>
							</if>
						</div>
					</if>
					<if {body != null && body.length > 0}>
						<div class={css.drawerBody} ref={bodyEl}>{...body}</div>
					</if>
					<if {footer != null && footer.length > 0}>
						<div class={css.drawerFooter} ref={footerEl}>{...footer}</div>
					</if>
				</div>
			</div>
		</if>;
}
