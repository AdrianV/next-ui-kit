package nextui.util;

/**
 Locale-aware number, money, percent, date and time formatting/parsing.

 Covers the US and major European locales. Numbers use the locale's decimal
 and thousands separators (space-grouping locales use a regular space and
 accept NBSP/narrow NBSP on input; Swiss accepts straight or typographic
 apostrophes). Dates and times use per-locale patterns; the model value stays
 ISO ("YYYY-MM-DD", "HH:mm", "YYYY-MM-DDTHH:mm"), while inputs display and
 parse the locale form and also accept ISO text as a fallback.

 Percent values are in percent points (12.5 means 12.5%).
**/
class Locale {
	public var code(default, null):String;
	public var language(default, null):String;
	public var name(default, null):String;
	public var decimalSeparator(default, null):String;
	public var thousandsSeparator(default, null):String;
	public var currencySymbol(default, null):String;
	public var currencySuffix(default, null):Bool;
	/** Date display/parse pattern using YYYY, MM, DD. */
	public var datePattern(default, null):String;
	/** Time display/parse pattern using HH (24h), hh (12h), mm and A (AM/PM). */
	public var timePattern(default, null):String;
	/** 0 = Sunday, 1 = Monday. */
	public var firstDayOfWeek(default, null):Int;
	public var hour12(default, null):Bool;
	/** Twelve localized month names, January first. */
	public var months(default, null):Array<String>;
	/** Seven localized short weekday names, Monday first. */
	public var weekdaysShort(default, null):Array<String>;
	public var amLabel(default, null):String;
	public var pmLabel(default, null):String;
	public var hourLabel(default, null):String;
	public var minuteLabel(default, null):String;
	public var todayLabel(default, null):String;
	public var nowLabel(default, null):String;
	public var clearLabel(default, null):String;
	public var applyLabel(default, null):String;
	public var chooseLabel(default, null):String;
	public var previousMonthLabel(default, null):String;
	public var nextMonthLabel(default, null):String;

	public function new(code:String, ?decimalSeparator:String = ".", ?thousandsSeparator:String = ",", ?currencySymbol:String = "$", ?currencySuffix:Bool = false,
			?datePattern:String = "MM/DD/YYYY", ?timePattern:String = "HH:mm", ?firstDayOfWeek:Int = 1,
			?months:Array<String> = null, ?weekdaysShort:Array<String> = null, ?name:String = null,
			?amLabel:String = "AM", ?pmLabel:String = "PM") {
		this.code = code;
		this.language = code.split("-")[0];
		this.name = name ?? code;
		var labels = LABELS.get(this.language) ?? LABELS.get("en");
		this.hourLabel = labels[0];
		this.minuteLabel = labels[1];
		this.todayLabel = labels[2];
		this.nowLabel = labels[3];
		this.clearLabel = labels[4];
		this.applyLabel = labels[5];
		this.chooseLabel = labels[6];
		this.previousMonthLabel = labels[7];
		this.nextMonthLabel = labels[8];
		this.decimalSeparator = decimalSeparator ?? ".";
		this.thousandsSeparator = thousandsSeparator ?? ",";
		this.currencySymbol = currencySymbol ?? "$";
		this.currencySuffix = currencySuffix ?? false;
		this.datePattern = datePattern ?? "MM/DD/YYYY";
		this.timePattern = timePattern ?? "HH:mm";
		this.firstDayOfWeek = firstDayOfWeek ?? 1;
		this.hour12 = timePattern != null && timePattern.indexOf("A") >= 0;
		this.months = months ?? EN_MONTHS;
		this.weekdaysShort = weekdaysShort ?? EN_WEEKDAYS;
		this.amLabel = amLabel ?? "AM";
		this.pmLabel = pmLabel ?? "PM";
	}

	// ---- month / weekday names (Monday-first weekday arrays) ----

