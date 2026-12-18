package kit;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.HeadingLevel;
import nextui.Space;
import nextui.Variant;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.data.Column;
import nextui.data.DataSource;
import nextui.data.DataSourceRequest;
import nextui.data.DataSourceResult;
import nextui.data.SelectionMode;
import nextui.data.VirtualGrid;
import nextui.forms.ComboBox;
import nextui.forms.Field;
import nextui.forms.LookupField;
import nextui.forms.Presentation;
import nextui.nav.VirtualList;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;
import tink.core.Promise;
import tink.core.Promise.PromiseTrigger;

typedef RemoteLookupRequest = {
	var query:String;
	var trigger:PromiseTrigger<DataSourceResult<OrderRow>>;
}

/** Phase 1 fixture: composable lookup fields, markup lookup, variable-height collections. */
class LookupDemoView extends View {
	@:skipCheck @:attribute var lookupSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var listSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var markupSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var vgridSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var remoteSource:DataSource<OrderRow>;

	@:state var lookupValue:String = "";
	@:state var lookupSelected:String = "none";
	@:state var mobileLookupValue:String = "";
	@:state var mobileLookupSelected:String = "none";
	@:state var listValue:String = "";
	@:state var listSelected:String = "none";
	@:state var remoteValue:String = "";
	@:state var remoteSelected:String = "none";
	@:state var markupOpen:Bool = false;
	@:state var markupText:String = "";
	@:state var markupActive:String = null;
	@:state var markupPicked:String = "none";
	@:state var vlistActive:String = null;
	@:state var vlistSelectedCsv:String = "";
	@:state var vlistActivated:String = "none";
	@:state var vlistExpanded:String = "";
	@:state var vgridActive:String = null;
	@:state var vgridSelectedCsv:String = "";
	@:state var vgridExpandedCsv:String = "";
	@:state var vgridActivated:String = "none";
	@:state var sizeProbe:Bool = false;

	var vlistHandle:CollectionHandle = null;
	var vgridHandle:CollectionHandle = null;
	var markupHandle:CollectionHandle = null;

	public static function createRemote(requests:Array<RemoteLookupRequest>):DataSource<OrderRow> {
		return new DataSource([], GridData.lookupColumns(), {
			rowKey: row -> row.id,
			loader: (request:DataSourceRequest<OrderRow>) -> {
				var trigger:PromiseTrigger<DataSourceResult<OrderRow>> = Promise.trigger();
				requests.push({query: request.search, trigger: trigger});
				return trigger.asPromise();
			}
		});
	}

	function csv(value:String):Array<String>
		return value.length == 0 ? [] : value.split(",");

	function vlistSelected():Array<String>
		return csv(vlistSelectedCsv);

	function vgridSelected():Array<String>
		return csv(vgridSelectedCsv);

	function vgridExpanded():Array<String>
		return csv(vgridExpandedCsv);

	function lookupLabel(row:OrderRow):String
		return row.customer;

	function lookupListRow(row:OrderRow, state:ItemState):RenderResult
		return <span id={"list-row-" + row.id} data-row-active={state.active ? "true" : "false"}><strong>{row.customer}</strong> <span>{row.region}</span></span>;

	// ---- variable-height virtual list

	function vlistItems():Array<String>
		return [for (i in 0...300) "vrow-" + (i + 1)];

	function vlistContentHeight(row:String):Int {
		var index = Std.parseInt(row.substring(5));
		if (row == vlistExpanded) return 120;
		return (index % 3) * 20 + 40;
	}

	function vlistRow(row:String, state:ItemState):RenderResult
		return <div id={"vlist-body-" + row} data-row-index={Std.string(state.index)} data-row-active={state.active ? "true" : "false"} data-row-selected={state.selected ? "true" : "false"} style={{height: Std.string(vlistContentHeight(row)) + "px"}}>{row}</div>;

	function vlistExpand()
		vlistExpanded = vlistExpanded == "vrow-5" ? "" : "vrow-5";

	function vlistToTail() {
		if (vlistHandle != null) vlistHandle.scrollToIndex(295);
	}

	function vlistToHead() {
		if (vlistHandle != null) vlistHandle.scrollToIndex(0);
	}

	// ---- variable-height virtual grid with row detail

	function vgridRowDetail(row:OrderRow):RenderResult {
		var index = Std.parseInt(row.id.substring(2));
		var height = 50 + (index % 3) * 20;
		return <div id={"vgrid-detail-" + row.id} data-detail-for={row.id} style={{height: Std.string(height) + "px"}}>{"Detail for " + row.customer}</div>;
	}

	function vgridToMid() {
		if (vgridHandle != null) vgridHandle.scrollToIndex(199);
	}

