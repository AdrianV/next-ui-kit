package kit;

import coconut.ui.View;
import nextui.Align;
import nextui.HeadingLevel;
import nextui.IconName;
import nextui.Space;
import nextui.Tone;
import nextui.Variant;
import nextui.collections.ListSection;
import nextui.forms.Field;
import nextui.forms.SearchBar;
import nextui.forms.SegmentedControl;
import nextui.forms.SelectOption;
import nextui.forms.SmartSelect;
import nextui.feedback.PullToRefresh;
import nextui.forms.Stepper;
import nextui.nav.Navbar;
import nextui.nav.Tabbar;
import nextui.nav.TabbarItem;
import nextui.nav.Timeline;
import nextui.nav.TimelineItem;
import nextui.overlays.ActionSheet;
import nextui.overlays.ActionSheetItem;
import nextui.overlays.Modal;
import nextui.overlays.Picker;
import nextui.overlays.PickerColumn;
import nextui.overlays.Sheet;
import nextui.primitives.Fab;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Chip;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;

/** Phase 3 fixture: Sheet, ActionSheet, SearchBar-backed SmartSelect, Stepper, SegmentedControl, Chip and Picker. */
class MobileDemoView extends View {
	@:state var searchQuery:String = "";
	@:state var searchSubmitted:String = "";
	@:state var sheetOpen:Bool = false;
	@:state var sheetDetent:Int = 0;
	@:state var sheetClosed:Int = 0;
	@:state var sheetApplies:Int = 0;
	@:state var actionsOpen:Bool = false;
	@:state var actionSelected:String = "none";
	@:state var actionClosed:Int = 0;
	@:state var segValue:String = "list";
	@:state var stepperValue:Float = 5;
	@:state var chipSelectedCsv:String = "design";
	@:state var chipItemsCsv:String = "design,frontend,backend";
	@:state var pickerOpen:Bool = false;
	@:state var pickerSelectedCsv:String = "0,1";
	@:state var pickerClosed:Int = 0;
	@:state var smartRole:String = "editor";
	@:state var smartTagsCsv:String = "frontend";
	@:state var navbarBacks:Int = 0;
	@:state var navbarActions:Int = 0;
	@:state var tabActive:String = "home";
	@:state var fabPresses:Int = 0;
	@:state var ptrRefreshes:Int = 0;
	@:state var ptrRefreshing:Bool = false;
	@:state var ptrInner:Int = 0;
	@:state var fullscreenOpen:Bool = false;
	@:state var fullscreenCloses:Int = 0;

	function csv(value:String):Array<String> {
		if (value == null || value == "") return [];
		return [for (part in value.split(",")) if (part != "") part];
	}

	function closeSheet() {
		sheetOpen = false;
		sheetClosed++;
	}

	function closeActions() {
		actionsOpen = false;
		actionClosed++;
	}

	function closePicker() {
		pickerOpen = false;
		pickerClosed++;
	}

	function actionItems():Array<ActionSheetItem>
		return [
			new ActionSheetItem("view", "View details", Info),
			new ActionSheetItem("edit", "Edit order", Info),
			new ActionSheetItem("delete", "Delete order", Warning, true),
			new ActionSheetItem("archive", "Archive", null, false, true)
		];

	function segOptions():Array<SelectOption>
		return [new SelectOption("List", "list"), new SelectOption("Grid", "grid"), new SelectOption("Board", "board")];

	function pickerColumns():Array<PickerColumn>
		return [
			new PickerColumn("fruit", "Fruit", ["Apple", "Banana", "Cherry", "Date"]),
			new PickerColumn("size", "Size", ["Small", "Medium", "Large"])
		];

	function pickerSelected():Array<Int>
		return [for (part in csv(pickerSelectedCsv)) Std.parseInt(part)];

	function smartTags():Array<String>
		return csv(smartTagsCsv);

	function roleSections():Array<ListSection<SelectOption>>
		return [
			new ListSection("admins", "Admins", [new SelectOption("Admin", "admin")]),
			new ListSection("members", "Members", [
				new SelectOption("Editor", "editor"),
				new SelectOption("Viewer", "viewer"),
				new SelectOption("Suspended", "suspended", true)
			])
		];

	function tagOptions():Array<SelectOption>
		return [
			new SelectOption("Frontend", "frontend"),
			new SelectOption("Backend", "backend"),
			new SelectOption("Design", "design"),
			new SelectOption("QA", "qa")
		];

	function chipItems():Array<String>
		return csv(chipItemsCsv);

	function chipSelected():Array<String>
		return csv(chipSelectedCsv);

	function toggleChip(chip:String) {
		var selected = chipSelected();
		var index = selected.indexOf(chip);
		if (index >= 0) selected.splice(index, 1) else selected.push(chip);
		chipSelectedCsv = selected.join(",");
	}

	function tabItems():Array<TabbarItem>
		return [
			new TabbarItem("home", "Home", Menu),
			new TabbarItem("orders", "Orders", Info, "3"),
			new TabbarItem("account", "Account", Check)
		];

