package kit;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.Direction;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.IconName;
import nextui.Space;
import nextui.Variant;
import nextui.layout.AppShell;
import nextui.layout.Layout;
import nextui.layout.Pane;
import nextui.layout.Splitter;
import nextui.nav.Accordion;
import nextui.nav.AccordionItem;
import nextui.nav.BreadcrumbItem;
import nextui.nav.Breadcrumbs;
import nextui.nav.List;
import nextui.nav.ListItem;
import nextui.nav.MenuBar;
import nextui.nav.MenuBarMenu;
import nextui.nav.Pagination;
import nextui.nav.Sidebar;
import nextui.nav.TabItem;
import nextui.nav.Tabs;
import nextui.nav.Toolbar;
import nextui.nav.ToolbarItem;
import nextui.nav.ToolbarItemKind;
import nextui.nav.TreeNav;
import nextui.nav.TreeNode;
import nextui.nav.VirtualList;
import nextui.overlays.MenuItem;
import nextui.primitives.Button;
import nextui.primitives.Stack;
import nextui.primitives.Text;

/** Phase 3 shell, layout and navigation fixture. */
class NavigationDemoView extends View {
	@:state var activeTab:String = "tab-overview";
	@:state var tabClosed:String = "";
	@:state var treeSelected:String = "inbox";
	@:state var treeExpandedCsv:String = "workspace";
	@:state var toolbarLast:String = "none";
	@:state var toolbarBold:Bool = false;
	@:state var menuLast:String = "none";
	@:state var crumbLast:String = "Home";
	@:state var page:Int = 3;
	@:state var accordionOpenCsv:String = "acc-1";
	@:state var listSelected:String = "inbox";
	@:state var listLast:String = "inbox";
	@:state var virtualActive:String = "row-1";
	var virtualHandle:CollectionHandle = null;
	@:state var splitRow:Float = 0.4;
	@:state var splitCol:Float = 0.5;
	@:state var splitCollapsed:Bool = false;
	@:state var splitColCollapsed:Bool = false;

	function csv(value:String):Array<String>
		return value.length == 0 ? [] : value.split(",");

	function treeExpanded():Array<String>
		return csv(treeExpandedCsv);

	function accordionOpen():Array<String>
		return csv(accordionOpenCsv);

	function tabItems():Array<TabItem>
		return [
			new TabItem("tab-overview", "Overview", Info),
			new TabItem("tab-details", "Details", Search, false, true, "3"),
			new TabItem("tab-disabled", "Disabled", null, true)
		];

	function treeNodes():Array<TreeNode>
		return [
			new TreeNode("workspace", "Workspace", [
				new TreeNode("inbox", "Inbox", [], Search, false, "4"),
				new TreeNode("projects", "Projects", [
					new TreeNode("project-alpha", "Alpha"),
					new TreeNode("project-beta", "Beta", [], null, false, "2")
				], Menu),
				new TreeNode("archived", "Archived", [], null, true)
			], Menu),
			new TreeNode("reports", "Reports", [], Info)
		];

	function toolbarItems():Array<ToolbarItem>
		return [
			new ToolbarItem("tb-new", "New", ToolbarItemKind.Button, Plus),
			new ToolbarItem("tb-save", "Save", ToolbarItemKind.Button, Check),
			ToolbarItem.separator(),
			new ToolbarItem("tb-bold", "Bold", ToolbarItemKind.Toggle, null, false, toolbarBold),
			new ToolbarItem("tb-disabled", "Disabled", ToolbarItemKind.Button, Close, true),
			ToolbarItem.separator(),
			new ToolbarItem("tb-export", "Export", ToolbarItemKind.Menu, More, false, false, [
				new MenuItem("Export CSV", () -> toolbarLast = "menu-csv", "tb-export-csv"),
				new MenuItem("Export JSON", () -> toolbarLast = "menu-json", "tb-export-json")
			]),
			ToolbarItem.spacer(),
			new ToolbarItem("tb-help", "Help", ToolbarItemKind.Button, Info)
		];

	function toolbarAction(item:ToolbarItem) {
		switch item.id {
			case "tb-new": toolbarLast = "new";
			case "tb-save": toolbarLast = "save";
			case "tb-bold":
				toolbarBold = !toolbarBold;
				toolbarLast = "bold";
			case "tb-help": toolbarLast = "help";
			default: toolbarLast = item.id;
		}
	}

	function menuBarMenus():Array<MenuBarMenu>
		return [
			new MenuBarMenu("File", [
				new MenuItem("New", () -> menuLast = "new", "mb-file-new", Plus),
				new MenuItem("Save", () -> menuLast = "save", "mb-file-save", Check),
				MenuItem.divider(),
				new MenuItem("Disabled", null, "mb-file-disabled", null, true)
			], "file"),
			new MenuBarMenu("Edit", [
				new MenuItem("Undo", () -> menuLast = "undo", "mb-edit-undo"),
				new MenuItem("Redo", () -> menuLast = "redo", "mb-edit-redo")
			], "edit")
		];

	function breadcrumbItems():Array<BreadcrumbItem>
		return [
			new BreadcrumbItem("Home", null, () -> crumbLast = "Home", "crumb-home"),
			new BreadcrumbItem("Projects", "/projects", () -> crumbLast = "Projects", "crumb-projects"),
			new BreadcrumbItem("Alpha", null, () -> crumbLast = "Alpha", "crumb-alpha"),
			new BreadcrumbItem("Settings", null, null, "crumb-settings")
		];

