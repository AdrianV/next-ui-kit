package nextui.forms;

import nextui.Size;
import nextui.TemporalKind;

import coconut.ui.View;

/** Controlled date input (ISO-style value). */
class DateField extends View {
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
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";

	function render()
		<TemporalInput
			id={id}
			name={name}
			value={value}
			onChange={onChange}
			kind={TemporalKind.Date}
			min={min}
			max={max}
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
