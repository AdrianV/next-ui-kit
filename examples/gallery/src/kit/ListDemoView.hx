package kit;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.HeadingLevel;
import nextui.Space;
import nextui.Variant;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.collections.ListAction;
import nextui.collections.ListSection;
import nextui.data.SelectionMode;
import nextui.forms.TextField;
import nextui.nav.Accordion;
import nextui.nav.AccordionItem;
import nextui.nav.List;
import nextui.nav.ListItem;
import nextui.nav.VirtualList;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;

/** Phase 2 fixture: media/grouped/index/swipe/reorder lists, composable accordion and virtual sections. */
class ListDemoView extends View {
	@:state var mediaSelectedCsv:String = "c1";
	@:state var customSelectedCsv:String = "";
	@:state var groupedSelectedCsv:String = "alice";
	@:state var groupedActive:String = null;
	@:state var swipeSelected:String = "sw-1";
	@:state var swipeLastAction:String = "none";
	@:state var reorderCsv:String = "r1,r2,r3,r4";
	@:state var accordionOpenCsv:String = "acc-embedded";
	@:state var embeddedInput:String = "";
	@:state var embeddedPresses:Int = 0;
	@:state var vsActive:String = null;
	@:state var vsSelectedCsv:String = "";
	@:state var vsEndCount:Int = 0;
	@:state var vsActivated:String = "none";
	@:state var vlistBehCsv:String = "vb1,vb2,vb3,vb4";
	@:state var vlistBehAction:String = "none";

	var vsHandle:CollectionHandle = null;
	var vlistBehHandle:CollectionHandle = null;

	function csv(value:String):Array<String>
		return value.length == 0 ? [] : value.split(",");

	// ---- media / custom rows

	function mediaContacts():Array<ListItem>
		return [
			new ListItem("c1", "Alice Johnson", "Product designer", null, false, null, "AJ"),
			new ListItem("c2", "Ben Carter", "Frontend engineer", null, false, null, "BC"),
			new ListItem("c3", "Chloe Diaz", "Research lead", null, false, "2", "CD"),
			new ListItem("c4", "Dev Patel", "Backend engineer", null, false, null, "DP"),
			new ListItem("c5", "Eva Novak", "Design manager", null, false, null, "EN"),
			new ListItem("c6", "Finn Okafor", "Data analyst", null, false, null, "FO")
		];

	function customItems():Array<ListItem>
		return mediaContacts().slice(0, 3);

	function customRow(item:ListItem, state:ItemState):RenderResult
		return <span id={"custom-row-" + item.id} data-row-active={state.active ? "true" : "false"} data-row-selected={state.selected ? "true" : "false"}>{"★ " + item.label + " · " + item.description}</span>;

	// ---- grouped contacts with index rail

	function groupedSections():Array<ListSection<ListItem>> {
		return [
			new ListSection("A", "A", [
				new ListItem("alice", "Alice Johnson", "Product designer", null, false, null, "AJ"),
				new ListItem("adam", "Adam Lee", "Platform engineer", null, false, null, "AL")
			]),
			new ListSection("B", "B", [
				new ListItem("bob", "Bob Smith", "Sales", null, false, "1", "BS"),
				new ListItem("bella", "Bella Rossi", "Support", null, false, null, "BR")
			]),
			new ListSection("C", "C", [
				new ListItem("cara", "Cara Ng", "Finance", null, false, null, "CN"),
				new ListItem("carl", "Carl Weber", "Operations", null, false, null, "CW")
			]),
			new ListSection("D", "D", [
				new ListItem("dan", "Dan Brown", "Legal", null, false, null, "DB"),
				new ListItem("dana", "Dana Kim", "People", null, false, null, "DK")
			])
		];
	}

	// ---- swipe actions

	function swipeItems():Array<ListItem>
		return [
			new ListItem("sw-1", "Swipe row one", "Use the actions toggle or swipe left"),
			new ListItem("sw-2", "Swipe row two", "Destructive action example"),
			new ListItem("sw-3", "Swipe row three", "Second row for selection"),
			new ListItem("sw-4", "Swipe row four", "Last swipe row")
		];

	function swipeActionsFor(item:ListItem):Array<ListAction>
		return [new ListAction("edit", "Edit"), new ListAction("delete", "Delete", null, true)];

	function handleSwipeAction(item:ListItem, action:String) {
		swipeLastAction = item.id + ":" + action;
	}

	// ---- reorder

	function reorderItems():Array<ListItem>
		return [for (id in csv(reorderCsv)) new ListItem(id, "Row " + id.substring(1), "Drag the handle or use ArrowUp/ArrowDown")];

	function handleReorder(items:Array<ListItem>) {
		reorderCsv = [for (item in items) item.id].join(",");
	}

	// ---- empty / loading

	function emptyItems():Array<ListItem>
		return [];

	// ---- composable accordion

