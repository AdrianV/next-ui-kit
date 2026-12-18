# Component catalog (0.1 + phases 1-4; 0.2.0)

For "which control should I use?" see [selection-guide.md](selection-guide.md).

The catalog is grouped by package. Every component is a Coconut `View` compiled from the same
source for native Helder and browser; typed enums (`Variant`, `Size`, `Tone`, `Space`, `Direction`,
`Align`, `Justify`, `TextVariant`, `HeadingLevel`, `IconName`, `ButtonType`, `TextInputType`,
`SelectionMode`, `SortDirection`, `FilterOperator`, ...) replace stringly-typed props.

The shared test fixture in [`tests/kit/shared/kit`](../../tests/kit/shared/kit) and the example
demo views in [`examples/gallery/src/kit`](../examples/gallery/src/kit) are the executable
reference for attributes, events and states; the gallery in
[`examples/gallery/src/gallery`](../examples/gallery/src/gallery) shows a composition.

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
| `Fab` / `FabPosition` | Floating action button: `icon`, optional extended `label` (aria-label fallback), `onPress`, `disabled`, `size`, `position` (`Inline` default, or fixed `BottomRight`/`BottomLeft` with safe-area offsets); Enter/Space activates. |
| `Chip` | Token/filter chip: `label`/children, optional `icon`, `tone`, `size`, `disabled`; `onSelect` renders a button with `aria-pressed` (controlled `selected`), `removable` adds `{id}-remove` with `onRemove` (click does not select). |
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
| `PullToRefresh` | Scroll region with pull-down refresh: `onRefresh`, controlled `refreshing`, `disabled`, `threshold`, `height`, custom status texts, `body` slot; pointer pull follows and snaps, triggers at threshold and holds while refreshing; Refresh button (`{id}-refresh`, Enter/Space) is the keyboard/touch-safe path; `{id}-viewport` is a `role=region` scroll area, `{id}-status` is `role=status`, `{id}-indicator`/`{id}-content` show the shift; reduced motion. |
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
| `Locale` | Locale layer for numbers, money, percent, dates and times. Presets (21): `English` (en-US, default), `EnglishGB`, `German`, `GermanAT`, `GermanCH`, `French`, `FrenchCH`, `Spanish`, `Italian`, `Dutch`, `Portuguese`, `Polish`, `Swedish`, `Norwegian`, `Danish`, `Finnish`, `Czech`, `Hungarian`, `Romanian`, `Greek`, `Turkish`; `Locale.all()` and `Locale.forCode("de-DE" | "de_AT" | "de")`. Fields: `decimalSeparator`, `thousandsSeparator`, `currencySymbol`/`currencySuffix`, `datePattern` (`YYYY`/`MM`/`DD`), `timePattern` (`HH`/`hh`/`mm`/`A`), `firstDayOfWeek`, `hour12`, `months`, `weekdaysShort`, AM/PM and picker labels. Number: `formatNumber`/`parseNumber` (space grouping accepts space/NBSP/narrow NBSP; Swiss accepts `'`/`’`), `formatMoney`/`parseMoney` (symbol/code/override), `formatPercent`/`parsePercent`. Date/time: `formatDate`/`parseDate`, `formatTime`/`parseTime`, `formatDateTime`/`parseDateTime`, `formatTimeParts`, `monthName`, `weekdayLabels`; model values stay ISO, parsing validates ranges and accepts ISO as fallback. |
| `TextField` / `TextArea` | Controlled `value`/`onChange`; `type` (`TextInputType`), `placeholder`, `disabled`, `readOnly`, `invalid`, `size`, `name`. |
| `Checkbox` / `Toggle` | Controlled `checked`/`onChange`; label children; `Toggle` uses `role="switch"`. |
| `NumberField` / `MoneyField` / `PercentField` | Numeric controls with `locale` (default `Locale.English`), min/max/step, `NumberKind`, invalid/disabled states. Display/parse use the locale's decimal and thousands separators and currency placement; `onChange` receives the raw number or null for empty/invalid text; the field reformats on blur and when locale/decimals/currency changes. |
| `DateField` / `TimeField` / `DateTimeField` | Controlled ISO-style value (`YYYY-MM-DD`, `HH:mm`, `YYYY-MM-DDTHH:mm`) with locale-aware text display/parsing (default `locale={Locale.English}`: US `MM/DD/YYYY`, 12-hour `hh:mm A`; European locales use their day/month order and 24-hour time). Typing stays raw until blur, which reformats or clears invalid input; ISO text is accepted as a fallback. `nativeInput={true}` keeps native `input type=date/time/datetime-local` and raw ISO display. The portable calendar/time popover (`{id}-picker` button, `{id}-picker-panel`) localizes month names, weekday headers, first day of week (Sunday for en-US, Monday for Europe), 24h or 12h grids with localized AM/PM buttons, day aria-labels and Hour/Minute/Today/Now/Clear/Apply/Choose/Previous/Next labels; min/max, Escape/outside-click close. |
| `ColorField` | Native colour input + text value (`value`/`onChange`). |
| `Select` / `MultiSelect` / `ComboBox` | Keyboard listbox/popup controls built on `Popover`: `options` (`SelectOption`), `value`/`onChange`; MultiSelect uses a string array; ComboBox supports free text + options. Full-width triggers/inputs; outside clicks close the popup without stealing focus from a clicked control. `ComboBox` is also the composable input+popup shell: a `panel` slot replaces the default option list, `renderOption` customises built-in options, and `onPanelNavigate`/`onPanelNavigatePage`/`onPanelNavigateEdge`/`onPanelActivate` relay keys to a `CollectionHandle` while focus stays in the input; `activeDescendantId`, `hasPopup` and `panelRole` wire ARIA. `open`/`onOpenChange` can control the popup; `trailing` holds a clear button. |
| `LookupField<T>` | Composable lookup/autocomplete form control built from `ComboBox` + `VirtualGrid<T>` (grid mode, the default) or `VirtualList<T>` (list mode when `renderItem` is given), driven by `source:DataSource<T>`. `value` is the selected row key; `label:T->String` supplies the input text; `onChange`/`onSelect`; clear button; typing calls `source.setSearch` and remote sources reload with a debounced `source.load()` (existing stale-response protection applies); loading/error/no-match states; `aria-activedescendant` tracks the active row while focus stays in the input; `hasPopup="grid"` for grid mode. **Presentation**: `presentation` = `Presentation.Auto` (default), `Popover` or `Sheet`; Auto opens a Sheet below `sheetBelow` (default 720px) with its own SearchBar, a grid/list (focusable in the Sheet) and ArrowDown/Up/Enter relay from that search field; `sheetTitle` titles it. Callers needing the anchored panel at every width pass `Presentation.Popover`. Tracks viewport resizes. Use `Field` outside it for label/hint/error. |
| `SearchBar` | Controlled search input: `value`/`onChange`, `onSubmit` (Enter), `placeholder`, `clearable` (`{id}-clear` clears and refocuses; Escape also clears), search icon, `disabled`, `ariaLabel`, optional `ariaControls`/`ariaActivedescendant`. |
| `SmartSelect` | Mobile-friendly select on `List`: single (`value`/`onChange`) or `multiple` (`values`/`onValuesChange`), `options` or `sections` (grouped), `isItemDisabled` from `SelectOption.disabled`, optional `searchable` SearchBar filter, selected summary/placeholder, Done for multiple, `Presentation.Auto` (Popover wide / Sheet with search narrow, `sheetBelow`), `placement`, `name` hidden input, `required`/`invalid`/`disabled`/`size`, `ariaLabel`. Selection rows are `{id}-option-{value}`, search `{id}-search`, list `{id}-list`, panel `{id}-panel`, Sheet `{id}-sheet`; focus opens on search (or first option), restores to the trigger. |
| `Stepper` | Bounded numeric input: `value:Float`/`onChange`, `min`/`max`/`step`, `disabled`, `invalid`, `size`, `name`, `ariaLabel`; `{id}-dec` / `{id}-inc` buttons disable at bounds; input accepts typed values and ArrowUp/Down/Home/End. |
| `SegmentedControl` | Controlled single-select radiogroup: `options:Array<SelectOption>`, `value`/`onChange`, `disabled`, `size`, `name`, `ariaLabel`; roving tabindex, ArrowLeft/Right/Up/Down, Home/End and Enter/Space; options `{id}-option-{value}`. |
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
| `Modal` | Declarative dialog: `open`, `title`, `onClose`, `size`, `fullScreen` (fills the viewport with safe-area header/body/footer padding and a scrollable body; ignores `size`), named slots `body`/`footer`; `role="dialog"`, `aria-modal`, close button; focus trap and restore. |
| `Drawer` | Side/bottom sheet: `open`, `side` (`DrawerSide`), `title`, `onClose`, `width`, children; modal semantics and scroll lock. |
| `Sheet` | Bottom sheet: `open`, `onClose`, `title`/`ariaLabel`, `detents:Array<Float>` (fractions of viewport height, default `[0.5, 0.9]`), controlled `detent`/`onDetentChange`, or `autoHeight` for content-driven height; `body`/`footer` slots; grabber and header drag follows the pointer and snaps to the nearest detent, dragging below half of the lowest detent dismisses; grabber `{id}-grabber` with ArrowUp/Down/Home/End; `{id}-backdrop` closes only when the press both started and ended on the backdrop (a drag from inside the sheet that ends over it does not close); focus trap/restore, scroll lock, back/Escape, safe-area footer (`--nextui-safe-bottom`); `data-detent`/`data-dragging`/`data-animating`. |
| `ActionSheet` / `ActionSheetItem` | Auto-height Sheet with title/message, action buttons (`id`, `label`, optional `icon`, `destructive`, `disabled`), ArrowUp/Down/Home/End and Enter/Space, `onSelect:String->Void` then close, cancel footer (`{id}-cancel`); rows `{id}-item-{itemId}`, menu `{id}-menu`. |
| `Picker` / `PickerColumn` | Multi-column wheel in an auto-height Sheet: `columns:Array<PickerColumn>` (`id`, `label`, `items:Array<String>`), controlled `selected:Array<Int>`/`onChange`, `title`, `doneLabel`, `onClose`; columns `{id}-col-{n}` (role listbox, tabIndex 0) follow pointer drag and snap to the nearest 40px row; ArrowUp/Down/Home/End; mouse wheel/trackpad (one row per notch, smooth deltas accumulate, ends clamp, event consumed); options `{id}-col-{n}-option-{m}` with `aria-selected`; Done `{id}-done`. |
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
| `AppShell` | Application frame with named slots `header`/`sidebar`/`body` and optional `tabbar` (rendered below the body, wrapper `{id}-tabbar`); `breakpoint` (default 720px). Below it the sidebar becomes a left `Drawer` opened by a header toggle; `data-narrow`, drawer focus trap/Escape/back; header applies horizontal safe-area insets. |
| `Layout` / `Pane` | Compose resizable regions from panes (show/hide, min/max). |
| `Splitter` | `first`/`second` named slots; `ratio`, `onRatioChange`, `collapsed`, `onCollapsedChange`, `minRatio`/`maxRatio`, `orientation`; mouse drag + arrow/Home/End/Enter keys; collapse button; nestable. |

