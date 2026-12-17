# Control selection guide

This guide maps common UI jobs to the next-ui-kit component that fits them, and records the
trade-offs between similarly named controls. APIs are in [components.md](components.md);
Framework7 feature dispositions are in [parity-framework7.md](parity-framework7.md).

## How to choose

1. **Prefer composition over a new widget.** A lookup is `ComboBox` + `VirtualGrid` (packaged as
   `LookupField`); an action sheet is `Sheet` + action rows (`ActionSheet`); a smart select is
   `List` + `SearchBar` in a `Popover` or `Sheet`. Compose the smaller parts when the packaged
   control does not expose the markup you need.
2. **Pick the overlay from the task, not the size.** Dialogs interrupt a decision; sheets and
   drawers belong to the edge of the viewport; popovers anchor to their trigger; menus list
   commands; toasts report background outcomes.
3. **Keep state controlled.** `value`/`onChange`, `open`/`onClose`, `refreshing`/`onRefresh`
   and `selected`/`onChange` make the parent the source of truth and keep tests deterministic.
4. **Choose virtualization by row count and height behaviour.** Plain `List` for tens of rows;
   `VirtualList`/`VirtualGrid` for hundreds/thousands or measured variable heights; `DataTable`
   when cells, editing, sorting, filtering, copy/paste or column layout are needed.
5. **Every pointer gesture needs a button equivalent.** Swipe actions have the actions toggle;
   pull-to-refresh has the Refresh button; sheet detents have the grabber keys; lookups/smart
   selects have the trigger + keyboard relay. Keep that path when wrapping or restyling.

## Overlays

| Job | Use | Notes |
| --- | --- | --- |
| Focused decision, short form, confirmation | `Modal` | Centered, focus trap/return, Escape/back/backdrop, scroll lock. `fullScreen` turns it into a page-filling dialog with safe-area padding. |
| Page-filling task on a phone | `Modal fullScreen` | Full viewport, scrollable body, header/footer safe-area insets; keeps dialog semantics. |
| Persistent side navigation or filters | `Drawer` | Left/right/bottom; `AppShell` turns its sidebar into a left Drawer below the breakpoint. |
| Mobile bottom panel with snap points | `Sheet` | Fractional `detents` (default 0.5/0.9) or `autoHeight`; pointer-following grabber/header drag, nearest-detent snap, drag-down dismiss, keys, backdrop/Escape/back, focus trap/restore, safe-area footer. |
| Choosing one of a few actions | `ActionSheet` | Auto-height `Sheet` + action rows (icon/destructive/disabled) + cancel; arrow/Home/End and Enter/Space. |
| Wheel/column selection | `Picker` | Auto-height `Sheet`; drag, wheel/trackpad, Arrow/Home/End; Done footer. For short option lists; no wrap/virtualisation. |
| Options anchored to a trigger | `Popover` | Trigger/content slots, placement/flip/shift, Escape/outside click; used by Select, MultiSelect, ComboBox, SmartSelect and LookupField on wide screens. |
| Commands / context actions | `Menu`, `Dropdown`, `ContextMenu` | Popup menu list, trigger composition, or pointer-positioned menu; keyboard arrows/Enter/Escape. |
| Hint for an icon/control | `Tooltip` | Hover/focus, `role=tooltip`, Escape; wire `aria-describedby` on the trigger in app code. |
| Background outcome | `OverlayController.toast` + `OverlayHost` | Non-blocking, `aria-live` stack; `duration: 0` until dismissed. |
| Error/summary inline or promise dialog | `Alert`, `OverlayController.confirm/alert/prompt` | Inline alert keeps layout; controller dialogs return promises. |

**Modal vs Sheet vs Drawer:** Modal is the only centered/task dialog; Sheet comes from the bottom
with detents and drag-dismiss; Drawer is edge-anchored navigation/filters. Use Sheet on narrow
viewports when a Popover would overflow or when a mobile bottom-panel pattern is expected.

