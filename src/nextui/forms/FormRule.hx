package nextui.forms;

import tink.core.Promise;

enum FormRule {
	Sync(field:String, validate:Dynamic->FormContext->Null<String>);
	Async(field:String, validate:Dynamic->FormContext->Promise<Null<String>>);
}