## Collections and composition

The collection contract lives in `nextui.collections`: `ItemState` carries `key`, `index`, `total`,
`active`, `selected` and `disabled` to item render callbacks; `CollectionHandle` exposes
`scrollToIndex`, `scrollToKey`, `moveActive`, `moveActivePage`, `moveActiveEdge`,
`activateActive`, `activeId`, `focus`, and for selection `selectedKeys()`,
`selectAllVisible()`, `clearVisibleSelection()` and `clearSelection()` (for app-mounted
select-all/clear controls). `List<T>`, `VirtualList<T>` and `VirtualGrid<T>`
accept a `handle:Ref<CollectionHandle>` attribute (for example `handle={h -> gridHandle = h}`)
and emit controlled `activeKey`/`onActiveChange`, `selectedKeys`/`onSelectedChange`,
`onActivate` and (for list reorder) `onReorder` callbacks. `SelectionOps` is the shared pure
implementation of the multi-select rules below.

### Multi-select semantics

All four collections (`List`, `VirtualList`, `VirtualGrid`, `DataTable`) share these rules in
`selectionMode={SelectionMode.Multiple}`:

| Input | Non-checkbox mode | Checkbox mode (`checkboxSelection`) |
| --- | --- | --- |
| Plain click on row | Select only that row (collapse; clicking the sole selected row keeps it) | Toggle that row, keeping other selections |
| Checkbox click | — | Toggle that row, keeping other selections |
| Ctrl/Cmd+click | Toggle one row | Toggle one row |
| Shift+click | Replace selection with the visible range from the anchor | Same |
| Ctrl/Cmd+Shift+click | Delta range: add the range if the clicked row is unselected, remove it if selected | Same |
| Header checkbox (grids) | Not shown | Select all visible; when all visible are selected, deselect visible only; mixed state is indeterminate |
| App select-all / clear | `CollectionHandle` or DataSource methods operate on visible rows only | Same |