**Popover vs Sheet:** `LookupField` and `SmartSelect` default to `Presentation.Auto` (Popover on
wide viewports, Sheet with its own search below 720px). Force either with
`Presentation.Popover` / `Presentation.Sheet` and tune `sheetBelow`.

## Selection and input

| Job | Use | Notes |
| --- | --- | --- |
| Small fixed single choice | `Select` or `SegmentedControl` | Select is a popup listbox; SegmentedControl shows all 2–5 choices inline (radiogroup, arrow/Home/End, Enter/Space). |
| Small fixed multiple choice | `MultiSelect` or `Checkbox` list | MultiSelect is a popover listbox with checkbox-like selection; chips fit filter tokens. |
| Searchable single select with groups, mobile-friendly | `SmartSelect` | Single or multiple, `sections` groups, `searchable` SearchBar filter, disabled options, summary/placeholder, Done for multiple, Auto Popover/Sheet. |
| Autocomplete with custom panel/keyboard relay | `ComboBox` | Input + popup shell; `panel` slot can host any collection; focus stays in the input with `aria-activedescendant`. |
| Pick one row from a large/grid/list source | `LookupField<T>` | Source-driven grid (default) or list (`renderItem`) lookup; local or remote search with debounce/stale protection; Sheet presentation below 720px. Single-select. |
| Short free text query / submit / clear | `SearchBar` | Controlled icon input with clear button, Enter submit and Escape clear; used inside SmartSelect/LookupField sheets. |
| Token/filter selection | `Chip` | Selectable (`aria-pressed`) or removable (`onRemove`); icon, tone, sizes. |
| Numeric with bounds and steps | `Stepper` | Dec/inc buttons and ArrowUp/Down/Home/End; min/max/step; buttons disable at bounds. Free numeric entry with locale formatting: `NumberField`/`MoneyField`/`PercentField`. |
| Single thumb range | `Slider` | Native range input; dual-thumb ranges are not planned. |
| Date/time | `DateField`, `TimeField`, `DateTimeField` | Native input + calendar/hour-minute popover with Today/Now/Clear/Apply; wheel Picker does not replace these. |
| Small form validation | `Form` + `FormState` (or `ModelFormState`) + `Rules` | Sync/async/cross-field validation, dirty/reset/getChanges, focus-first-error. |

**Select vs SmartSelect vs LookupField:** `Select`/`MultiSelect` are compact fixed-option popups;
`SmartSelect` adds search, groups, multiple + Done and the narrow Sheet presentation;
`LookupField` is driven by a `DataSource` (local filtering or remote load) and renders a
`VirtualGrid` or `VirtualList`. `ComboBox` is the low-level composable shell behind
`LookupField` and the markup lookup.

**Stepper vs NumberField:** Stepper communicates bounded increments; NumberField is for arbitrary
numeric entry/formatting. Both are controlled; Stepper clamps to min/max.

**Locales:** `NumberField`, `MoneyField`, `PercentField`, `DateField`, `TimeField` and
`DateTimeField` accept `locale` (`Locale.forCode(selected)`, default `Locale.English`/en-US).
Covered presets: en-US, en-GB, de-DE/AT/CH, fr-FR/CH, es-ES, it-IT, nl-NL, pt-PT, pl-PL, sv-SE,
nb-NO, da-DK, fi-FI, cs-CZ, hu-HU, ro-RO, el-GR, tr-TR. Numeric fields show/parse the locale's
decimal and thousands separators and currency placement. Date/time fields show and parse
localized text (`MM/DD/YYYY`, `DD.MM.YYYY`, `YYYY-MM-DD`, 12-hour US vs 24-hour European, ...)
with ISO values as the model; pass `nativeInput={true}` to keep the browser/native date/time
controls and raw ISO display instead. Picker month/weekday names, first day of week, 12/24-hour
grid, AM/PM and action labels follow the locale.