	function embeddedAccordionBody(item:AccordionItem):RenderResult
		return <div id="acc-embedded-body">
			<Stack direction={Row} gap={Space.Sm} align={Center} wrap={true}>
				<TextField id="acc-embedded-input" value={embeddedInput} onChange={v -> embeddedInput = v} placeholder="Type here" ariaLabel="Embedded text" />
				<Button id="acc-embedded-button" variant={Variant.Secondary} onPress={() -> embeddedPresses = embeddedPresses + 1}>Press</Button>
				<Text id="acc-embedded-mirror">{embeddedInput + ":" + embeddedPresses}</Text>
			</Stack>
		</div>;

	function customAccordionTitle(item:AccordionItem):RenderResult
		return <span id="acc-custom-title">{"★ " + item.title}</span>;

	function listAccordionItems():Array<AccordionItem> {
		var embedded = new AccordionItem("acc-embedded", "Embedded controls", null);
		embedded.render = embeddedAccordionBody;
		var titled = new AccordionItem("acc-titled", "Fallback title", "Plain content panel", false);
		titled.renderTitle = customAccordionTitle;
		var plain = new AccordionItem("acc-plain", "Plain section", "Plain body text");
		return [embedded, titled, plain];
	}

	// ---- virtual list with sections, sticky headers and end-reached

	function sectionItems(prefix:String):Array<String>
		return [for (i in 1...13) prefix + "-" + StringTools.lpad(Std.string(i), "0", 2)];

	function vlistSections():Array<ListSection<String>>
		return [
			new ListSection("a", "Group A", sectionItems("A")),
			new ListSection("b", "Group B", sectionItems("B")),
			new ListSection("c", "Group C", sectionItems("C")),
			new ListSection("d", "Group D", sectionItems("D"))
		];

	function vlistSectionRow(row:String, state:ItemState):RenderResult {
		var number = Std.parseInt(row.substring(2));
		var height = 40 + ((number % 3) * 20);
		return <div id={"vs-body-" + row} data-row-active={state.active ? "true" : "false"} data-row-selected={state.selected ? "true" : "false"} style={{height: Std.string(height) + "px"}}>{row}</div>;
	}

	function vsGotoC() {
		if (vsHandle != null) vsHandle.scrollToKey("c");
	}

	function vsGotoD() {
		if (vsHandle != null) vsHandle.scrollToKey("d");
	}

	function vsEnd() {
		if (vsHandle != null) vsHandle.scrollToIndex(47);
	}

	function vsHead() {
		if (vsHandle != null) vsHandle.scrollToIndex(0);
	}

	// ---- virtual list swipe / reorder

	function vlistBehItems():Array<String>
		return csv(vlistBehCsv);

	function vlistBehRow(row:String, state:ItemState):RenderResult
		return <div id={"vb-body-" + row} style={{height: "30px"}}>{row}</div>;

	function vlistBehActions(row:String):Array<ListAction>
		return [new ListAction("edit", "Edit"), new ListAction("delete", "Delete", null, true)];

	function handleVlistAction(row:String, action:String) {
		vlistBehAction = row + ":" + action;
	}

	function railSections():Array<ListSection<ListItem>> {
		var out:Array<ListSection<ListItem>> = [];
		var labels = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T"];
		for (label in labels) {
			out.push(new ListSection(label, "Group " + label, [
				new ListItem("rail-" + label + "-1", "Contact " + label + " 1", "Group " + label),
				new ListItem("rail-" + label + "-2", "Contact " + label + " 2", "Group " + label)
			]));
		}
		return out;
	}

	function handleVlistReorder(next:Array<String>) {
		vlistBehCsv = next.join(",");
	}

	function render()
		<Card id="list-card">
			<header>
				<Heading id="list-heading" level={HeadingLevel.H2}>Lists, grouped lists and accordion</Heading>
			</header>
			<body>
				<Stack id="list-demo" direction={Column} gap={Space.Md}>
					<Text id="media-heading">Media list with avatar rows</Text>
					<List
						id="media-list"
						items={mediaContacts()}
						itemKey={item -> item.id}
						selectionMode={SelectionMode.Single}
						selectedKeys={csv(mediaSelectedCsv)}
						onSelectedChange={keys -> mediaSelectedCsv = keys.join(",")}
						ariaLabel="Team members"
					/>
					<Text id="media-mirror">{"selected=" + mediaSelectedCsv}</Text>

					<Text id="custom-heading">Composable list with custom item renderer</Text>
					<List
						id="custom-list"
						items={customItems()}
						itemKey={item -> item.id}
						renderItem={customRow}
						selectionMode={SelectionMode.Single}
						selectedKeys={csv(customSelectedCsv)}
						onSelectedChange={keys -> customSelectedCsv = keys.join(",")}
						ariaLabel="Custom rows"
					/>
					<Text id="custom-mirror">{"selected=" + customSelectedCsv}</Text>

