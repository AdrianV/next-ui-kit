# Changelog

## Unreleased — scrolling, scrollbars and drag gestures (2026-12-18)

### Added

- **Themed scrollbars:** `--nextui-color-scrollbar-track/-thumb/-thumb-hover` tokens for light,
  dark and system themes, `color-scheme` on the token blocks and `scrollbar-color` on `html`.
- **Virtual grid sticky headers:** `VirtualGrid` renders its header table in a sticky wrapper;
  `DataTable` virtual headers use CSS sticky cells in browsers and keep scroll transforms on
  native Helder (via `Platform.supportsStickyTableHeaders`). Headers no longer lag/scroll out
  during scrolling, including DataTable filter rows.
- **Index rail controls:** long grouped-list index rails hide the scrollbar, show only the
  overflow-direction up/down buttons, and support pointer drag scrolling. The native/browser
  kit tests cover the controls, geometry and drag scrolling.
- **Pointer drag scrolling** for `List`, `VirtualList`, `DataTable` and `VirtualGrid` through
  `nextui.internal.DragScroll`: direction-locked, ignores interactive controls, stops at
  resize/separator handles and suppresses the trailing click. Lists disable horizontal drag
  so row swipe actions and reorder handles keep working; vertical drag and horizontal swipe
  arbitrate by first movement direction.
- **`Platform.scrollHeight`** and **`Platform.supportsStickyTableHeaders`** portable
  capabilities.

## Unreleased — splitter sizing (2026-12-18)

### Changed

- **Splitter separators are 10px thick in both orientations** (previously the collapse
  button forced an 18px width for the vertical separator and a 26px height for the
  horizontal separator). The collapse button now fits inside the separator and keeps its
  22px length along the split direction.
- **Splitter collapse/expand no longer leaves stale inline styles**: the first pane,
  separator and second pane are keyed in HXX so removing/readding the first pane does not
  reuse the pane's `flex` style on the separator. The gallery's nested horizontal splitter
  is controlled by its own collapsed state, and pressing the collapse button no longer
  starts a drag.

## Unreleased — theme picker (2026-12-18)

### Added

- **`nextui.Theme`** (`System`, `Light`, `Dark`) and a theme picker in the example gallery
  header. Dark mode uses the existing token theme via `data-theme="dark"` on the document
  root; System removes the attribute so the host preference applies. The gallery browser
  lane checks dark token values and restores System.

## Unreleased — example gallery (2026-12-18)

### Added

- **Example gallery in the kit repository:** the gallery app moved from the workspace
  `tests/gallery` into `examples/gallery`, with its demo stories under `examples/gallery/src`.
  The committed browser build lives in `examples/live` for GitHub Pages; the README now
  documents dependencies, native/browser build steps, the live demo and a screenshot. The
  Windows direct build is `examples/gallery/build.hxml`.

### Changed

- Workspace gallery scripts (`tests/scripts/check-gallery.mjs`, `run-gallery-native.mjs`) and
  the kit test fixture class paths now reference `next-ui-kit/examples/gallery`; the moved
  demo stories are shared from there instead of `tests/kit/shared`.

## Unreleased — multi-select for collections (2026-12-17)

### Added

- **Shared multi-select semantics** for `List<T>`, `VirtualList<T>`, `VirtualGrid<T>` and
  `DataTable<T>` through `nextui.collections.SelectionOps` (pure helpers for toggle, select-only,
  visible ranges, delta ranges, select/deselect visible and all/some checks):
  - **Non-checkbox mode:** plain click selects only the clicked row (collapsing any multi-selection;
    clicking the sole selected row keeps it selected); `Ctrl`/`Cmd`-click toggles one row;
    `Shift`-click replaces the selection with the visible range from the anchor;
    `Ctrl`/`Cmd`+`Shift`-click is a **delta range** — adds the range when the clicked row is
    unselected, removes the range when it is selected. A hidden/stale anchor falls back to the
    clicked row (single toggle).
  - **Checkbox mode (Model B):** any row or checkbox click toggles that row and keeps the other
    selections; checkbox mode is a selection mode, not just a visual affordance. `Shift`,
    `Ctrl` and `Ctrl+Shift` behave as above.
  - **Header select-all** (grids, in checkbox mode): selects all currently visible rows; when all
    visible rows are selected, deselects the visible rows only and preserves hidden selections.
    The header checkbox shows checked / indeterminate / unchecked (`Platform.setIndeterminate`).
    Ctrl/Cmd+A selects all visible rows for List/VirtualList/VirtualGrid; DataTable keeps
    `selectAllFiltered` for all filtered rows across pages.
  - **Keep selection** is opt-in: `keepSelection:Bool = false` by default on all four components
    (DataTable syncs it to `DataSource.setKeepSelection`). Off: query/view changes
    (search/filter/sort/paging for DataSource; visible-key changes for List/VirtualList/VirtualGrid,
    including item append/remove) clear the selection. On: selection persists, hidden selected rows
    are retained, removed DataSource rows are dropped, header select-all/clear-visible act on the
    visible rows only, and the first click follows the normal click/Ctrl/Shift rules.
  - **Anchors:** plain click, Ctrl-click, checkbox toggles and keyboard Space move the anchor;
    Shift-range keeps the anchor; programmatic selection does not move it; after filter/sort the
    anchor stays until a click, and a hidden anchor falls back to the clicked row.
  - **Keyboard:** Space toggles in checkbox mode and selects only the active row otherwise;
    Ctrl/Cmd+Space toggles and moves the anchor; Shift+Arrow/Page/Home/End extends/replaces the
    range (Ctrl/Cmd+Shift toggles the range); Ctrl/Cmd+A selects visible; Escape clears the
    selection (after closing open actions); Enter activates without changing selection in
    Multiple mode. DataTable follows the same row rules alongside its cell navigation.
  - **Mobile/touch:** no Shift gesture and no long-press range in this pass (checkbox mode + tap
    toggles, header/app select-all; long-press can be added by the app as a Ctrl equivalent).