- **Checkbox mode** shows a leading checkbox per row and, on grids, the header select-all checkbox.
  `checkboxSelection` defaults to `false` on `List`/`VirtualList` and `true` on
  `VirtualGrid`/`DataTable` (existing grid look). No checkbox column is rendered in Single or
  None mode. Any click in checkbox mode toggles and keeps other selections ("Model B"); the row
  click is not a single-select collapse.
- **Keep selection** (`keepSelection:Bool = false` default) is opt-in. With it off, changing the
  view/query clears the selection: search/filter/sort/paging and row-set changes for
  `DataTable`/`DataSource`; any visible-key change for `List`/`VirtualList`/`VirtualGrid`
  (including append/remove). With it on, selection persists across filter/sort/paging, hidden
  selected rows are retained, DataSource drops removed rows, and select-all/clear-visible act only
  on visible rows. DataTable syncs the attribute to `DataSource.setKeepSelection`; callers using
  a bare `DataSource` can set it directly.
- **Anchors:** plain click, Ctrl-click, checkbox toggles and keyboard Space move the anchor to the
  clicked row; Shift-range keeps the anchor; programmatic selection does not move it. A hidden or
  stale anchor (filtered-out/sorted away) makes the next Shift/Ctrl+Shift click fall back to the
  clicked row (a single select/toggle).
