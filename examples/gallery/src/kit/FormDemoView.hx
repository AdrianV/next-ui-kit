package kit;

import coconut.ui.View;
import nextui.ButtonType;
import nextui.css.UiCss;
import nextui.Direction;
import nextui.HeadingLevel;
import nextui.Size;
import nextui.Variant;
import nextui.forms.Checkbox;
import nextui.forms.ColorField;
import nextui.forms.ComboBox;
import nextui.forms.DateField;
import nextui.forms.DateTimeField;
import nextui.forms.Field;
import nextui.forms.FileField;
import nextui.forms.Form;
import nextui.forms.FormState;
import nextui.forms.HiddenField;
import nextui.forms.MoneyField;
import nextui.forms.MultiSelect;
import nextui.forms.NumberField;
import nextui.forms.PercentField;
import nextui.forms.RadioGroup;
import nextui.forms.RadioOption;
import nextui.forms.Select;
import nextui.forms.SelectOption;
import nextui.forms.Slider;
import nextui.forms.TextArea;
import nextui.forms.TextField;
import nextui.forms.TimeField;
import nextui.forms.Toggle;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;
import nextui.util.Locale;

/** Representative business form covering every phase-2 field control. */
class FormDemoView extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:skipCheck @:attribute var form:FormState;
	@:state var formStatus:String = "Ready";

	function text(field:String):String {
		var value = form.value(field);
		return value == null ? "" : Std.string(value);
	}

	function number(field:String):Null<Float> {
		var value = form.value(field);
		return value == null ? null : cast value;
	}

	function floatValue(field:String, fallback:Float):Float {
		var value = form.value(field);
		return value == null ? fallback : cast value;
	}

	function flag(field:String):Bool
		return form.value(field) == true;

	function list(field:String):Array<String> {
		var value = form.value(field);
		return value == null ? [] : cast value;
	}

	function saveForm() {
		form.submit(values -> {
			formStatus = "Submitted for " + Std.string(values.get("name"));
		}, () -> {
			formStatus = "Please fix the highlighted fields";
		});
	}

	function resetForm() {
		form.reset();
		formStatus = "Reset";
	}

	function render()
		<Card id="form-card">
			<header>
				<Heading id="form-heading" level={HeadingLevel.H2}>Business form</Heading>
			</header>
			<body>
				<Form state={form} id="business-form" onSubmit={saveForm}>
					<Field id="form-name-field" htmlFor="name" label="Full name" hint="At least 2 characters" error={form.error("name")} required={true}>
						<TextField id="name" name="name" value={text("name")} onChange={v -> form.set("name", v)} required={true} invalid={form.error("name") != null} ariaDescribedBy="form-name-field-hint form-name-field-error" />
					</Field>
					<Field id="form-email-field" htmlFor="email" label="Email" error={form.error("email")} required={true}>
						<TextField id="email" name="email" value={text("email")} onChange={v -> form.set("email", v)} required={true} invalid={form.error("email") != null} ariaDescribedBy="form-email-field-error" />
					</Field>
					<Field id="form-confirm-email-field" htmlFor="confirmEmail" label="Confirm email" error={form.error("confirmEmail")} required={true}>
						<TextField id="confirmEmail" name="confirmEmail" value={text("confirmEmail")} onChange={v -> form.set("confirmEmail", v)} required={true} invalid={form.error("confirmEmail") != null} ariaDescribedBy="form-confirm-email-field-error" />
					</Field>
					<Field id="form-amount-field" htmlFor="amount" label="Amount" error={form.error("amount")}>
						<MoneyField id="amount" name="amount" value={number("amount")} onChange={v -> form.set("amount", v)} locale={Locale.English} invalid={form.error("amount") != null} ariaDescribedBy="form-amount-field-error" />
					</Field>
					<Field id="form-percent-field" htmlFor="percent" label="Discount">
						<PercentField id="percent" name="percent" value={number("percent")} onChange={v -> form.set("percent", v)} locale={Locale.English} />
					</Field>
					<Field id="form-number-field" htmlFor="number" label="Quantity">
						<NumberField id="number" name="number" value={number("quantity")} onChange={v -> form.set("quantity", v)} min={0} max={10000} step={1} />
					</Field>
					<Field id="form-role-field" htmlFor="role" label="Role" error={form.error("role")} required={true}>
						<Select
							id="role"
							panelId="role-panel"
							value={text("role")}
							onChange={v -> form.set("role", v)}
							options={[new SelectOption("Admin", "admin"), new SelectOption("Editor", "editor"), new SelectOption("Viewer", "viewer"), new SelectOption("Suspended", "suspended", true)]}
							placeholder="Choose a role"
							required={true}
							invalid={form.error("role") != null}
							ariaDescribedBy="form-role-field-error"
						/>
					</Field>
					<Field id="form-roles-field" htmlFor="roles" label="Roles">
						<MultiSelect
							id="roles"
							panelId="roles-panel"
							values={list("roles")}
							onChange={v -> form.set("roles", v)}
							options={[new SelectOption("Admin", "admin"), new SelectOption("Editor", "editor"), new SelectOption("Viewer", "viewer")]}
							placeholder="Choose roles"
						/>
					</Field>
					<Field id="form-combo-field" htmlFor="combo" label="Department">
						<ComboBox
							id="combo"
							panelId="combo-panel"
							value={text("combo")}
							onChange={v -> form.set("combo", v)}
							options={[new SelectOption("Accounting", "accounting"), new SelectOption("Engineering", "engineering"), new SelectOption("Sales", "sales"), new SelectOption("Support", "support")]}
							placeholder="Type or choose a department"
						/>
					</Field>
					<Field id="form-priority-field" label="Priority">
						<RadioGroup
							id="priority"
							name="priority"
							value={text("priority")}
							onChange={v -> form.set("priority", v)}
							options={[new RadioOption("Low", "low"), new RadioOption("Normal", "normal"), new RadioOption("High", "high")]}
							direction={Direction.Row}
							ariaLabelledBy="form-priority-field-label"
						/>
					</Field>
					<Field id="form-date-field" htmlFor="date" label="Start date">
						<DateField id="date" name="date" value={text("date")} onChange={v -> form.set("date", v)} />
					</Field>
					<Field id="form-time-field" htmlFor="time" label="Start time">
						<TimeField id="time" name="time" value={text("time")} onChange={v -> form.set("time", v)} />
					</Field>
					<Field id="form-datetime-field" htmlFor="datetime" label="Review at">
						<DateTimeField id="datetime" name="datetime" value={text("datetime")} onChange={v -> form.set("datetime", v)} />
					</Field>
					<Field id="form-color-field" htmlFor="color" label="Accent colour">
						<ColorField id="color" name="color" value={text("color")} onChange={v -> form.set("color", v)} />
					</Field>
					<Field id="form-score-field" htmlFor="score" label="Confidence">
						<Slider id="score" name="score" value={floatValue("score", 50)} onChange={v -> form.set("score", v)} min={0} max={100} step={5} />
					</Field>
					<Field id="form-file-field" htmlFor="file" label="Attachment" hint="PDF or image">
						<FileField id="file" name="file" accept=".pdf,image/*" onChange={infos -> {}} ariaDescribedBy="form-file-field-hint" />
					</Field>
					<Field id="form-active-field" htmlFor="active" label="Active">
						<Checkbox id="active" name="active" checked={flag("active")} onChange={v -> form.set("active", v)} />
					</Field>
					<Field id="form-notify-field" htmlFor="notify" label="Notify by email">
						<Toggle id="notify" name="notify" checked={flag("notify")} onChange={v -> form.set("notify", v)} label="Notify by email" />
					</Field>
					<Field id="form-notes-field" htmlFor="notes" label="Notes">
						<TextArea id="notes" name="notes" value={text("notes")} onChange={v -> form.set("notes", v)} rows={2} />
					</Field>
					<HiddenField id="hidden" name="hidden" value={text("hidden")} />
					<div class={css.actions}>
						<Button id="form-submit" type={ButtonType.Button} onPress={saveForm}>Save</Button>
						<Button id="form-reset" variant={Variant.Secondary} type={ButtonType.Button} onPress={resetForm}>Reset</Button>
						<Text id="form-status">{formStatus}</Text>
					</div>
				</Form>
			</body>
		</Card>;
}
