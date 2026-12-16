package nextui.layout;

import coconut.ui.Children;
import coconut.ui.View;
import nextui.IconName;
import nextui.css.UiCss;
import nextui.overlays.Drawer;
import nextui.overlays.DrawerSide;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Platform;

/**
 Application shell with a header, responsive sidebar and main body. Below
 `breakpoint` the sidebar becomes a left Drawer opened from a header button.
**/
class AppShell extends View {
	static final css = UiCss.load("nextui/css/components/layout.module.css");

	@:attribute var id:String = null;
	@:attribute var header:Children = null;
	@:attribute var sidebar:Children = null;
	@:attribute var body:Children = null;
	/** Optional bottom bar slot (for example a Tabbar); rendered below the main body. */
	@:attribute var tabbar:Children = null;
	@:attribute var breakpoint:Float = 720.0;
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:state var narrow:Bool = false;
	@:state var drawerOpen:Bool = false;
	var resizeUnsub:Null<Void->Void> = null;

	function hasSlot(slot:Children):Bool
		return slot != null && slot.length > 0;

	function measure() {
		if (root == null) return;
		var vp = Platform.viewport(root);
		var isNarrow = vp.width > 0 && vp.width < breakpoint;
		if (isNarrow != narrow) {
			tink.state.Scheduler.atomically(() -> {
				narrow = isNarrow;
				if (!isNarrow) drawerOpen = false;
			});
		}
	}

	override function viewDidMount() {
		measure();
		if (root != null) resizeUnsub = Platform.onResize(root, measure);
	}

	override function viewDidUpdate() {
		measure();
	}

	override function viewWillUnmount() {
		if (resizeUnsub != null) {
			resizeUnsub();
			resizeUnsub = null;
		}
	}

	function openDrawer() {
		drawerOpen = true;
	}

	function closeDrawer() {
		drawerOpen = false;
	}

	function toggleDrawer(event:Event) {
		if (drawerOpen) closeDrawer() else openDrawer();
	}

	function render()
		<div id={id} ref={root} class={Classes.join(css.shell, className)} data-narrow={narrow ? "true" : "false"}>
			<if {hasSlot(header) || hasSlot(sidebar)}>
				<div class={css.shellHeader}>
					<if {hasSlot(sidebar) && narrow}>
						<button
							id={id == null ? null : id + "-sidebar-toggle"}
							type="button"
							class={css.shellMenuButton}
							aria-label="Open navigation"
							aria-expanded={drawerOpen ? "true" : "false"}
							onclick={toggleDrawer}
						>
							<Icon name={Menu} size={Md} />
						</button>
					</if>
					<if {hasSlot(header)}>{...header}</if>
				</div>
			</if>
			<div class={css.shellBody}>
				<if {hasSlot(sidebar) && !narrow}>
					<aside id={id == null ? null : id + "-sidebar"} class={css.shellSidebar}>{...sidebar}</aside>
				</if>
				<main id={id == null ? null : id + "-main"} class={css.shellMain}>
					<if {hasSlot(body)}>{...body}</if>
				</main>
			</div>
			<if {hasSlot(tabbar)}>
				<div id={id == null ? null : id + "-tabbar"} class={css.shellTabbar}>{...tabbar}</div>
			</if>
			<if {hasSlot(sidebar)}>
				<Drawer
					id={id == null ? null : id + "-sidebar-drawer"}
					open={drawerOpen}
					onClose={closeDrawer}
					title="Navigation"
					side={DrawerSide.Left}
				>
					<body>{...sidebar}</body>
				</Drawer>
			</if>
		</div>;
}
