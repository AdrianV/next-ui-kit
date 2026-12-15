package nextui.forms;

import nextui.forms.FormContext;
import nextui.forms.FormRule;
import tink.core.Promise;

/** Built-in validation rules and constructors for custom (including async) rules. */
class Rules {
	public static function sync(field:String, validate:Dynamic->FormContext->Null<String>):FormRule
		return Sync(field, validate);

	public static function async(field:String, validate:Dynamic->FormContext->Promise<Null<String>>):FormRule
		return Async(field, validate);

	public static function required(field:String, ?message:String):FormRule
		return Sync(field, (value, _) -> isEmpty(value) ? (message ?? "This field is required") : null);

	public static function minLength(field:String, length:Int, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			var s = value == null ? "" : Std.string(value);
			return s.length < length ? (message ?? 'Enter at least $length characters') : null;
		});

	public static function maxLength(field:String, length:Int, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			var s = value == null ? "" : Std.string(value);
			return s.length > length ? (message ?? 'Enter at most $length characters') : null;
		});

	public static function email(field:String, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			if (isEmpty(value)) return null;
			var s = Std.string(value);
			return ~/^[^@\s]+@[^@\s]+\.[^@\s]+$/.match(s) ? null : (message ?? "Enter a valid email address");
		});

	public static function pattern(field:String, regex:EReg, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			if (isEmpty(value)) return null;
			return regex.match(Std.string(value)) ? null : (message ?? "Invalid value");
		});

	public static function min(field:String, minimum:Float, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			if (value == null) return null;
			var n = toNumber(value);
			return n != null && n < minimum ? (message ?? 'Must be at least $minimum') : null;
		});

	public static function max(field:String, maximum:Float, ?message:String):FormRule
		return Sync(field, (value, _) -> {
			if (value == null) return null;
			var n = toNumber(value);
			return n != null && n > maximum ? (message ?? 'Must be at most $maximum') : null;
		});

	public static function custom(field:String, validate:Dynamic->FormContext->Null<String>):FormRule
		return Sync(field, validate);

	public static function customAsync(field:String, validate:Dynamic->FormContext->Promise<Null<String>>):FormRule
		return Async(field, validate);

	public static function isEmpty(value:Dynamic):Bool {
		if (value == null) return true;
		if (Std.isOfType(value, String)) return StringTools.trim(cast value).length == 0;
		if (Std.isOfType(value, Array)) return (cast value : Array<Dynamic>).length == 0;
		return false;
	}

	static function toNumber(value:Dynamic):Null<Float> {
		if (Std.isOfType(value, Float) || Std.isOfType(value, Int)) return cast value;
		if (Std.isOfType(value, String)) {
			var parsed = Std.parseFloat(cast value);
			return Math.isNaN(parsed) ? null : parsed;
		}
		return null;
	}
}