- **Ranges** follow the visible/filtered/sorted row order and never include filtered-out rows.
  Disabled `List` rows are skipped by range/select-all. DataTable Ctrl/Cmd+A keeps
  `selectAllFiltered` (all filtered rows across pages); header select-all covers the current page
  (all filtered rows in virtual mode). Ctrl/Cmd+A on the other collections selects all visible
  rows. Shift-arrows on a paged DataTable stay within the current page.
- **Keyboard** (Multiple): Space toggles in checkbox mode and selects only the active row in
  non-checkbox mode; Ctrl/Cmd+Space toggles and moves the anchor; Shift+Arrow/PageUp/PageDown/
  Home/End extends/replaces the range (Ctrl/Cmd+Shift toggles it); Ctrl/Cmd+A selects visible;
  Escape clears the selection (List/VirtualList close an open actions tray first); Enter activates
  without changing selection. DataTable keeps its full cell-navigation model and applies the same
  row rules alongside it.
- **Touch:** no Shift gesture and no long-press range in this pass (touch users get checkbox mode +
  tap toggles + app/header select-all). Long-press can be added by an app as a Ctrl equivalent;
  a long-press-drag range conflicts with swipe actions/reorder/scroll. `ListSection<T>` describes a labelled
section (`id`, `label`, `items`); `ListAction` describes a swipe/actions button (`id`,
`label`, optional `icon`, `destructive`, `disabled`). The shared internal `VirtualWindow` keeps fixed or measured item heights, prefix
offsets and the visible range; `DataTable` uses the same windowing, so virtual `rowDetail` rows
are measured and virtualised too.

A lookup can be composed directly in markup from those pieces:

```haxe
// <ComboBox id="customer" value={text} onChange={onQuery} open={open} onOpenChange={onOpenChange}
//     hasPopup="grid" activeDescendantId={activeId} onPanelNavigate={...} onPanelActivate={...}>
//   <panel>
//     <VirtualGrid id="customer-grid" columns={source.columns} rows={source.filteredRows()}
//       rowKey={row -> source.keyOf(row)} height={220} activeKey={activeKey}
//       onActiveChange={k -> activeKey = k} onActivate={chooseRow} activateOnClick={true}
//       focusable={false} handle={h -> gridHandle = h} />
//   </panel>
// </ComboBox>
```

