package nextui.forms;

import nextui.NumberKind;
import nextui.Size;
import nextui.css.UiCss;
import nextui.util.Classes;
import nextui.util.Locale;
import portable.Dom.Event;
import portable.Dom.InputElement;

import coconut.ui.View;

/** Shared localized numeric text input behind NumberField/MoneyField/PercentField. */
class NumericInput extends View {
	static final css = UiCss.load("nextui/css/components/input.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:Null<Float> = null;
	@:attribute var onChange:Null<Float>->Void = null;
	@:attribute var kind:NumberKind = Number;
	@:skipCheck @:attribute var locale:Locale = Locale.English;
	@:attribute var decimals:Null<Int> = null;
	@:attribute var currency:String = null;
	@:attribute var min:Null<Float> = null;
	@:attribute var max:Null<Float> = null;
	@:attribute var step:Float = 1;
	@:attribute var placeholder:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	@:state var text:String = "";
	var lastValue:Null<Float> = null;
	var lastSignature:String = null;
	var initialized = false;

	function formatSignature():String
		return locale.code + "|" + Std.string(kind) + "|" + Std.string(decimals) + "|" + Std.string(currency);

	function digits():Int
		return decimals ?? (kind == Percent ? 1 : 2);

	function format(value:Null<Float>):String {
		if (value == null) return "";
		return switch kind {
			case Money: locale.formatMoney(value, currency, digits());
			case Percent: locale.formatPercent(value, digits());
			default: locale.formatNumber(value, digits(), true);
		}
	}

	function parse(raw:String):Null<Float> {
		if (raw == null) return null;
		if (StringTools.trim(raw).length == 0) return null;
		return switch kind {
			case Money: locale.parseMoney(raw);
			case Percent: locale.parsePercent(raw);
			default: locale.parseNumber(raw);
		}
	}

	function same(a:Null<Float>, b:Null<Float>):Bool {
		if (a == null || b == null) return a == b;
		return Math.abs(a - b) < 0.0000001;
	}

	function syncFromValue(force:Bool) {
		var formatted = format(value);
		if (force || text != formatted) tink.state.Scheduler.atomically(() -> { text = formatted; });
		lastValue = value;
	}

	override function viewDidMount() {
		initialized = true;
		lastSignature = formatSignature();
		syncFromValue(true);
	}

	override function viewDidUpdate() {
		var signature = formatSignature();
		if (initialized && (!same(value, lastValue) || signature != lastSignature)) {
			lastSignature = signature;
			syncFromValue(false);
		}
	}

	function inputChanged(event:Event) {
		var input:InputElement = cast event.currentTarget;
		text = input.value;
		var parsed = parse(input.value);
		lastValue = parsed;
		if (onChange != null) onChange(parsed);
	}

	function blurred(event:Event) {
		var parsed = parse(text);
		var formatted = format(parsed);
		if (formatted != text) text = formatted;
		lastValue = parsed;
		if (onChange != null) onChange(parsed);
	}

	function render()
		<input
			id={id}
			name={name}
			type="text"
			value={text}
			placeholder={placeholder}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			aria-label={ariaLabel}
			aria-describedby={ariaDescribedBy}
			aria-invalid={invalid ? "true" : "false"}
			class={Classes.join(css.root, className)}
			data-size={Std.string(size)}
			data-invalid={invalid ? "true" : "false"}
			data-locale={locale.code}
			data-value={value == null ? "" : Std.string(value)}
			oninput={inputChanged}
			onblur={blurred}
		/>;
}
