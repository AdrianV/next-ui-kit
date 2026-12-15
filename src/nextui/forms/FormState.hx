package nextui.forms;

import nextui.forms.FormContext;
import nextui.forms.FormRule;
import nextui.util.Locale;
import portable.Dom.Element;
import portable.Platform;
import tink.core.Outcome;
import tink.core.Promise;
import tink.state.State;

typedef FormSnapshot = {
	var values:Map<String, Dynamic>;
	var errors:Map<String, String>;
	var touched:Map<String, Bool>;
	var submitted:Bool;
	var pending:Int;
}

/**
 Observable form state: values, errors, touched flags, dirty tracking and
 validation. Create it with the field order and initial values, then bind
 controls to `value`/`set`. Field ids should match form field names so
 `focusFirstError` can focus the control inside a mounted `Form`.
**/
class FormState {
	final fields:Array<String>;
	final initial:Map<String, Dynamic>;
	final rules:Array<FormRule>;
	final data:State<FormSnapshot>;
	var root:Null<Element> = null;
	var asyncSeq = 0;

	public function new(fields:Array<String>, initial:Map<String, Dynamic>, ?rules:Array<FormRule>) {
		this.fields = fields.copy();
		this.initial = copyValues(initial);
		this.rules = rules == null ? [] : rules.copy();
		var values = copyValues(initial);
		data = new State({
			values: values,
			errors: new Map(),
			touched: new Map(),
			submitted: false,
			pending: 0
		});
	}

	public function snapshot():FormSnapshot
		return data.value;

	public function value(field:String):Dynamic
		return data.value.values.get(field);

	public function values():Map<String, Dynamic>
		return copyValues(data.value.values);

	public function error(field:String):Null<String>
		return data.value.errors.get(field);

	public function errors():Map<String, String> {
		var out = new Map();
		for (field => message in data.value.errors) out.set(field, message);
		return out;
	}

	public function hasErrors():Bool {
		for (_ in data.value.errors) return true;
		return false;
	}

	public function touched(field:String):Bool
		return data.value.touched.get(field) == true;

	public function dirty(field:String):Bool
		return !same(data.value.values.get(field), initial.get(field));

	public function isDirty():Bool {
		for (field in fields) if (dirty(field)) return true;
		return false;
	}

	public function getChanges():Map<String, Dynamic> {
		var out = new Map();
		var current = data.value.values;
		for (field in fields) {
			if (!same(current.get(field), initial.get(field))) out.set(field, current.get(field));
		}
		return out;
	}

	public function set(field:String, value:Dynamic):Void {
		var snap = data.value;
		if (same(snap.values.get(field), value)) return;
		var values = copyValues(snap.values);
		values.set(field, value);
		var touched = copyFlags(snap.touched);
		touched.set(field, true);
		var next:FormSnapshot = {
			values: values,
			errors: copyErrors(snap.errors),
			touched: touched,
			submitted: snap.submitted,
			pending: snap.pending
		};
		data.set(next);
		if (snap.submitted || snap.errors.exists(field)) validateField(field);
	}

	public function reset():Void {
		data.set({
			values: copyValues(initial),
			errors: new Map(),
			touched: new Map(),
			submitted: false,
			pending: 0
		});
	}

	/** Replaces the baseline used for dirty tracking; current values are kept. */
	public function setInitial(fieldsInitial:Map<String, Dynamic>):Void {
		var values = data.value.values;
		for (field => value in fieldsInitial) {
			initial.set(field, value);
			if (!values.exists(field)) values.set(field, value);
		}
		data.set({
			values: copyValues(values),
			errors: copyErrors(data.value.errors),
			touched: copyFlags(data.value.touched),
			submitted: data.value.submitted,
			pending: data.value.pending
		});
	}

	public function attach(el:Element):Void
		root = el;

	public function detach():Void
		root = null;

	/** Runs sync rules for one field and launches any async follow-ups. */
	public function validateField(field:String):Bool {
		var fields = [field];
		return runRules(fields, false, null);
	}

	/** Runs sync rules for all fields; async rules continue in the background. */
	public function validate():Bool
		return runRules(fields, false, null);

	/**
	 Runs all rules and invokes `onValid` only after async rules finish with no
	 errors. Invalid submissions focus the first error field.
	**/
	public function submit(onValid:Map<String, Dynamic>->Void, ?onInvalid:Void->Void):Void {
		var snap = data.value;
		data.set({
			values: copyValues(snap.values),
			errors: copyErrors(snap.errors),
			touched: copyFlags(snap.touched),
			submitted: true,
			pending: snap.pending
		});
		runRules(fields, true, ok -> {
			if (ok) onValid(values())
			else {
				focusFirstError();
				if (onInvalid != null) onInvalid();
			}
		});
	}

