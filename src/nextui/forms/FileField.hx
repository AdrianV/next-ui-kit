package nextui.forms;

import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.Element;
import portable.Platform;
import portable.Platform.FileInfo;

import coconut.ui.View;

/** File input. Reports selected file metadata (name/size/type, plus path on native) through `onChange`. */
class FileField extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var accept:String = null;
	@:attribute var multiple:Bool = false;
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var onChange:Array<FileInfo>->Void = null;
	@:attribute var showNames:Bool = true;
	@:attribute var className: String = "";

	@:state var selectedNames:String = "";
	@:ref var root:Element;

	function applyInfos(infos:Array<FileInfo>) {
		if (infos.length == 0) return;
		selectedNames = [for (info in infos) info.name].join(", ");
		if (onChange != null) onChange(infos);
	}

	function changed(event:Event) {
		var input:Element = cast event.currentTarget;
		applyInfos(Platform.inputFiles(input));
	}

	function browse() {
		if (disabled || root == null) return;
		var input = id == null ? null : Platform.byId(root, id);
		if (input == null) return;
		Platform.pickFiles(input, "Choose " + (multiple ? "files" : "file"), accept, multiple, applyInfos);
	}

	function inputClick(event:Event) {
		if (Platform.hasSystemFileDialog()) {
			event.preventDefault();
			browse();
		}
	}

	function render()
		<div id={id == null ? null : id + "-field"} ref={root} class={Classes.join(css.fileRoot, className)}>
			<div class={css.fileControl}>
				<input
					id={id}
					name={name}
					type="file"
					accept={accept}
					multiple={multiple}
					disabled={disabled}
					required={required}
					aria-label={ariaLabel}
					aria-describedby={ariaDescribedBy}
					aria-invalid={invalid ? "true" : "false"}
					class={css.fileInput}
					onchange={changed}
					onclick={inputClick}
				/>
				<button
					id={id == null ? null : id + "-browse"}
					type="button"
					class={css.fileBrowse}
					disabled={disabled}
					onclick={_ -> browse()}
				>{multiple ? "Choose files" : "Choose file"}</button>
			</div>
			<if {showNames && selectedNames.length > 0}>
				<span id={id == null ? null : id + "-names"} class={css.fileNames}>{selectedNames}</span>
			</if>
		</div>;
}
