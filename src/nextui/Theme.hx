package nextui;

/**
 Theme selection for the token themes in `tokens.css`.

 `System` follows the host's `prefers-color-scheme` preference (no
 `data-theme` attribute). `Light` and `Dark` force a theme on the document
 root with `data-theme="light"` / `data-theme="dark"`.
**/
enum abstract Theme(String) from String to String {
	var System = "system";
	var Light = "light";
	var Dark = "dark";
}
