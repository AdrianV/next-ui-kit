package nextui.overlays;

import nextui.Tone;
import nextui.Variant;
import tink.core.Noise;
import tink.core.Promise;
import tink.core.Promise.PromiseTrigger;
import tink.state.State;

typedef ConfirmOptions = {
	title:String,
	message:String,
	?confirmLabel:String,
	?cancelLabel:String,
	?tone:Variant,
	?dismissable:Bool
}

typedef AlertOptions = {
	title:String,
	message:String,
	?confirmLabel:String,
	?tone:Variant,
	?dismissable:Bool
}

typedef PromptOptions = {
	title:String,
	message:String,
	?initialValue:String,
	?placeholder:String,
	?confirmLabel:String,
	?cancelLabel:String,
	?tone:Variant,
	?dismissable:Bool
}

typedef ToastOptions = {
	?tone:Tone,
	?duration:Float
}

/**
 App-owned overlay state. Create one controller per application, render one
 `OverlayHost` with it, and call the methods from event handlers. Dialog
 promises resolve when their buttons/backdrop/Escape close them.
**/
class OverlayController {
	final dialogs:State<Array<ActiveDialog>>;
	final toasts:State<Array<ActiveToast>>;
	var nextId = 1;

	public function new() {
		dialogs = new State<Array<ActiveDialog>>([]);
		toasts = new State<Array<ActiveToast>>([]);
	}

	public function activeDialogs():Array<ActiveDialog>
		return dialogs.value;

	public function activeToasts():Array<ActiveToast>
		return toasts.value;

	public function confirm(options:ConfirmOptions):Promise<Bool> {
		var trigger:PromiseTrigger<Bool> = Promise.trigger();
		var id = nextId++;
		function finish(value:Bool) {
			removeDialog(id);
			trigger.resolve(value);
		}
		addDialog(new ActiveDialog(
			id,
			DialogKind.Confirm,
			options.title,
			options.message,
			options.confirmLabel == null ? "OK" : options.confirmLabel,
			options.cancelLabel == null ? "Cancel" : options.cancelLabel,
			options.tone == null ? Variant.Primary : options.tone,
			null,
			null,
			options.dismissable == null ? true : options.dismissable,
			() -> finish(true),
			() -> finish(false)
		));
		return trigger.asPromise();
	}

	public function alert(options:AlertOptions):Promise<Noise> {
		var trigger:PromiseTrigger<Noise> = Promise.trigger();
		var id = nextId++;
		function finish() {
			removeDialog(id);
			trigger.resolve(Noise);
		}
		addDialog(new ActiveDialog(
			id,
			DialogKind.Alert,
			options.title,
			options.message,
			options.confirmLabel == null ? "OK" : options.confirmLabel,
			"",
			options.tone == null ? Variant.Primary : options.tone,
			null,
			null,
			options.dismissable == null ? true : options.dismissable,
			finish,
			finish
		));
		return trigger.asPromise();
	}

	public function prompt(options:PromptOptions):Promise<Null<String>> {
		var trigger:PromiseTrigger<Null<String>> = Promise.trigger();
		var id = nextId++;
		var input = new State<String>(options.initialValue == null ? "" : options.initialValue);
		function finish(value:Null<String>) {
			removeDialog(id);
			trigger.resolve(value);
		}
		addDialog(new ActiveDialog(
			id,
			DialogKind.Prompt,
			options.title,
			options.message,
			options.confirmLabel == null ? "OK" : options.confirmLabel,
			options.cancelLabel == null ? "Cancel" : options.cancelLabel,
			options.tone == null ? Variant.Primary : options.tone,
			input,
			options.placeholder == null ? "" : options.placeholder,
			options.dismissable == null ? true : options.dismissable,
			() -> finish(input.value),
			() -> finish(null)
		));
		return trigger.asPromise();
	}

	public function toast(message:String, ?options:ToastOptions):ActiveToast {
		var tone = options != null && options.tone != null ? options.tone : Tone.Default;
		var duration = options != null && options.duration != null ? options.duration : 3.0;
		var toast = new ActiveToast(nextId++, message, tone);
		var next = toasts.value.copy();
		next.push(toast);
		toasts.value = next;
		if (duration > 0) {
			var id = toast.id;
			haxe.Timer.delay(() -> dismissToast(id), Std.int(duration * 1000));
		}
		return toast;
	}

	public function dismissToast(id:Int):Void {
		var changed = false;
		var next = [];
		for (toast in toasts.value) {
			if (toast.id == id) changed = true else next.push(toast);
		}
		if (changed) toasts.value = next;
	}

	function addDialog(dialog:ActiveDialog):Void {
		var next = dialogs.value.copy();
		next.push(dialog);
		dialogs.value = next;
	}

	function removeDialog(id:Int):Void {
		var changed = false;
		var next = [];
		for (dialog in dialogs.value) {
			if (dialog.id == id) changed = true else next.push(dialog);
		}
		if (changed) dialogs.value = next;
	}
}