	static final EN_MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
	static final EN_WEEKDAYS = ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
	static final DE_MONTHS = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli", "August", "September", "Oktober", "November", "Dezember"];
	static final DE_WEEKDAYS = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"];
	static final FR_MONTHS = ["janvier", "février", "mars", "avril", "mai", "juin", "juillet", "août", "septembre", "octobre", "novembre", "décembre"];
	static final FR_WEEKDAYS = ["Lu", "Ma", "Me", "Je", "Ve", "Sa", "Di"];
	static final ES_MONTHS = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"];
	static final ES_WEEKDAYS = ["Lu", "Ma", "Mi", "Ju", "Vi", "Sá", "Do"];
	static final IT_MONTHS = ["gennaio", "febbraio", "marzo", "aprile", "maggio", "giugno", "luglio", "agosto", "settembre", "ottobre", "novembre", "dicembre"];
	static final IT_WEEKDAYS = ["Lu", "Ma", "Me", "Gi", "Ve", "Sa", "Do"];
	static final NL_MONTHS = ["januari", "februari", "maart", "april", "mei", "juni", "juli", "augustus", "september", "oktober", "november", "december"];
	static final NL_WEEKDAYS = ["Ma", "Di", "Wo", "Do", "Vr", "Za", "Zo"];
	static final PT_MONTHS = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro", "outubro", "novembro", "dezembro"];
	static final PT_WEEKDAYS = ["Seg", "Ter", "Qua", "Qui", "Sex", "Sáb", "Dom"];
	static final PL_MONTHS = ["styczeń", "luty", "marzec", "kwiecień", "maj", "czerwiec", "lipiec", "sierpień", "wrzesień", "październik", "listopad", "grudzień"];
	static final PL_WEEKDAYS = ["Pn", "Wt", "Śr", "Cz", "Pt", "So", "Nd"];
	static final SV_MONTHS = ["januari", "februari", "mars", "april", "maj", "juni", "juli", "augusti", "september", "oktober", "november", "december"];
	static final SV_WEEKDAYS = ["Mån", "Tis", "Ons", "Tor", "Fre", "Lör", "Sön"];
	static final NB_MONTHS = ["januar", "februar", "mars", "april", "mai", "juni", "juli", "august", "september", "oktober", "november", "desember"];
	static final NB_WEEKDAYS = ["Man", "Tir", "Ons", "Tor", "Fre", "Lør", "Søn"];
	static final DA_MONTHS = ["januar", "februar", "marts", "april", "maj", "juni", "juli", "august", "september", "oktober", "november", "december"];
	static final DA_WEEKDAYS = ["Man", "Tir", "Ons", "Tor", "Fre", "Lør", "Søn"];
	static final FI_MONTHS = ["tammikuu", "helmikuu", "maaliskuu", "huhtikuu", "toukokuu", "kesäkuu", "heinäkuu", "elokuu", "syyskuu", "lokakuu", "marraskuu", "joulukuu"];
	static final FI_WEEKDAYS = ["Ma", "Ti", "Ke", "To", "Pe", "La", "Su"];
	static final CS_MONTHS = ["leden", "únor", "březen", "duben", "květen", "červen", "červenec", "srpen", "září", "říjen", "listopad", "prosinec"];
	static final CS_WEEKDAYS = ["Po", "Út", "St", "Čt", "Pá", "So", "Ne"];
	static final HU_MONTHS = ["január", "február", "március", "április", "május", "június", "július", "augusztus", "szeptember", "október", "november", "december"];
	static final HU_WEEKDAYS = ["Hé", "Ke", "Sze", "Cs", "Pé", "Szo", "Va"];
	static final RO_MONTHS = ["ianuarie", "februarie", "martie", "aprilie", "mai", "iunie", "iulie", "august", "septembrie", "octombrie", "noiembrie", "decembrie"];
	static final RO_WEEKDAYS = ["Lu", "Ma", "Mi", "Jo", "Vi", "Sâ", "Du"];
	static final EL_MONTHS = ["Ιανουάριος", "Φεβρουάριος", "Μάρτιος", "Απρίλιος", "Μάιος", "Ιούνιος", "Ιούλιος", "Αύγουστος", "Σεπτέμβριος", "Οκτώβριος", "Νοέμβριος", "Δεκέμβριος"];
	static final EL_WEEKDAYS = ["Δε", "Τρ", "Τε", "Πέ", "Πα", "Σά", "Κυ"];
	static final TR_MONTHS = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"];
	static final TR_WEEKDAYS = ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"];

