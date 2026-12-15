package nextui.primitives;

import nextui.IconName;

/** Built-in 24x24 icon path data, filled with `currentColor`. */
class Icons {
	public static function path(name:IconName):String
		return switch name {
			case Check: "M9.5 16.2 4.8 11.5 3.4 12.9 9.5 19 20.6 7.9 19.2 6.5z";
			case ChevronDown: "M7.4 8.6 12 13.2l4.6-4.6L18 10l-6 6-6-6z";
			case ChevronRight: "M8.6 16.6 13.2 12 8.6 7.4 10 6l6 6-6 6z";
			case ChevronLeft: "M15.4 7.4 14 6l-6 6 6 6 1.4-1.4L10.8 12z";
			case ChevronUp: "M7.4 15.4 12 10.8l4.6 4.6L18 14l-6-6-6 6z";
			case Close: "M18.3 5.7 12 12l6.3 6.3-1.4 1.4L10.6 13.4 4.3 19.7 2.9 18.3 9.2 12 2.9 5.7 4.3 4.3 10.6 10.6 16.9 4.3z";
			case Plus: "M11 4h2v7h7v2h-7v7h-2v-7H4v-2h7z";
			case Minus: "M4 11h16v2H4z";
			case Search: "M10 3a7 7 0 1 0 4.2 12.6l4.1 4.1 1.4-1.4-4.1-4.1A7 7 0 0 0 10 3zm0 2a5 5 0 1 1 0 10 5 5 0 0 1 0-10z";
			case Menu: "M3 6h18v2H3zM3 11h18v2H3zM3 16h18v2H3z";
			case More: "M4 10h4v4H4zM10 10h4v4h-4zM16 10h4v4h-4z";
			case Info: "M11 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zm0 2a7 7 0 1 1 0 14 7 7 0 0 1 0-14zm-1 2h2v2h-2zm0 4h2v6h-2z";
			case Warning: "M1 21h22L12 2zm12-4h-2v2h2zm0-6h-2v4h2z";
			case Error: "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 2a8 8 0 1 1 0 16 8 8 0 0 1 0-16zm-1 4h2v6h-2zm0 8h2v2h-2z";
			case Success: "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 2a8 8 0 1 1 0 16 8 8 0 0 1 0-16zm3.9 4.6-1.3-1.3-4.8 4.8-1.6-1.6-1.3 1.3 2.9 2.9z";
			case Calendar: "M7 2v2H4a1 1 0 0 0-1 1v15a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1V5a1 1 0 0 0-1-1h-3V2h-2v2H9V2zm11 6v11H6V8zM8 10h3v3H8zm5 0h3v3h-3z";
			case Clock: "M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 2a8 8 0 1 1 0 16 8 8 0 0 1 0-16zm-1 3v6l5 3 1-1.7-4-2.3V7z";
		}
}
