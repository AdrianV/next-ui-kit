package nextui.util;

/** Joins structural and application class names, skipping empty parts. */
class Classes {
	public static inline function join(base:Null<String>, extra:Null<String>):String {
		if (base == null || base == "") return extra == null ? "" : extra;
		if (extra == null || extra == "") return base;
		return base + " " + extra;
	}

	public static function many(parts:Array<Null<String>>):String {
		var out = [];
		for (p in parts)
			if (p != null && p != "") out.push(p);
		return out.join(" ");
	}
}
