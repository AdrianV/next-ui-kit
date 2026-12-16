package nextui.nav;

import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Event;
import portable.Dom.KeyboardEvent;

import coconut.ui.View;

/** Controlled accordion with multiple/single open modes. */
class Accordion extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var items:Array<AccordionItem> = [];
	@:skipCheck @:attribute var open:Array<String> = [];
	@:attribute var onOpenChange:Array<String>->Void = null;
	@:attribute var multiple:Bool = true;
	@:attribute var className:String = "";

	function isOpen(item:AccordionItem):Bool
		return open.indexOf(item.id) >= 0;

	function toggle(item:AccordionItem) {
		if (item.disabled) return;
		var next = open.copy();
		var index = next.indexOf(item.id);
		if (index >= 0) next.splice(index, 1)
		else {
			if (!multiple) next = [];
			next.push(item.id);
		}
		if (onOpenChange != null) onOpenChange(next);
	}

	function triggerHandler(item:AccordionItem):Event->Void
		return _ -> toggle(item);

	function triggerKeyHandler(item:AccordionItem):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				toggle(item);
			}
		};
	}

	function render()
		<div id={id} class={Classes.join(css.accordion, className)}>
			<for {item in items}>
				<div class={css.accordionItem} data-open={isOpen(item) ? "true" : "false"}>
					<button
						id={item.id + "-trigger"}
						type="button"
						class={css.accordionTrigger}
						aria-expanded={isOpen(item) ? "true" : "false"}
						aria-controls={item.id + "-panel"}
						disabled={item.disabled}
						onclick={triggerHandler(item)}
						onkeydown={triggerKeyHandler(item)}
					>
						<Icon name={isOpen(item) ? ChevronDown : ChevronRight} size={Size.Sm} />
						<if {item.renderTitle != null}>
							<span class={css.accordionTitle}>{item.renderTitle(item)}</span>
						<else>
							<span class={css.accordionTitle}>{item.title}</span>
						</if>
					</button>
					<if {isOpen(item)}>
						<div id={item.id + "-panel"} class={css.accordionPanel} role="region" aria-labelledby={item.id + "-trigger"}>
							<if {item.render != null}>
								{item.render(item)}
							<else>
								{item.content}
							</if>
						</div>
					</if>
				</div>
			</for>
		</div>;
}
