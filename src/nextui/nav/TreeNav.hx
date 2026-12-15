package nextui.nav;

import nextui.IconName;
import nextui.Size;
import nextui.css.UiCss;
import nextui.primitives.Icon;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.Event;
import portable.Dom.InputElement;
import portable.Dom.KeyboardEvent;
import portable.Platform;

import coconut.ui.View;

private typedef TreeRow = {
	node:TreeNode,
	level:Int,
	hasChildren:Bool,
	parentId:Null<String>
}

/** Hierarchical tree navigation with expand/collapse, keyboard support and filtering. */
class TreeNav extends View {
	static final css = UiCss.load("nextui/css/components/nav.module.css");

	@:attribute var id:String = null;
	@:skipCheck @:attribute var nodes:Array<TreeNode> = [];
	@:attribute var selected:String = "";
	@:attribute var onSelect:String->Void = null;
	@:skipCheck @:attribute var expanded:Array<String> = [];
	@:attribute var onExpandedChange:Array<String>->Void = null;
	@:attribute var searchable:Bool = false;
	@:attribute var searchPlaceholder:String = "Filter";
	@:attribute var ariaLabel:String = "Navigation";
	@:attribute var className:String = "";

	@:ref var root:Element;
	@:state var query:String = "";

	function baseId():String
		return id ?? "tree";

	function isExpanded(nodeId:String):Bool
		return expanded.indexOf(nodeId) >= 0;

	function rowId(nodeId:String):String
		return baseId() + "-row-" + nodeId;

	function toggleId(nodeId:String):String
		return baseId() + "-toggle-" + nodeId;

	function subtreeMatches(node:TreeNode, q:String):Bool {
		if (node.label.toLowerCase().indexOf(q) >= 0) return true;
		if (node.children != null) for (child in node.children) if (subtreeMatches(child, q)) return true;
		return false;
	}

	function collect(list:Array<TreeNode>, level:Int, parentId:Null<String>, out:Array<TreeRow>, q:String) {
		for (node in list) {
			var hasChildren = node.children != null && node.children.length > 0;
			var direct = q.length == 0 || node.label.toLowerCase().indexOf(q) >= 0;
			var childMatch = false;
			if (hasChildren && q.length > 0) for (child in node.children) if (subtreeMatches(child, q)) childMatch = true;
			if (q.length > 0 && !direct && !childMatch) continue;
			out.push({node: node, level: level, hasChildren: hasChildren, parentId: parentId});
			if (hasChildren && (q.length > 0 || isExpanded(node.id))) collect(node.children, level + 1, node.id, out, q);
		}
	}

	function visibleRows():Array<TreeRow> {
		var out:Array<TreeRow> = [];
		var q = StringTools.trim(query).toLowerCase();
		collect(nodes, 1, null, out, q);
		return out;
	}

	function focusNode(nodeId:String) {
		var el = Platform.byId(root, rowId(nodeId));
		if (el != null) Platform.focus(el);
	}

	function selectNode(node:TreeNode) {
		if (node.disabled) return;
		if (onSelect != null) onSelect(node.id);
	}

	function toggleNode(node:TreeNode) {
		if (node.disabled || node.children == null || node.children.length == 0) return;
		var next = expanded.copy();
		var index = next.indexOf(node.id);
		if (index >= 0) next.splice(index, 1) else next.push(node.id);
		if (onExpandedChange != null) onExpandedChange(next);
	}

	function rowHandler(node:TreeNode):Event->Void
		return _ -> selectNode(node);

	function toggleHandler(node:TreeNode):Event->Void {
		return event -> {
			event.stopPropagation();
			toggleNode(node);
		};
	}

	function toggleKeyHandler(node:TreeNode):KeyboardEvent->Void {
		return event -> {
			if (event.key == "Enter" || event.key == " ") {
				event.preventDefault();
				event.stopPropagation();
				toggleNode(node);
			}
		};
	}

