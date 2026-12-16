# Component catalog (0.1)

The catalog is grouped by package. Every component is a Coconut `View` compiled from the same
source for native Helder and browser; typed enums (`Variant`, `Size`, `Tone`, `Space`, `Direction`,
`Align`, `Justify`, `TextVariant`, `HeadingLevel`, `IconName`, `ButtonType`, `TextInputType`,
`SelectionMode`, `SortDirection`, `FilterOperator`, ...) replace stringly-typed props.

The shared fixture in [`tests/kit/shared/kit`](../../tests/kit/shared/kit) is the executable
reference for attributes, events and states; the gallery in
[`tests/gallery/shared/gallery`](../../tests/gallery/shared/gallery) shows a composition.

## Primitives (`nextui.primitives`)

| Component | Summary / key API |
| --- | --- |
| `Box` | Flexible block with `className` and inline style; escape hatch for layout. |
| `Stack` | Flex row/column layout: `direction` (`Row`/`Column`), `gap` (`Space`), `align`, `justify`, `wrap`. |
| `Surface` | Token-styled panel surface (`tone`, `className`). |
| `Card` | Named slots `header`/`body`/`footer`; optional `id`, `className`. |
| `Text` | Typography primitive: `variant` (`Body`/`Label`/`Caption`/`Code`...), `tone` (`Default`/`Muted`/...), `truncate`-style use via CSS/app classes. |
| `Heading` | `level` (`H1`..`H4`); renders the matching heading element. |
| `Icon` | Named icon from `IconName`; `size`; inherits current colour. |
| `Button` | `onPress`, `variant` (`Primary`/`Secondary`/`Outline`/`Ghost`/`Danger`), `size`, `disabled`, `loading`, `type` (`ButtonType`), `icon`, `className`. |
| `IconButton` | Icon-only button with required `label` → `aria-label`; `onPress`, `variant`, `size`, `disabled`. |
| `Link` | `href` and/or `onClick`; app navigation stays app-owned (cancelable click), `className`; renders an anchor. |
| `Divider` | Horizontal separator (`className`, token colour). |
| `Spacer` | Flex spacer for toolbars/rows (`size`). |
| `ScrollArea` | Scroll container with token scrollbars and `className`; used inside panes and popovers. |

Example:

```haxe
<Stack direction={Row} gap={Space.Sm} align={Align.Center}>
  <Badge tone={Tone.Success}>Paid</Badge>
  <Button variant={Variant.Primary} onPress={save}>Save</Button>
</Stack>
```

## Feedback (`nextui.feedback`)

| Component | Summary / key API |
| --- | --- |
| `Alert` | Inline `role="alert"` message: `tone`, `title`, optional dismiss `onClose`, children. |
| `Badge` | Small status label: `tone`, children. |
| `Progress` | Determinate `role="progressbar"`: `value`, `max`, `tone`; ARIA value attributes. |
| `Spinner` | `role="status"` loading indicator: `label` → `aria-label`, `size`; honours reduced motion. |
| `Skeleton` | `aria-hidden` placeholder: `variant` (`Text`/`Rect`/`Circle`), `width`, `height`. |
| `EmptyState` | `title`, `description`, optional children actions. |

## Forms (`nextui.forms`)

