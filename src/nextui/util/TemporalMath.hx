package nextui.util;

/** Calendar math for the temporal picker, kept free of the TemporalKind type names. */
class TemporalMath {
	public static function pad2(value:Int):String
		return value < 10 ? "0" + value : Std.string(value);

	public static function formatDate(year:Int, month:Int, day:Int):String
		return Std.string(year) + "-" + pad2(month + 1) + "-" + pad2(day);

	public static function nowParts():{year:Int, month:Int, day:Int, hour:Int, minute:Int} {
		var now = Date.now();
		return {year: now.getFullYear(), month: now.getMonth(), day: now.getDate(), hour: now.getHours(), minute: now.getMinutes()};
	}

	public static function todayKey():String {
		var now = nowParts();
		return formatDate(now.year, now.month, now.day);
	}

	public static function daysInMonth(year:Int, month:Int):Int
		return DateTools.getMonthDays(new Date(year, month, 1, 0, 0, 0));

	/** Monday = 0 ... Sunday = 6. */
	public static function firstWeekday(year:Int, month:Int):Int {
		var day = new Date(year, month, 1, 0, 0, 0).getDay();
		return (day + 6) % 7;
	}
}
