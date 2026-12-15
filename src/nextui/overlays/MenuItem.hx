package nextui.overlays;

import nextui.IconName;
import nextui.Tone;

/** One entry of a `Menu`; use `MenuItem.divider()` for a separator. */
class MenuItem {
	public final id:String;
	public final label:String;
	public final onPress:Void->Void;
	public final icon:IconName;
	public final disabled:Bool;
	public final tone:Tone;
	public final separator:Bool;

	public function new(label:String, onPress:Void->Void = null, ?id:String, ?icon:IconName, disabled:Bool = false, tone:Tone = Tone.Default, separator:Bool = false) {
		this.label = label;
		this.onPress = onPress;
		this.id = id;
		this.icon = icon;
		this.disabled = disabled;
		this.tone = tone;
		this.separator = separator;
	}

	public static function divider():MenuItem
		return new MenuItem("", null, null, null, false, Tone.Default, true);
}