- **`checkboxSelection:Bool`** on List, VirtualList, VirtualGrid and DataTable: shows a leading
  checkbox per row (and the header select-all checkbox on grids) in Multiple mode. Defaults:
  `false` for List/VirtualList, `true` for VirtualGrid/DataTable (compatibility). In Single/None
  mode no checkbox column is rendered.
- **`CollectionHandle` selection methods:** `selectedKeys()`, `selectAllVisible()`,
  `clearVisibleSelection()` and `clearSelection()` so apps can mount their own select-all /
  clear controls for lists; DataSource adds `setKeepSelection`, `keepSelectionEnabled()` and
  `deselectVisible()`.
- **`Platform.setIndeterminate(el, value)`** portable helper for native and browser checkbox
  mixed state.
- **Selection fixture and gallery story:** `SelectionDemoView` (List, VirtualList, VirtualGrid,
  DataTable) with checkbox/keep/filter/reverse/page/sort toggles, app-mounted select-all/clear
  buttons, sorted selection mirrors; mounted in the kit and as the **Selection** gallery story.
- **Tests:** 106 native + 104 browser + 104 mobile checks covering non-checkbox and checkbox-mode
  clicks, Shift ranges, Ctrl toggles, Ctrl+Shift delta add/remove, Model B toggles, header
  select-all/deselect with hidden retention and indeterminate state, keep-selection off/on across
  filters/sorts/pages, hidden anchor fallback, app select-all/clear-visible, keyboard
  Shift+Arrow/Ctrl+Space/Ctrl+A/Escape and DataTable paging/filter/sort.

### Changed

- **Behavior change:** List/VirtualList/VirtualGrid/DataTable in Multiple mode no longer toggle on
  plain click outside checkbox mode; plain click now selects only the clicked row (standard
  Explorer/Finder behavior). Existing fixtures/tests updated for the new semantics:
  - List/VirtualGrid/DataTable checkbox mode (Model B) toggles on plain row click and keeps other
    selections; DataTable's default Multiple checkbox mode now toggles instead of replacing.
  - `VirtualList`/`VirtualGrid` fixtures using Multiple without checkboxes now select only on
    plain click; keyboard Space selects only in non-checkbox mode and Ctrl+Space toggles.
  - `SmartSelect` multi mode uses `checkboxSelection` + `keepSelection` so option clicks keep
    toggling and search does not clear selected tags; the custom duplicate check mark was removed
    in favor of the built-in checkbox.
  - DataTable/VirtualGrid no longer render a checkbox column in Single mode (checkbox column is
    Multiple-only); the virtual grid horizontal-overflow test was relaxed accordingly.
  - DataTable Multiple selection now supports Ctrl+Shift delta range (replacing additive union);
    Shift still replaces with the range.
- DataTable defaults: `checkboxSelection=true`, `keepSelection=false`; `DataSource` clears
  view-bound selection on search/filter/sort/page/pageSize, row-set changes and remote loads when
  keep selection is off, and keeps explicit `restoreState` selection.
- Docs: components/design/selection guide/accessibility audit/parity updated; gallery nav gains
  the Selection story (desktop baselines refreshed for the sidebar entry).

## Unreleased — locale-aware inputs (input i18n, 2026-12-16)

### Added

- **Locale presets (21)**: US and major European locales with decimal/thousands separators,
  currency symbol/placement, date pattern, time pattern, month names, short weekday names, first
  day of week and picker labels:
  `en-US` (default `Locale.English`), `en-GB`, `de-DE`, `de-AT`, `de-CH`, `fr-FR`,
  `fr-CH`, `es-ES`, `it-IT`, `nl-NL`, `pt-PT`, `pl-PL`, `sv-SE`, `nb-NO`,
  `da-DK`, `fi-FI`, `cs-CZ`, `hu-HU`, `ro-RO`, `el-GR`, `tr-TR`.
  `Locale.all()` lists them in display order; `Locale.forCode("de-AT" | "de_AT" | "de" | ...)`
  resolves by full tag or language fallback (returns null when unknown).