## Collections and lists

| Job | Use | Notes |
| --- | --- | --- |
| Menu, contacts, settings rows | `List<T>` | Generic rows with `renderItem` or `ListItem` descriptors; single/multiple selection (checkbox mode + keep selection + range/delta), active key, activation, legacy `selected`/`onSelect`. |
| Grouped rows with sticky headers/index | `List` `sections` + `showIndex` | `ListSection<T>` groups; sticky headers in a scrolling ancestor; sticky "Jump to …" index rail capped to the scroll viewport and independently scrollable when long; avatars/`inset`. |
| Swipe actions | `List`/`VirtualList` `swipeActions` | Content follows the drag; opens at full action width, early release closes, open rows drag closed past half width; always-available actions toggle + Escape is the keyboard path. |
| Reorder rows | `List`/`VirtualList` `reorderable` | Drag handle or ArrowUp/Down; focus follows the moved handle; flat lists only. |
| Large or variable-height list | `VirtualList<T>` | Scroll-driven window with measured heights, sections + pinned sticky overlay, `scrollToKey`, `onEndReached`, swipe/reorder, `CollectionHandle`. |
| Large grid / row detail | `VirtualGrid<T>` | Embeds in Popover/Sheet; row-level keyboard model, selection, activation, pinned header, virtual row detail. |
| Business data grid | `DataTable<T>` | Sort/filter/search/page, multi-select with checkbox mode/header select-all/keep selection, cell editing, ranges, copy/paste, column move, CSV, state, row detail, 5,000-row virtual scrolling; use for cell-level work. |
| Activity/event history | `Timeline` | Time/title/content with tone dots, icons, connector and active step (`aria-current="step"`). |
| Accordion sections | `Accordion` + `AccordionItem` | `render` body markup, `renderTitle`; embedded controls do not toggle. |

**List vs VirtualList:** use `List` when all rows fit comfortably and native DOM focus per row is
useful; use `VirtualList` beyond roughly 100 rows, with measured variable heights, or when sections
should keep a pinned header. Both share `ItemState`, selection modes, swipe/reorder and the
`CollectionHandle` contract.

### Multi-select (all four collections)

Set `selectionMode={SelectionMode.Multiple}` and control `selectedKeys`/`onSelectedChange`
(DataTable uses its `DataSource` selection instead). Rules are shared by `List`,
`VirtualList`, `VirtualGrid` and `DataTable`:

- **Checkbox mode** (`checkboxSelection`, default false for List/VirtualList, true for
  VirtualGrid/DataTable): leading row checkboxes and, on grids, a header select-all checkbox.
  Any row or checkbox click toggles and keeps the other selections (Model B). Without checkbox
  mode, plain click selects only the clicked row (standard collapse); `Ctrl`/`Cmd`-click toggles;
  `Shift`-click replaces with the visible range; `Ctrl`/`Cmd`+`Shift`-click delta-toggles the range
  (adds when the clicked row is unselected, removes when selected).
- **Select-all / clear:** grid header checkbox acts on currently visible rows (select all when not
  all visible are selected, otherwise deselect visible only, keeping hidden selections); it shows
  indeterminate for partial visible selection. List/VirtualList have no header — mount your own
  control and call `handle.selectAllVisible()` / `handle.clearVisibleSelection()` /
  `handle.clearSelection()` (or use `DataSource.selectAllVisible()`/`deselectVisible()` for
  DataTable).
- **Keep selection** (`keepSelection`, default **false**): off = selection is view-bound and clears
  on filter/sort/paging (and any visible-key change for List/VirtualList/VirtualGrid); on = hidden
  selected rows survive filter/sort/paging and select-all/clear-visible act on visible rows only.
  Turn it on only when the app needs cross-view selection; on very large/database-backed datasets
  keeping millions of keys is wasteful.
