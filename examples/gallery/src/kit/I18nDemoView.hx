package kit;

import coconut.ui.View;
import nextui.Direction;
import nextui.HeadingLevel;
import nextui.Space;
import nextui.forms.DateField;
import nextui.forms.DateTimeField;
import nextui.forms.Field;
import nextui.forms.MoneyField;
import nextui.forms.NumberField;
import nextui.forms.PercentField;
import nextui.forms.Select;
import nextui.forms.SelectOption;
import nextui.forms.TimeField;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;
import nextui.util.Locale;

/** i18n fixture: locale switch for numeric separators, money/percent, date, time and date-time inputs. */
class I18nDemoView extends View {
	@:state var localeCode:String = "en-US";
	@:state var numberValue:Null<Float> = 1234.56;
	@:state var moneyValue:Null<Float> = 1234.5;
	@:state var percentValue:Null<Float> = 12.5;
	@:state var dateValue:String = "2027-01-02";
	@:state var timeValue:String = "14:30";
	@:state var dateTimeValue:String = "2027-01-02T14:30";
	@:state var nativeDateValue:String = "2027-01-02";

	function currentLocale():Locale
		return Locale.forCode(localeCode) ?? Locale.English;

	function localeOptions():Array<SelectOption>
		return [for (locale in Locale.all()) new SelectOption(locale.name, locale.code)];

	function show(value:Null<Float>):String
		return value == null ? "" : Std.string(value);

	function render()
		<Card id="i18n-card">
			<header>
				<Heading id="i18n-heading" level={HeadingLevel.H2}>Locale-aware inputs</Heading>
			</header>
			<body>
				<Stack id="i18n-demo" direction={Column} gap={Space.Md}>
					<Field id="i18n-locale-field" htmlFor="i18n-locale" label="Locale" hint="Numbers, money, percent, date and time reformat and parse using the selected locale.">
						<Select id="i18n-locale" options={localeOptions()} value={localeCode} onChange={code -> localeCode = code} ariaLabel="Locale" />
					</Field>
					<Text id="i18n-info">{"code=" + currentLocale().code + " decimal=[" + currentLocale().decimalSeparator + "] thousands=[" + currentLocale().thousandsSeparator + "] currency=" + currentLocale().currencySymbol + " date=" + currentLocale().datePattern + " time=" + currentLocale().timePattern}</Text>

					<Field id="i18n-number-field" htmlFor="i18n-number" label="Number">
						<NumberField id="i18n-number" name="i18n-number" value={numberValue} onChange={v -> numberValue = v} decimals={2} locale={currentLocale()} ariaLabel="Localized number" />
					</Field>
					<Field id="i18n-money-field" htmlFor="i18n-money" label="Money">
						<MoneyField id="i18n-money" name="i18n-money" value={moneyValue} onChange={v -> moneyValue = v} decimals={2} locale={currentLocale()} ariaLabel="Localized money" />
					</Field>
					<Field id="i18n-percent-field" htmlFor="i18n-percent" label="Percent">
						<PercentField id="i18n-percent" name="i18n-percent" value={percentValue} onChange={v -> percentValue = v} decimals={1} locale={currentLocale()} ariaLabel="Localized percent" />
					</Field>
					<Field id="i18n-date-fieldwrap" htmlFor="i18n-date" label="Date">
						<DateField id="i18n-date" name="i18n-date" value={dateValue} onChange={v -> dateValue = v} locale={currentLocale()} ariaLabel="Localized date" />
					</Field>
					<Field id="i18n-time-fieldwrap" htmlFor="i18n-time" label="Time">
						<TimeField id="i18n-time" name="i18n-time" value={timeValue} onChange={v -> timeValue = v} locale={currentLocale()} ariaLabel="Localized time" />
					</Field>
					<Field id="i18n-datetime-fieldwrap" htmlFor="i18n-datetime" label="Date and time">
						<DateTimeField id="i18n-datetime" name="i18n-datetime" value={dateTimeValue} onChange={v -> dateTimeValue = v} locale={currentLocale()} ariaLabel="Localized date and time" />
					</Field>
					<Field id="i18n-native-date-fieldwrap" htmlFor="i18n-native-date" label="Native date input (ISO model value)">
						<DateField id="i18n-native-date" name="i18n-native-date" value={nativeDateValue} onChange={v -> nativeDateValue = v} locale={currentLocale()} nativeInput={true} ariaLabel="Native date" />
					</Field>
					<Text id="i18n-mirror">{"locale=" + currentLocale().code + " number=" + show(numberValue) + " money=" + show(moneyValue) + " percent=" + show(percentValue) + " date=" + dateValue + " time=" + timeValue + " datetime=" + dateTimeValue + " native=" + nativeDateValue}</Text>
				</Stack>
			</body>
		</Card>;
}