	public function focusFirstError():Bool {
		if (root == null) return false;
		for (field in fields) {
			if (data.value.errors.exists(field)) {
				var target = Platform.byId(root, field);
				if (target != null) {
					Platform.focus(target);
					return true;
				}
			}
		}
		return false;
	}

	function runRules(targetFields:Array<String>, waitForAsync:Bool, onDone:Null<Bool->Void>):Bool {
		var snap = data.value;
		var values = copyValues(snap.values);
		var errors = copyErrors(snap.errors);
		for (field in targetFields) errors.remove(field);
		var ctx:FormContext = {
			value: field -> values.get(field),
			values: values
		};
		var asyncRules:Array<{field:String, validate:Dynamic->FormContext->Promise<Null<String>>}> = [];
		for (rule in rules) {
			switch rule {
				case Sync(field, validate):
					if (targetFields.indexOf(field) < 0) continue;
					var message = validate(values.get(field), ctx);
					if (message != null && message.length > 0) errors.set(field, message);
				case Async(field, validate):
					if (targetFields.indexOf(field) < 0) continue;
					asyncRules.push({field: field, validate: validate});
			}
		}
		var syncErrors = copyErrors(errors);
		var pendingAsync = asyncRules.length;
		var next:FormSnapshot = {
			values: values,
			errors: errors,
			touched: copyFlags(snap.touched),
			submitted: snap.submitted,
			pending: pendingAsync
		};
		data.set(next);
		if (pendingAsync == 0) {
			var ok = true;
			for (field in targetFields) {
				var message = syncErrors.get(field);
				if (message != null && message.length > 0) {
					ok = false;
					break;
				}
			}
			if (waitForAsync && onDone != null) onDone(ok);
			return ok;
		}
		var seq = ++asyncSeq;
		var remaining = pendingAsync;
		var asyncErrors = new Map<String, String>();
		for (entry in asyncRules) {
			var field = entry.field;
			var run = entry.validate;
			try {
				run(values.get(field), ctx).handle(outcome -> {
					switch outcome {
						case Success(message):
							if (message != null && message.length > 0) asyncErrors.set(field, message);
						case Failure(_):
							asyncErrors.set(field, "Validation failed");
					}
					remaining--;
					if (remaining == 0) finishAsync(seq, targetFields, syncErrors, asyncErrors, waitForAsync, onDone);
				});
			} catch (_:Dynamic) {
				remaining--;
				asyncErrors.set(field, "Validation failed");
				if (remaining == 0) finishAsync(seq, targetFields, syncErrors, asyncErrors, waitForAsync, onDone);
			}
		}
		return false;
	}

	function finishAsync(seq:Int, targetFields:Array<String>, syncErrors:Map<String, String>, asyncErrors:Map<String, String>, waitForAsync:Bool, onDone:Null<Bool->Void>):Void {
		if (seq != asyncSeq) return;
		var snap = data.value;
		var errors = copyErrors(snap.errors);
		for (field in targetFields) {
			if (asyncErrors.exists(field)) errors.set(field, asyncErrors.get(field))
			else if (syncErrors.exists(field)) errors.set(field, syncErrors.get(field))
			else errors.remove(field);
		}
		data.set({
			values: copyValues(snap.values),
			errors: errors,
			touched: copyFlags(snap.touched),
			submitted: snap.submitted,
			pending: 0
		});
		var ok = true;
		for (field in targetFields) {
			var message = errors.get(field);
			if (message != null && message.length > 0) ok = false;
		}
		if (waitForAsync && onDone != null) onDone(ok);
	}

	static function copyValues(source:Map<String, Dynamic>):Map<String, Dynamic> {
		var out = new Map();
		for (key => value in source) out.set(key, value);
		return out;
	}

	static function copyErrors(source:Map<String, String>):Map<String, String> {
		var out = new Map();
		for (key => value in source) out.set(key, value);
		return out;
	}

	static function copyFlags(source:Map<String, Bool>):Map<String, Bool> {
		var out = new Map();
		for (key => value in source) out.set(key, value);
		return out;
	}

	static function same(a:Dynamic, b:Dynamic):Bool {
		if (a == b) return true;
		if (a == null || b == null) return false;
		if (Std.isOfType(a, Array) && Std.isOfType(b, Array)) return Std.string(a) == Std.string(b);
		return false;
	}
}