	// picker chrome labels: hour, minute, today, now, clear, apply, choose, previous month, next month
	static final LABELS:Map<String, Array<String>> = [
		"en" => ["Hour", "Minute", "Today", "Now", "Clear", "Apply", "Choose", "Previous month", "Next month"],
		"de" => ["Stunde", "Minute", "Heute", "Jetzt", "Leeren", "Anwenden", "Auswählen", "Vorheriger Monat", "Nächster Monat"],
		"fr" => ["Heure", "Minute", "Aujourd'hui", "Maintenant", "Effacer", "Appliquer", "Choisir", "Mois précédent", "Mois suivant"],
		"es" => ["Hora", "Minuto", "Hoy", "Ahora", "Borrar", "Aplicar", "Elegir", "Mes anterior", "Mes siguiente"],
		"it" => ["Ora", "Minuto", "Oggi", "Adesso", "Cancella", "Applica", "Scegli", "Mese precedente", "Mese successivo"],
		"nl" => ["Uur", "Minuut", "Vandaag", "Nu", "Wissen", "Toepassen", "Kiezen", "Vorige maand", "Volgende maand"],
		"pt" => ["Hora", "Minuto", "Hoje", "Agora", "Limpar", "Aplicar", "Escolher", "Mês anterior", "Próximo mês"],
		"pl" => ["Godzina", "Minuta", "Dzisiaj", "Teraz", "Wyczyść", "Zastosuj", "Wybierz", "Poprzedni miesiąc", "Następny miesiąc"],
		"sv" => ["Timme", "Minut", "Idag", "Nu", "Rensa", "Tillämpa", "Välj", "Föregående månad", "Nästa månad"],
		"nb" => ["Time", "Minutt", "I dag", "Nå", "Tøm", "Bruk", "Velg", "Forrige måned", "Neste måned"],
		"da" => ["Time", "Minut", "I dag", "Nu", "Ryd", "Anvend", "Vælg", "Forrige måned", "Næste måned"],
		"fi" => ["Tunti", "Minuutti", "Tänään", "Nyt", "Tyhjennä", "Käytä", "Valitse", "Edellinen kuukausi", "Seuraava kuukausi"],
		"cs" => ["Hodina", "Minuta", "Dnes", "Nyní", "Vymazat", "Použít", "Vybrat", "Předchozí měsíc", "Následující měsíc"],
		"hu" => ["Óra", "Perc", "Ma", "Most", "Törlés", "Alkalmaz", "Választás", "Előző hónap", "Következő hónap"],
		"ro" => ["Oră", "Minut", "Astăzi", "Acum", "Șterge", "Aplică", "Alege", "Luna anterioară", "Luna următoare"],
		"el" => ["Ώρα", "Λεπτό", "Σήμερα", "Τώρα", "Καθαρισμός", "Εφαρμογή", "Επιλογή", "Προηγούμενος μήνας", "Επόμενος μήνας"],
		"tr" => ["Saat", "Dakika", "Bugün", "Şimdi", "Temizle", "Uygula", "Seç", "Önceki ay", "Sonraki ay"]
	];

	// ---- presets ----