- **Keyboard:** Space selects only in non-checkbox mode and toggles in checkbox mode;
  Ctrl/Cmd+Space toggles; Shift+Arrow/Page/Home/End ranges (Ctrl/Cmd+Shift delta); Ctrl/Cmd+A
  selects visible (DataTable: all filtered); Escape clears; Enter activates. DataTable keeps its
  full cell-navigation model.
- **Touch:** no Shift gesture and no long-press range in the collections; use checkbox mode + tap
  toggles + header/app select-all. Long-press as a Ctrl equivalent, or long-press-drag ranges, must
  be layered by the app (long-press-drag conflicts with swipe/reorder/scroll).
- **Visual feedback:** the library does not add a toolbar/selection counter; mount your own
  feedback element driven by `selectedKeys`/`onSelectedChange` (or `source.selectedKeys()`) and
  pass `checkboxSelection`/`keepSelection` from your tool window. `SelectionDemoView` /
  `story-selection` shows the pattern.
- **SmartSelect multiple** uses checkbox mode + keep selection internally so option clicks keep
  toggling and searching does not drop hidden tags.

## Shell, navigation and actions

| Job | Use | Notes |
| --- | --- | --- |
| Responsive app frame | `AppShell` | Header, sidebar (left Drawer below breakpoint), main body, optional `tabbar` slot; horizontal safe-area insets. |
| Top app bar | `Navbar` | Back button, title/subtitle, left/right slots, transparent mode, top safe-area inset. |
| Bottom destinations | `Tabbar` + `TabbarItem` | Icons/labels/badges, roving tabindex, arrows/Home/End, Enter/Space, bottom safe-area inset. Use `Tabs` for in-page tab strips. |
| Primary floating action | `Fab` | Inline or fixed bottom-right/bottom-left with safe-area offsets; aria-label fallback; Enter/Space. |
| In-page navigation | `Tabs` | Controlled active, close buttons, scrollable strip, arrow/Home/End/Delete. |
| Hierarchical navigation | `Sidebar` + `TreeNav` | Tree with expand/collapse, selection, search/filter and keyboard parent/child navigation. |
| Command bar / menus | `Toolbar`, `MenuBar` | Overflow menu, arrows/Enter/Escape, tooltips. |
| Breadcrumb trail / paging | `Breadcrumbs`, `Pagination` | `nav` landmarks, current page, ellipsis window. |

## Feedback and async state

| Job | Use | Notes |
| --- | --- | --- |
| Inline message | `Alert` | Tones, optional dismiss/action; `role=alert`. |
| Loading | `Spinner`, `Skeleton`, `Progress` | Accessible status/progressbar; reduced motion. |
| Empty result | `EmptyState` | Presentational with optional action. |
| Pull-down refresh | `PullToRefresh` | Gesture follows pointer; threshold/release/refreshing states; visible Refresh button + Enter/Space; status `role=status`. |
| Status label | `Badge` | Static tone/label; use `Chip` for selectable/removable tokens. |

## Mobile and accessibility checklist

- Use safe-area tokens `--nextui-safe-top/right/bottom/left` (0px default so native needs no
  `env()`); Navbar/Tabbar/Fab/Sheet footer/Modal full-screen/AppShell consume them.
- Below 720px, let `LookupField`/`SmartSelect` switch to Sheet; test both widths.
- Keep the button path for every drag (swipe actions toggle, Refresh, grabber keys, picker Done).
- Confirm focus: overlay opens on the first meaningful control, traps Tab, restores the opener;
  selection/search moves focus to search/rows and returns to the trigger; sheet/popover Escape
  restores the trigger.
- Respect reduced motion: Sheet/Picker/PullToRefresh/list transitions disable.
- Avoid text selection on drag surfaces (`user-select: none`, `touch-action: pan-y` for lists,
  `touch-action: none` for handles/columns).
- Give every icon-only control an explicit label (`ariaLabel`/`IconButton.label`).