- **Number/money/percent parsing hardening**: space-grouping locales accept regular, NBSP and
  narrow-NBSP grouping; Swiss accepts straight or typographic apostrophes; Unicode minus signs
  normalise; `parseMoney` accepts the locale symbol/code plus common symbols (`€`, `£`, `,
  `CHF`, `zł`, `Kč`, `Ft`, `lei`, `kr`, `₺`, ...) and an explicit currency override; percent
  accepts a space before `%`.
- **Locale date/time formatting and parsing**: `formatDate`/`parseDate`,
  `formatTime`/`parseTime`, `formatDateTime`/`parseDateTime`, `monthName`,
  `weekdayLabels`, `formatTimeParts`. Patterns use `YYYY`, `MM`, `DD` and `HH`/`hh`/`mm`/`A`
  (for example `MM/DD/YYYY`, `DD.MM.YYYY`, `YYYY-MM-DD`, `YYYY.MM.DD.`, `hh:mm A`).
  Parsing validates real calendar dates and times, accepts ISO text as a fallback, and supports
  US 12-hour times with AM/PM (plus 24-hour input in 12-hour locales). The model value stays ISO
  (`YYYY-MM-DD`, `HH:mm`, `YYYY-MM-DDTHH:mm`).
- **Locale-aware temporal inputs**: `DateField`, `TimeField` and `DateTimeField` accept
  `locale` (default `Locale.English`) and display/parse the locale's date/time pattern in a text
  input (with `data-input-mode="localized"`, `data-locale`, `data-date-pattern`,
  `data-time-pattern`). Typing is kept as-is until blur; blur reformats or clears invalid input.
  `nativeInput={true}` retains the previous native `input type=date/time/datetime-local` and raw
  ISO display. The calendar/time popover localizes month names, weekday headers, first day of
  week (Sunday for en-US, Monday for European locales), 24h vs 12h grids with localized AM/PM
  buttons, and the Hour/Minute/Today/Now/Clear/Apply/Choose/Previous/Next labels; day aria-labels
  use the locale date form.
- **i18n fixture**: `I18nDemoView` (mounted in the kit and the gallery **Forms** story) switches
  locale and shows number, money, percent, date, time, date-time and a native date field, with a
  raw-value mirror.
- **Tests**: data-driven round-trips for all 21 locales, specific separator/currency/date/time
  expectations (US, UK, German, French, Swiss, Dutch, Polish, Swedish, Hungarian, ...), UI tests for
  en-US ↔ de-DE reformatting, localized typing and blur, German calendar/24h picker, en-US
  calendar/AM-PM picker, invalid/ISO fallbacks and native date mode.

### Changed

- `DateField`/`TimeField`/`DateTimeField` now default to localized text inputs using
  `Locale.English` (US format, 12-hour time); pass `nativeInput={true}` to keep the native input
  types and ISO display.
- `NumericInput` reformats when its locale/kind/decimals/currency signature changes, in addition
  to value changes; temporal inputs derive their display from value + locale so switching locale
  immediately reformats.
- Number/money/percent/date/time defaults: `Locale.English` is now `en-US` (`MM/DD/YYYY`,
  `hh:mm A`, Sunday-first); `Locale.German`/`Locale.French` keep their separators and gain
  patterns, month/weekday names and picker labels.

## Unreleased — sticky, independently scrollable list index rail (2026-12-16)

### Fixed

- **Grouped-list index rail**: the shortcut rail no longer scrolls away with the list. It is now
  `position: sticky; top: 0` inside its nearest vertical scroll container (or the page viewport)
  and its `max-height` tracks that scrollport height, so a rail with more shortcuts than the
  viewport can hold scrolls on its own without moving the list. A `ResizeObserver`/host resize
  watcher keeps the cap current; the page fallback uses the viewport height.
- **Index jump** still scrolls the list to the chosen section while the rail stays pinned; the rail
  keeps its own scroll position across list scrolls, and clicking a later shortcut works even when
  that shortcut has been scrolled inside the rail.
- Added `Platform.scrollParent(el)` (nearest vertical scroll ancestor, or null for the page) to
  support this and other sticky-inside-scroller patterns portably on native Helder and the browser.

### Changed

- `.listIndex` widened to 32px and uses `overflow-y: auto` with `scrollbar-width: thin` so
  long rails remain usable; `List` exposes its index rail max height via an inline `max-height`
  when the rail is shown.

### Tests

- Grouped list test now asserts the rail stays pinned to the scroll viewport while the list
  scrolls; a new 20-section `rail-list` fixture asserts 20 shortcuts render, the rail height is
  capped to the 140px scroll viewport, the rail stays pinned after list scroll and after an index
  jump, and the rail scrolls independently of the list. Covered on native, browser and 360px
  mobile (806 / 781 / 789 checks).

## 0.2.0 — shell patterns and close-out (phase 4, 2026-12-16)

### Added

- **`nav.Navbar`**: top app bar with optional back button (`{id}-back`, Enter/Space and click),
  `title`/`subtitle`, `left`/`right` slots, `transparent` mode, top safe-area inset, `aria-label`.
- **`nav.Tabbar` + `TabbarItem`**: bottom navigation destinations with icon/label/badge, roving
  tabindex, ArrowLeft/Right/Up/Down and Home/End (selecting as they move), Enter/Space activation,
  `aria-current="page"`, badge-aware accessible labels and bottom safe-area inset. `AppShell`
  gains an optional `tabbar` slot rendered below the main body.
- **`primitives.Fab` + `FabPosition`**: floating action button (icon, optional extended label,
  aria-label fallback, Enter/Space, disabled); `Inline`, `BottomRight` or `BottomLeft`
  positioning with safe-area offsets.
- **`nav.Timeline` + `TimelineItem`**: vertical event timeline with time, title, content or
  custom `renderContent`, tone-coloured/icon dots, connectors and an active step marked
  `aria-current="step"`.
- **`feedback.PullToRefresh`**: scroll region that follows a pull-down at the top, shows
  pull/release/refreshing status and an indicator, triggers `onRefresh` at threshold and holds the
  shifted state while controlled `refreshing` is true. Includes a visible Refresh button with
  Enter/Space as the keyboard/touch-safe path; accessible scroll region (`role=region`,
  `tabIndex=0`), status `role=status`, reduced-motion transitions.
- **Full-screen `Modal` variant**: `fullScreen` fills the viewport with safe-area header/body/
  footer padding and a scrollable body while keeping dialog semantics, focus trap/restore,
  Escape/back/backdrop handling and scroll lock.
- **Safe-area tokens**: added `--nextui-safe-left` and `--nextui-safe-right` alongside top/bottom
  (all 0px by default; host-set). Adopted by Navbar, Tabbar, Fab, full-screen Modal, Sheet footer
  and AppShell horizontal insets.
- **Selection guide**: [docs/selection-guide.md](docs/selection-guide.md) maps common jobs to
  overlays, selection/input, collections, shell/navigation and feedback controls, including
  Select vs SmartSelect vs LookupField, List vs VirtualList vs DataTable, and mobile/a11y checklists.
- **0.2.0 version bump** in `haxelib.json` (0.1.0 was the first tagged release).
- Fixture/gallery: `MobileDemoView` adds Navbar, Tabbar, Fab, Timeline, PullToRefresh and the
  full-screen Modal; native/browser/mobile tests cover them.

### Changed

- `AppShell` header applies horizontal safe-area insets and exposes the optional `tabbar` slot;
  existing header/sidebar/body callers are unchanged.
- `Modal` roots/cards expose `data-full-screen`; `fullScreen` ignores `size`.

## 0.2.0 — mobile overlays and selection controls (phase 3, 2026-12-16)

### Added

- **`overlays.Sheet`**: bottom sheet with fractional `detents` (default `[0.5, 0.9]`, or
  measured `autoHeight`), a grabber/header drag that follows the pointer and snaps to the nearest
  detent, drag-down dismissal below half of the lowest detent, grabber ArrowUp/Down/Home/End detent
  control, backdrop/Escape/back dismissal, focus trap and return, scroll lock, safe-area footer
  padding (`--nextui-safe-bottom`) and reduced-motion handling. Content, title, close button and
  footer slots; `data-detent`/`data-dragging`/`data-animating` state attributes.
- **`overlays.ActionSheet`** + `ActionSheetItem`: auto-height Sheet with optional title/message,
  action rows (icon, destructive, disabled), ArrowUp/Down/Home/End and Enter/Space activation, and
  a cancel footer.
- **`forms.SearchBar`**: controlled search input with search icon, clear button
  (`{id}-clear`, clears and refocuses), Enter submit and Escape clear.
- **`forms.SmartSelect`**: single/multiple select built on `List`, with `sections` (groups),
  `options`, disabled options, optional `searchable` SearchBar filtering, selected summary,
  placeholder, Done for multiple, and `Presentation.Auto` (Popover on wide viewports, Sheet with
  search below `sheetBelow`, default 720px); tracks viewport changes and restores trigger focus.
- **`forms.Stepper`**: bounded numeric input with decrement/increment buttons and
  ArrowUp/Down/Home/End keys; disabled buttons at min/max, `invalid`, sizes, name/aria-label.
- **`forms.SegmentedControl`**: controlled radiogroup with roving tabindex, ArrowLeft/Right/Up/Down,
  Home/End and Enter/Space activation; disabled options skipped.
- **`primitives.Chip`**: selectable (`onSelect` + `aria-pressed`) and removable (`onRemove`,
  `{id}-remove`) chips with optional icon, tone, size and disabled state.
- **`overlays.Picker`** + `PickerColumn`: multi-column wheel in an auto-height Sheet. Columns
  follow pointer drag and snap to the nearest 40px row (no CSS scroll-snap needed), with
  ArrowUp/Down/Home/End, `aria-selected`, and a Done footer; `{id}-col-{n}` and
  `{id}-col-{n}-option-{m}` ids.
- **`forms.LookupField` Sheet presentation**: `presentation` (`Presentation.Auto`/`Popover`/
  `Sheet`), `sheetBelow` and `sheetTitle`. Auto opens a Sheet below the breakpoint with its own
  SearchBar, grid/list results and ArrowDown/Up/Enter relay from the search field; existing lookups
  can opt into `Presentation.Popover`.
- **`List.isItemDisabled`**: optional generic item disabled predicate (ListItem.disabled is the
  fallback); used by SmartSelect.
- **Safe-area tokens**: `--nextui-safe-top` and `--nextui-safe-bottom` (0px by default so native
  does not depend on `env()`); Sheet footers use the bottom inset.

### Changed

- `LookupField` defaults to `Presentation.Auto`: below 720px it now presents results in a Sheet
  instead of an anchored popover. Callers that need the anchored panel at every width set
  `presentation={Presentation.Popover}` (the phase 1 fixture fields do this so their anchored
  tests remain explicit; a new Auto field exercises the Sheet).
- `SmartSelect` and `LookupField` subscribe to `Platform.onResize` so their narrow/Sheet mode
  updates when the viewport is resized, not only on their next render.
- Mobile list/action patterns stay composed from existing pieces: SmartSelect composes List +
  SearchBar + Popover/Sheet, ActionSheet composes Sheet, and Picker composes Sheet.

### Fixed

- Sheet height measurement does not animate on first open (the height transition is enabled only
  for explicit snap/detent animations; dragging disables it), so measured detents are immediate
  and deterministic.
- `Sheet`/drag handlers disable text selection on grabbers, picker columns and smart-select
  search, consistent with the list swipe/reorder rules.
- **Picker input (post-review fix)**: each wheel column handles mouse-wheel/trackpad input —
  a conventional notch (~100–120px, or line/page mode) moves exactly one row; smooth trackpad
  deltas accumulate to the same threshold; deltas are clamped at the ends. Wheel events over a
  column are consumed so the sheet/content does not scroll.
- **Backdrop clicks no longer fire after a drag (post-review fix)**: `Sheet` records whether a
  press started on the backdrop (`onmousedown`) and only dismisses when the gesture both started
  and ended on the backdrop. A picker-column/sheet drag that ends over the backdrop (where the
  browser synthesizes a click on the common ancestor) therefore no longer closes the sheet;
  programmatic click dispatch still closes it for compatibility. Tests cover a press on a picker
  column followed by a backdrop click, a genuine backdrop press, and wheel selection.

## 0.2.0 — list family and composable accordion (phase 2, 2026-12-16)

### Added

- **Generic composable `List<T>`** (legacy `ListItem`/`selected`/`onSelect` callers keep
  working): `itemKey`, `renderItem:(T, ItemState)->RenderResult`, controlled
  `selectionMode`/`selectedKeys`/`onSelectedChange`, `activeKey`/`onActiveChange`,
  `onActivate`/`activateOnClick`, `CollectionHandle`, `inset`, `stickyHeaders`.
- **Sections and index rail**: `ListSection<T>` (`id`, `label`, `items`) and `showIndex` on
  `List` render sticky section headers and a "Jump to …" index rail (buttons
  `{id}-index-{sectionId}`), with keyboard arrows skipping headers/index buttons.
- **Media rows**: `ListItem.avatar` initials render a leading avatar; custom media rows use
  `renderItem`. `List` also supports empty/loading states (`emptyText`, `loading`,
  `loadingText`).
- **Swipe actions**: `ListAction` (label, optional icon, destructive, disabled),
  `swipeActions:T->Array<ListAction>` and `onAction:(T, String)->Void` on `List` and
  `VirtualList`. Pointer swipe reveals action buttons; an always-available "Actions for …" toggle
  (focusable button, `aria-expanded`) and Escape provide the keyboard path, and revealed actions
  are real buttons in the tab order.
- **Reorder**: `reorderable` + `onReorder:Array<T>->Void` on flat `List`/`VirtualList`:
  drag handle (pointer) or focus the handle and use ArrowUp/ArrowDown; focus returns to the moved
  handle. Reorder is disabled while sections are present.
- **`VirtualList<T>` sections**: `sections:Array<ListSection<T>>` with a single pinned sticky
  header overlay, measured header/row heights, `scrollToKey(sectionId)` jumping to a section,
  `data-sections` and item position/set size across sections.
- **Infinite scroll**: `VirtualList.onEndReached` + `endReachedThreshold` fires once near the
  end, re-arms when scrolling away or when the row count changes, and leaves appending rows to the
  caller.
- **Composable `AccordionItem`**: `render:AccordionItem->RenderResult` for arbitrary body markup
  (string `content` remains the fallback) and `renderTitle` for inline trigger content;
  inputs/buttons inside a panel do not toggle the section.
- **Fixture/gallery**: `ListDemoView` covers media, custom-renderer, grouped/index, swipe,
  reorder, empty/loading lists, embedded accordion controls, virtual sections with sticky headers
  and end-reached, and virtual swipe/reorder; the gallery adds a **Lists** story (native-lists and
  browser-lists screenshots, native visual checks / 5 captures).

### Changed

- `List` rows are now generic `role=option` rows with a content wrapper (for actions/reorder)
  instead of `<button>`; arrow/Home/End still move DOM focus, Enter selects and activates, Space
  selects/toggles. Legacy `selected`/`onSelect` and `ListItem` rendering are preserved.
- `List`/`VirtualList` row markup shares `.listRow`/`.listRowContent`; virtual rows get the
  same actions/reorder wrapper. Inset styling no longer clips sticky headers.
- `VirtualList` data attributes: `data-total` stays the item count (sections excluded),
  `data-window-start`/`data-last` are entry indices, and `data-sections` reports grouped mode.
  Appending rows (an extended key prefix) no longer resets the scroll position; replacing or
  reordering keys still does.

### Fixed

- Grouped sticky headers work inside a scrolling ancestor on native Helder and the browser
  (Helder supports `position: sticky`; the inset wrapper no longer creates a clipping ancestor).
- Swipe gestures do not select the row; revealed actions are reachable by keyboard; Escape closes
  an open action tray.
- **Swipe gesture feel (post-review fix)**: the content now follows the pointer continuously
  instead of snapping at a 28px threshold. A closed row opens only when fully dragged to the
  action width; an early release animates it closed. An open row follows a drag back and closes
  once dragged past half of the action width (snap-back otherwise). The snap uses a 160ms
  transform transition, disabled while dragging and under reduced motion. Revealed action buttons
  are not selectable/swipe targets.
- **No mouse text selection while swiping**: swipeable rows get `user-select: none` and
  `touch-action: pan-y` (vertical scrolling still works on touch), reorder handles get
  `user-select: none` / `touch-action: none`, and the swipe handler calls `preventDefault()` on
  the initiating mouse/pointer press so dragging does not start a selection or native drag.
- Reorder keyboard actions keep focus on the moved handle; drag targets are computed from measured
  row midpoints and clamped.

## 0.2.0 — composable collections and lookup fields (phase 1, 2026-12-16)

### Added

- **Collection contract** (`nextui.collections`): `ItemState` passed to item renderers and
  `CollectionHandle` (`scrollToIndex`/`scrollToKey`, `moveActive`, `moveActivePage`,
  `moveActiveEdge`, `activateActive`, `activeId`, `focus`).
- **`VirtualList<T>`** rebuilt as a scroll-driven virtual list: fixed or measured variable row
  heights, custom row markup via `renderItem:(T, ItemState)->RenderResult`, controlled
  active/selection state, activation, `CollectionHandle`, ARIA list/listbox rows with
  position/set size. Replaces the old controlled-window `VirtualList` API
  (`start`/`windowSize`/`onStartChange` removed).
- **`VirtualGrid<T>`** (`nextui.data`): embeddable read/select grid for lookups and compositions —
  typed `Column<T>` cells with formatter/renderer, pinned header, horizontal overflow, virtual
  rows (fixed or measured), optional row detail, checkbox selection, active row, activation and a
  `CollectionHandle`. No query chrome, inline editing or column operations (those stay in
  `DataTable`).
- **Composable `ComboBox`**: optional `panel` content replaces the built-in option list;
  `renderOption` customises options; `onPanelNavigate`/`onPanelNavigatePage`/
  `onPanelNavigateEdge`/`onPanelActivate` relay keys to a `CollectionHandle` while focus stays
  in the input; `activeDescendantId`, `hasPopup`, `panelRole`, controlled `open`/`onOpenChange`,
  and a `trailing` slot. The default options list keeps its API.
- **`LookupField<T>`** (`nextui.forms`): lookup/autocomplete control built from `ComboBox` +
  `VirtualGrid<T>` (grid mode) or `VirtualList<T>` (list mode) over a `DataSource<T>`: selected
  key value, display label, clear button, `Field`-friendly ids/ARIA, local search, debounced
  remote reload with the source's stale-response protection, and loading/error/no-match states.
- **Shared `VirtualWindow`** (`nextui.internal`): fixed/measured height math, prefix offsets,
  overscan window and scroll-to/ensure-visible/page-step helpers used by `VirtualList`,
  `VirtualGrid` and `DataTable`.
- **`Platform.observeSize(el, cb)`**: element size observation (browser ResizeObserver plus
  window-resize size check; native shares the Helder post-layout notification and fires only on a
  measured size change).
- **`DataSource.filteredRows()`/`allRows()`/`keyOf()`** exposed for lookups and collections.
- **Fixture/gallery coverage**: a grid lookup composed purely in markup from `ComboBox` +
  `VirtualGrid`, the same through `LookupField` (grid and list modes), a remote lookup with
  loading/error/stale-response checks, a 300-row variable-height `VirtualList`, a 300-row
  variable-height `VirtualGrid` with row detail, `Platform.observeSize`, and a 360px fit check.
- **Docs**: [docs/parity-framework7.md](docs/parity-framework7.md) — Framework7 feature inventory
  with per-control dispositions and composition recipes; [docs/design.md](docs/design.md) and
  [docs/components.md](docs/components.md) updated with the collection contract and lookup recipes.

### Changed

- `DataTable` virtual mode now uses `VirtualWindow`; rows are keyed so window changes do not
  confuse DOM table layout, and `rowDetail` rows are measured and virtualised instead of falling
  back to paged rows. The public `DataTable` attributes are unchanged; `rowHeight` acts as the
  fixed height or initial estimate.
- `ComboBox` keyboard/focus model: focus stays in the input and the active option is exposed via
  `aria-activedescendant` (previously DOM focus moved into the option buttons). Tab closes the
  popup; Escape/outside click still close it and focus returns to the input where appropriate.
- `DataSource` row windowing now uses the shared window: virtual rows render a slightly smaller
  overscan window than before; scroll positions are unchanged for fixed-height rows.
- Breaking API changes (pre-1.0): `VirtualList` generic/scroll-driven attributes; `ComboBox`
  keyboard behavior. In-repo fixtures, gallery and docs are updated in the same change.

### Fixed

- Virtual `DataTable` window changes and focused last-row scrolling on the browser no longer
  stretch the final row/table: data rows, detail rows and spacer rows carry explicit HXX keys.
- `DataTable.rowDetail` and virtual scrolling now work together (expanded rows are measured and
  included in the window).
- `VirtualList`/`VirtualGrid` keyboard paging counts partially visible rows, matching the
  visible window on both backends.

## Unreleased — parity and complete grid story (2026-12-15)

### Added

- **Portable date/time/datetime pickers**: `DateField`, `TimeField` and `DateTimeField` keep the
  native input types and add a calendar/time selection popover (month navigation, day/hour/minute
  buttons, Today/Now, Clear, Apply for datetime). Works on native and browser.
- **System file selection**: `FileField` keeps the HTML file input and adds a labelled "Choose
  file" button. Browser opens the file input dialog; native apps use `helder.app.os.FileDialog`
  (`Platform.pickFiles`, single file on native) and report name/size/mime/path.
- **Popover outside-click dismissal**: `Popover` closes on document clicks outside its root
  (select, multiselect, combobox, menus, dropdown, tooltip), without stealing focus from a clicked
  control.
- **Virtual scrolling grid**: `DataTable` `virtual`/`virtualHeight`/`rowHeight`/`overscan` render
  only the visible window of a 5,000-row source, with spacer rows, sticky headers/filter row,
  scroll-position reset on query changes and frozen columns.
- **Column moving**: draggable header handles (`{id}-move-{columnId}`) reorder columns by pointer
  drag or ArrowLeft/ArrowRight; `DataSource.moveColumn` is insert-based and `moveColumnTo` targets
  a column. Frozen column headings and cells are sticky on both axes.
- **Editable grid actions**: `DataSource.addRow`, `removeRows`, `removeSelected` and an
  editable-grid toolbar (Add order / Delete selected) in the gallery fixture.
- **Complete grid story**: gallery Data grid now shows an editable orders grid, a 1,200-row paged
  grid, a 5,000-row virtual grid (frozen Order/Customer, sort/filter/resize/drag-move/single
  selection/read-only) and a wide read-only fixed-column grid with two frozen columns.
- **Platform capabilities**: `onOutsideClick`, `scrollTop`/`setScrollTop`, `scrollLeft`/
  `setScrollLeft`, `onScroll`, `clientWidth`/`clientHeight`, `disableScrollAnchoring`,
  `pickFiles`, `hasSystemFileDialog`, `startPointerDrag`, plus `FileInfo.path`.
- **Grid keyboard and selection model**: roving tab stop; arrows with minimal auto-scroll (virtual
  and horizontal); Home/End first/last data column; Ctrl+Home/End corners; Ctrl+Up/Down first/last
  row; PageUp/PageDown by visible rows (virtual), page (paged) or in-page; Ctrl+Left/Right column
  paging to the next not-fully-visible column; Shift+navigation range extension; Enter/F2 editing;
  Space toggle row; Shift+Space range; Ctrl/Cmd+A select all filtered; Ctrl/Cmd+C/V. On paged
  grids, plain ArrowDown on the last row opens the next page at its first row and ArrowUp on the
  first row opens the previous page at its last row (boundary pages stay put; Shift/Ctrl arrows keep
  their in-page range/edge behavior). Mouse:
  plain/Ctrl/Cmd/Shift/Ctrl+Shift click selection, checkbox, select-all; single selection follows
  focus, multiple selection is explicit. `DataSource.selectRowRange`, `selectAllFiltered` and
  `ensureRangeAnchor` added; virtual rows now use exact `rowHeight` cells so scroll targets land on
  the true row grid.

### Fixed

- **Virtual header/filter rows and frozen columns stay pinned on native and browser**: table-cell
  `position: sticky` does not move vertically in native Helder, and nested interactive windows did
  not pin frozen columns horizontally. Header/filter rows and action/frozen columns are now pinned
  with scroll-driven transforms (`scrollTop`/`scrollLeft` state tracked via `Platform.onScroll`);
  browser scroll anchoring is disabled on virtual scrollers so spacer heights do not chase the
  scroll position. Regression checks cover headless native/browser/mobile and the real `UiWindow`
  smoke (virtual header pinned, virtual frozen cells/headers pinned after vertical+horizontal
  scroll, fixed-grid frozen cells/header pinned after horizontal scroll).
- `Select`, `MultiSelect` and `ComboBox` now fill their field width on native (the Department
  combo previously collapsed to a tiny width); tested against the text field width.
- Outside clicks close multiselect/select/combobox popups on both backends; focus is only returned
  to the trigger when focus did not move to another control.
- Column drag reordering no longer swaps distant columns; it inserts at the target position.
- `copySnapshot` duplicate field cleanup; frozen header style now applies sticky positioning
  (previously only cells had it).

## 0.1.0 — 2026-12-15

First tagged release of the portable business UI kit. One component source compiles for native
Helder (`coconut-helder` + hxmc) and the browser (`coconut-vdom` + hxmc js-gen).

### Added

- **Styling foundation**: semantic tokens (`tokens.css`), base styles, light/dark/system themes,
  compact density, `UiCss` macro with Helder CSS modules on native and deterministic static CSS on
  the browser, typed scoped class names, negative compile checks.
- **Primitives**: `Box`, `Stack`, `Surface`, `Card`, `Text`, `Heading`, `Icon`, `Divider`, `Spacer`,
  `ScrollArea`, `Button`, `IconButton`, `Link`, and typed enums.
- **Feedback**: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- **Forms**: `Field`, `Form`, `FormState`, `ModelFormState`, `Rules`, `Locale`, and controls
  (`TextField`, `TextArea`, `Checkbox`, `Toggle`, `NumberField`, `MoneyField`, `PercentField`,
  `DateField`, `TimeField`, `DateTimeField`, `ColorField`, `Select`, `MultiSelect`, `ComboBox`,
  `RadioGroup`, `Slider`, `FileField`, `HiddenField`); sync/async/cross-field validation,
  dirty/reset/change tracking, focus-first-error, `coconut.data` model binding.
- **Overlays**: `OverlayController`/`OverlayHost` with promise `confirm`/`alert`/`prompt`, toasts,
  `Modal`, `Drawer`, `Popover`, `Dropdown`, `ContextMenu`, `Tooltip`, `Menu`; focus trap/return,
  Escape/back/backdrop dismissal, scroll lock, anchored flip/shift geometry.
- **Layout/navigation**: `AppShell` responsive sidebar drawer, `Layout`/`Pane`, nested `Splitter`,
  `Toolbar` with measured overflow, `Tabs`, `Sidebar`/`TreeNav`, `MenuBar`, `Breadcrumbs`,
  `Pagination`, `Accordion`, `List`, controlled-window `VirtualList`.
- **Data grid**: `Column<T>`, `DataSource<T>`, `DataTable<T>`, `GridState` — formatters/renderers,
  single/multi sort, search, per-column filter operators, paging, selection/select-all, inline
  editing and change tracking, cell range/copy/paste, CSV export, column show/hide/resize/reorder,
  frozen attributes, row detail, row reorder, summary footer, keyboard cell navigation, remote
  loader contract with stale-response protection; 1,200-row paged fixture.
- **Portable platform capability layer** (`portable.Platform`/`portable.Dom`): viewport, rects,
  focus, focusables, scroll, subscriptions, clipboard, scroll lock, back interception, file
  metadata.
- **Gallery/story app** (`tests/gallery`): Overview, Forms, Navigation and Data grid stories.
  Native is a real interactive Helder window (`helder.app.ui.UiWindow`, `node
  tests/scripts/run-gallery-native.mjs`), with a `--smoke` self-closing check; browser is served
  and driven via Chromium CDP at 1280×900, 768×900 and 390×844. Headless native visual captures
  live in `tests/gallery/native-visual`. Committed per-backend visual baselines; 12 native visual,
  7 interactive native and 30 browser checks; overlay/modal/toolbar/mobile-drawer/story-switch
  smoke tests.
- **Docs**: this changelog, `docs/tokens.md`, `docs/components.md`,
  `docs/accessibility-audit.md`, `docs/parity-report.md`, and root `doc/performance.md`.

### Fixed

- Controlled input/checkbox reconciliation, SVG tag casing, event hydration and focus-preserving
  keyed moves are handled by the `coconut-portable` browser overlay (upstream candidates).
- Single-column sort toggles Asc → Desc → cleared without requiring a modifier; multi-sort stays
  additive on Shift-click.
- Grid status rows no longer inherit stale `data-row-key` attributes across empty/loaded
  transitions.
- `Breadcrumbs` class merging cleanup; table exposes `aria-rowcount`/`aria-colcount`; spinner
  honours `prefers-reduced-motion`.
- Gallery fixture id collision between a toolbar item and modal dialog removed.

### Known limitations

See [docs/parity-report.md](docs/parity-report.md) for the 0.1 parity snapshot. Deferred items
include column groups/column menu, tree/group rows, scroll-driven virtualization, native file
picking, custom calendar/time popovers, TreeNav roving tabindex, tooltip trigger
`aria-describedby`, and the TIM migration (phase 6).