	function vgridToHead() {
		if (vgridHandle != null) vgridHandle.scrollToIndex(0);
	}

	// ---- lookup built purely in markup from ComboBox + VirtualGrid

	function markupInput(text:String) {
		markupText = text;
		markupActive = null;
		markupSource.setSearch(text);
	}

	function markupOpenChange(next:Bool) {
		markupOpen = next;
		if (!next) {
			markupActive = null;
			if (markupSource.search() != "") markupSource.setSearch("");
		}
	}

	function markupChoose(row:OrderRow) {
		markupText = row.customer;
		markupPicked = row.id;
		markupActive = null;
		if (markupSource.search() != "") markupSource.setSearch("");
		markupOpen = false;
	}

	function markupNavigate(delta:Int):Bool {
		if (markupHandle != null) return markupHandle.moveActive(delta);
		var rows = markupSource.filteredRows();
		if (rows.length == 0) return false;
		markupActive = markupSource.keyOf(rows[delta >= 0 ? 0 : rows.length - 1]);
		return true;
	}

	function markupNavigatePage(delta:Int):Bool {
		if (markupHandle != null) return markupHandle.moveActivePage(delta);
		return markupNavigate(delta);
	}

	function markupNavigateEdge(first:Bool):Bool {
		if (markupHandle != null) return markupHandle.moveActiveEdge(first);
		var rows = markupSource.filteredRows();
		if (rows.length == 0) return false;
		markupActive = markupSource.keyOf(rows[first ? 0 : rows.length - 1]);
		return true;
	}

	function markupActivate():Bool {
		if (markupHandle != null) return markupHandle.activateActive();
		if (markupActive == null) return false;
		for (row in markupSource.filteredRows()) if (markupSource.keyOf(row) == markupActive) {
			markupChoose(row);
			return true;
		}
		return false;
	}

	function markupActiveId():Null<String>
		return markupActive == null ? null : "markup-grid-row-" + markupActive;

	function vlistMirror():String
		return vlistActive == null ? "none" : vlistActive;

	function vgridMirror():String
		return vgridActive == null ? "none" : vgridActive;

	function render()
		<Card id="lookup-card">
			<header>
				<Heading id="lookup-heading" level={HeadingLevel.H2}>Lookup fields and virtual collections</Heading>
			</header>
			<body>
				<Stack id="lookup-demo" direction={Column} gap={Space.Md}>
					<Field id="lookup-field" htmlFor="lookup" label="Customer lookup" hint="Type to filter; arrows move the active row; Enter selects.">
						<LookupField
							id="lookup"
							source={lookupSource}
							value={lookupValue}
							onChange={k -> lookupValue = k}
							onSelect={row -> lookupSelected = row.id}
							label={lookupLabel}
							placeholder="Search customers"
							clearable={true}
							ariaLabel="Customer lookup"
							ariaDescribedBy="lookup-field-hint lookup-field-error"
							presentation={Presentation.Popover}
						/>
					</Field>
					<Text id="lookup-mirror">{"value=" + lookupValue + " selected=" + lookupSelected}</Text>

					<Field id="lookup-mobile-field" htmlFor="lookup-mobile" label="Customer lookup (Auto: popover on wide, sheet on narrow)">
						<LookupField
							id="lookup-mobile"
							source={lookupSource}
							value={mobileLookupValue}
							onChange={k -> mobileLookupValue = k}
							onSelect={row -> mobileLookupSelected = row.id}
							label={lookupLabel}
							placeholder="Search customers"
							clearable={true}
							ariaLabel="Mobile customer lookup"
							presentation={Presentation.Auto}
						/>
					</Field>
					<Text id="lookup-mobile-mirror">{"value=" + mobileLookupValue + " selected=" + mobileLookupSelected}</Text>

					<Field id="lookup-list-field" htmlFor="lookup-list" label="Customer autocomplete">
						<LookupField
							id="lookup-list"
							source={listSource}
							value={listValue}
							onChange={k -> listValue = k}
							onSelect={row -> listSelected = row.id}
							label={lookupLabel}
							renderItem={lookupListRow}
							placeholder="Search customers"
							ariaLabel="Customer autocomplete"
							presentation={Presentation.Popover}
						/>
					</Field>
					<Text id="lookup-list-mirror">{"value=" + listValue + " selected=" + listSelected}</Text>

					<Field id="remote-lookup-field" htmlFor="remote-lookup" label="Remote lookup">
						<LookupField
							id="remote-lookup"
							source={remoteSource}
							value={remoteValue}
							onChange={k -> remoteValue = k}
							onSelect={row -> remoteSelected = row.id}
							label={lookupLabel}
							placeholder="Search remote customers"
							debounceMs={0}
							ariaLabel="Remote lookup"
							presentation={Presentation.Popover}
						/>
					</Field>
					<Text id="remote-mirror">{"value=" + remoteValue + " selected=" + remoteSelected}</Text>

