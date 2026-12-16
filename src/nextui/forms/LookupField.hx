package nextui.forms;

import coconut.ui.RenderResult;
import coconut.ui.View;
import nextui.Size;
import nextui.collections.CollectionHandle;
import nextui.collections.ItemState;
import nextui.css.UiCss;
import nextui.data.Column;
import nextui.data.DataSource;
import nextui.nav.VirtualList;
import nextui.data.VirtualGrid;
import nextui.overlays.PopoverPlacement;
import nextui.overlays.Sheet;
import nextui.util.Classes;
import portable.Dom.Element;
import portable.Dom.KeyboardEvent;
import portable.Platform;

/**
 Composable lookup/autocomplete field built from ComboBox + VirtualGrid (grid
 mode, the default) or VirtualList (list mode when `renderItem` is given).
 The source supplies columns, local filtering, an optional remote loader with
 stale-response protection, and loading/error state. Typing drives
 `source.setSearch`; remote loads are debounced. Focus stays in the input and
 the active row is exposed through aria-activedescendant.
**/
class LookupField<T> extends View {
	static final css = UiCss.load("nextui/css/components/forms.module.css");

	@:attribute var id:String = null;
	@:attribute var name:String = null;
	/** Selected row key. */
	@:attribute var value:String = "";
	@:attribute var onChange:String->Void = null;
	@:attribute var onSelect:T->Void = null;
	@:attribute var onQueryChange:String->Void = null;
	@:skipCheck @:attribute var source:DataSource<T>;
	/** Optional column subset; defaults to source.columns. */
	@:skipCheck @:attribute var columns:Null<Array<Column<T>>> = null;
	/** When set, renders a VirtualList with this item renderer instead of a VirtualGrid. */
	@:attribute var renderItem:Null<(T, ItemState)->RenderResult> = null;
	/** Display label for a row (and the input text of the selected row). */
	@:attribute var label:Null<T->String> = null;
	@:attribute var placeholder:String = "Search…";
	@:attribute var emptyText:String = "No matches";
	@:attribute var loadingText:String = "Loading…";
	@:attribute var disabled:Bool = false;
	@:attribute var required:Bool = false;
	@:attribute var invalid:Bool = false;
	@:attribute var size:Size = Md;
	@:attribute var ariaLabel:String = null;
	@:attribute var ariaDescribedBy:String = null;
	@:attribute var className:String = "";
	@:attribute var panelId:String = null;
	@:attribute var height:Float = 280;
	@:attribute var itemHeight:Float = 44;
	@:attribute var variableItemHeights:Bool = false;
	@:attribute var debounceMs:Int = 200;
	@:attribute var clearable:Bool = true;
	@:attribute var placement:PopoverPlacement = PopoverPlacement.Bottom;
	/** Auto presents the results in a Sheet on narrow viewports; Popover forces the anchored panel. */
	@:attribute var presentation:Presentation = Presentation.Auto;
	@:attribute var sheetBelow:Float = 720.0;
	@:attribute var sheetTitle:String = null;

	@:ref var root:Element;
	@:state var narrow:Bool = false;
	@:state var open:Bool = false;
	@:state var editing:Bool = false;
	@:state var queryText:String = "";
	@:state var activeKey:String = null;
	@:state var labelValue:String = null;
	@:state var displayLabel:String = null;
	var panelHandle:CollectionHandle = null;
	var searchTimer:Null<haxe.Timer> = null;
	var sizeUnsub:Null<Void->Void> = null;
	var lastValue:String = null;

	function baseId():String
		return id == null ? "lookup" : id;

	function panelIdentifier():String
		return panelId ?? (baseId() + "-panel");

	function gridId():String
		return baseId() + "-grid";

	function listId():String
		return baseId() + "-list";

	function listMode():Bool
		return renderItem != null;

	function sheetMode():Bool {
		if (presentation == Presentation.Sheet) return true;
		if (presentation == Presentation.Popover) return false;
		if (root != null) return Platform.viewport(root).width < sheetBelow;
		return narrow;
	}

	function sheetId():String
		return baseId() + "-sheet";

	function updateNarrow() {
		if (root == null) return;
		var vp = Platform.viewport(root);
		var next = presentation == Presentation.Sheet || (presentation == Presentation.Auto && vp.width < sheetBelow);
		if (next != narrow) tink.state.Scheduler.atomically(() -> { narrow = next; });
	}

	function effectiveColumns():Array<Column<T>>
		return columns != null ? columns : source.columns;

	function labelOf(row:T):String
		return label != null ? label(row) : Std.string(row);

