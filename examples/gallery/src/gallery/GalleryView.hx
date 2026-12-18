package gallery;

import coconut.ui.View;
import kit.FormDemoView;
import kit.GridData;
import kit.GridDemoView;
import kit.FormFixtures;
import kit.I18nDemoView;
import kit.SelectionDemoView;
import kit.ListDemoView;
import kit.LookupDemoView;
import kit.MobileDemoView;
import kit.LookupDemoView.RemoteLookupRequest;
import kit.NavigationDemoView;
import kit.OrderRow;
import nextui.Direction;
import nextui.IconName;
import nextui.Size;
import nextui.Space;
import nextui.Theme;
import nextui.Tone;
import nextui.data.DataSource;
import nextui.feedback.Badge;
import nextui.forms.FormState;
import nextui.forms.Select;
import nextui.forms.SelectOption;
import nextui.layout.AppShell;
import nextui.nav.List;
import nextui.nav.ListItem;
import nextui.nav.Sidebar;
import nextui.overlays.OverlayController;
import nextui.overlays.OverlayHost;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;
import portable.Dom.Element;

/** Gallery stories: overview, forms, navigation, data grid and lookups/virtual collections. */
class GalleryView extends View {
	@:state var story:String = "story-overview";
	@:state var theme:Theme = Theme.System;
	@:attribute var initialStory:String = "story-overview";
	@:attribute var initialTheme:Theme = Theme.System;
	@:attribute var height:String = "100vh";
	@:ref var root:Element;

	var formState:FormState = FormFixtures.createForm();
	var gridSource:DataSource<OrderRow> = GridData.orders();
	var bigGridSource:DataSource<OrderRow> = GridData.big();
	var virtualGridSource:DataSource<OrderRow> = GridData.virtual();
	var fixedGridSource:DataSource<OrderRow> = GridData.fixed();
	static var remoteLookupRequestStore:Array<RemoteLookupRequest> = [];
	var lookupSource:DataSource<OrderRow> = GridData.lookup(2000);
	var lookupListSource:DataSource<OrderRow> = GridData.lookup(120);
	var lookupMarkupSource:DataSource<OrderRow> = GridData.lookup(300);
	var lookupVgridSource:DataSource<OrderRow> = GridData.lookup(300);
	var remoteLookupRequests:Array<RemoteLookupRequest> = remoteLookupRequestStore;
	var remoteLookupSource:DataSource<OrderRow> = createRemoteLookup();
	var overlays:OverlayController = new OverlayController();
	var themeRoot:Null<Element> = null;
	var previousTheme:Null<String> = null;
	var capturedTheme:Bool = false;

	static function createRemoteLookup():DataSource<OrderRow>
		return LookupDemoView.createRemote(remoteLookupRequestStore);

	override function viewDidMount() {
		var setStory = initialStory != null && initialStory.length > 0 && initialStory != story;
		var setTheme = initialTheme != null && initialTheme != theme;
		if (setStory || setTheme) {
			tink.state.Scheduler.atomically(() -> {
				if (setStory) story = initialStory;
				if (setTheme) theme = initialTheme;
			});
		}
		applyTheme();
	}

	override function viewDidUpdate() {
		applyTheme();
	}

	override function viewWillUnmount() {
		if (!capturedTheme || themeRoot == null) return;
		if (previousTheme == null) themeRoot.removeAttribute("data-theme");
		else themeRoot.setAttribute("data-theme", previousTheme);
		themeRoot = null;
		capturedTheme = false;
	}

	function applyTheme() {
		if (root == null) return;
		var doc = root.ownerDocument;
		var html = doc == null ? null : doc.documentElement;
		if (html == null) return;
		if (!capturedTheme) {
			capturedTheme = true;
			themeRoot = cast html;
			previousTheme = html.getAttribute("data-theme");
		}
		if (theme == Theme.System) html.removeAttribute("data-theme");
		else html.setAttribute("data-theme", theme);
	}

	function themeOptions():Array<SelectOption>
		return [
			new SelectOption("System", Theme.System),
			new SelectOption("Light", Theme.Light),
			new SelectOption("Dark", Theme.Dark)
		];

	function selectTheme(next:Theme) {
		if (next == theme) return;
		theme = next;
		applyTheme();
	}

	function storyItems():Array<ListItem>
		return [
			new ListItem("story-overview", "Overview", "Highlights, feedback, toolbar and overlays", Info),
			new ListItem("story-forms", "Forms", "Business form, validation, field controls and locale-aware inputs", Check),
			new ListItem("story-navigation", "Navigation", "Shell, splitter, toolbar, tabs and tree", Menu),
			new ListItem("story-data", "Data grid", "Editable orders and 1,200-row paging", Search),
			new ListItem("story-lookup", "Lookups", "Lookup fields and virtual collections", Info),
			new ListItem("story-lists", "Lists", "Media, grouped, swipe/reorder lists and accordion", Menu),
			new ListItem("story-selection", "Selection", "Multi-select, range/delta, checkboxes and keep selection", Check),
			new ListItem("story-mobile", "Mobile", "Sheets, smart select, picker, stepper, segmented and chips", Info)
		];

	function render()
		<div id="gallery-app" ref={root} style={{height: height}}>
			<AppShell id="gallery-shell" breakpoint={720.0}>
				<header>
					<div id="gallery-header-bar" style={{display: "flex", alignItems: "center", justifyContent: "space-between", gap: "8px", width: "100%"}}>
						<Stack id="gallery-header" direction={Row} gap={Sm} align={Center}>
							<Heading id="gallery-title" level={H2}>next-ui gallery</Heading>
							<Badge id="gallery-version-badge" tone={Tone.Accent}>0.1</Badge>
						</Stack>
						<div style={{width: "130px", flex: "0 0 auto"}}>
							<Select
								id="gallery-theme"
								size={Size.Sm}
								options={themeOptions()}
								value={theme}
								onChange={selectTheme}
								ariaLabel="Theme"
							/>
						</div>
					</div>
				</header>
				<sidebar>
					<Sidebar id="gallery-sidebar" ariaLabel="Story navigation">
						<div id="gallery-nav-wrap" style={{padding: "12px"}}>
							<Stack direction={Column} gap={Sm}>
								<Text variant={Label} tone={Muted}>Stories</Text>
								<List id="gallery-nav" items={storyItems()} selected={story} onSelect={id -> story = id} ariaLabel="Stories" />
							</Stack>
						</div>
					</Sidebar>
				</sidebar>
				<body>
					<div id="gallery-content" style={{padding: "16px"}}>
						<if {story == "story-overview"}><OverviewView overlays={overlays} /></if>
						<if {story == "story-forms"}><FormDemoView form={formState} /></if>
						<if {story == "story-forms"}><I18nDemoView /></if>
						<if {story == "story-navigation"}><NavigationDemoView /></if>
						<if {story == "story-data"}><GridDemoView source={gridSource} bigSource={bigGridSource} virtualSource={virtualGridSource} fixedSource={fixedGridSource} /></if>
						<if {story == "story-lookup"}><LookupDemoView lookupSource={lookupSource} listSource={lookupListSource} markupSource={lookupMarkupSource} vgridSource={lookupVgridSource} remoteSource={remoteLookupSource} /></if>
						<if {story == "story-lists"}><ListDemoView /></if>
						<if {story == "story-selection"}><SelectionDemoView /></if>
						<if {story == "story-mobile"}><MobileDemoView /></if>
					</div>
				</body>
			</AppShell>
			<OverlayHost controller={overlays} />
		</div>;
}
