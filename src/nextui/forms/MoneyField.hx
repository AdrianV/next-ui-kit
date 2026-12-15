package nextui.forms;

import nextui.NumberKind;
import nextui.Size;
import nextui.util.Locale;

import coconut.ui.View;

/** Controlled localized money field. */
class MoneyField extends View {
	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:Null<Float> = null;
	@:attribute var onChange:Null<Float>->Void = null;
	@:attribute var decimals:Null<Int> = null;
	@:attribute var currency:String = null;
	@:attribute var placeholder:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:skipCheck @:attribute var locale:Locale = Locale.English;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function render()
		<NumericInput
			id={id}
			name={name}
			value={value}
			onChange={onChange}
			kind={NumberKind.Money}
			locale={locale}
			decimals={decimals}
			currency={currency}
			placeholder={placeholder}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			invalid={invalid}
			size={size}
			ariaLabel={ariaLabel}
			ariaDescribedBy={ariaDescribedBy}
			className={className}
		/>;
}
