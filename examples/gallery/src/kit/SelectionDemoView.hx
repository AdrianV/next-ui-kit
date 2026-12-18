package kit;

import coconut.ui.View;
import nextui.HeadingLevel;
import nextui.Space;
import nextui.Variant;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.data.Column;
import nextui.data.DataSource;
import nextui.data.DataTable;
import nextui.data.SelectionMode;
import nextui.data.VirtualGrid;
import nextui.nav.List;
import nextui.nav.ListItem;
import nextui.nav.VirtualList;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;

/** Selection fixture: shared multi-select semantics on List, VirtualList, VirtualGrid and DataTable. */
class SelectionDemoView extends View {
	@:state var listCheckbox:Bool = false;
	@:state var listKeep:Bool = false;
	@:state var listFilter:Bool = false;
	@:state var listReverse:Bool = false;
	@:state var listSelectedCsv:String = "";
	@:state var vlistCheckbox:Bool = false;
	@:state var vlistKeep:Bool = false;
	@:state var vlistFilter:Bool = false;
	@:state var vlistReverse:Bool = false;
	@:state var vlistSelectedCsv:String = "";
	@:state var vgridCheckbox:Bool = true;
	@:state var vgridKeep:Bool = false;
	@:state var vgridFilter:Bool = false;
	@:state var vgridReverse:Bool = false;
	@:state var vgridSelectedCsv:String = "";
	@:state var tableCheckbox:Bool = true;
	@:state var tableKeep:Bool = false;
	@:state var tableFilter:Bool = false;
	var listHandle:CollectionHandle = null;
	var vlistHandle:CollectionHandle = null;
	var vgridHandle:CollectionHandle = null;
	var tableSource:DataSource<SelectionRow> = createTableSource();

	static function createTableSource():DataSource<SelectionRow>
		return new DataSource(selectionRows(), tableColumns(), {rowKey: row -> row.id, pageSize: 4});

