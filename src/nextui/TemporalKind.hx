package nextui;

enum abstract TemporalKind(String) from String to String {
	var Date = "date";
	var Time = "time";
	var DateTime = "datetime-local";
}
