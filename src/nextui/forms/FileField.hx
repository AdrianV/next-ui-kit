package nextui.forms;

import nextui.css.UiCss;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.Element;
import portable.Platform;
import portable.Platform.FileInfo;

import coconut.ui.View;

/** File input. Reports selected file metadata (name/size/type) through `onChange`. */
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

	function changed(event:Event) {
		var input:Element = cast event.currentTarget;
		var infos = Platform.inputFiles(input);
		selectedNames = [for (info in infos) info.name].join(", ");
		if (onChange != null) onChange(infos);
	}

	function render()
		<div class={Classes.join(css.fileRoot, className)}>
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
			/>
			<if {showNames && selectedNames.length > 0}>
				<span id={id == null ? null : id + "-names"} class={css.fileNames}>{selectedNames}</span>
			</if>
		</div>;
}
