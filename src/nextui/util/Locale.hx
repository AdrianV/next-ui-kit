package nextui.util;

/**
 Locale-aware number, money and percent formatting/parsing.

 Percent values are in percent points (12.5 means 12.5%).
**/
class Locale {
	public var code(default, null):String;
	public var decimalSeparator(default, null):String;
	public var thousandsSeparator(default, null):String;
	public var currencySymbol(default, null):String;
	public var currencySuffix(default, null):Bool;

	public function new(code:String, ?decimalSeparator:String, ?thousandsSeparator:String, ?currencySymbol:String, ?currencySuffix:Bool) {
		this.code = code;
		this.decimalSeparator = decimalSeparator ?? ".";
		this.thousandsSeparator = thousandsSeparator ?? ",";
		this.currencySymbol = currencySymbol ?? "$";
		this.currencySuffix = currencySuffix ?? false;
	}

	public static final English = new Locale("en", ".", ",", "$", false);
	public static final German = new Locale("de", ",", ".", "€", true);
	public static final French = new Locale("fr", ",", " ", "€", true);

	public function formatNumber(value:Null<Float>, ?decimals:Int, ?grouping:Bool = true):String {
		if (value == null || Math.isNaN(value) || !Math.isFinite(value)) return "";
		var digits = decimals ?? 2;
		if (digits < 0) digits = 0;
		var negative = value < 0;
		var factor = Math.pow(10, digits);
		var scaled = Math.round(Math.abs(value) * factor);
		var integerValue = Math.floor(scaled / factor);
		var fractionValue = scaled - integerValue * factor;
		var integer = Std.string(integerValue);
		if (integer.length > 0 && integer.indexOf(".") >= 0) integer = integer.split(".")[0];
		var fraction = digits > 0 ? StringTools.lpad(Std.string(Math.round(fractionValue)), "0", digits) : "";
		if (grouping != false) integer = group(integer);
		var out = fraction.length > 0 ? integer + decimalSeparator + fraction : integer;
		return negative ? "-" + out : out;
	}

	function group(digits:String):String {
		var out = "";
		var count = 0;
		for (i in 0...digits.length) {
			var index = digits.length - 1 - i;
			if (count > 0 && count % 3 == 0) out = thousandsSeparator + out;
			out = digits.charAt(index) + out;
			count++;
		}
		return out;
	}

	public function parseNumber(text:String):Null<Float> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		if (s.length == 0) return null;
		if (thousandsSeparator.length > 0) s = StringTools.replace(s, thousandsSeparator, "");
		if (decimalSeparator != ".") s = StringTools.replace(s, decimalSeparator, ".");
		if (!~/^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$/.match(s)) return null;
		var value = Std.parseFloat(s);
		return Math.isNaN(value) || !Math.isFinite(value) ? null : value;
	}

	public function formatMoney(value:Null<Float>, ?currency:String, ?decimals:Int = 2):String {
		if (value == null || Math.isNaN(value) || !Math.isFinite(value)) return "";
		var symbol = currency ?? currencySymbol;
		var amount = formatNumber(value, decimals, true);
		return currencySuffix ? amount + " " + symbol : symbol + " " + amount;
	}

	public function parseMoney(text:String):Null<Float> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		if (currencySymbol.length > 0) s = StringTools.replace(s, currencySymbol, "");
		s = StringTools.replace(s, "$", "");
		s = StringTools.replace(s, "€", "");
		s = StringTools.replace(s, "£", "");
		s = StringTools.trim(s);
		return parseNumber(s);
	}

	public function formatPercent(value:Null<Float>, ?decimals:Int = 1):String {
		if (value == null || Math.isNaN(value) || !Math.isFinite(value)) return "";
		return formatNumber(value, decimals, false) + "%";
	}

	public function parsePercent(text:String):Null<Float> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		s = StringTools.replace(s, "%", "");
		s = StringTools.trim(s);
		return parseNumber(s);
	}
}