	function timelineItems():Array<TimelineItem>
		return [
			new TimelineItem("placed", "Order placed", "09:12", "Payment authorised", Check, Tone.Success, true),
			new TimelineItem("packed", "Packed", "10:40", "Warehouse A", null, Tone.Accent),
			new TimelineItem("shipped", "Shipped", "12:05", "In transit", Info, Tone.Default),
			new TimelineItem("delivered", "Delivered", "—", "Pending hand-off", null, Tone.Muted)
		];

	function startRefresh() {
		ptrRefreshing = true;
		ptrRefreshes++;
	}

	function closeFullscreen() {
		fullscreenOpen = false;
		fullscreenCloses++;
	}

	function removeChip(chip:String) {
		var items = [for (item in chipItems()) if (item != chip) item];
		var selected = [for (item in chipSelected()) if (item != chip) item];
		chipItemsCsv = items.join(",");
		chipSelectedCsv = selected.join(",");
	}

	function render()
		<Card id="mobile-card">
			<header>
				<Heading id="mobile-heading" level={HeadingLevel.H2}>Mobile controls</Heading>
			</header>
			<body>
			<Stack id="mobile-demo" direction={Column} gap={Space.Md}>
				<Text id="search-caption">SearchBar: clear button, Enter submit and Escape clear.</Text>
				<SearchBar
					id="mobile-search"
					value={searchQuery}
					onChange={q -> searchQuery = q}
					onSubmit={q -> searchSubmitted = q}
					placeholder="Search demos"
					ariaLabel="Search demos"
				/>
				<Text id="search-mirror">{"query=" + searchQuery + " submitted=" + searchSubmitted}</Text>
				<Text id="sheet-caption">Bottom sheet with detents, a drag grabber and focus-trapped actions.</Text>
				<Stack id="sheet-actions" direction={Row} gap={Space.Sm}>
					<Button id="mobile-open-sheet" variant={Variant.Secondary} onPress={() -> { sheetOpen = true; sheetDetent = 0; }}>Open sheet</Button>
					<Text id="sheet-mirror">{"open=" + sheetOpen + " detent=" + sheetDetent + " closed=" + sheetClosed + " applies=" + sheetApplies}</Text>
				</Stack>
				<Sheet
					id="demo-sheet"
					open={sheetOpen}
					onClose={closeSheet}
					title="Filters"
					detents={[0.5, 0.9]}
					detent={sheetDetent}
					onDetentChange={d -> sheetDetent = d}
				>
					<body>
						<Text id="sheet-body-text">Drag the grabber, or focus it and use Up/Down, to snap between detents; drag down past half to dismiss.</Text>
						<Button id="sheet-apply" onPress={() -> { sheetApplies++; closeSheet(); }}>Apply filters</Button>
					</body>
					<footer>
						<Button id="sheet-cancel" variant={Variant.Secondary} onPress={closeSheet}>Cancel</Button>
					</footer>
				</Sheet>

				<Text id="actions-caption">Action sheet built on the same Sheet.</Text>
				<Stack id="actions-buttons" direction={Row} gap={Space.Sm}>
					<Button id="mobile-open-actions" variant={Variant.Secondary} onPress={() -> actionsOpen = true}>Open action sheet</Button>
					<Text id="actions-mirror">{"open=" + actionsOpen + " selected=" + actionSelected + " closed=" + actionClosed}</Text>
				</Stack>
				<ActionSheet
					id="demo-action-sheet"
					open={actionsOpen}
					onClose={closeActions}
					title="Order actions"
					message="Choose what to do with this order."
					items={actionItems()}
					onSelect={id -> actionSelected = id}
				/>

				<Text id="seg-caption">Segmented control (arrow keys, Home/End).</Text>
				<SegmentedControl id="mobile-segmented" options={segOptions()} value={segValue} onChange={v -> segValue = v} ariaLabel="View mode" />
				<Text id="seg-mirror">{"value=" + segValue}</Text>

				<Field id="mobile-stepper-field" htmlFor="mobile-stepper" label="Quantity" hint="Steps of 2, range 0-10.">
					<Stepper id="mobile-stepper" value={stepperValue} min={0} max={10} step={2} onChange={v -> stepperValue = v} ariaLabel="Quantity" />
				</Field>
				<Text id="stepper-mirror">{"value=" + Std.string(Math.round(stepperValue))}</Text>

				<Text id="chips-caption">Selectable and removable chips.</Text>
				<Stack id="chips-row" direction={Row} gap={Space.Sm}>
					<for {chip in chipItems()}>
						<Chip
							id={"chip-" + chip}
							label={chip}
							selected={chipSelected().indexOf(chip) >= 0}
							onSelect={() -> toggleChip(chip)}
							removable={true}
							onRemove={() -> removeChip(chip)}
						/>
					</for>
				</Stack>
				<Text id="chip-mirror">{"selected=" + chipSelectedCsv + " chips=" + chipItemsCsv}</Text>

