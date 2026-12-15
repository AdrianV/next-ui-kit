package nextui.overlays;

import nextui.Variant;
import tink.state.State;

/** One dialog currently displayed by an `OverlayHost`. */
class ActiveDialog {
	public final id:Int;
	public final kind:DialogKind;
	public final title:String;
	public final message:String;
	public final confirmLabel:String;
	public final cancelLabel:String;
	public final tone:Variant;
	public final input:State<String>;
	public final placeholder:String;
	public final dismissable:Bool;
	final confirmAction:Void->Void;
	final cancelAction:Void->Void;

	public function new(id:Int, kind:DialogKind, title:String, message:String, confirmLabel:String, cancelLabel:String,
			tone:Variant, input:State<String>, placeholder:String, dismissable:Bool,
			confirmAction:Void->Void, cancelAction:Void->Void) {
		this.id = id;
		this.kind = kind;
		this.title = title;
		this.message = message;
		this.confirmLabel = confirmLabel;
		this.cancelLabel = cancelLabel;
		this.tone = tone;
		this.input = input;
		this.placeholder = placeholder;
		this.dismissable = dismissable;
		this.confirmAction = confirmAction;
		this.cancelAction = cancelAction;
	}

	public function confirm():Void
		confirmAction();

	public function cancel():Void
		cancelAction();
}