	/** US English (default). */
	public static final English = new Locale("en-US", ".", ",", "$", false, "MM/DD/YYYY", "hh:mm A", 0, EN_MONTHS, EN_WEEKDAYS, "English (United States)");
	public static final EnglishUS = English;
	public static final EnglishGB = new Locale("en-GB", ".", ",", "£", false, "DD/MM/YYYY", "HH:mm", 1, EN_MONTHS, EN_WEEKDAYS, "English (United Kingdom)");
	public static final German = new Locale("de-DE", ",", ".", "€", true, "DD.MM.YYYY", "HH:mm", 1, DE_MONTHS, DE_WEEKDAYS, "Deutsch (Deutschland)");
	public static final GermanAT = new Locale("de-AT", ",", ".", "€", true, "DD.MM.YYYY", "HH:mm", 1, DE_MONTHS, DE_WEEKDAYS, "Deutsch (Österreich)");
	public static final GermanCH = new Locale("de-CH", ".", "'", "CHF", true, "DD.MM.YYYY", "HH:mm", 1, DE_MONTHS, DE_WEEKDAYS, "Deutsch (Schweiz)");
	public static final French = new Locale("fr-FR", ",", " ", "€", true, "DD/MM/YYYY", "HH:mm", 1, FR_MONTHS, FR_WEEKDAYS, "Français (France)");
	public static final FrenchCH = new Locale("fr-CH", ".", "'", "CHF", true, "DD.MM.YYYY", "HH:mm", 1, FR_MONTHS, FR_WEEKDAYS, "Français (Suisse)");
	public static final Spanish = new Locale("es-ES", ",", ".", "€", true, "DD/MM/YYYY", "HH:mm", 1, ES_MONTHS, ES_WEEKDAYS, "Español (España)");
	public static final Italian = new Locale("it-IT", ",", ".", "€", true, "DD/MM/YYYY", "HH:mm", 1, IT_MONTHS, IT_WEEKDAYS, "Italiano (Italia)");
	public static final Dutch = new Locale("nl-NL", ",", ".", "€", false, "DD-MM-YYYY", "HH:mm", 1, NL_MONTHS, NL_WEEKDAYS, "Nederlands (Nederland)");
	public static final Portuguese = new Locale("pt-PT", ",", " ", "€", true, "DD/MM/YYYY", "HH:mm", 1, PT_MONTHS, PT_WEEKDAYS, "Português (Portugal)");
	public static final Polish = new Locale("pl-PL", ",", " ", "zł", true, "DD.MM.YYYY", "HH:mm", 1, PL_MONTHS, PL_WEEKDAYS, "Polski (Polska)");
	public static final Swedish = new Locale("sv-SE", ",", " ", "kr", true, "YYYY-MM-DD", "HH:mm", 1, SV_MONTHS, SV_WEEKDAYS, "Svenska (Sverige)");
	public static final Norwegian = new Locale("nb-NO", ",", " ", "kr", true, "DD.MM.YYYY", "HH:mm", 1, NB_MONTHS, NB_WEEKDAYS, "Norsk bokmål (Norge)");
	public static final Danish = new Locale("da-DK", ",", ".", "kr", true, "DD-MM-YYYY", "HH:mm", 1, DA_MONTHS, DA_WEEKDAYS, "Dansk (Danmark)");
	public static final Finnish = new Locale("fi-FI", ",", " ", "€", true, "DD.MM.YYYY", "HH:mm", 1, FI_MONTHS, FI_WEEKDAYS, "Suomi (Suomi)");
	public static final Czech = new Locale("cs-CZ", ",", " ", "Kč", true, "DD.MM.YYYY", "HH:mm", 1, CS_MONTHS, CS_WEEKDAYS, "Čeština (Česko)");
	public static final Hungarian = new Locale("hu-HU", ",", " ", "Ft", true, "YYYY.MM.DD.", "HH:mm", 1, HU_MONTHS, HU_WEEKDAYS, "Magyar (Magyarország)");
	public static final Romanian = new Locale("ro-RO", ",", ".", "lei", true, "DD.MM.YYYY", "HH:mm", 1, RO_MONTHS, RO_WEEKDAYS, "Română (România)");
	public static final Greek = new Locale("el-GR", ",", ".", "€", true, "DD/MM/YYYY", "HH:mm", 1, EL_MONTHS, EL_WEEKDAYS, "Ελληνικά (Ελλάδα)");
	public static final Turkish = new Locale("tr-TR", ",", ".", "₺", true, "DD.MM.YYYY", "HH:mm", 1, TR_MONTHS, TR_WEEKDAYS, "Türkçe (Türkiye)");

	static final ALL:Array<Locale> = [
		English, EnglishGB, German, GermanAT, GermanCH, French, FrenchCH, Spanish, Italian, Dutch, Portuguese,
		Polish, Swedish, Norwegian, Danish, Finnish, Czech, Hungarian, Romanian, Greek, Turkish
	];

