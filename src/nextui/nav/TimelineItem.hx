package nextui.nav;

import nextui.IconName;
import nextui.Tone;

/** Descriptor for one Timeline entry. */
class TimelineItem {
	public var id:String;
	public var title:String;
	public var time:String;
	public var content:String;
	public var icon:Null<IconName>;
	public var tone:Tone;
	public var active:Bool;

	public function new(id:String, title:String, ?time:String = null, ?content:String = null, ?icon:Null<IconName>, ?tone:Tone = Tone.Default, ?active:Bool = false) {
		this.id = id;
		this.title = title;
		this.time = time;
		this.content = content;
		this.icon = icon;
		this.tone = tone == null ? Tone.Default : tone;
		this.active = active == true;
	}
}
