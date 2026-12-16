package nextui.forms;

/** How a panel-based form control presents its options. */
enum abstract Presentation(String) to String {
	var Auto = "auto";
	var Popover = "popover";
	var Sheet = "sheet";
}