	static final LANGUAGE_DEFAULTS:Map<String, Locale> = [
		"en" => English, "de" => German, "fr" => French, "es" => Spanish, "it" => Italian, "nl" => Dutch,
		"pt" => Portuguese, "pl" => Polish, "sv" => Swedish, "nb" => Norwegian, "no" => Norwegian,
		"da" => Danish, "fi" => Finnish, "cs" => Czech, "hu" => Hungarian, "ro" => Romanian,
		"el" => Greek, "tr" => Turkish
	];

	/** All supported locales, in display order (US, UK, then Europe). */
	public static function all():Array<Locale>
		return ALL.copy();

	/** Finds a locale by BCP-47-ish code ("de-DE", "de_AT", "en", "nb", "no"). Returns null when unknown. */
	public static function forCode(code:String):Null<Locale> {
		if (code == null) return null;
		var tag = StringTools.trim(code).toLowerCase().split("_").join("-");
		if (tag.length == 0) return null;
		if (tag == "uk") tag = "en-gb";
		for (locale in ALL) if (locale.code.toLowerCase() == tag) return locale;
		var language = tag.split("-")[0];
		return LANGUAGE_DEFAULTS.get(language);
	}

	public function monthName(month:Int):String {
		if (month < 0) month = 0;
		if (month >= months.length) month = months.length - 1;
		return months[month];
	}

	/** Short weekday labels ordered for this locale's first day of the week. */
	public function weekdayLabels():Array<String> {
		var out:Array<String> = [];
		var count = weekdaysShort.length;
		for (i in 0...count) {
			var index = firstDayOfWeek == 0 ? (i + 6) % 7 : i;
			out.push(weekdaysShort[index]);
		}
		return out;
	}

