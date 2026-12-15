package nextui.forms;

import nextui.IconName;
import nextui.Size;
import nextui.TemporalKind as Kind;
import nextui.css.UiCss;
import nextui.overlays.Popover;
import nextui.overlays.PopoverPlacement;
import nextui.primitives.Icon;
import nextui.util.Classes;
import nextui.util.TemporalMath;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Shared date/time/datetime input with a portable calendar/time selection popover. */
class TemporalInput extends View {
	static final css = UiCss.load("nextui/css/components/input.module.css");
	static final pickerCss = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var kind:Kind = Date;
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

	@:state var open:Bool = false;
	@:state var viewYear:Int = 2026;
	@:state var viewMonth:Int = 0;
	@:state var draftDate:String = "";
	@:state var draftHour:Int = 0;
	@:state var draftMinute:Int = 0;
	@:ref var root:Element;
	var pendingFocus = false;

	function panelId():Null<String>
		return id == null ? null : id + "-picker-panel";

	function kindLabel():String
		return switch kind {
			case Kind.Date: "date";
			case Kind.Time: "time";
			case Kind.DateTime: "date and time";
		}

	function pickerIcon():IconName
		return kind == Kind.Time ? Clock : Calendar;

	static function parseDatePart(value:String):{year:Int, month:Int, day:Int} {
		var now = TemporalMath.nowParts();
		var year = now.year, month = now.month, day = now.day;
		if (value != null && value.length >= 10) {
			var parts = value.substring(0, 10).split("-");
			if (parts.length == 3) {
				var y = Std.parseInt(parts[0]), m = Std.parseInt(parts[1]), d = Std.parseInt(parts[2]);
				if (y != null && m != null && d != null && m >= 1 && m <= 12 && d >= 1 && d <= 31) {
					year = y;
					month = m - 1;
					day = d;
				}
			}
		}
		return {year: year, month: month, day: day};
	}