| Component | Summary / key API |
| --- | --- |
| `Field` | Label/hint/error wrapper: `id`, `label`, `hint`, `error`, `required`, `children`; ids `<id>-hint` / `<id>-error`; wires `aria-describedby` on the control via the form field id. |
| `Form` | Form layout + submit/reset handling and focus-first-error: `id`, `form` (`FormState`), `onSubmit`/`onReset` or handled through `FormState`; named slots. |
| `FormState` | Observable values/errors/touched, dirty/reset/getChanges, sync/async validation, submit `Promise`; constructor takes field names, initial values and `Rules`; `submit(onValid, onInvalid)`. |
| `ModelFormState` | Binds a form to a `coconut.data` model with explicit field read/write callbacks (avoids platform reflection limits). |
| `Rules` | Built-in validators: `required`, `email`, `minLength`, `maxLength`, `min`, `max`, `pattern`, `custom`, `async`; cross-field access through context. |
| `Locale` | `English`, `German`, `French`: number/money/percent/date format and parse helpers. |
| `TextField` / `TextArea` | Controlled `value`/`onChange`; `type` (`TextInputType`), `placeholder`, `disabled`, `readOnly`, `invalid`, `size`, `name`. |
| `Checkbox` / `Toggle` | Controlled `checked`/`onChange`; label children; `Toggle` uses `role="switch"`. |
| `NumberField` / `MoneyField` / `PercentField` | Numeric controls with `Locale`, min/max/step, `NumberKind`, invalid/disabled states. |
| `DateField` / `TimeField` / `DateTimeField` | Native `input type=date/time/datetime-local` plus a portable calendar/time popover (`{id}-picker` button, `{id}-picker-panel`): month navigation and day buttons for dates, hour/minute grids for times, Today/Now, Clear and Apply (datetime); controlled ISO-style value, min/max, Escape/outside-click close. |
| `ColorField` | Native colour input + text value (`value`/`onChange`). |
| `Select` / `MultiSelect` / `ComboBox` | Keyboard listbox/popup controls built on `Popover`: `options` (`SelectOption`), `value`/`onChange`; MultiSelect uses a string array; ComboBox supports free text + options. Full-width triggers/inputs; outside clicks close the popup without stealing focus from a clicked control. |
| `RadioGroup` | `RadioOption` descriptors, controlled `value`/`onChange`, `name`. |
| `Slider` | Range input with min/max/step and value output; keyboard native. |
| `FileField` | HTML file input + labelled "Choose file" button (`{id}-browse`); browser opens the input's file dialog; native apps use the system `FileDialog` (`Platform.pickFiles`) and report `name`/`size`/`mimeType`/`path`. Native picks one file; browser supports `multiple`. |
| `HiddenField` | Hidden input for form submission/values. |

Example form state:

```haxe
final form = new FormState(["name", "email"], ["name" => "", "email" => ""], [
  Rules.required("name", "Name is required"),
  Rules.email("email", "Enter a valid email")
]);
// <Form id="profile-form" form={form}> ... <TextField id="name" value={form.value("name")} onChange={v -> form.setValue("name", v)} /> ... </Form>
```

## Overlays (`nextui.overlays`)

| Component | Summary / key API |
| --- | --- |
| `OverlayController` | Per-app overlay state: `confirm(options):Promise<Bool>`, `alert(options):Promise<Noise>`, `prompt(options):Promise<Null<String>>`, `toast(message, ?options):ActiveToast`, `dismissToast(id)`; `activeDialogs()`/`activeToasts()`. |
| `OverlayHost` | Renders the controller's active dialogs and toasts (`controller`); focus trap/return, Escape/back/backdrop dismissal, scroll lock. |
| `Modal` | Declarative dialog: `open`, `title`, `onClose`, `size`, named slots `body`/`footer`; `role="dialog"`, `aria-modal`, close button; focus trap and restore. |
| `Drawer` | Side/bottom sheet: `open`, `side` (`DrawerSide`), `title`, `onClose`, `width`, children; modal semantics and scroll lock. |
| `Popover` | Anchored panel: `trigger`/`content` named slots, `open`, `onOpenChange`, placement/flip/shift, Escape/outside-click close, focus restore. |
| `Tooltip` | Hover/focus tooltip with delay, `role="tooltip"`; Escape hides; trigger association is app-wired for now (see accessibility audit). |
| `Menu` / `MenuItem` | Popup menu list: items with label/icon/disabled/shortcut/checked, `onSelect`, keyboard arrows/Enter/Escape. |
| `Dropdown` | Button/trigger + menu/popover composition for action menus. |
| `ContextMenu` | Positioned menu opened at a client point; keyboard nav; focus restore. |

Overlay pattern:

```haxe
final overlays = new OverlayController();
// <OverlayHost controller={overlays} />
overlays.confirm({title: "Delete?", message: "This cannot be undone.", confirmLabel: "Delete"})
  .handle(outcome -> switch outcome { case Success(true): remove(); default: });
```

## Layout (`nextui.layout`)