				<Text id="picker-caption">Wheel picker: drag a column or use Up/Down.</Text>
				<Stack id="picker-buttons" direction={Row} gap={Space.Sm}>
					<Button id="mobile-open-picker" variant={Variant.Secondary} onPress={() -> pickerOpen = true}>Open picker</Button>
					<Text id="picker-mirror">{"open=" + pickerOpen + " selected=" + pickerSelectedCsv + " closed=" + pickerClosed}</Text>
				</Stack>
				<Picker
					id="demo-picker"
					open={pickerOpen}
					onClose={closePicker}
					title="Pick options"
					columns={pickerColumns()}
					selected={pickerSelected()}
					onChange={vals -> pickerSelectedCsv = vals.join(",")}
				/>

				<Text id="smart-caption">SmartSelect: searchable single select with groups; opens a popover on wide screens and a sheet on narrow screens.</Text>
				<Field id="smart-role-field" htmlFor="smart-role" label="Role" hint="Search and pick a role.">
					<SmartSelect id="smart-role" sections={roleSections()} searchable={true} value={smartRole} onChange={v -> smartRole = v} ariaLabel="Role" />
				</Field>
				<Text id="smart-role-mirror">{"value=" + smartRole}</Text>

				<Text id="smart-tags-caption">SmartSelect: multiple select with search and a Done button.</Text>
				<Field id="smart-tags-field" htmlFor="smart-tags" label="Tags">
					<SmartSelect
						id="smart-tags"
						multiple={true}
						options={tagOptions()}
						values={smartTags()}
						onValuesChange={vals -> smartTagsCsv = vals.join(",")}
						searchable={true}
						placeholder="Choose tags"
						ariaLabel="Tags"
					/>
				</Field>
				<Text id="smart-tags-mirror">{"values=" + smartTagsCsv}</Text>

				<Text id="navbar-caption">Navbar with back button, title/subtitle and an action slot.</Text>
				<Navbar id="demo-navbar" title="Orders" subtitle="12 open" back={true} onBack={() -> navbarBacks++}>
					<right><Button id="navbar-action" variant={Variant.Secondary} onPress={() -> navbarActions++}>New</Button></right>
				</Navbar>
				<Text id="navbar-mirror">{"backs=" + navbarBacks + " actions=" + navbarActions}</Text>

				<Text id="tabbar-caption">Bottom tabbar with icons, a badge and arrow-key navigation.</Text>
				<Tabbar id="demo-tabbar" items={tabItems()} active={tabActive} onChange={id -> tabActive = id} ariaLabel="Demo tabs" />
				<Text id="tabbar-mirror">{"active=" + tabActive}</Text>

				<Text id="fab-caption">Floating action button (inline; BottomRight/BottomLeft fixed positions are available).</Text>
				<Stack id="fab-row" direction={Row} gap={Space.Sm} align={Align.Center}>
					<Fab id="demo-fab" icon={Plus} label="Add item" ariaLabel="Add item" onPress={() -> fabPresses++} />
					<Fab id="demo-fab-disabled" icon={Plus} ariaLabel="Disabled action" disabled={true} onPress={() -> fabPresses++} />
					<Text id="fab-mirror">{"presses=" + fabPresses}</Text>
				</Stack>

				<Text id="timeline-caption">Timeline with time, tone-coloured dots and an active step.</Text>
				<Timeline id="demo-timeline" items={timelineItems()} />

				<Text id="ptr-caption">Pull-to-refresh scroll region (the Refresh button is the keyboard path).</Text>
				<PullToRefresh id="demo-ptr" onRefresh={startRefresh} refreshing={ptrRefreshing} height={110} threshold={64}>
					<body>
						<Stack id="ptr-body" direction={Column} gap={Space.Sm}>
							<Text id="ptr-text">Pull down at the top to refresh. The content stays scrollable.</Text>
							<Button id="ptr-inner" variant={Variant.Secondary} onPress={() -> ptrInner++}>Inner action</Button>
						</Stack>
					</body>
				</PullToRefresh>
				<Stack id="ptr-actions" direction={Row} gap={Space.Sm} align={Align.Center}>
					<Button id="ptr-complete" variant={Variant.Secondary} disabled={!ptrRefreshing} onPress={() -> ptrRefreshing = false}>Complete refresh</Button>
					<Text id="ptr-mirror">{"refreshes=" + ptrRefreshes + " refreshing=" + ptrRefreshing + " inner=" + ptrInner}</Text>
				</Stack>

				<Text id="fullscreen-caption">Full-screen Modal variant.</Text>
				<Stack id="fullscreen-actions" direction={Row} gap={Space.Sm} align={Align.Center}>
					<Button id="mobile-open-fullscreen" variant={Variant.Secondary} onPress={() -> fullscreenOpen = true}>Open full-screen dialog</Button>
					<Text id="fullscreen-mirror">{"open=" + fullscreenOpen + " closes=" + fullscreenCloses}</Text>
				</Stack>
				<Modal id="demo-fullscreen-modal" open={fullscreenOpen} onClose={closeFullscreen} title="Full-screen dialog" fullScreen={true}>
					<body>
						<Text id="fullscreen-body-text">This dialog fills the viewport and respects the safe-area insets.</Text>
					</body>
					<footer>
						<Button id="fullscreen-close" onPress={closeFullscreen}>Done</Button>
					</footer>
				</Modal>
			</Stack>
			</body>
		</Card>;
}