	static function parseTimePart(value:String):{hour:Int, minute:Int} {
		var now = TemporalMath.nowParts();
		var hour = now.hour, minute = now.minute;
		if (value != null) {
			var start = value.indexOf("T");
			var time = start >= 0 ? value.substring(start + 1) : value;
			var parts = time.split(":");
			if (parts.length >= 2) {
				var h = Std.parseInt(parts[0]), m = Std.parseInt(parts[1]);
				if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
					hour = h;
					minute = m;
				}
			}
		}
		return {hour: hour, minute: minute};
	}

	function draftTime():String
		return TemporalMath.pad2(draftHour) + ":" + TemporalMath.pad2(draftMinute);

	function initDraft() {
		var date = parseDatePart(value);
		var time = parseTimePart(value);
		draftDate = TemporalMath.formatDate(date.year, date.month, date.day);
		viewYear = date.year;
		viewMonth = date.month;
		draftHour = time.hour;
		draftMinute = time.minute;
	}

	function emit(next:String, closeAfter:Bool = true) {
		if (onChange != null) onChange(next);
		if (closeAfter) open = false;
	}

	function openPicker() {
		if (disabled || readOnly) return;
		initDraft();
		open = true;
		pendingFocus = true;
	}

	function close() {
		if (open) open = false;
	}

	function toggle() {
		if (open) open = false else openPicker();
	}

	function shiftMonth(delta:Int) {
		var month = viewMonth + delta;
		var year = viewYear;
		while (month < 0) { month += 12; year--; }
		while (month > 11) { month -= 12; year++; }
		viewYear = year;
		viewMonth = month;
	}

	function chooseDay(day:Int) {
		var date = TemporalMath.formatDate(viewYear, viewMonth, day);
		if (kind == Kind.Date) {
			emit(date);
		} else {
			draftDate = date;
		}
	}

	function chooseHour(hour:Int) {
		draftHour = hour;
		if (kind == Kind.Time) emit(draftTime(), false);
	}

	function chooseMinute(minute:Int) {
		draftMinute = minute;
		if (kind == Kind.Time) emit(draftTime());
	}

	function applyDraft() {
		if (kind == Kind.DateTime) emit(draftDate + "T" + draftTime())
		else if (kind == Kind.Date) emit(draftDate)
		else emit(draftTime());
	}

	function chooseNow() {
		var now = TemporalMath.nowParts();
		if (kind == Kind.Date) emit(TemporalMath.formatDate(now.year, now.month, now.day))
		else if (kind == Kind.Time) emit(TemporalMath.pad2(now.hour) + ":" + TemporalMath.pad2(now.minute))
		else emit(TemporalMath.formatDate(now.year, now.month, now.day) + "T" + TemporalMath.pad2(now.hour) + ":" + TemporalMath.pad2(now.minute));
	}

	function clearValue() {
		emit("");
	}

	function changed(event:Event) {
		var input:InputElement = cast event.currentTarget;
		if (onChange != null) onChange(input.value);
	}

	function keyDown(event:KeyboardEvent) {
		if (event.key == "Escape" && open) {
			event.preventDefault();
			event.stopPropagation();
			open = false;
		}
	}

	function weeks():Array<Array<Int>> {
		var out:Array<Array<Int>> = [];
		var lead = TemporalMath.firstWeekday(viewYear, viewMonth);
		var total = TemporalMath.daysInMonth(viewYear, viewMonth);
		var cells:Array<Int> = [];
		for (i in 0...lead) cells.push(0);
		for (day in 1...total + 1) cells.push(day);
		while (cells.length % 7 != 0) cells.push(0);
		var i = 0;
		while (i < cells.length) {
			out.push(cells.slice(i, i + 7));
			i += 7;
		}
		return out;
	}

	function monthTitle():String {
		var names = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"];
		return names[viewMonth] + " " + viewYear;
	}

	function dayId(day:Int):Null<String>
		return id == null ? null : id + "-day-" + TemporalMath.formatDate(viewYear, viewMonth, day);

	function focusFirstPickerControl() {
		if (root == null) return;
		var pid = panelId();
		var panel = pid == null ? null : Platform.byId(root, pid);
		if (panel == null) return;
		var buttons = Platform.focusables(panel);
		if (buttons.length == 0) return;
		var target = buttons[0];
		for (button in buttons) {
			var bid = button.getAttribute("id");
			if (bid != null && bid.indexOf("-day-") >= 0 && button.getAttribute("data-selected") == "true") { target = button; break; }
			if (bid != null && bid.indexOf("-hour-") >= 0 && button.getAttribute("data-selected") == "true") { target = button; break; }
		}
		Platform.focus(target);
	}

	override function viewDidUpdate() {
		if (open && pendingFocus) {
			focusFirstPickerControl();
			var pid = panelId();
			var panel = pid == null ? null : Platform.byId(root, pid);
			if (panel != null) {
				var active = Platform.activeElement(root);
				if (active != null && panel.contains(cast active)) pendingFocus = false;
			}
		}
	}

	function renderCalendar() {
		var todayKey = TemporalMath.todayKey();
		var selectedKey = draftDate;
		return <div class={pickerCss.calendar}>
			<div class={pickerCss.calendarHeader}>
				<button id={id == null ? null : id + "-prev-month"} type="button" class={pickerCss.calendarNav} aria-label="Previous month" onclick={_ -> shiftMonth(-1)}><Icon name={ChevronLeft} size={Sm} /></button>
				<span id={id == null ? null : id + "-month-label"} class={pickerCss.calendarTitle}>{monthTitle()}</span>
				<button id={id == null ? null : id + "-next-month"} type="button" class={pickerCss.calendarNav} aria-label="Next month" onclick={_ -> shiftMonth(1)}><Icon name={ChevronRight} size={Sm} /></button>
			</div>
			<div class={pickerCss.calendarGrid}>
				<for {label in ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]}>
					<span class={pickerCss.calendarWeekday}>{label}</span>
				</for>
				<for {week in weeks()}>
					<for {day in week}>
						<if {day == 0}>
							<span class={pickerCss.calendarBlank}></span>
						<else>
							<button
								id={dayId(day)}
								type="button"
								class={pickerCss.calendarDay}
								data-selected={TemporalMath.formatDate(viewYear, viewMonth, day) == selectedKey ? "true" : "false"}
								data-today={TemporalMath.formatDate(viewYear, viewMonth, day) == todayKey ? "true" : "false"}
								aria-label={TemporalMath.formatDate(viewYear, viewMonth, day)}
								aria-pressed={TemporalMath.formatDate(viewYear, viewMonth, day) == selectedKey ? "true" : "false"}
								onclick={_ -> chooseDay(day)}
							>{Std.string(day)}</button>
						</if>
					</for>
				</for>
			</div>
		</div>;
	}

	function renderHours() {
		return <div class={pickerCss.timeColumn}>
			<div class={pickerCss.timeHeading}>Hour</div>
			<div class={pickerCss.timeGrid}>
				<for {hour in 0...24}>
					<button
						id={id == null ? null : id + "-hour-" + Std.string(hour)}
						type="button"
						class={pickerCss.timeButton}
						data-selected={hour == draftHour ? "true" : "false"}
						aria-label={"Hour " + Std.string(hour)}
						aria-pressed={hour == draftHour ? "true" : "false"}
						onclick={_ -> chooseHour(hour)}
					>{TemporalMath.pad2(hour)}</button>
				</for>
			</div>
		</div>;
	}

	function renderMinutes() {
		return <div class={pickerCss.timeColumn}>
			<div class={pickerCss.timeHeading}>Minute</div>
			<div class={pickerCss.timeGrid}>
				<for {minute in 0...60}>
					<button
						id={id == null ? null : id + "-minute-" + Std.string(minute)}
						type="button"
						class={pickerCss.timeButton}
						data-selected={minute == draftMinute ? "true" : "false"}
						aria-label={"Minute " + Std.string(minute)}
						aria-pressed={minute == draftMinute ? "true" : "false"}
						onclick={_ -> chooseMinute(minute)}
					>{TemporalMath.pad2(minute)}</button>
				</for>
			</div>
		</div>;
	}

	function renderPicker() {
		var isDate = kind == Kind.Date || kind == Kind.DateTime;
		var isTime = kind == Kind.Time || kind == Kind.DateTime;
		return <div class={pickerCss.temporalPanel}>
			<if {isDate}>{renderCalendar()}</if>
			<if {isTime}>
				<div class={pickerCss.timeRow}>
					{renderHours()}
					{renderMinutes()}
				</div>
			</if>
			<div class={pickerCss.temporalFooter}>
				<button id={id == null ? null : id + "-now"} type="button" class={pickerCss.temporalAction} onclick={_ -> chooseNow()}>{kind == Kind.Time ? "Now" : "Today"}</button>
				<button id={id == null ? null : id + "-clear"} type="button" class={pickerCss.temporalAction} onclick={_ -> clearValue()}>Clear</button>
				<if {kind == Kind.DateTime}>
					<button id={id == null ? null : id + "-apply"} type="button" class={Classes.join(pickerCss.temporalAction, pickerCss.temporalActionPrimary)} onclick={_ -> applyDraft()}>Apply</button>
				</if>
			</div>
		</div>;
	}

	function render()
		<div id={id == null ? null : id + "-field"} ref={root} class={pickerCss.temporalRoot} data-open={open ? "true" : "false"} onkeydown={keyDown}>
			<Popover panelId={panelId()} open={open} onClose={close} placement={PopoverPlacement.Bottom} fullWidth={true} panelRole="dialog">
				<trigger>
					<div class={pickerCss.temporalControl}>
						<input
							id={id}
							name={name}
							type={Std.string(kind)}
							value={value}
							min={min}
							max={max}
							disabled={disabled}
							readOnly={readOnly}
							required={required}
							aria-label={ariaLabel}
							aria-describedby={ariaDescribedBy}
							aria-invalid={invalid ? "true" : "false"}
							class={Classes.many([css.root, pickerCss.temporalInput, className])}
							data-size={Std.string(size)}
							data-invalid={invalid ? "true" : "false"}
							oninput={changed}
							onchange={changed}
						/>
						<button
							id={id == null ? null : id + "-picker"}
							type="button"
							class={pickerCss.temporalButton}
							aria-label={"Choose " + kindLabel()}
							aria-haspopup="dialog"
							aria-expanded={open ? "true" : "false"}
							aria-controls={panelId()}
							disabled={disabled || readOnly}
							onclick={_ -> toggle()}
						>
							<Icon name={pickerIcon()} size={Sm} />
						</button>
					</div>
				</trigger>
				<content>
					{renderPicker()}
				</content>
			</Popover>
		</div>;
}
