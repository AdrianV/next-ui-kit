package nextui.nav;

import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

/** Tab strip with active state, icons, badges, close actions and keyboard navigation. */
class Tabs extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var tabs:Array<TabItem> = [];
	@:attribute var active:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var onClose:String->Void = null;
	@:attribute var ariaLabel:String = "Tabs";
	@:attribute var className:String = "";

	@:ref var root:Element;

	function baseId():String
		return id ?? "tabs";

	function isActive(tab:TabItem):Bool
		return active == tab.id;

	function selectTab(tab:TabItem) {
		if (tab.disabled) return;
		if (onChange != null) onChange(tab.id);
	}

	function tabHandler(tab:TabItem):Event->Void
		return _ -> selectTab(tab);

	function tabKeyHandler(tab:TabItem):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				selectTab(tab);
			}
		};
	}

	function closeTab(tab:TabItem) {
		if (onClose != null) onClose(tab.id);
	}

	function closeHandler(tab:TabItem):Event->Void {
		return event -> {
			event.stopPropagation();
			closeTab(tab);
		};
	}

	function closeKeyHandler(tab:TabItem):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				closeTab(tab);
			}
		};
	}

	function enabledTabs():Array<TabItem>
		return [for (tab in tabs) if (!tab.disabled) tab];

	function keyDown(event:KeyboardEvent) {
		var key = event.key;
		if (key != "ArrowLeft" && key != "ArrowRight" && key != "Home" && key != "End") return;
		var enabled = enabledTabs();
		if (enabled.length == 0) return;
		var activeEl = Platform.activeElement(root);
		var currentIndex = -1;
		for (i in 0...enabled.length) {
			var button = Platform.byId(root, enabled[i].id);
			if (button != null && button == activeEl) currentIndex = i;
		}
		if (currentIndex < 0) {
			for (i in 0...enabled.length) if (enabled[i].id == active) currentIndex = i;
		}
		var next = switch key {
			case "Home": 0;
			case "End": enabled.length - 1;
			case "ArrowLeft": currentIndex < 0 ? 0 : (currentIndex - 1 + enabled.length) % enabled.length;
			default: currentIndex < 0 ? 0 : (currentIndex + 1) % enabled.length;
		};
		event.preventDefault();
		var target = enabled[next];
		if (onChange != null) onChange(target.id);
		var button = Platform.byId(root, target.id);
		if (button != null) Platform.focus(button);
	}

	function render() {
		var base = baseId();
		return <div
			id={id}
			ref={root}
			class={Classes.join(css.tabs, className)}
			role="tablist"
			aria-label={ariaLabel}
			onkeydown={keyDown}
		>
			<for {tab in tabs}>
				<div class={css.tabWrap} data-active={isActive(tab) ? "true" : "false"}>
					<button
						id={tab.id}
						type="button"
						role="tab"
						aria-selected={isActive(tab) ? "true" : "false"}
						tabIndex={isActive(tab) ? 0 : -1}
						disabled={tab.disabled}
						class={css.tab}
						onclick={tabHandler(tab)}
						onkeydown={tabKeyHandler(tab)}
					>
						<if {tab.icon != null}><Icon name={tab.icon} size={Size.Sm} /></if>
						<span>{tab.label}</span>
						<if {tab.badge != null}><span class={css.tabBadge}>{tab.badge}</span></if>
					</button>
					<if {tab.closable && onClose != null}>
						<button
							id={base + "-close-" + tab.id}
							type="button"
							class={css.tabClose}
							aria-label={"Close " + tab.label}
							disabled={tab.disabled}
							onclick={closeHandler(tab)}
							onkeydown={closeKeyHandler(tab)}
						>
							<Icon name={Close} size={Size.Sm} />
						</button>
					</if>
				</div>
			</for>
		</div>;
	}
}