	function searchChanged(event:Event) {
		var input:InputElement = cast event.currentTarget;
		query = input.value;
	}

	function keyDown(event:KeyboardEvent) {
		var target:Element = cast event.target;
		if (target == null || target.getAttribute("role") != "treeitem") return;
		var nodeId = target.getAttribute("data-node-id");
		if (nodeId == null) return;
		var rows = visibleRows();
		var index = -1;
		for (i in 0...rows.length) if (rows[i].node.id == nodeId) index = i;
		if (index < 0) return;
		var row = rows[index];
		var key = event.key;
		if (key == "ArrowDown") {
			event.preventDefault();
			if (index + 1 < rows.length) focusNode(rows[index + 1].node.id);
		} else if (key == "ArrowUp") {
			event.preventDefault();
			if (index > 0) focusNode(rows[index - 1].node.id);
		} else if (key == "Home") {
			event.preventDefault();
			if (rows.length > 0) focusNode(rows[0].node.id);
		} else if (key == "End") {
			event.preventDefault();
			if (rows.length > 0) focusNode(rows[rows.length - 1].node.id);
		} else if (key == "Enter" || key == " ") {
			event.preventDefault();
			selectNode(row.node);
		} else if (key == "ArrowRight") {
			event.preventDefault();
			if (row.hasChildren) {
				if (!isExpanded(row.node.id)) toggleNode(row.node);
				else if (index + 1 < rows.length && rows[index + 1].parentId == row.node.id) focusNode(rows[index + 1].node.id);
			}
		} else if (key == "ArrowLeft") {
			event.preventDefault();
			if (row.hasChildren && isExpanded(row.node.id)) toggleNode(row.node)
			else if (row.parentId != null) focusNode(row.parentId);
		}
	}

	function render() {
		var base = baseId();
		var rows = visibleRows();
		return <nav id={id} ref={root} class={Classes.join(css.treeNav, className)} aria-label={ariaLabel} onkeydown={keyDown}>
			<if {searchable}>
				<input
					id={base + "-search"}
					type="search"
					class={css.treeSearch}
					value={query}
					placeholder={searchPlaceholder}
					aria-label="Filter navigation"
					oninput={searchChanged}
				/>
			</if>
			<div id={base + "-tree"} class={css.tree} role="tree" aria-label={ariaLabel}>
				<for {row in rows}>
					<div
						id={rowId(row.node.id)}
						class={css.treeRow}
						role="treeitem"
						tabIndex={0}
						aria-level={Std.string(row.level)}
						aria-expanded={row.hasChildren ? (isExpanded(row.node.id) ? "true" : "false") : null}
						aria-selected={selected == row.node.id ? "true" : "false"}
						data-node-id={row.node.id}
						data-level={Std.string(row.level)}
						data-disabled={row.node.disabled ? "true" : "false"}
						onclick={rowHandler(row.node)}
					>
						<if {row.hasChildren}>
							<button
								id={toggleId(row.node.id)}
								type="button"
								class={css.treeToggle}
								aria-label={(isExpanded(row.node.id) ? "Collapse " : "Expand ") + row.node.label}
								onclick={toggleHandler(row.node)}
								onkeydown={toggleKeyHandler(row.node)}
							>
								<Icon name={isExpanded(row.node.id) ? ChevronDown : ChevronRight} size={Size.Sm} />
							</button>
						<else>
							<span class={css.treeSpacer}></span>
						</if>
						<if {row.node.icon != null}><Icon name={row.node.icon} size={Size.Sm} /></if>
						<span class={css.treeLabel}>{row.node.label}</span>
						<if {row.node.badge != null}><span class={css.treeBadge}>{row.node.badge}</span></if>
					</div>
				</for>
			</div>
			<if {rows.length == 0}>
				<div class={css.treeEmpty}>No matches</div>
			</if>
		</nav>;
	}
}