`LookupField<T>` packages exactly that composition (plus label/clear/loading states) for grid and
list modes; the markup path remains supported and fixture-tested. `CollectionHandle` lets the
`ComboBox` input keep focus and drive `VirtualGrid`/`VirtualList` navigation without moving DOM
focus into the popup.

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
| `Navbar` | Top app bar (`<header>`): `title`, `subtitle`, `back` + `backLabel` + `onBack` (`{id}-back`, click or Enter/Space), `left`/`right` slots, `transparent`, `ariaLabel`, top safe-area inset; title `{id}-title`, subtitle `{id}-subtitle`. |
| `Tabbar` / `TabbarItem` | Bottom destinations (`<nav>`): `items` (`id`, `label`, optional `icon`, `badge`, `disabled`), controlled `active`/`onChange`; `aria-current="page"`, badge-aware aria-label, roving tabindex, arrows/Home/End select + focus, Enter/Space, bottom safe-area inset; items `{id}-item-{itemId}`. |
| `Timeline` / `TimelineItem` | Vertical event history (`<ol aria-label>`): items `id`, `title`, optional `time`, `content` or `renderContent`, `icon`, `tone` (`Default`/`Accent`/`Success`/`Warning`/`Danger`/`Muted`), `active` (`aria-current="step"`); item ids `{id}-item-{itemId}`, dots `{id}-dot-{itemId}`. |
| `Accordion` / `AccordionItem` | Controlled open set (`open`/`onOpenChange` or string list), multiple-open support, disabled, keyboard; ARIA expanded/controls/region. `AccordionItem.render` supplies arbitrary body markup (with the string `content` as fallback) and `renderTitle` customises the trigger's inline title content; inputs/buttons inside a panel do not toggle it. |
| `List<T>` / `ListItem` | Composable listbox. Generic form: `items`, `itemKey`, `renderItem:(T, ItemState)->RenderResult`, controlled `selectionMode`/`selectedKeys`/`onSelectedChange` (or legacy `selected`/`onSelect`); `checkboxSelection` (default false) and `keepSelection` (default false) per the multi-select rules; row checkboxes use ids `{id}-select-{key}`; `activeKey`/`onActiveChange`, `onActivate`, `activateOnClick`, `handle`. Sections: `sections:Array<ListSection<T>>` with sticky headers, `inset`, `showIndex` rail (`{id}-index-{sectionId}`), `stickyHeaders`. The index rail is `position: sticky` within the nearest vertical scroll container (or page viewport) and its height is capped to that scrollport, so it stays visible as the list scrolls and scrolls independently when it has more shortcuts than fit; `jumpToSection` scrolls the list while the rail stays pinned; `loading`/`loadingText` and `emptyText` states. Mobile behaviors: `swipeActions:T->Array<ListAction>` + `onAction` (the row content follows the pointer; a closed row stays open only when fully dragged out to the action width, early release animates closed, and an open row drags back and closes past half width; an always-tab-focusable "Actions for …" toggle and Escape close are the keyboard path; swipeable rows are `user-select: none` with `touch-action: pan-y`, and the press is default-prevented so a mouse drag never starts text selection), `reorderable` + `onReorder:Array<T>->Void` (drag handle or ArrowUp/ArrowDown on the handle; flat lists only). `ListItem` is the convenience row (`id`, `label`, `description`, `icon`, `disabled`, `badge`, optional `avatar` initials) and renders through the built-in row when `renderItem` is absent. Rows are `role=option`; arrow/Home/End move DOM focus and skip headers/index buttons; Enter selects+activates, Space selects/toggles. |
| `VirtualList<T>` | Scroll-driven virtual list with custom markup: `items`, `itemKey:T->String`, `renderItem:(T, ItemState)->RenderResult`, `height`, `itemHeight` (fixed height or estimate), `variableHeights` (measured per-key heights), `overscan`, controlled `activeKey`/`onActiveChange`, `selectionMode`/`selectedKeys`/`onSelectedChange`, `onActivate`, `activateOnClick`, `role` (`list` default or `listbox`), `focusable`, `handle:Ref<CollectionHandle>`, `ariaLabel`, `emptyText`. Sections: `sections:Array<ListSection<T>>` (with `stickyHeaders`, default true) render headers and rows in one window; the current section header is pinned in an overlay and `scrollToKey(sectionId)` jumps to a section. Also `swipeActions`/`onAction` (same drag-follow/full-swipe-to-open/half-drag-to-close gesture as `List`, with the actions toggle as the keyboard path), `reorderable`/`onReorder`, `onEndReached`/`endReachedThreshold` (infinite scroll; re-arms when scrolling away or rows grow). Renders only the window plus spacers. Selection: `checkboxSelection` (default false), `keepSelection` (default false), `{id}-select-{key}` checkboxes; keyboard ArrowUp/Down, PageUp/Down (measured heights), Home/End (skip headers), Enter activates, Space selects only/toggles in checkbox mode, Ctrl/Cmd+Space toggles, Shift+navigation ranges, Ctrl/Cmd+A selects visible, Escape clears; ARIA `aria-posinset`/`aria-setsize`/`aria-activedescendant`. |

List family example:

```haxe
final sections = [
  new ListSection("A", "A", [new ListItem("alice", "Alice", "Designer", null, false, null, "AJ")]),
  new ListSection("B", "B", [new ListItem("bob", "Bob", "Sales", null, false, null, "BS")])
];
// <div style="height:180px;overflow:auto">
//   <List id="contacts" sections={sections} itemKey={item -> item.id} showIndex={true}
//         selectedKeys={selected} onSelectedChange={keys -> selected = keys} />
// </div>

// <List id="rows" items={rows} itemKey={row -> row.id} renderItem={rowView}
//       swipeActions={row -> [new ListAction("edit", "Edit"), new ListAction("delete", "Delete", null, true)]}
//       onAction={handleAction} reorderable={true} onReorder={items -> rows = items} />

// <Accordion items={[embeddedItem]} open={open} onOpenChange={ids -> open = ids} />
//   where embeddedItem.render = item -> <div><TextField .../><Button .../></div>
```

## Data (`nextui.data`)

