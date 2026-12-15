package nextui.nav;

enum abstract ToolbarItemKind(String) from String to String {
	var Button = "button";
	var Toggle = "toggle";
	var Menu = "menu";
	var Separator = "separator";
	var Spacer = "spacer";
}