| Component | Summary / key API |
| --- | --- |
| `AppShell` | Application frame with named slots `header`/`sidebar`/`body`; `breakpoint` (default 720px). Below it the sidebar becomes a left `Drawer` opened by a header toggle; `data-narrow`, drawer focus trap/Escape/back. |
| `Layout` / `Pane` | Compose resizable regions from panes (show/hide, min/max). |
| `Splitter` | `first`/`second` named slots; `ratio`, `onRatioChange`, `collapsed`, `onCollapsedChange`, `minRatio`/`maxRatio`, `orientation`; mouse drag + arrow/Home/End/Enter keys; collapse button; nestable. |

## Navigation and display (`nextui.nav`)

| Component | Summary / key API |
| --- | --- |
| `Toolbar` | `items:Array<ToolbarItem>` (`Button`, `Toggle`, `Menu`, `separator()`, `spacer()`), `onAction`, `overflow`, `overflowBelow`; measured overflow menu, arrow navigation, tooltips/titles, `role="toolbar"`. |
| `Tabs` | `items:Array<TabItem>`, `active`/`onChange`, `onClose`, scrollable strip; roving tabindex, arrow/Home/End/Delete, `role=tablist`/`tab`. |
| `Sidebar` | Semantic aside (`ariaLabel`, children); used by `AppShell` and standalone. |
| `TreeNav` | `nodes:Array<TreeNode>`, `expanded`/`onExpandedChange`, `selected`/`onSelect`, `searchable`, filter, keyboard parent/child navigation, icons/badges/disabled; `role=tree`/`treeitem`. |
| `MenuBar` / `MenuBarMenu` | Top-level menu bar with popup `Menu`s; arrows/Enter/Escape, focus restore. |
| `Breadcrumbs` / `BreadcrumbItem` | `<nav aria-label="Breadcrumb">` with links/buttons; `aria-current="page"`. |
| `Pagination` | `page`, `pageCount`, `onPageChange`; ellipsis window, prev/next labels, `aria-current`. |
| `Accordion` / `AccordionItem` | Controlled open set (`open`/`onOpenChange` or string list), multiple-open support, disabled, keyboard; ARIA expanded/controls/region. |
| `List` / `ListItem` | Controlled listbox: `items`, `selected`, `onSelect`, keyboard arrows/Enter, icons/secondary text; `role=listbox`/`option`. |
| `VirtualList` | Controlled window over a large row list: `items`/count, `start`, `windowSize`, `onStartChange`; keyboard PageUp/PageDown/Home/End; `role=list`/`listitem` with position info. Scroll-offset-driven windowing is planned. |

## Data (`nextui.data`)

| Component | Summary / key API |
| --- | --- |
| `Column<T>` | `id`, `label`, `width`/`minWidth`, `align`, `accessor` (`T -> Dynamic`), `formatter`, `renderer` (`(Dynamic, T) -> RenderResult`), `sortable`, `filterable`, `editable`, `visible`, `frozen`, `group`, `operators:Array<FilterOperator>`, `summary`. |
| `DataSource<T>` | `new(rows, columns, ?options)` with `rowKey`, `pageSize`, `loader`. Local filter/sort/page; optional remote `loader(request):Promise<DataSourceResult<T>>` with request sequence + stale protection and `loading`/`error`; selection, edits, `addRow`/`removeRows`/`removeSelected`, cell/range selection, expansion, row reorder, column show/hide/resize/moving (`moveColumn`, `moveColumnTo`), `GridState` save/restore, `toCsv()`, `pasteText()`. |
| `DataTable<T>` | Renders a `DataSource<T>`: search box, filter row with cycling operator buttons, sortable headers, selection/expand/reorder columns, inline edit inputs, row detail rows, summary footer, paging info + `Pagination`, loading/empty/error rows, column resize handles, drag/keyboard column moving, frozen headings/cells, scroll-driven virtual rows (spacers + fixed headers), keyboard cell navigation, Ctrl/Cmd+C/V copy/paste; attributes `id`, `source`, `selectionMode`, `editable`, `reorderable`, `movable`, `searchable`, `filterable`, `paging`, `virtual`, `virtualHeight`, `rowHeight`, `overscan`, `rowDetail`, `ariaLabel`, `emptyText`, `loadingText`, `className`. |
| `GridState` | Serialisable snapshot of `sort`, `search`, `filters`, `page`, `pageSize`, `selected`, `edits`, `hiddenColumns`, `columnOrder`, `columnWidths`; `saveState()`/`restoreState()`. |
| Support types | `SortSpec`, `SortDirection`, `ColumnFilter` (`op`), `FilterOperator`, `CellAddress`, `CellChange`, `ColumnWidth`, `SelectionMode`, `DataSourceRequest`, `DataSourceResult`, `DataSourceOptions`. |