| Component | Summary / key API |
| --- | --- |
| `Column<T>` | `id`, `label`, `width`/`minWidth`, `align`, `accessor` (`T -> Dynamic`), `formatter`, `renderer` (`(Dynamic, T) -> RenderResult`), `sortable`, `filterable`, `editable`, `visible`, `frozen`, `group`, `operators:Array<FilterOperator>`, `summary`. |
| `DataSource<T>` | `new(rows, columns, ?options)` with `rowKey`, `pageSize`, `loader`. Local filter/sort/page; optional remote `loader(request):Promise<DataSourceResult<T>>` with request sequence + stale protection and `loading`/`error`; selection, edits, `addRow`/`removeRows`/`removeSelected`, cell/range selection, expansion, row reorder, column show/hide/resize/moving (`moveColumn`, `moveColumnTo`), `GridState` save/restore, `toCsv()`, `pasteText()`; `filteredRows()`/`allRows()`/`keyOf()` expose rows for lookups and virtual collections. |
| `VirtualGrid<T>` | Embeddable read/select virtual grid for lookups and layouts: `columns:Array<Column<T>>`, `rows`, `rowKey`, `height`, `rowHeight` (fixed height or estimate), `variableHeights`, `overscan`, pinned header with horizontal overflow, per-column width/alignment/formatter/renderer, optional `rowDetail` + controlled `expandedKeys`/`onExpandedChange`, controlled `activeKey`/`onActiveChange`, `selectionMode`/`selectedKeys`/`onSelectedChange`, `checkboxSelection` (default true, Multiple only), `keepSelection` (default false), `onActivate`/`activateOnClick`, `focusable`, `handle:Ref<CollectionHandle>`, `ariaLabel`, `emptyText`. Multi-select follows the shared rules (checkbox mode toggles and keeps; non-checkbox plain click selects only; Shift range; Ctrl toggle; Ctrl+Shift delta; header `{id}-select-all` selects/deselects visible with indeterminate; row checkboxes `{id}-select-{key}`). ARIA `grid`/`row`/`gridcell`, `aria-rowcount`/`aria-colcount`, `aria-activedescendant`; keyboard arrows/PageUp/PageDown/Home/End/Enter/Space, Shift+navigation ranges, Ctrl/Cmd+Space toggles, Ctrl/Cmd+A selects visible, Escape clears. No query chrome, inline editing, column moving or frozen columns (those stay in DataTable). No query chrome, inline editing, column moving or frozen columns (those stay in DataTable). |
| `DataTable<T>` | Renders a `DataSource<T>`: search box, filter row with cycling operator buttons, sortable headers, selection/expand/reorder columns, inline edit inputs, row detail rows, summary footer, paging info + `Pagination`, loading/empty/error rows, column resize handles, drag/keyboard column moving, frozen headings/cells, scroll-driven virtual rows (spacers + fixed headers), keyboard cell navigation, Ctrl/Cmd+C/V copy/paste; attributes `id`, `source`, `selectionMode`, `checkboxSelection` (default true, Multiple only), `keepSelection` (default false; synced to `source.setKeepSelection`), `editable`, `reorderable`, `movable`, `searchable`, `filterable`, `paging`, `virtual`, `virtualHeight`, `rowHeight`, `overscan`, `rowDetail`, `ariaLabel`, `emptyText`, `loadingText`, `className`. Row selection uses the shared rules: checkbox/row click toggles and keeps in checkbox mode (default), plain click selects only when checkboxes are off, Ctrl/Cmd toggles, Shift replaces with the visible range, Ctrl/Cmd+Shift toggles the range; header `{id}-select-all` selects/deselects the current page (all filtered rows in virtual mode) with indeterminate state; Ctrl/Cmd+A keeps `selectAllFiltered`; Escape clears; see the keyboard table below. Virtual mode and virtual `rowDetail` use the shared `VirtualWindow`; rows are keyed so window changes do not confuse DOM-based table layout. |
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
and filtering reset the scroll position. When `rowDetail` is set, virtual rows (and their expanded
detail rows) are measured with `VirtualWindow` instead of using a fixed height, so detail rows stay
virtualised. Action columns (expand/check/reorder) and frozen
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
| Shift + navigation | Extend the cell range from the anchor; in multiple row selection it also replaces the row selection with the contiguous range from the anchor row (Ctrl/Cmd+Shift toggles the range — delta). |
| Space | Multiple checkbox mode: toggle the active row; Multiple non-checkbox mode: select only the active row. Single: select the active row. |
| Ctrl/Cmd+Space | Multiple: toggle the active row and move the row anchor. |
| Shift+Space | Multiple: select/replace the contiguous row range from the anchor row to the active row (Ctrl/Cmd+Shift toggles it). |
| Ctrl/Cmd+A | Multiple: select all rows in the filtered result (`selectAllFiltered`); the header checkbox selects/deselects the visible page (or all virtual rows). |
| Enter / F2 | Edit the active editable cell; Escape cancels; Enter commits; Tab commits and leaves. |
| Ctrl/Cmd+C / V | Copy the selected cell range as TSV; paste starting at the active cell. |

**Mouse**

- Plain click on a row/cell: in checkbox mode (default) toggle that row and keep other selections
  ("Model B"); without checkboxes select only that row. Move the active cell and anchor at the
  clicked cell.