					<Field id="markup-lookup-field" htmlFor="markup-lookup" label="Markup-composed lookup (ComboBox + VirtualGrid)">
						<ComboBox
							id="markup-lookup"
							panelId="markup-lookup-panel"
							value={markupText}
							onChange={markupInput}
							open={markupOpen}
							onOpenChange={markupOpenChange}
							hasPopup="grid"
							activeDescendantId={markupActiveId()}
							onPanelNavigate={markupNavigate}
							onPanelNavigatePage={markupNavigatePage}
							onPanelNavigateEdge={markupNavigateEdge}
							onPanelActivate={markupActivate}
							placeholder="Type to filter"
							ariaLabel="Markup customer lookup"
						>
							<panel>
								<VirtualGrid
									id="markup-grid"
									columns={markupSource.columns}
									rows={markupSource.filteredRows()}
									rowKey={row -> markupSource.keyOf(row)}
									height={200}
									activeKey={markupActive}
									onActiveChange={k -> markupActive = k}
									onActivate={row -> markupChoose(row)}
									activateOnClick={true}
									focusable={false}
									handle={h -> markupHandle = h}
									ariaLabel="Markup lookup results"
								/>
							</panel>
						</ComboBox>
					</Field>
					<Text id="markup-mirror">{"text=" + markupText + " picked=" + markupPicked}</Text>

					<Text id="vlist-heading">Variable-height virtual list</Text>
					<VirtualList
						id="vlist-variable"
						items={vlistItems()}
						itemKey={row -> row}
						renderItem={vlistRow}
						height={260}
						itemHeight={56}
						variableHeights={true}
						activeKey={vlistActive}
						onActiveChange={k -> vlistActive = k}
						selectionMode={SelectionMode.Multiple}
						selectedKeys={vlistSelected()}
						onSelectedChange={rows -> vlistSelectedCsv = rows.join(",")}
						onActivate={row -> vlistActivated = row}
						activateOnClick={true}
						handle={h -> vlistHandle = h}
						ariaLabel="Variable height list"
					/>
					<Stack id="vlist-actions" direction={Row} gap={Space.Sm}>
						<Button id="vlist-head" variant={Variant.Secondary} onPress={vlistToHead}>Head</Button>
						<Button id="vlist-tail" variant={Variant.Secondary} onPress={vlistToTail}>Tail</Button>
						<Button id="vlist-expand" variant={Variant.Secondary} onPress={vlistExpand}>Expand row 5</Button>
						<Text id="vlist-mirror">{"active=" + vlistMirror() + " activated=" + vlistActivated + " selected=" + vlistSelected().join(",")}</Text>
					</Stack>

					<Text id="vgrid-heading">Variable-height virtual grid with row detail</Text>
					<VirtualGrid
						id="vgrid"
						columns={vgridSource.columns}
						rows={vgridSource.filteredRows()}
						rowKey={row -> vgridSource.keyOf(row)}
						height={260}
						rowHeight={36}
						variableHeights={true}
						activeKey={vgridActive}
						onActiveChange={k -> vgridActive = k}
						selectionMode={SelectionMode.Multiple}
						selectedKeys={vgridSelected()}
						onSelectedChange={rows -> vgridSelectedCsv = rows.join(",")}
						onActivate={row -> vgridActivated = row.id}
						activateOnClick={true}
						rowDetail={vgridRowDetail}
						expandedKeys={vgridExpanded()}
						onExpandedChange={rows -> vgridExpandedCsv = rows.join(",")}
						handle={h -> vgridHandle = h}
						ariaLabel="Variable height grid"
					/>
					<Stack id="vgrid-actions" direction={Row} gap={Space.Sm}>
						<Button id="vgrid-goto-head" variant={Variant.Secondary} onPress={vgridToHead}>Head</Button>
						<Button id="vgrid-goto-mid" variant={Variant.Secondary} onPress={vgridToMid}>Row 200</Button>
						<Text id="vgrid-mirror">{"active=" + vgridMirror() + " activated=" + vgridActivated + " selected=" + vgridSelected().join(",") + " expanded=" + vgridExpanded().join(",")}</Text>
					</Stack>

					<Stack id="size-probe-row" direction={Row} gap={Space.Sm}>
						<div id="size-probe" style={{height: sizeProbe ? "64px" : "20px"}}>probe</div>
						<Button id="size-probe-toggle" variant={Variant.Secondary} onPress={() -> sizeProbe = !sizeProbe}>Toggle size</Button>
					</Stack>
				</Stack>
			</body>
		</Card>;
}