Data grid example:

```haxe
final source = new DataSource(rows, columns, {rowKey: row -> row.id, pageSize: 20});
// <DataTable id="orders" source={source} selectionMode={SelectionMode.Multiple} editable={true} reorderable={true} rowDetail={orderDetail} />

// Scroll-driven virtual grid: all filtered rows in the source, only the visible window in the DOM.
final virtualSource = new DataSource(rows, columns, {rowKey: row -> row.id, pageSize: rows.length});
// <DataTable id="virtual-grid" source={virtualSource} virtual={true} virtualHeight={360} paging={false} editable={false} />
```

`DataTable` virtual mode renders a fixed-height scroll container (`virtualHeight`, default 360px)
with pinned header/filter rows, top/bottom spacer rows and rows of `rowHeight` (default 36px)
around `scrollTop`; `overscan` (default 4) controls the extra rendered rows. Sorting, searching
and filtering reset the scroll position. `rowDetail` disables virtual windowing (it falls back to
paged rows to keep expanded heights correct). Action columns (expand/check/reorder) and frozen
columns are pinned with scroll-driven transforms, and virtual header/filter rows are translated by
`scrollTop`; this works on native Helder (CSS sticky table cells do not move vertically there) and
on the browser, where scroll anchoring is disabled on the virtual scroller so spacer heights do not
fight the scroll position. Column moving is available from the header drag handle (`{id}-move-{columnId}`):
drag with the pointer or focus the handle and use ArrowLeft/ArrowRight; `moveColumn`/`moveColumnTo`
remain available on the source. Read-only grids are `editable={false}` (and typically
`reorderable={false}`); editable grids use `editable={true}` plus `source.addRow` /
`removeRows` / `removeSelected` for toolbar actions.

`DataSource` local query semantics:

- Filters apply before sort; search is a case-insensitive contains across visible columns; sort is
  multi-key with stable ordering; paging slices the filtered/sorted rows. Total count is the
  filtered count. Summary callbacks receive the filtered rows, not only the current page.
- Filter operators: `Contains`, `Equals`, `StartsWith`, `GreaterThan`, `LessThan`, `IsEmpty`,
  `NotEmpty`; numeric columns coerce values. An empty filter value clears the filter except for
  `IsEmpty`/`NotEmpty`.
- Inline edits store original vs current values; `getChanges()` returns only changed cells;
  `cancelEdit()` restores the current cell; `clearChanges()` restores all original values.
- Copy serialises the selected cell range as TSV; `pasteText` applies a TSV block to editable
  columns starting at the active cell and returns whether anything was applied.
- Remote mode sends `DataSourceRequest` (`page`, `pageSize`, `sort`, `search`, `filters`) through
  `loader`; only the latest request sequence may apply. Call `source.load()` on mount and after
  query changes your app wants to push to the server.

### Grid keyboard and selection model

The grid is one tab stop (roving `tabindex`): the active cell has `tabIndex=0`, other cells
`-1`. Filter inputs and header/action buttons remain separately tabbable. Arrow keys only act when
focus is on a `gridcell`.