- Ctrl/Cmd+click: toggle that row, move the active cell, reset the anchor.
- Shift+click: replace the selection with the contiguous visible row range from the anchor row to
  the clicked row (cell range from the anchor cell to the clicked cell).
- Ctrl/Cmd+Shift+click: **delta range** — add the range when the clicked row is unselected; remove
  the range when it is selected.
- Checkbox: toggles the row in checkbox mode; the select-all checkbox selects/deselects the visible
  rows only (hidden selections are retained when `keepSelection` is on) and shows an indeterminate
  state for partial selection.
- Clicking the active editable cell again (or Enter/F2) starts inline editing; modifier clicks never
  start editing.

**Does keyboard navigation select?**

- **Single selection:** yes — selection follows focus for every navigation key.
- **Multiple selection:** no — plain navigation moves the active cell and collapses the cell range,
  but leaves row selection intact so a multi-selection is not lost. Selection is explicit: Space,
  Ctrl/Cmd+Space, Shift+Space, Shift+Arrow (range; Ctrl/Cmd+Shift delta), Ctrl/Cmd+A (all
  filtered), checkbox, Ctrl/Cmd+click, Shift+click and Ctrl/Cmd+Shift+click. Escape clears the
  row selection (after canceling any edit).
- **Cell range:** plain navigation collapses the range to the active cell; Shift+navigation extends
  from the anchor; the active cell is always the range end.
- **Paged grids:** plain ArrowDown/ArrowUp at the row boundary turn the page as above; the row
  selection/anchor behavior matches other plain navigation (single follows focus, multiple keeps
  existing rows). Shift+ArrowDown/Up at the boundary stays within the current page so a cell range
  never spans two pages.

**Mobile / touch**

- No modifier keys: in checkbox mode tapping a row or checkbox toggles and keeps other selections
  (Model B); without checkboxes tapping a row selects only that row. The header select-all is the
  multi-select mechanism; tapping an active editable cell again starts editing. Tapping a checkbox
  toggles selection without moving the active cell.
- Shift/Ctrl range selection, touch drag ranges and long-press multi-select are not implemented by
  the collections; the keyboard scheme applies to hardware keyboards. An app can treat long-press
  as the Ctrl equivalent or opt into checkbox mode for touch. Touch targets follow the
  control/density tokens and the mobile fixture covers 360px layout.

## Portable capabilities (`portable.Platform`)