	function accordionItems():Array<AccordionItem>
		return [
			new AccordionItem("acc-1", "General", "General settings content"),
			new AccordionItem("acc-2", "Billing", "Billing settings content"),
			new AccordionItem("acc-3", "Advanced", "Advanced content", true)
		];

	function listItems():Array<ListItem>
		return [
			new ListItem("inbox", "Inbox", "4 unread messages", Search, false, "4"),
			new ListItem("sent", "Sent", "Recent outgoing", Check),
			new ListItem("drafts", "Drafts", "Saved drafts", Menu, false, "2"),
			new ListItem("archived", "Archived", "Disabled example", Close, true)
		];

	function virtualItems():Array<String>
		return [for (i in 0...100) "row-" + (i + 1)];

	function virtualRow(row:String, state:ItemState):RenderResult
		return <span>{"Row " + row.substring(4)}</span>;

	function virtualTop() {
		if (virtualHandle != null) virtualHandle.scrollToIndex(0);
	}

	function virtualEnd() {
		if (virtualHandle != null) virtualHandle.scrollToIndex(95);
	}

	function splitterLabel():String
		return Std.string(Math.round(splitRow * 100)) + "," + Std.string(Math.round(splitCol * 100)) + "," + (splitCollapsed ? "collapsed" : "open");

	function render()
		<div id="nav-demo" style={{height: "440px"}}>
			<AppShell id="app-shell">
				<header>
					<Toolbar id="demo-toolbar" items={toolbarItems()} onAction={toolbarAction} />
				</header>
				<sidebar>
					<Sidebar id="demo-sidebar">
						<TreeNav
							id="demo-tree"
							nodes={treeNodes()}
							selected={treeSelected}
							onSelect={id -> treeSelected = id}
							expanded={treeExpanded()}
							onExpandedChange={next -> treeExpandedCsv = next.join(",")}
							searchable={true}
						/>
					</Sidebar>
				</sidebar>
				<body>
					<div id="nav-body" style={{padding: "12px"}}>
						<Stack id="nav-stack" direction={Column} gap={Space.Lg}>
							<MenuBar id="demo-menubar" menus={menuBarMenus()} />
							<Breadcrumbs id="demo-breadcrumbs" items={breadcrumbItems()} />
							<Tabs
								id="demo-tabs"
								tabs={tabItems()}
								active={activeTab}
								onChange={id -> activeTab = id}
								onClose={id -> {
									tabClosed = id;
									if (activeTab == id) activeTab = "tab-overview";
								}}
							/>
							<Text id="tab-content">{"Active: " + activeTab}</Text>
							<Text id="tab-closed-mirror">{tabClosed}</Text>
							<div id="splitter-box" style={{height: "160px"}}>
								<Splitter
									id="demo-splitter"
									direction={Direction.Row}
									ratio={splitRow}
									onRatioChange={r -> splitRow = r}
									collapsed={splitCollapsed}
									onCollapsedChange={c -> splitCollapsed = c}
								>
									<first>
										<Pane id="split-left"><Text id="split-left-text">Left pane</Text></Pane>
									</first>
									<second>
										<Splitter
											id="nested-splitter"
											direction={Direction.Column}
											ratio={splitCol}
											onRatioChange={r -> splitCol = r}
											collapsed={splitColCollapsed}
											onCollapsedChange={c -> splitColCollapsed = c}
										>
											<first><Pane id="split-top"><Text id="split-top-text">Top pane</Text></Pane></first>
											<second><Pane id="split-bottom"><Text id="split-bottom-text">Bottom pane</Text></Pane></second>
										</Splitter>
									</second>
								</Splitter>
							</div>
							<Text id="splitter-mirror">{splitterLabel()}</Text>
							<Accordion
								id="demo-accordion"
								items={accordionItems()}
								open={accordionOpen()}
								onOpenChange={next -> accordionOpenCsv = next.join(",")}
							/>
							<List
								id="demo-list"
								items={listItems()}
								selected={listSelected}
								onSelect={id -> {
									listSelected = id;
									listLast = id;
								}}
							/>
							<Pagination id="demo-pagination" page={page} pageCount={10} onChange={p -> page = p} />
							<Text id="page-mirror">{Std.string(page)}</Text>
							<VirtualList
								id="virtual-list"
								items={virtualItems()}
								itemKey={row -> row}
								renderItem={virtualRow}
								height={160}
								itemHeight={32}
								activeKey={virtualActive}
								onActiveChange={k -> virtualActive = k}
								ariaLabel="Virtual list"
								handle={h -> virtualHandle = h}
							/>
							<Layout id="virtual-actions" direction={Row} gap={Space.Sm}>
								<Button id="virtual-top" variant={Variant.Secondary} onPress={virtualTop}>Top</Button>
								<Button id="virtual-end" variant={Variant.Secondary} onPress={virtualEnd}>End</Button>
								<Text id="virtual-mirror">{virtualActive}</Text>
							</Layout>
							<Stack id="nav-mirrors" direction={Row} gap={Space.Md}>
								<Text id="toolbar-mirror">{toolbarLast}</Text>
								<Text id="menubar-mirror">{menuLast}</Text>
								<Text id="breadcrumb-mirror">{crumbLast}</Text>
								<Text id="list-mirror">{listLast}</Text>
								<Text id="tree-mirror">{treeSelected}</Text>
							</Stack>
						</Stack>
					</div>
				</body>
			</AppShell>
		</div>;
}