	function rowLabelForKey(key:String):String {
		if (key == null || key == "") return "";
		if (displayLabel != null && labelValue == key) return displayLabel;
		var rows = source.allRows();
		for (row in rows) if (source.keyOf(row) == key) return labelOf(row);
		if (displayLabel != null) return displayLabel;
		return key;
	}

	function displayText():String
		return editing ? queryText : rowLabelForKey(value);

	function activeDescendant():Null<String> {
		if (activeKey == null) return null;
		return listMode() ? listId() + "-item-" + activeKey : gridId() + "-row-" + activeKey;
	}

	function cancelSearchTimer() {
		if (searchTimer != null) {
			searchTimer.stop();
			searchTimer = null;
		}
	}

	function scheduleSearchLoad() {
		cancelSearchTimer();
		if (!source.isRemote()) return;
		if (debounceMs <= 0) {
			if (open && editing && source.isRemote()) source.load();
			return;
		}
		searchTimer = haxe.Timer.delay(() -> {
			searchTimer = null;
			if (open && editing && source.isRemote()) source.load();
		}, debounceMs);
	}

	function handleOpenChange(next:Bool) {
		setOpen(next);
	}

	function setOpen(next:Bool) {
		if (open == next) return;
		open = next;
		if (next) {
			activeKey = null;
			if (source.isRemote()) {
				if (!editing) {
					cancelSearchTimer();
					source.load();
				} else if (debounceMs <= 0) {
					cancelSearchTimer();
					source.load();
				}
			}
		} else {
			cancelSearchTimer();
			if (editing) {
				editing = false;
				queryText = "";
				if (source.search() != "") source.setSearch("", false);
			}
			activeKey = null;
		}
	}

	function handleInputChanged(text:String) {
		editing = true;
		queryText = text;
		activeKey = null;
		if (source.search() != text) source.setSearch(text, false);
		if (onQueryChange != null) onQueryChange(text);
		if (source.isRemote()) scheduleSearchLoad();
	}

	function clearValue() {
		cancelSearchTimer();
		editing = false;
		queryText = "";
		activeKey = null;
		labelValue = null;
		displayLabel = null;
		if (source.search() != "") source.setSearch("", false);
		open = false;
		if (onChange != null) onChange("");
	}

	function chooseRow(row:T) {
		var key = source.keyOf(row);
		cancelSearchTimer();
		editing = false;
		queryText = "";
		activeKey = null;
		labelValue = key;
		displayLabel = labelOf(row);
		if (source.search() != "") source.setSearch("", false);
		open = false;
		if (onChange != null) onChange(key);
		if (onSelect != null) onSelect(row);
	}

	function fallbackPick(delta:Int, edge:Bool):Bool {
		var rows = source.filteredRows();
		if (rows.length == 0) return false;
		var index = delta >= 0 ? 0 : rows.length - 1;
		if (!edge && rows.length > 1) {
			// no active row yet: ArrowDown picks the first, ArrowUp the last
			index = delta >= 0 ? 0 : rows.length - 1;
		}
		activeKey = source.keyOf(rows[index]);
		return true;
	}

	function navigate(delta:Int):Bool {
		if (panelHandle != null) return panelHandle.moveActive(delta);
		return fallbackPick(delta >= 0 ? 1 : -1, false);
	}

	function navigatePage(delta:Int):Bool {
		if (panelHandle != null) return panelHandle.moveActivePage(delta);
		return fallbackPick(delta >= 0 ? 1 : -1, false);
	}

	function navigateEdge(first:Bool):Bool {
		if (panelHandle != null) return panelHandle.moveActiveEdge(first);
		return fallbackPick(first ? 1 : -1, true);
	}

	function activateCurrent():Bool {
		if (panelHandle != null) return panelHandle.activateActive();
		if (activeKey == null) return false;
		var rows = source.filteredRows();
		for (row in rows) {
			if (source.keyOf(row) == activeKey) {
				chooseRow(row);
				return true;
			}
		}
		return false;
	}

	function handleActiveChange(key:String) {
		activeKey = key;
	}

	function receiveHandle(h:CollectionHandle) {
		panelHandle = h;
	}

	override function viewDidMount() {
		lastValue = value;
		updateNarrow();
		if (root != null && sizeUnsub == null) sizeUnsub = Platform.onResize(root, () -> updateNarrow());
	}

	override function viewDidUpdate() {
		updateNarrow();
		if (value != lastValue) {
			lastValue = value;
			tink.state.Scheduler.atomically(() -> {
				editing = false;
				queryText = "";
				activeKey = null;
				if (value == null || value == "") {
					labelValue = null;
					displayLabel = null;
				}
			});
		}
	}

	override function viewWillUnmount() {
		cancelSearchTimer();
		if (sizeUnsub != null) {
			sizeUnsub();
			sizeUnsub = null;
		}
	}