					<Text id="grouped-heading">Grouped contacts with sticky headers and index rail</Text>
					<div id="grouped-scroll" style={{height: "190px", overflow: "auto"}}>
						<List
							id="grouped-list"
							sections={groupedSections()}
							itemKey={item -> item.id}
							showIndex={true}
							inset={true}
							stickyHeaders={true}
							selectionMode={SelectionMode.Single}
							selectedKeys={csv(groupedSelectedCsv)}
							onSelectedChange={keys -> groupedSelectedCsv = keys.join(",")}
							activeKey={groupedActive}
							onActiveChange={k -> groupedActive = k}
							ariaLabel="Contacts"
						/>
					</div>
					<Text id="grouped-mirror">{"selected=" + groupedSelectedCsv + " active=" + (groupedActive == null ? "none" : groupedActive)}</Text>

					<Text id="rail-heading">Grouped list with an independently scrollable index rail</Text>
					<div id="rail-scroll" style={{height: "140px", overflow: "auto"}}>
						<List
							id="rail-list"
							sections={railSections()}
							itemKey={item -> item.id}
							showIndex={true}
							ariaLabel="Rail contacts"
						/>
					</div>

					<Text id="swipe-heading">Swipe actions with a keyboard-accessible actions toggle</Text>
					<List
						id="swipe-list"
						items={swipeItems()}
						itemKey={item -> item.id}
						selected={swipeSelected}
						onSelect={id -> swipeSelected = id}
						swipeActions={swipeActionsFor}
						onAction={handleSwipeAction}
						ariaLabel="Swipe actions"
					/>
					<Text id="swipe-mirror">{"selected=" + swipeSelected + " action=" + swipeLastAction}</Text>

					<Text id="reorder-heading">Reorderable list (drag handle or ArrowUp/ArrowDown)</Text>
					<List
						id="reorder-list"
						items={reorderItems()}
						itemKey={item -> item.id}
						reorderable={true}
						onReorder={handleReorder}
						ariaLabel="Reorderable list"
					/>
					<Text id="reorder-mirror">{reorderCsv}</Text>

					<Text id="status-heading">Empty and loading states</Text>
					<List id="empty-list" items={emptyItems()} emptyText="No results" ariaLabel="Empty list" />
					<List id="loading-list" items={emptyItems()} loading={true} loadingText="Loading contacts…" ariaLabel="Loading list" />

					<Text id="accordion-heading">Composable accordion</Text>
					<Accordion
						id="list-demo-accordion"
						items={listAccordionItems()}
						open={csv(accordionOpenCsv)}
						onOpenChange={next -> accordionOpenCsv = next.join(",")}
					/>

					<Text id="vs-heading">Virtual list with sections, sticky headers and end-reached</Text>
					<VirtualList
						id="vlist-sections"
						sections={vlistSections()}
						itemKey={row -> row}
						renderItem={vlistSectionRow}
						height={240}
						itemHeight={48}
						stickyHeaders={true}
						activeKey={vsActive}
						onActiveChange={k -> vsActive = k}
						selectionMode={SelectionMode.Multiple}
						selectedKeys={csv(vsSelectedCsv)}
						onSelectedChange={rows -> vsSelectedCsv = rows.join(",")}
						onActivate={row -> vsActivated = row}
						onEndReached={() -> vsEndCount = vsEndCount + 1}
						endReachedThreshold={1.0}
						handle={h -> vsHandle = h}
						ariaLabel="Grouped virtual list"
					/>
					<Stack id="vs-actions" direction={Row} gap={Space.Sm} align={Center} wrap={true}>
						<Button id="vs-goto-c" variant={Variant.Secondary} onPress={vsGotoC}>Group C</Button>
						<Button id="vs-goto-d" variant={Variant.Secondary} onPress={vsGotoD}>Group D</Button>
						<Button id="vs-end" variant={Variant.Secondary} onPress={vsEnd}>End</Button>
						<Button id="vs-head" variant={Variant.Secondary} onPress={vsHead}>Head</Button>
						<Text id="vs-mirror">{"active=" + (vsActive == null ? "none" : vsActive) + " activated=" + vsActivated + " selected=" + vsSelectedCsv + " end=" + Std.string(vsEndCount)}</Text>
					</Stack>

					<Text id="vb-heading">Virtual list swipe/reorder</Text>
					<VirtualList
						id="vlist-behavior"
						items={vlistBehItems()}
						itemKey={row -> row}
						renderItem={vlistBehRow}
						height={200}
						itemHeight={48}
						swipeActions={vlistBehActions}
						onAction={handleVlistAction}
						reorderable={true}
						onReorder={handleVlistReorder}
						handle={h -> vlistBehHandle = h}
						ariaLabel="Virtual list behaviors"
					/>
					<Text id="vb-mirror">{"order=" + vlistBehCsv + " action=" + vlistBehAction}</Text>
				</Stack>
			</body>
		</Card>;
}
