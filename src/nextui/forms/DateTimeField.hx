package nextui.forms;

import nextui.Size;
import nextui.TemporalKind;
import nextui.util.Locale;

import coconut.ui.View;

/** Controlled datetime-local input (ISO-style value). */
class DateTimeField extends View {
	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var min:String = null;
	@:attribute var max:String = null;
	@:attribute var disabled:Bool = false;
	@:attribute var readOnly:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	/** Locale used for the visible date/time format and picker names. */
	@:skipCheck @:attribute var locale:Locale = Locale.English;
	/** Keep the native date/time input and raw ISO display instead of localized text. */
	@:attribute var nativeInput:Bool = false;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function render()
		<TemporalInput
			id={id}
			name={name}
			value={value}
			onChange={onChange}
			kind={TemporalKind.DateTime}
			min={min}
			max={max}
			disabled={disabled}
			readOnly={readOnly}
			required={required}
			invalid={invalid}
			size={size}
			locale={locale}
			nativeInput={nativeInput}
			ariaLabel={ariaLabel}
			ariaDescribedBy={ariaDescribedBy}
			className={className}
		/>;
}