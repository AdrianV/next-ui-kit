package nextui.overlays;

import coconut.ui.View;
import nextui.IconName;
import nextui.Size;
import nextui.Variant;
import nextui.css.UiCss;
import nextui.forms.TextField;
import nextui.primitives.Button;
import nextui.primitives.Icon;
import nextui.primitives.Text;
import nextui.util.Classes;
import portable.Dom.Event;

/**
 Renders the dialogs and toasts of an `OverlayController`. Mount it once in
 the application tree; the controller is the explicit owner of all overlay
 state (there is no global singleton).
**/
class OverlayHost extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:skipCheck @:attribute var controller:OverlayController;
	@:attribute var className:String = "";

	function render() {
		var dialogs = controller.activeDialogs();
		var toasts = controller.activeToasts();
		return
			<div class={Classes.join(css.host, className)}>
				<for {dialog in dialogs}>
					<DialogHost controller={controller} dialog={dialog} />
				</for>
				<if {toasts.length > 0}>
					<div class={css.toastStack} aria-live="polite">
						<for {toast in toasts}>
							<ToastHost controller={controller} toast={toast} />
						</for>
					</div>
				</if>
			</div>;
	}
}

private class DialogHost extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:skipCheck @:attribute var controller:OverlayController;
	@:skipCheck @:attribute var dialog:ActiveDialog;

	function render() {
		var dismissable = dialog.dismissable;
		var close:Void->Void = dismissable ? () -> dialog.cancel() : null;
		var baseId = "overlay-dialog-" + dialog.id;
		return
			<Modal id={baseId} open={true} title={dialog.title} size={Size.Sm} onClose={close}>
				<body>
					<if {dialog.kind == DialogKind.Prompt}>
						<TextField
							id={baseId + "-input"}
							value={dialog.input.value}
							placeholder={dialog.placeholder}
							onChange={value -> { dialog.input.value = value; }}
						/>
					</if>
					<if {dialog.message != null && dialog.message != ""}>
						<Text>{dialog.message}</Text>
					</if>
				</body>
				<footer>
					<if {dialog.kind != DialogKind.Alert}>
						<Button id={baseId + "-cancel"} variant={Variant.Secondary} onPress={() -> dialog.cancel()}>{dialog.cancelLabel}</Button>
					</if>
					<Button id={baseId + "-confirm"} variant={dialog.tone} onPress={() -> dialog.confirm()}>{dialog.confirmLabel}</Button>
				</footer>
			</Modal>;
	}
}

private class ToastHost extends View {
	static final css = UiCss.load("nextui/css/components/overlay.module.css");

	@:skipCheck @:attribute var controller:OverlayController;
	@:skipCheck @:attribute var toast:ActiveToast;

	function dismiss(event:Event) {
		controller.dismissToast(toast.id);
	}

	function render()
		<div id={"overlay-toast-" + toast.id} class={css.toast} data-tone={Std.string(toast.tone)} role="status">
			<span class={css.toastMessage}>{toast.message}</span>
			<button
				id={"overlay-toast-" + toast.id + "-close"}
				type="button"
				class={css.toastClose}
				aria-label="Dismiss notification"
				onclick={dismiss}
			>
				<Icon name={IconName.Close} size={Size.Sm} />
			</button>
		</div>;
}