	static function selectionRows():Array<SelectionRow> {
		var names = ["Alpha", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel"];
		var groups = ["A", "B", "A", "B", "A", "B", "A", "B"];
		return [for (i in 0...names.length) new SelectionRow("R" + Std.string(i + 1), names[i], groups[i])];
	}

	static function tableColumns():Array<Column<SelectionRow>> {
		return [
			new Column<SelectionRow>("name", "Name", row -> row.name, 180),
			new Column<SelectionRow>("group", "Group", row -> row.group, 120)
		];
	}

	function visibleItems(prefix:String, filter:Bool, reverse:Bool):Array<ListItem> {
		var all = [for (i in 0...8) new ListItem(prefix + Std.string(i + 1), "Item " + Std.string(i + 1), "Group " + (i % 2 == 0 ? "A" : "B"))];
		var items = filter ? [for (i in [0, 2, 4, 6]) all[i]] : all;
		if (reverse) {
			items = items.copy();
			items.reverse();
		}
		return items;
	}

	function vgridRows():Array<SelectionRow> {
		var rows = selectionRows();
		if (vgridFilter) rows = [for (row in rows) if (row.group == "A") row];
		if (vgridReverse) {
			rows = rows.copy();
			rows.reverse();
		}
		return rows;
	}

	function csv(text:String):Array<String>
		return text == null || text.length == 0 ? [] : text.split(",");

	function sortedKeys(keys:Array<String>):Array<String> {
		var copy = keys == null ? [] : keys.copy();
		copy.sort((a, b) -> a < b ? -1 : a > b ? 1 : 0);
		return copy;
	}

	function join(keys:Array<String>):String
		return sortedKeys(keys).join(",");

	function keyList(items:Array<ListItem>):String {
		return [for (item in items) item.id].join(",");
	}

	function rowKeys(rows:Array<SelectionRow>):String {
		return [for (row in rows) row.id].join(",");
	}

	function render()
		<Card id="selection-card">
			<header>
				<Heading id="selection-heading" level={HeadingLevel.H2}>Multi-select</Heading>
			</header>
			<body>
				<Stack id="selection-demo" direction={Column} gap={Space.Md}>
					<Text id="selection-hint">Plain click selects one row in non-checkbox mode; Ctrl/Cmd toggles, Shift selects a range, Ctrl/Cmd+Shift toggles a range. Checkbox mode toggles on any row/checkbox click and keeps other selections. Keep selection is off by default; enable it to preserve selection across filter/sort/page changes.</Text>

					<Text id="sel-list-title">List (non-checkbox default, app-mounted select-all)</Text>
					<Stack direction={Row} gap={Space.Sm}>
						<Button id="sel-list-checkbox" variant={Variant.Secondary} onPress={() -> listCheckbox = !listCheckbox}>{"Checkbox: " + (listCheckbox ? "on" : "off")}</Button>
						<Button id="sel-list-keep" variant={Variant.Secondary} onPress={() -> listKeep = !listKeep}>{"Keep: " + (listKeep ? "on" : "off")}</Button>
						<Button id="sel-list-filter" variant={Variant.Secondary} onPress={() -> listFilter = !listFilter}>{"Filter: " + (listFilter ? "on" : "off")}</Button>
						<Button id="sel-list-reverse" variant={Variant.Secondary} onPress={() -> listReverse = !listReverse}>{"Reverse: " + (listReverse ? "on" : "off")}</Button>
						<Button id="sel-list-select-all" variant={Variant.Secondary} onPress={() -> if (listHandle != null) listHandle.selectAllVisible()}>Select all visible</Button>
						<Button id="sel-list-clear-visible" variant={Variant.Secondary} onPress={() -> if (listHandle != null) listHandle.clearVisibleSelection()}>Clear visible</Button>
						<Button id="sel-list-clear" variant={Variant.Secondary} onPress={() -> if (listHandle != null) listHandle.clearSelection()}>Clear all</Button>
					</Stack>
					<Text id="sel-list-mirror">{"checkbox=" + (listCheckbox ? "on" : "off") + " keep=" + (listKeep ? "on" : "off") + " visible=" + keyList(visibleItems("L", listFilter, listReverse)) + " selected=" + listSelectedCsv}</Text>
					<List
						id="sel-list"
						items={visibleItems("L", listFilter, listReverse)}
						itemKey={item -> item.id}
						selectionMode={SelectionMode.Multiple}
						checkboxSelection={listCheckbox}
						keepSelection={listKeep}
						selectedKeys={csv(listSelectedCsv)}
						onSelectedChange={keys -> listSelectedCsv = join(keys)}
						handle={h -> listHandle = h}
						ariaLabel="Selection list"
					/>

					<Text id="sel-vlist-title">VirtualList (non-checkbox default, app-mounted select-all)</Text>
					<Stack direction={Row} gap={Space.Sm}>
						<Button id="sel-vlist-checkbox" variant={Variant.Secondary} onPress={() -> vlistCheckbox = !vlistCheckbox}>{"Checkbox: " + (vlistCheckbox ? "on" : "off")}</Button>
						<Button id="sel-vlist-keep" variant={Variant.Secondary} onPress={() -> vlistKeep = !vlistKeep}>{"Keep: " + (vlistKeep ? "on" : "off")}</Button>
						<Button id="sel-vlist-filter" variant={Variant.Secondary} onPress={() -> vlistFilter = !vlistFilter}>{"Filter: " + (vlistFilter ? "on" : "off")}</Button>
						<Button id="sel-vlist-reverse" variant={Variant.Secondary} onPress={() -> vlistReverse = !vlistReverse}>{"Reverse: " + (vlistReverse ? "on" : "off")}</Button>
						<Button id="sel-vlist-select-all" variant={Variant.Secondary} onPress={() -> if (vlistHandle != null) vlistHandle.selectAllVisible()}>Select all visible</Button>
						<Button id="sel-vlist-clear-visible" variant={Variant.Secondary} onPress={() -> if (vlistHandle != null) vlistHandle.clearVisibleSelection()}>Clear visible</Button>
						<Button id="sel-vlist-clear" variant={Variant.Secondary} onPress={() -> if (vlistHandle != null) vlistHandle.clearSelection()}>Clear all</Button>
					</Stack>
					<Text id="sel-vlist-mirror">{"checkbox=" + (vlistCheckbox ? "on" : "off") + " keep=" + (vlistKeep ? "on" : "off") + " visible=" + keyList(visibleItems("V", vlistFilter, vlistReverse)) + " selected=" + vlistSelectedCsv}</Text>
					<VirtualList
						id="sel-vlist"
						items={visibleItems("V", vlistFilter, vlistReverse)}
						itemKey={item -> item.id}
						renderItem={(item, state) -> <div id={"sel-vlist-row-" + item.id}><span>{item.label}</span><span>{" · " + item.description}</span></div>}
						height={240}
						itemHeight={40}
						selectionMode={SelectionMode.Multiple}
						checkboxSelection={vlistCheckbox}
						keepSelection={vlistKeep}
						selectedKeys={csv(vlistSelectedCsv)}
						onSelectedChange={keys -> vlistSelectedCsv = join(keys)}
						handle={h -> vlistHandle = h}
						ariaLabel="Selection virtual list"
					/>

					<Text id="sel-vgrid-title">VirtualGrid (checkbox default, header select-all)</Text>
					<Stack direction={Row} gap={Space.Sm}>
						<Button id="sel-vgrid-checkbox" variant={Variant.Secondary} onPress={() -> vgridCheckbox = !vgridCheckbox}>{"Checkbox: " + (vgridCheckbox ? "on" : "off")}</Button>
						<Button id="sel-vgrid-keep" variant={Variant.Secondary} onPress={() -> vgridKeep = !vgridKeep}>{"Keep: " + (vgridKeep ? "on" : "off")}</Button>
						<Button id="sel-vgrid-filter" variant={Variant.Secondary} onPress={() -> vgridFilter = !vgridFilter}>{"Filter: " + (vgridFilter ? "on" : "off")}</Button>
						<Button id="sel-vgrid-reverse" variant={Variant.Secondary} onPress={() -> vgridReverse = !vgridReverse}>{"Reverse: " + (vgridReverse ? "on" : "off")}</Button>
						<Button id="sel-vgrid-app-select-all" variant={Variant.Secondary} onPress={() -> if (vgridHandle != null) vgridHandle.selectAllVisible()}>Select all visible</Button>
						<Button id="sel-vgrid-app-clear" variant={Variant.Secondary} onPress={() -> if (vgridHandle != null) vgridHandle.clearSelection()}>Clear all</Button>
					</Stack>
					<Text id="sel-vgrid-mirror">{"checkbox=" + (vgridCheckbox ? "on" : "off") + " keep=" + (vgridKeep ? "on" : "off") + " visible=" + rowKeys(vgridRows()) + " selected=" + vgridSelectedCsv}</Text>
					<VirtualGrid
						id="sel-vgrid"
						columns={tableColumns()}
						rows={vgridRows()}
						rowKey={row -> row.id}
						height={220}
						rowHeight={36}
						selectionMode={SelectionMode.Multiple}
						checkboxSelection={vgridCheckbox}
						keepSelection={vgridKeep}
						selectedKeys={csv(vgridSelectedCsv)}
						onSelectedChange={keys -> vgridSelectedCsv = join(keys)}
						handle={h -> vgridHandle = h}
						ariaLabel="Selection virtual grid"
					/>

					<Text id="sel-table-title">DataTable (checkbox default, header select-all, paging/filter/sort)</Text>
					<Stack direction={Row} gap={Space.Sm}>
						<Button id="sel-table-checkbox" variant={Variant.Secondary} onPress={() -> tableCheckbox = !tableCheckbox}>{"Checkbox: " + (tableCheckbox ? "on" : "off")}</Button>
						<Button id="sel-table-keep" variant={Variant.Secondary} onPress={() -> tableKeep = !tableKeep}>{"Keep: " + (tableKeep ? "on" : "off")}</Button>
						<Button id="sel-table-filter" variant={Variant.Secondary} onPress={() -> { tableFilter = !tableFilter; tableSource.setFilter("group", tableFilter ? "A" : ""); }}>{"Filter: " + (tableFilter ? "on" : "off")}</Button>
						<Button id="sel-table-sort" variant={Variant.Secondary} onPress={() -> tableSource.toggleSort("name")}>Sort name</Button>
						<Button id="sel-table-app-select-all" variant={Variant.Secondary} onPress={() -> tableSource.selectAllVisible()}>Select all visible</Button>
						<Button id="sel-table-app-clear-visible" variant={Variant.Secondary} onPress={() -> tableSource.deselectVisible()}>Clear visible</Button>
						<Button id="sel-table-app-clear" variant={Variant.Secondary} onPress={() -> tableSource.clearSelection()}>Clear all</Button>
					</Stack>
					<Text id="sel-table-mirror">{"checkbox=" + (tableCheckbox ? "on" : "off") + " keep=" + (tableKeep ? "on" : "off") + " visible=" + tableSource.visibleRowKeys().join(",") + " selected=" + join(tableSource.selectedKeys())}</Text>
					<DataTable
						id="sel-table"
						source={tableSource}
						selectionMode={SelectionMode.Multiple}
						checkboxSelection={tableCheckbox}
						keepSelection={tableKeep}
						paging={true}
						editable={false}
						reorderable={false}
						searchable={false}
						filterable={true}
						ariaLabel="Selection data table"
					/>
				</Stack>
			</body>
		</Card>;
}

class SelectionRow {
	public var id:String;
	public var name:String;
	public var group:String;

	public function new(id:String, name:String, group:String) {
		this.id = id;
		this.name = name;
		this.group = group;
	}
}