	// ---- number / money / percent ----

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
		if (thousandsSeparator == null || thousandsSeparator.length == 0) return digits;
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
		var s = normalizeInput(text);
		if (s.length == 0) return null;
		if (thousandsSeparator.length > 0) s = StringTools.replace(s, thousandsSeparator, "");
		if (decimalSeparator != ".") s = StringTools.replace(s, decimalSeparator, ".");
		if (!~/^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$/.match(s)) return null;
		var value = Std.parseFloat(s);
		return Math.isNaN(value) || !Math.isFinite(value) ? null : value;
	}

	/** Normalize whitespace variants, typographic apostrophes and Unicode minus signs before parsing. */
	static function normalizeInput(text:String):String {
		var s = StringTools.trim(text);
		var nbsp = String.fromCharCode(0xA0);
		var narrowNbsp = String.fromCharCode(0x202F);
		var thinSpace = String.fromCharCode(0x2009);
		var typographicApostrophe = String.fromCharCode(0x2019);
		var minus = String.fromCharCode(0x2212);
		s = StringTools.replace(s, nbsp, " ");
		s = StringTools.replace(s, narrowNbsp, " ");
		s = StringTools.replace(s, thinSpace, " ");
		s = StringTools.replace(s, typographicApostrophe, "'");
		s = StringTools.replace(s, minus, "-");
		return StringTools.trim(s);
	}

	public function formatMoney(value:Null<Float>, ?currency:String, ?decimals:Int = 2):String {
		if (value == null || Math.isNaN(value) || !Math.isFinite(value)) return "";
		var symbol = currency ?? currencySymbol;
		var amount = formatNumber(value, decimals, true);
		if (symbol == null || symbol.length == 0) return amount;
		return currencySuffix ? amount + " " + symbol : symbol + " " + amount;
	}

	public function parseMoney(text:String, ?currency:String):Null<Float> {
		if (text == null) return null;
		var s = normalizeInput(text);
		var tokens:Array<String> = [];
		if (currency != null && currency.length > 0) tokens.push(currency);
		if (currencySymbol != null && currencySymbol.length > 0) tokens.push(currencySymbol);
		for (token in ["CHF", "zł", "Kč", "Ft", "lei", "kr", "R$", "$", "€", "£", "¥", "₺"]) tokens.push(token);
		// longest first so "CHF" is removed before shorter symbols
		tokens.sort((a, b) -> b.length - a.length);
		for (token in tokens) {
			if (token.length > 0) s = StringTools.replace(s, token, "");
		}
		return parseNumber(s);
	}

	public function formatPercent(value:Null<Float>, ?decimals:Int = 1):String {
		if (value == null || Math.isNaN(value) || !Math.isFinite(value)) return "";
		return formatNumber(value, decimals, false) + "%";
	}

	public function parsePercent(text:String):Null<Float> {
		if (text == null) return null;
		var s = StringTools.replace(normalizeInput(text), "%", "");
		s = StringTools.trim(s);
		return parseNumber(s);
	}

	// ---- date / time ----

	static function pad2(value:Int):String
		return value < 10 ? "0" + value : Std.string(value);

	static function pad4(value:Int):String {
		var s = Std.string(value);
		while (s.length < 4) s = "0" + s;
		return s;
	}

	static function escapeRegex(ch:String):String {
		var special = ".\\+*?[^]$(){}=!<>|:-/";
		return special.indexOf(ch) >= 0 ? "\\" + ch : ch;
	}

	static function compilePattern(pattern:String):{regex:EReg, fields:Array<String>} {
		var body = "^";
		var fields:Array<String> = [];
		var i = 0;
		while (i < pattern.length) {
			var rest = pattern.substr(i);
			if (StringTools.startsWith(rest, "YYYY")) { body += "(\\d{4})"; fields.push("YYYY"); i += 4; }
			else if (StringTools.startsWith(rest, "MM")) { body += "(\\d{1,2})"; fields.push("MM"); i += 2; }
			else if (StringTools.startsWith(rest, "DD")) { body += "(\\d{1,2})"; fields.push("DD"); i += 2; }
			else if (StringTools.startsWith(rest, "HH")) { body += "(\\d{1,2})"; fields.push("HH"); i += 2; }
			else if (StringTools.startsWith(rest, "hh")) { body += "(\\d{1,2})"; fields.push("hh"); i += 2; }
			else if (StringTools.startsWith(rest, "mm")) { body += "(\\d{1,2})"; fields.push("mm"); i += 2; }
			else if (StringTools.startsWith(rest, "A")) { body += "(AM|PM)"; fields.push("A"); i += 1; }
			else {
				var ch = pattern.charAt(i);
				body += ch == " " ? "\\s+" : escapeRegex(ch);
				i++;
			}
		}
		body += "$";
		return {regex: new EReg(body, "i"), fields: fields};
	}

	static function validDate(year:Int, month:Int, day:Int):Bool {
		if (year < 1 || year > 9999 || month < 1 || month > 12 || day < 1) return false;
		return day <= TemporalMath.daysInMonth(year, month - 1);
	}

	static function isValidTime(hour:Int, minute:Int):Bool
		return hour >= 0 && hour < 24 && minute >= 0 && minute < 60;

	function parseIsoDate(value:String):Null<{year:Int, month:Int, day:Int}> {
		if (value == null) return null;
		var s = StringTools.trim(value);
		if (s.length < 10) return null;
		var head = s.substring(0, 10);
		var re = ~/^(\d{4})-(\d{2})-(\d{2})$/;
		if (!re.match(head)) return null;
		var year = Std.parseInt(re.matched(1));
		var month = Std.parseInt(re.matched(2));
		var day = Std.parseInt(re.matched(3));
		if (year == null || month == null || day == null || !validDate(year, month, day)) return null;
		return {year: year, month: month, day: day};
	}

	function parseIsoTime(value:String):Null<{hour:Int, minute:Int}> {
		if (value == null) return null;
		var s = StringTools.trim(value);
		var t = s.indexOf("T");
		if (t >= 0) s = s.substring(t + 1);
		var re = ~/^(\d{1,2}):(\d{2})(?::\d{2})?$/;
		if (!re.match(s)) return null;
		var hour = Std.parseInt(re.matched(1));
		var minute = Std.parseInt(re.matched(2));
		if (hour == null || minute == null || !isValidTime(hour, minute)) return null;
		return {hour: hour, minute: minute};
	}

	/** Parses ISO ("YYYY-MM-DD") or the locale pattern; returns ISO or null. */
	public function parseDate(text:String):Null<String> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		if (s.length == 0) return null;
		var iso = parseIsoDate(s);
		if (iso != null && ~/^\d{4}-\d{2}-\d{2}$/.match(s)) return TemporalMath.formatDate(iso.year, iso.month - 1, iso.day);
		var compiled = compilePattern(datePattern);
		if (compiled.regex.match(s)) {
			var year:Null<Int> = null, month:Null<Int> = null, day:Null<Int> = null;
			for (i in 0...compiled.fields.length) {
				var raw = compiled.regex.matched(i + 1);
				switch compiled.fields[i] {
					case "YYYY": year = Std.parseInt(raw);
					case "MM": month = Std.parseInt(raw);
					case "DD": day = Std.parseInt(raw);
					default:
				}
			}
			if (year != null && month != null && day != null && validDate(year, month, day)) return TemporalMath.formatDate(year, month - 1, day);
		}
		var isoOnly = parseIsoDate(s);
		if (isoOnly != null) return TemporalMath.formatDate(isoOnly.year, isoOnly.month - 1, isoOnly.day);
		return null;
	}

	/** Formats an ISO date/time/date-time value's date part; invalid/unknown text is returned unchanged. */
	public function formatDate(value:String):String {
		if (value == null || value == "") return "";
		var parts = parseIsoDate(value);
		if (parts == null) return value;
		var out = datePattern;
		out = StringTools.replace(out, "YYYY", pad4(parts.year));
		out = StringTools.replace(out, "MM", pad2(parts.month));
		out = StringTools.replace(out, "DD", pad2(parts.day));
		return out;
	}

	/** Formats a 24-hour "HH:mm" value (or an ISO datetime's time part) using the locale pattern. */
	public function formatTime(value:String):String {
		if (value == null || value == "") return "";
		var parts = parseIsoTime(value);
		if (parts == null) return value;
		return formatTimeParts(parts.hour, parts.minute);
	}

	public function formatTimeParts(hour:Int, minute:Int):String {
		var out = timePattern;
		if (hour12) {
			var h = hour % 12;
			if (h == 0) h = 12;
			out = StringTools.replace(out, "hh", pad2(h));
			out = StringTools.replace(out, "A", hour >= 12 ? pmLabel : amLabel);
		} else {
			out = StringTools.replace(out, "HH", pad2(hour));
		}
		out = StringTools.replace(out, "mm", pad2(minute));
		return out;
	}

	/** Parses ISO ("HH:mm") or the locale time pattern; returns "HH:mm" or null. */
	public function parseTime(text:String):Null<String> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		if (s.length == 0) return null;
		var compiled = compilePattern(timePattern);
		if (compiled.regex.match(s)) {
			var hour:Null<Int> = null, minute:Null<Int> = null;
			var period:Null<String> = null;
			for (i in 0...compiled.fields.length) {
				var raw = compiled.regex.matched(i + 1);
				switch compiled.fields[i] {
					case "HH": hour = Std.parseInt(raw);
					case "hh": hour = Std.parseInt(raw);
					case "mm": minute = Std.parseInt(raw);
					case "A": period = raw == null ? null : raw.toUpperCase();
					default:
				}
			}
			if (hour != null && minute != null && isValidTime(0, minute)) {
				if (period != null) {
					if (hour >= 1 && hour <= 12) {
						var h24 = hour % 12 + (period == "PM" ? 12 : 0);
						return pad2(h24) + ":" + pad2(minute);
					}
				} else if (hour >= 0 && hour < 24) {
					return pad2(hour) + ":" + pad2(minute);
				}
			}
		}
		// ISO 24h fallback (also lets a 12h locale accept "14:30").
		var iso = parseIsoTime(s);
		if (iso != null) return pad2(iso.hour) + ":" + pad2(iso.minute);
		// Generic AM/PM fallback (also lets a 24h locale accept US-style time).
		var ampm = ~/^(\d{1,2}):(\d{2})\s*(AM|PM)$/i;
		if (ampm.match(s)) {
			var h = Std.parseInt(ampm.matched(1));
			var min = Std.parseInt(ampm.matched(2));
			var pm = ampm.matched(3).toUpperCase() == "PM";
			if (h >= 1 && h <= 12 && min >= 0 && min < 60) {
				var h24 = h % 12 + (pm ? 12 : 0);
				return pad2(h24) + ":" + pad2(min);
			}
		}
		return null;
	}

	/** Formats an ISO date-time ("YYYY-MM-DDTHH:mm") as locale date + space + locale time. */
	public function formatDateTime(value:String):String {
		if (value == null || value == "") return "";
		if (value.indexOf("T") < 0 && value.indexOf(" ") < 0) return formatDate(value);
		var datePart = value.indexOf("T") >= 0 ? value.split("T")[0] : value.split(" ")[0];
		var timePart = value.indexOf("T") >= 0 ? value.substring(value.indexOf("T") + 1) : (value.indexOf(" ") >= 0 ? value.substring(value.indexOf(" ") + 1) : "");
		var date = formatDate(datePart);
		var time = formatTime(timePart);
		return time.length == 0 ? date : date + " " + time;
	}

	/** Parses ISO or locale date + time ("date time"); returns "YYYY-MM-DDTHH:mm" or null. */
	public function parseDateTime(text:String):Null<String> {
		if (text == null) return null;
		var s = StringTools.trim(text);
		if (s.length == 0) return null;
		// ISO datetime (T or space separated, 24h)
		var isoRe = ~/^(\d{4})-(\d{1,2})-(\d{1,2})[T ](\d{1,2}):(\d{2})(?::\d{2})?$/;
		if (isoRe.match(s)) {
			var year = Std.parseInt(isoRe.matched(1)), month = Std.parseInt(isoRe.matched(2)), day = Std.parseInt(isoRe.matched(3));
			var hour = Std.parseInt(isoRe.matched(4)), minute = Std.parseInt(isoRe.matched(5));
			if (year != null && month != null && day != null && hour != null && minute != null && validDate(year, month, day) && isValidTime(hour, minute)) return TemporalMath.formatDate(year, month - 1, day) + "T" + pad2(hour) + ":" + pad2(minute);
		}
		// Locale combined pattern (handles AM/PM with a space).
		var compiled = compilePattern(datePattern + " " + timePattern);
		if (compiled.regex.match(s)) {
			var year:Null<Int> = null, month:Null<Int> = null, day:Null<Int> = null;
			var hour:Null<Int> = null, minute:Null<Int> = null;
			var period:Null<String> = null;
			for (i in 0...compiled.fields.length) {
				var raw = compiled.regex.matched(i + 1);
				switch compiled.fields[i] {
					case "YYYY": year = Std.parseInt(raw);
					case "MM": month = Std.parseInt(raw);
					case "DD": day = Std.parseInt(raw);
					case "HH": hour = Std.parseInt(raw);
					case "hh": hour = Std.parseInt(raw);
					case "mm": minute = Std.parseInt(raw);
					case "A": period = raw == null ? null : raw.toUpperCase();
					default:
				}
			}
			if (year != null && month != null && day != null && hour != null && minute != null && validDate(year, month, day) && isValidTime(0, minute)) {
				if (period != null) {
					if (hour >= 1 && hour <= 12) {
						var h24 = hour % 12 + (period == "PM" ? 12 : 0);
						return TemporalMath.formatDate(year, month - 1, day) + "T" + pad2(h24) + ":" + pad2(minute);
					}
				} else if (hour >= 0 && hour < 24) {
					return TemporalMath.formatDate(year, month - 1, day) + "T" + pad2(hour) + ":" + pad2(minute);
				}
			}
		}
		// Split fallback: date prefix + time suffix (allows 24h input in a 12h locale).
		var parts = s.split(" ");
		for (i in 1...parts.length) {
			var datePart = parts.slice(0, i).join(" ");
			var timePart = parts.slice(i).join(" ");
			var d = parseDate(datePart);
			var t = parseTime(timePart);
			if (d != null && t != null) return d + "T" + t;
		}
		return null;
	}
}
