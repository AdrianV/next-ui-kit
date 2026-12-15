package nextui.overlays;

import nextui.Tone;

/** One notification currently displayed by an `OverlayHost`. */
class ActiveToast {
	public final id:Int;
	public final message:String;
	public final tone:Tone;

	public function new(id:Int, message:String, tone:Tone) {
		this.id = id;
		this.message = message;
		this.tone = tone;
	}
}