	function sheetKeyDown(event:KeyboardEvent) {
		var target:Element = cast event.target;
		if (target == null || target.localName != "input") return;
		var key = event.key;
		if (key == "ArrowDown" || key == "ArrowUp") {
			event.preventDefault();
			event.stopPropagation();
			navigate(key == "ArrowDown" ? 1 : -1);
		} else if (key == "Enter") {
			event.preventDefault();
			event.stopPropagation();
			activateCurrent();
		}
	}

	function renderResults(inSheet:Bool):RenderResult {
		var rows = source.filteredRows();
		var loading = source.loading();
		var error = source.error();
		var statusLabel = ariaLabel != null ? ariaLabel : "Lookup results";
		return <div class={css.lookupPanelBody}>
			<if {inSheet}>
				<div class={css.lookupSheetSearch} onkeydown={sheetKeyDown}>
					<SearchBar
						id={baseId() + "-sheet-search"}
						value={editing ? queryText : ""}
						onChange={v -> handleInputChanged(v)}
						placeholder={placeholder}
						ariaLabel={ariaLabel == null ? "Search" : ariaLabel}
						ariaControls={listMode() ? listId() : gridId()}
						ariaActivedescendant={activeDescendant()}
					/>
				</div>
			</if>
			<if {loading}>
				<div id={baseId() + "-status"} class={css.lookupStatus} role="status">{loadingText}</div>
			<else>
				<if {error != null}>
					<div id={baseId() + "-status"} class={Classes.join(css.lookupStatus, css.lookupError)} role="alert">{error}</div>
				<else>
					<if {rows.length == 0}>
						<div id={baseId() + "-status"} class={css.lookupStatus} role="status">{emptyText}</div>
					<else>
						<if {listMode()}>
							<VirtualList
								id={listId()}
								items={rows}
								itemKey={row -> source.keyOf(row)}
								renderItem={renderItem}
								height={height}
								itemHeight={itemHeight}
								variableHeights={variableItemHeights}
								activeKey={activeKey}
								onActiveChange={handleActiveChange}
								onActivate={row -> chooseRow(row)}
								activateOnClick={true}
								role="listbox"
								focusable={inSheet}
								handle={h -> receiveHandle(h)}
								ariaLabel={statusLabel}
							/>
						<else>
							<VirtualGrid
								id={gridId()}
								columns={effectiveColumns()}
								rows={rows}
								rowKey={row -> source.keyOf(row)}
								height={height}
								activeKey={activeKey}
								onActiveChange={handleActiveChange}
								onActivate={row -> chooseRow(row)}
								activateOnClick={true}
								focusable={inSheet}
								handle={h -> receiveHandle(h)}
								ariaLabel={statusLabel}
							/>
						</if>
					</if>
				</if>
			</if>
		</div>;
	}

	function render() {
		var isSheet = sheetMode();
		return <div id={id == null ? null : id + "-wrap"} ref={root} class={css.lookupRoot} data-presentation={isSheet ? "sheet" : "popover"}>
			<ComboBox
				id={id}
				panelId={isSheet ? sheetId() : panelIdentifier()}
				popover={!isSheet}
				value={displayText()}
				onChange={handleInputChanged}
				placeholder={placeholder}
				disabled={disabled}
				required={required}
				invalid={invalid}
				size={size}
				name={name}
				ariaLabel={ariaLabel}
				ariaDescribedBy={ariaDescribedBy}
				placement={placement}
				className={className}
				open={open}
				onOpenChange={handleOpenChange}
				hasPopup={isSheet ? "dialog" : (listMode() ? "listbox" : "grid")}
				activeDescendantId={isSheet ? null : activeDescendant()}
				onPanelNavigate={navigate}
				onPanelNavigatePage={navigatePage}
				onPanelNavigateEdge={navigateEdge}
				onPanelActivate={activateCurrent}
			>
				<panel>{renderResults(false)}</panel>
				<trailing>
					<if {clearable && (value != "" || editing)}>
						<button id={baseId() + "-clear"} type="button" class={css.comboClear} aria-label="Clear selection" onclick={_ -> clearValue()}>×</button>
					</if>
				</trailing>
			</ComboBox>
			<if {open && isSheet}>
				<Sheet
					id={sheetId()}
					open={true}
					onClose={() -> setOpen(false)}
					title={sheetTitle != null ? sheetTitle : (ariaLabel != null ? ariaLabel : placeholder)}
					ariaLabel={ariaLabel}
					detents={[0.72, 0.95]}
					showHandle={true}
				>
					<body>{renderResults(true)}</body>
				</Sheet>
			</if>
		</div>;
	}
}