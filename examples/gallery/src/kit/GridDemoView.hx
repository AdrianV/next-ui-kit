package kit;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.HeadingLevel;
import nextui.IconName;
import nextui.data.DataSource;
import nextui.data.DataTable;
import nextui.data.SelectionMode;
import nextui.nav.Toolbar;
import nextui.nav.ToolbarItem;
import nextui.nav.ToolbarItemKind;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Text;

/** Phase 4 DataTable fixture: editable/paged orders grid and a 1,200-row dataset. */
class GridDemoView extends View {
	@:skipCheck @:attribute var source:DataSource<OrderRow>;
	@:skipCheck @:attribute var bigSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var virtualSource:DataSource<OrderRow>;
	@:skipCheck @:attribute var fixedSource:DataSource<OrderRow>;

	@:state var toolbarNote:String = "Select a row, then add or delete; cells are edited inline.";
	var nextOrderId:Int = 1011;
	var virtualDetailSource:DataSource<OrderRow> = GridData.lookup(30);

	function addOrder() {
		var id = "ORD-" + nextOrderId++;
		source.addRow(new OrderRow(id, "New Customer", "North", 0.0, "Open", "2026-02-01", "Added from the grid toolbar"));
		source.setPage(source.pageCount());
		toolbarNote = "Added " + id + " · edit Customer or Amount inline, then delete the selected row.";
	}

	function deleteSelected() {
		if (source.selectedKeys().length == 0) {
			toolbarNote = "Select a row first to delete it.";
			return;
		}
		var removed = source.removeSelected();
		toolbarNote = "Removed " + removed + " selected row" + (removed == 1 ? "" : "s") + ".";
	}

	function toolbarAction(item:ToolbarItem) {
		switch item.id {
			case "grid-add": addOrder();
			case "grid-delete": deleteSelected();
			default:
		}
	}

	function orderDetail(row:OrderRow):RenderResult {
		return <div id={"order-detail-" + row.id}><Text id={"order-detail-text-" + row.id}>{"Notes: " + row.notes}</Text></div>;
	}

	function virtualDetail(row:OrderRow):RenderResult {
		return <div id={"virtual-detail-" + row.id} data-detail-for={row.id} style={{height: "60px"}}>{"Virtual detail for " + row.customer}</div>;
	}

	function selectionLabel():String
		return source.selectedKeys().join(",");

	function changesLabel():String
		return Std.string(source.getChanges().length);

	function render()
		<Card id="grid-card">
			<header>
				<Heading id="grid-heading" level={HeadingLevel.H2}>Editable orders grid</Heading>
			</header>
			<body>
				<Toolbar
					id="grid-toolbar"
					items={[
						new ToolbarItem("grid-add", "Add order", ToolbarItemKind.Button, Plus),
						new ToolbarItem("grid-delete", "Delete selected", ToolbarItemKind.Button, Close)
					]}
					onAction={toolbarAction}
					overflow={false}
					ariaLabel="Editable grid actions"
				/>
				<Text id="grid-toolbar-note">{toolbarNote}</Text>
				<DataTable
					id="orders-grid"
					source={source}
					selectionMode={SelectionMode.Multiple}
					editable={true}
					reorderable={true}
					rowDetail={orderDetail}
					ariaLabel="Orders"
				/>
				<Text id="grid-selection-mirror">{selectionLabel()}</Text>
				<Text id="grid-changes-mirror">{changesLabel()}</Text>
				<Heading id="big-grid-heading" level={HeadingLevel.H3}>Large dataset</Heading>
				<DataTable
					id="big-grid"
					source={bigSource}
					selectionMode={SelectionMode.None}
					editable={false}
					reorderable={false}
					searchable={false}
					filterable={false}
					ariaLabel="Large dataset"
				/>
				<Heading id="virtual-grid-heading" level={HeadingLevel.H3}>Virtual scrolling grid</Heading>
				<Text id="virtual-grid-hint">5,000 rows in a fixed-height scroller: only the visible window is in the DOM. Frozen Order and Customer columns, sortable/filterable headers, drag or keyboard column moving, resize handles, single selection; read-only.</Text>
				<DataTable
					id="virtual-grid"
					source={virtualSource}
					virtual={true}
					virtualHeight={360}
					paging={false}
					selectionMode={SelectionMode.Single}
					editable={false}
					reorderable={false}
					movable={true}
					searchable={true}
					filterable={true}
					ariaLabel="Virtual scrolling orders"
				/>
				<Heading id="virtual-detail-heading" level={HeadingLevel.H3}>Virtual grid with row detail</Heading>
				<Text id="virtual-detail-hint">30 rows; expanding a row measures its detail height and keeps the window virtualised while scrolling.</Text>
				<DataTable
					id="virtual-detail-grid"
					source={virtualDetailSource}
					virtual={true}
					virtualHeight={240}
					paging={false}
					selectionMode={SelectionMode.Single}
					editable={false}
					reorderable={false}
					searchable={false}
					filterable={false}
					rowDetail={virtualDetail}
					ariaLabel="Virtual grid with row detail"
				/>
				<Heading id="fixed-grid-heading" level={HeadingLevel.H3}>Read-only fixed columns</Heading>
				<Text id="fixed-grid-hint">Wide read-only grid with two frozen columns (Order, Customer), single selection, sortable headers and drag/keyboard column moving; scroll horizontally to keep the frozen columns in view.</Text>
				<DataTable
					id="fixed-grid"
					source={fixedSource}
					paging={false}
					selectionMode={SelectionMode.Single}
					editable={false}
					reorderable={false}
					movable={true}
					searchable={false}
					filterable={false}
					ariaLabel="Read-only fixed columns"
				/>
			</body>
		</Card>;
}
