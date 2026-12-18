package kit;

import coconut.ui.View;
import nextui.Tone;
import nextui.feedback.Badge;

class StatusBadge extends View {
	@:skipCheck @:attribute var row:OrderRow;

	function render() {
		var tone = switch row.status {
			case "Paid": Tone.Success;
			case "Open": Tone.Warning;
			default: Tone.Danger;
		};
		return <Badge id={"status-" + row.id} tone={tone}>{row.status}</Badge>;
	}
}