`Platform` hides backend DOM differences behind static functions: `viewport`, `rect`,
`activeElement`, `focus`/`blur`, `focusables`, `scrollIntoView`, `byId`, `darkScheme`,
`reducedMotion`, `clipboardWrite`/`clipboardRead`, `onResize`, `observeSize`, `onScroll`,
`scrollTop`/`setScrollTop`, `scrollLeft`/`setScrollLeft`, `clientWidth`/`clientHeight`,
`scrollHeight`, `supportsStickyTableHeaders`, `scrollParent` (nearest vertical scroll ancestor, or null for the page),
`onOutsideClick`, `startPointerDrag`, `pickFiles`, `lockScroll`, `onBack`, `onFocusWithin`,
`inputFiles`. DOM types are aliased in `portable.Dom`; event handlers use those aliases or
`portable.Dom.Event`. `observeSize` is ResizeObserver-backed in the browser and shares the native
post-layout notification (firing only when the element's measured size changed); collections also
measure rendered rows after each update, so measured heights do not depend on the observer alone.

## Known limitations (0.1 + phases 1-4 + input i18n + multi-select; 0.2.0)

- Column groups/column menu and tree/group rows (grid); `VirtualGrid` has no inline editing,
  column resizing/moving or frozen columns (use `DataTable`); virtual `DataTable` rows with
  `rowDetail` are measured, so very tall detail content that changes size without a data or
  relayout trigger relies on `Platform.observeSize`.
- `VirtualList`/`VirtualGrid` require unique item keys; a changed key list resets measured heights
  and scroll-to estimates for unmeasured rows (corrected after measurement). Keys become DOM ids
  for active-descendant/scroll targeting, so use id-safe keys for ARIA lookups.
- `List`/`VirtualList` sections: sticky headers and the `List` index rail work in a scrolling ancestor (use a fixed-height scroll container for sticky contacts lists; the inset wrapper does not clip so sticky can reach the scroller). The index rail's height is capped to the nearest vertical scroll container (or the viewport when the page scrolls) and scrolls on its own; with several independently scrolling rails/containers, each rail follows its nearest ancestor. Reorder is disabled when sections are present; swipe gestures are pointer/mouse driven (content follows the drag, opens at full action width, closes past half width; the actions toggle and Escape remain the keyboard path). Swipeable rows disable text selection and set `touch-action: pan-y`; content inside a swipe row cannot be selected with the mouse while swiping. Virtual `List` sticky headers are a single pinned overlay above the window (flow headers scroll away). Row keys become DOM ids for `List` (legacy `ListItem` uses `item.id`) and `{id}-item-{key}` for `VirtualList`.
- `LookupField` is single-select; remote mode debounces `source.load()` in the field, and
  `DataSource` still applies local search/filter to loaded rows. `Presentation.Auto` opens a
  Sheet below `sheetBelow` (720px default) with a SearchBar and ArrowDown/Up/Enter relay; pass
  `Presentation.Popover` to keep the anchored panel at every width. `ComboBox` keeps focus in
  the input and uses `aria-activedescendant` (the previous focus-moves-into-options behavior
  changed).
- **Multi-select**: checkbox mode defaults differ for compatibility (`List`/`VirtualList` false, `VirtualGrid`/`DataTable` true); only `Multiple` mode renders checkboxes. `List`/`VirtualList` have no built-in select-all header — mount an app control through `CollectionHandle.selectAllVisible()`/`clearVisibleSelection()` or add a checkbox mode; grids have the header checkbox. With `keepSelection=false` (default), any visible-key change clears selection on `List`/`VirtualList`/`VirtualGrid` (including append/remove and infinite-scroll growth; enable keep selection or pass a stable view), while `DataTable` clears on search/filter/sort/paging/row-set/remote-load changes. With `keepSelection=true`, controlled `List`/`VirtualList`/`VirtualGrid` retain selected keys that are not currently visible; if rows are permanently removed, the app must prune `selectedKeys` (DataSource drops removed rows automatically). DataTable's Ctrl/Cmd+A selects all filtered rows across pages, while the header checkbox targets the current page (all filtered rows in virtual mode); ranges never include filtered-out rows and Shift+arrows stay in the current page. Touch has no Shift or long-press range gesture; use checkbox mode, tap toggles and an app/header select-all (long-press as Ctrl is app-defined). `SmartSelect` multiple uses a checkbox-mode `List` with keep selection so option clicks keep toggling and search preserves hidden tags; its previous custom check glyph was replaced by the built-in checkbox. Header indeterminate state is set through `Platform.setIndeterminate` (native/browser); there is no custom partial glyph.
- **Input i18n**: 21 locales cover the US and major European countries; `min`/`max` are passed through to the native inputs (`nativeInput`) but are not yet enforced by localized text parsing or by disabling out-of-range calendar days/picker hours; space-grouping locales use a regular space for display (NBSP/narrow NBSP accepted on input) and `Locale` formatting is fixed to those separators (no plural rules, relative times, RTL or locale-specific currency decimal overrides). Temporal inputs keep the raw typed text while focused/until blur; switching locale reformats unedited values immediately. Locale selection is app state (`Locale.forCode(selectedCode)`), not persisted or auto-detected by the fields. Picker calendars do not yet disable days outside min/max, and the date/time picker chrome is localized for the covered locales, but validation messages and form labels remain app-supplied.
- `PullToRefresh` pulls only with a pointer/mouse gesture at scroll top (the Refresh button is the keyboard/touch-safe alternative); its scroll viewport has a fixed `height` and content scrolls inside it. `Navbar` owns the top safe-area inset and `Tabbar`/`Sheet`/`Fab` the bottom/edge insets; when nesting `Navbar` inside `AppShell`'s header wrapper only one should add top padding (tokens are 0 by default). `Timeline` is vertical only; `Tabbar` has no sliding indicator or hide-on-scroll.
- `Sheet` drag starts on the grabber/header (body content scrolls independently); a drag from inside that ends over the backdrop does not dismiss via the synthesized click; detent snaps
  animate unless dragging or reduced motion, and auto-height sheets snap back after an incomplete
  drag. `Picker` renders all items per column at a fixed 40px row height, does not wrap, and is
  intended for short option lists; it does not replace the date/time popovers. `SmartSelect` has
  no select-all or free-text create; `Stepper` has no press-and-hold repeat. `--nextui-safe-top`
  / `--nextui-safe-bottom` are host-set tokens (0px default); only the Sheet footer consumes the
  bottom inset until phase 4 adopts them in the shell/nav controls.
- Native `FileDialog` picks one file (browser supports `multiple`; Linux requires
  xdg-desktop-portal); temporal picker day/hour buttons are not disabled by min/max (validation
  applies); schema-driven form generation; form lock/error summary.
- TreeNav context menu, expand/collapse-all, flat/sort/drag; toolbar/tab tooltips; splitter
  resize-to-fit handle; roving tabindex in TreeNav; tooltip trigger `aria-describedby` auto-wiring.
- Other native OS targets compile from the same sources when their Helder toolchains are present;
  0.1 is verified on native Linux (hxmc/Helder) and Chromium.