| Key | Behavior |
| --- | --- |
| Arrow keys | Move the active cell one row/column and scroll it minimally into view on both axes (virtual grids move their row window). On a paged grid, ArrowDown on the last row opens the **next page at its first row** (same column), and ArrowUp on the first row opens the **previous page at its last row**; at the first/last page they stay put. Shift/Ctrl arrows keep their in-page range/edge behavior. |
| Home / End | First / last **data** column of the current row. Selection/expand/reorder action columns are buttons, reachable with Tab; every data cell is focusable (including read-only cells, so copy/TSV works). |
| Ctrl/Cmd+Home / End | First / last row and first / last data column (grid corners). |
| Ctrl/Cmd+Up / Down | First / last row, keeping the column. |
| PageUp / PageDown | Virtual grids: one viewport minus one row (keeps one overlap row; computed from the real scrollport height). Paged grids: previous/next page, first row. Single-page grids: jump within the page. Shift+PageUp/PageDown extends within the current page/virtual window. |
| Ctrl/Cmd+Left / Right | Column paging: move to the next/previous column that is not fully visible in that direction, then scroll it into view; falls back to first/last column. (Spreadsheets often use Ctrl+Arrow for the data-region edge; this grid uses it for horizontal column paging.) |
| Shift + navigation | Extend the cell range from the anchor; in multiple row selection it also replaces the row selection with the contiguous range from the anchor row. |
| Space | Multiple: toggle the active row. Single: select the active row. |
| Shift+Space | Multiple: select contiguous rows from the anchor row to the active row. |
| Ctrl/Cmd+A | Multiple: select all rows in the filtered result (`selectAllFiltered`); the header checkbox selects/toggles the visible page (or all virtual rows). |
| Enter / F2 | Edit the active editable cell; Escape cancels; Enter commits; Tab commits and leaves. |
| Ctrl/Cmd+C / V | Copy the selected cell range as TSV; paste starting at the active cell. |

**Mouse**

- Plain click on a row/cell: select only that row, move the active cell, anchor at the clicked cell.
- Ctrl/Cmd+click: toggle that row, move the active cell, reset the anchor.
- Shift+click: select the contiguous row range from the anchor row to the clicked row (cell range from
  the anchor cell to the clicked cell). Ctrl/Cmd+Shift+click unions that range with existing selection.
- Checkbox: toggles the row in multiple mode / selects it in single mode; the select-all checkbox
  selects or clears the visible rows.
- Clicking the active editable cell again (or Enter/F2) starts inline editing; modifier clicks never
  start editing.

**Does keyboard navigation select?**

- **Single selection:** yes — selection follows focus for every navigation key.
- **Multiple selection:** no — plain navigation moves the active cell and collapses the cell range,
  but leaves row selection intact so a multi-selection is not lost. Selection is explicit: Space,
  Shift+Space, Shift+Arrow (range), Ctrl/Cmd+A (all filtered), checkbox, Ctrl/Cmd+click, and
  Shift/Ctrl+Shift+click.
- **Cell range:** plain navigation collapses the range to the active cell; Shift+navigation extends
  from the anchor; the active cell is always the range end.
- **Paged grids:** plain ArrowDown/ArrowUp at the row boundary turn the page as above; the row
  selection/anchor behavior matches other plain navigation (single follows focus, multiple keeps
  existing rows). Shift+ArrowDown/Up at the boundary stays within the current page so a cell range
  never spans two pages.

**Mobile / touch**

- No modifier keys: tapping a row selects that row; checkboxes and the header select-all are the
  multi-selection mechanism; tapping an active editable cell again starts editing. Tapping a
  checkbox toggles selection without moving the active cell.
- Shift/Ctrl range selection, touch drag ranges and long-press multi-select are not implemented;
  the keyboard scheme applies to hardware keyboards. Touch targets follow the control/density
  tokens and the mobile fixture covers 360px layout.

## Portable capabilities (`portable.Platform`)

`Platform` hides backend DOM differences behind static functions: `viewport`, `rect`,
`activeElement`, `focus`/`blur`, `focusables`, `scrollIntoView`, `byId`, `darkScheme`,
`reducedMotion`, `clipboardWrite`/`clipboardRead`, `onResize`, `lockScroll`, `onBack`,
`onFocusWithin`, `inputFiles`. DOM types are aliased in `portable.Dom`; event handlers use those
aliases or `portable.Dom.Event`.

## Known limitations (0.1)

- Column groups/column menu and tree/group rows (grid); virtual scrolling currently falls back
  to paging when `rowDetail` is set; `VirtualList` itself still uses a controlled window.
- Native `FileDialog` picks one file (browser supports `multiple`; Linux requires
  xdg-desktop-portal); temporal picker day/hour buttons are not disabled by min/max (validation
  applies); schema-driven form generation; form lock/error summary.
- TreeNav context menu, expand/collapse-all, flat/sort/drag; toolbar/tab tooltips; splitter
  resize-to-fit handle; roving tabindex in TreeNav; tooltip trigger `aria-describedby` auto-wiring.
- Other native OS targets compile from the same sources when their Helder toolchains are present;
  0.1 is verified on native Linux (hxmc/Helder) and Chromium.
