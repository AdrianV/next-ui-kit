package nextui.forms;

/**
 FormState adapter for a coconut.data model (or any object), using explicit
 field readers and writers. Initial values are read once; `set` writes through
 and `reset` restores both the form and the object. Changes made to the model
 from elsewhere are not observed (one-way binding, form -> model).
**/
class ModelFormState extends FormState {
	final writer:Null<String->Dynamic->Void>;

	public function new(fields:Array<String>, read:String->Dynamic, ?rules:Array<FormRule>, ?write:String->Dynamic->Void) {
		var initial = new Map();
		for (field in fields) initial.set(field, read(field));
		super(fields, initial, rules);
		writer = write;
	}

	override public function set(field:String, value:Dynamic):Void {
		super.set(field, value);
		if (writer != null) writer(field, value);
	}

	override public function reset():Void {
		super.reset();
		if (writer != null) {
			for (field => value in values()) writer(field, value);
		}
	}
}
