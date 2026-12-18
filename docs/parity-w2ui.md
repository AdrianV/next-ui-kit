# w2ui feature parity checklist

Reference: [w2ui](https://github.com/vitmalina/w2ui) master (2.0 development line, MIT), reviewed for feature ideas only. No w2ui source or assets are used. Status values: **done** (covered by the kit/gallery fixture), **planned** (roadmap slice), **deferred** (not required initially). The 0.1 release snapshot is in [parity-report.md](parity-report.md).

## Widgets to next-ui components

| w2ui | next-ui component(s) | Status |
| --- | --- | --- |
| `w2layout` | `AppShell`/`Layout`, `Pane`, `Splitter` | **done** (responsive sidebar drawer, resizable/collapsible/nested splitter; show/hide and toolbar/tabs per pane by composition) |
| `w2toolbar` | `Toolbar`, `ToolbarItem` | **done** (items, toggles, menus, separators, spacers, responsive overflow, keyboard focus; item tooltips planned) |
| `w2tabs` | `Tabs`, `TabItem` | **done** (active/disabled, icons, badges, close callbacks, scrollable strip, keyboard; add/remove/drag planned) |
| `w2sidebar` | `Sidebar`, `TreeNav`, `TreeNode` | **done** (nested nodes, expand/collapse, selection, keyboard, icons/badges/disabled, search/filter; context menu, expand-all, flat/sort/drag planned) |
| `w2form` | `Form`, `Field`, `FormState`, `ModelFormState` | **done** (vertical field layout + actions; grid/sections/label-position planned) |
| `w2field` | `TextField`, `TextArea`, `NumberField`, `MoneyField`, `PercentField`, `DateField`, `TimeField`, `DateTimeField`, `ColorField`, `Select`, `MultiSelect`, `ComboBox`, `RadioGroup`, `Checkbox`, `Toggle`, `Slider`, `FileField`, `HiddenField` | **done** (portable calendar/time pickers; native system file dialog, single-file on native) |
| `w2grid` | `DataTable<T>`, `DataSource<T>`, `Column<T>`, `GridState`, `Pagination`, `Toolbar` composition | **done** core + advanced slices including scroll-driven virtualization, drag column moving, fixed columns and editable add/delete; column groups and tree/group rows planned |
| `w2popup` | `OverlayHost`/`OverlayController`, `Modal`, `Drawer`, `Popover`, `Menu`, `Dropdown`, `ContextMenu`, `Tooltip`, `Toast`; confirm/alert/prompt through the controller | **done** (loading/progress dialog, multi-dialog ordering fixture planned) |
| `w2tooltip` | `Tooltip`, `Popover` | **done** (hover and focus activation) |
| `w2utils` | `Locale` (format/parse numbers/money/percent), `Rules` (sync/async/cross-field validation), clipboard helpers | **done** (locale formatting/parsing/validation); CSV/export in phase 4 |

## Fields (`w2field` types / behaviors)

| Feature | Status |
| --- | --- |
| text, textarea | **done** (controlled value, disabled, readonly, invalid, size, placeholder) |
| checkbox | **done** (controlled checked, label children, disabled) |
| toggle/switch | **done** (role=switch, controlled, disabled, label children/aria) |
| password, email, search, tel, url | **done** through `TextField` `TextInputType` |
| int, float, money/currency, percent | **done** (`NumberField`, `MoneyField`, `PercentField`, locale-aware `Locale` format/parse) |
| date, time, datetime (calendar/time popover) | **done** (`DateField`/`TimeField`/`DateTimeField` keep native input type and add a portable calendar/time selection popover with day/hour/minute buttons, Today/Now/Clear/Apply) |
| color (palette + hex) | **done** (`ColorField`; system color input + hex label) |
| list, combo, enum (single/multi select, searchable) | **done** (`Select`, `MultiSelect`, `ComboBox`; keyboard navigation, filtering, ARIA listbox) |
| file field (platform file picker) | **done**: browser file input + "Choose file" button; native `FileDialog` system dialog (Linux xdg-desktop-portal, Windows IFileOpenDialog, macOS NSOpenPanel). Native dialog selects one file; multiple selection is browser-only |
| radio group, slider, hidden | **done** (`RadioGroup`, `Slider`, `HiddenField`) |
| formats/masks | number/money/percent format/parse **done**; input masks planned |

## Form (`w2form`) features

| Feature | Status |
| --- | --- |
| field labels, hints, errors, required markers | **done** (`Field` with linked label/message ids, `aria-describedby`, `role="alert"`) |
| layout: columns, sections, label position, action bar | vertical `Form` field layout + actions **done**; columns/sections/label-position planned |
| validation (required/min/max/pattern/custom, async, cross-field) | **done** (`Rules` + `FormState`; sync, async Promise rules, cross-field context) |
| dirty tracking, `getChanges`, reset | **done** (`FormState`; field-level and overall dirty, changes map, reset restores baseline/errors) |
| async submit, lock/disabled state, error summary, focus first error | async submit waits for Promise rules; `focusFirstError` **done**; lock/disabled state and error summary planned |
| coconut.data model binding; schema-driven generation as later sugar | `ModelFormState` explicit read/write binding **done**; schema-driven generation later |
| tabs/groups inside a form | planned (later) |

## Data grid (`w2grid`) features

Core:

| Feature | Status |
| --- | --- |
| typed columns: accessor, header, width, align, hidden, cell renderer/formatter | **done** (`Column<T>` accessor/formatter/renderer/align/width/summary) |
| row rendering, empty/loading/error states, stable keys | **done** (`rowKey`, loading/empty/error states) |
| single/multi-column sorting | **done** (click, shift-click additive, toggle/clear, aria-sort) |
| quick search, per-column filters and operators | **done** (search; filter inputs + cycling operators: contains/equals/startsWith/gt/lt/empty/notEmpty) |
| paging | **done** (`Pagination` integration; page info) |
| row selection (single/multi/checkbox) | **done** (single selection follows focus; multiple selection explicit via Space/Shift+Space/Shift+Arrow/Ctrl+A/Ctrl+click/Shift+click/Ctrl+Shift+click; cell ranges via Shift+navigation; checkboxes/select-all) |
| data source: local sort/filter/page and explicit remote contract, stale-request protection | **done** (`DataSource<T>` local pipeline; Promise loader, request sequence, loading/error) |
| inline editing, commit/cancel, change tracking, row add/delete | **done** (Enter/F2/click active editable cell, Enter commit, Escape cancel, typed coercion, `CellChange`s; `DataSource.addRow`/`removeRows`/`removeSelected` + editable-grid toolbar) |

Advanced parity slices:

| Feature | Status |
| --- | --- |
| column show/hide / column menu | show/hide via `DataSource.setColumnVisible` **done**; column menu planned |
| column resize, reorder, frozen columns, column groups | **done** for resize drag, drag/keyboard column moving (`moveColumnTo`/`moveColumn`), frozen headings/cells and action columns pinned with scroll-driven transforms; column groups planned |
| expandable rows, tree rows, grouping | expandable row detail **done**; tree rows and grouping planned |
| summary/footer | **done** (`Column.summary`, filtered rows) |
| cell/range selection | **done** (click, shift-click range, selected cell text) |
| keyboard cell navigation (ARIA grid pattern) | **done** (roving tab stop; arrows with minimal auto-scroll and paged-boundary page turns; Home/End; Ctrl+Home/End; Ctrl+Up/Down; PageUp/PageDown by visible rows or page; Ctrl+Left/Right column paging; Enter/F2 edit; active cell focus) |
| copy/paste, CSV export | **done** (Ctrl/Cmd+C TSV copy, Ctrl/Cmd+V clipboard read + pasteText, `toCsv()`) |
| state save/restore (column layout, sort, search, page) | **done** (`GridState`: sort/search/filters/page/pageSize/selected/edits/columns/widths) |
| row reorder | **done** (reorder buttons/API; local unsorted source) |
| virtualization for large row sets | **done**: scroll-driven `DataTable` windowing (`virtual`/`virtualHeight`/`rowHeight`) with a 5,000-row gallery fixture, spacers, transform-pinned headers/filter rows and frozen/action columns, browser scroll-anchoring disabled; paging remains for the 1,200-row grid |

## Data layer (`nextui.data`)

| Component | Status |
| --- | --- |
| `Column<T>` (accessor, formatter, renderer, width/align, editable/sortable/filterable, frozen, operators, summary) | **done** |
| `DataSource<T>` (local filter/sort/page, remote loader contract, selection, edits, row add/remove, cell selection, expansion, column layout/moving, state save/restore, CSV, paste) | **done** |
| `DataTable<T>` (grid, filters/operators, sorting, paging, selection, editing, row detail, summary, keyboard/cell navigation, copy/paste, reorder, loading/empty/error) | **done** |

## Layout (`w2layout`)

| Feature | Status |
| --- | --- |
| resize, collapse, min/max sizes | **done** (`Splitter` drag, arrow/Home/End keys, collapse toggle, ratio min/max) |
| nested layouts | **done** (nested Splitter fixture) |
| show/hide/toggle, resize to fit | collapse/expand **done**; conditional rendering by composition; explicit resize-to-fit handle planned |
| responsive collapse: sidebar/panel to drawer | **done** (`AppShell` sidebar becomes a left Drawer below its breakpoint) |
| toolbar/tabs per pane | **done** by composition (`Pane` children) |

## Toolbar (`w2toolbar`)

| Feature | Status |
| --- | --- |
| buttons, toggles/checks, icons + labels, disabled | **done** (`Toolbar`/`ToolbarItem`) |
| separators, spacers, right-aligned items, custom content | **done** (separator/spacer descriptors) |
| menus/dropdowns | **done** (`ToolbarItemKind.Menu` with `MenuItem`s) |
| overflow into a menu on narrow containers | **done** (measured container width; overflow "More" menu) |
| keyboard navigation/focus, tooltips | keyboard/focus **done**; item tooltips planned |

## Tabs (`w2tabs`)

| Feature | Status |
| --- | --- |
| add/remove/active, disabled, scrollable overflow | active/disabled, scrollable strip **done**; add/remove by controlled descriptors |
| close buttons, close callback | **done** |
| tooltips, icons | icons/badges **done**; tooltips planned |
| reorder/drag | planned (later slice) |

## Sidebar / tree (`w2sidebar`)

| Feature | Status |
| --- | --- |
| nested nodes, expand/collapse, expand/collapse all | nested expand/collapse **done**; expand/collapse all planned |
| selection, keyboard navigation | **done** (Arrow/Home/End/Enter, parent/child navigation) |
| icons/badges, counts, disabled nodes | **done** |
| search/filter, hide/show, lazy children | search/filter **done**; lazy children planned |
| context menu | planned |
| flat mode, sorting, drag reorder | planned (later slice) |

## Navigation and display components (phase 3 additions)

| Component | Status |
| --- | --- |
| `AppShell` (header/sidebar/body, responsive sidebar Drawer) | **done** |
| `Layout`, `Pane`, `Splitter` | **done** |
| `MenuBar` (top-level menus, popup menus, arrow-key navigation, Escape focus restore) | **done** |
| `Breadcrumbs` (links/buttons, current page, separators) | **done** |
| `Pagination` (prev/next, ellipsis window, current page) | **done** |
| `Accordion` (multiple open, disabled, keyboard toggle) | **done** |
| `List` (listbox selection, descriptions/icons/badges, keyboard) | **done** |
| `VirtualList` (windowed rendering by controlled `start`, keyboard/button paging) | **done**; scroll-offset-driven windowing planned (portable scroll-offset capability) |

## Popups and overlays (`w2popup`)

| Feature | Status |
| --- | --- |
| modal/dialog, backdrop, sizes, header/body/footer | **done** (`Modal`; named `body`/`footer` slots, `Size` scale, backdrop dismissal) |
| focus trap, return focus, Escape | **done** (Tab/Shift+Tab wrap, initial focus, focus restored on close/unmount) |
| browser/hardware back navigation, scroll lock | **done** (browser history/popstate, Helders `App.onBack`, body scroll lock with nesting count) |
| confirm/alert/prompt | **done** via `OverlayController` promises; loading/progress dialog planned |
| drawer / mobile bottom sheet | `Drawer` left/right/bottom sides **done**; 360px mobile fixture verifying bottom sheet width/fit **done**; automatic viewport-based side switching planned |
| stacking/multiple overlays, close callbacks | multiple dialogs/toasts supported by controller; ordering/back integration fixture planned |
| anchored popover/menu/tooltip positioning with flip/shift | **done** (`Popover`, `Dropdown`, `Tooltip`; viewport-clamped via portable geometry) |
| menu, dropdown, context menu | `Menu`, `Dropdown`, `ContextMenu` (pointer-positioned, viewport-clamped) **done** |
| toast/notification stack | **done** (tone, manual dismiss, optional timed dismissal) |
| resize/minimize/maximize | deferred (not needed for initial kit) |

## Feedback components (kit additions)

| Component | Status |
| --- | --- |
| `Alert` (tone, title, dismiss action, `role="alert"`) | **done** |
| `Badge` (tone pill) | **done** |
| `Progress` (determinate bar, tone, ARIA progressbar) | **done** |
| `Spinner` (sizes, `role="status"`, accessible label) | **done** |
| `Skeleton` (text/rect/circle variants, inline size) | **done** |
| `EmptyState` (title, description, action slot) | **done** |

## Platform capabilities (`portable.Platform`)

| Capability | Status |
| --- | --- |
| viewport, element rects, focus/active element, focusable tab order, `scrollIntoView` | **done** (native Helder document host; browser DOM) |
| element scroll offsets, `onScroll`, outside-click subscription, pointer drag tracking | **done** (used by virtual grid, popover dismissal and column moving) |
| viewport resize subscription | **done** (`onResize`; used by anchored overlays) |
| dark scheme / reduced motion preferences | **done** (`darkScheme`, `reducedMotion`) |
| clipboard read/write | **done** (native document host memory clipboard; browser `navigator.clipboard` with fallback) |
| scroll lock | **done** (nested count; restores prior body style/overflow) |
| back interception | **done** (native Helders `App.onBack`/`backDepth`; browser history entry + `popstate`) |
| focus-within subscription | **done** (`focusin`/`focusout`; used by `Tooltip`) |
| file picker | **done** (`FileField` + `Platform.pickFiles`: browser input dialog; native `FileDialog` system dialog; single file on native); browser `inputFiles` metadata, native reports name/size/mime/path |

## Utilities (`w2utils`) and base concepts

| Feature | Status |
| --- | --- |
| number/currency/date/time format and parse; locale bundles | **done** (`Locale`: English, German, French; numbers/money/percent/date/time) |
| i18n message catalog and locale provider | partial: locale-sensitive format/parse bundles exist; a message catalog/provider is not part of 0.1 |
| validation rules | **done** (`Rules`: required/email/length/min/max/pattern/custom/async + cross-field context) |
| event hooks | replaced by typed attributes/callbacks; controlled components **done** |
| imperative widget methods (`refresh`, `set`, ...) | replaced by reactive props plus typed handles; no global registry |
| server URL/AJAX protocol | explicitly not provided; use an explicit `DataSource` / callbacks |
| JSON widget configuration | replaced by typed descriptors; composition preferred |

## Delivered surface (0.1)

- Primitives: `Box`, `Stack` (direction/gap/align/justify/wrap), `Surface`, `Card` (named `header`/`body`/`footer` slots), `Text` (body/caption/label, tones), `Heading` (h1-h4), `Icon` (built-in SVG registry), `Divider`, `Spacer`, `ScrollArea`, `Button` (variants, sizes, disabled, press), `IconButton` (accessible label), `Link`.
- Forms: `Field`, `Form`, `FormState`/`ModelFormState`, `TextField` (text/password/email/search/tel/url, placeholder, disabled, readonly, invalid, size), `TextArea`, `Checkbox`, `Toggle` (role=switch), `NumberField`/`MoneyField`/`PercentField`, `DateField`/`TimeField`/`DateTimeField`, `ColorField`, `Select`/`MultiSelect`/`ComboBox`, `RadioGroup`, `Slider`, `FileField`, `HiddenField`; `Locale` format/parse and `Rules` validation (sync/async/cross-field); representative business form fixture.
- Feedback: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- Data: `Column<T>`, `DataSource<T>`, `DataTable<T>`, `GridState`, `SortSpec`, `ColumnFilter`, `CellChange`, `CellAddress`, `SelectionMode`.
- Layout/navigation: `AppShell`, `Layout`, `Pane`, `Splitter`, `Toolbar`/`ToolbarItem`, `Tabs`/`TabItem`, `Sidebar`/`TreeNav`/`TreeNode`, `MenuBar`/`MenuBarMenu`, `Breadcrumbs`/`BreadcrumbItem`, `Pagination`, `Accordion`/`AccordionItem`, `List`/`ListItem`, `VirtualList`.
- Overlays: `OverlayController`/`OverlayHost` (confirm/alert/prompt promises, toasts), `Modal`, `Drawer`, `Popover`, `Tooltip`, `Menu`/`MenuItem`, `Dropdown`, `ContextMenu`; focus trap/return focus, Escape/back/backdrop, scroll lock, viewport-clamped anchor and pointer placement.
- Portable platform capabilities (`portable.Platform`): viewport, element rects, focus/active element, focusable tab order, `scrollIntoView`, resize and focus-within subscriptions, dark/reduced-motion preferences, clipboard, scroll lock and back interception; native uses the Helder document host/App, browser uses the DOM/history.
- Design tokens: light/dark/system, explicit `data-theme`, `data-density="compact"`, component tokens, z-index tokens.
- Fixture coverage: native 561 checks and an 1100×900 native `Page`/`SoftCanvas` screenshot; browser 550 checks at 800px and 547 at a 360×640 mobile emulation (CDP) covering responsive shell/toolbar overflow/sidebar drawer, grid mobile fit, bottom-drawer and form fit, with 1100×900 desktop and 360×640 mobile screenshots; computed styles, controlled interactions, focus/keyboard/Escape/back, scroll lock, overlay promise flows, context menus, anchor flip/shift geometry, clipboard/media/resize, grid sorting/filtering/paging/selection/editing/state/CSV, 5,000-row virtual scrolling, fixed columns, drag/keyboard column moving, row add/delete, temporal pickers, file-dialog hook, popover outside-click dismissal, select sizing, additive classes, deterministic browser CSS (63,210 bytes), negative compile checks (typed class name, unsupported CSS).
- Gallery/story app (`examples/gallery`, 0.1 + grid update): Overview, Forms, Navigation and complete Data grid stories. Native is an interactive Helder `UiWindow` app (`node tests/scripts/run-gallery-native.mjs`, `--smoke`: 19 checks / 22 frames, including scrolling the virtual grid to row 1,000 and verifying pinned headers/frozen columns after real scrolls) with headless visual captures in `examples/gallery/native-visual` (12 checks + 3 captures at 1280×900, 390×844 and data story); 40 browser checks at 1280×900, 768×900 and 390×844; overlay/modal/toolbar/mobile-drawer/story-switch smoke; committed per-backend visual baselines (`examples/gallery/baselines`); deterministic static CSS (63,210 bytes) and reduced-motion-stable screenshots.
- Documentation: [tokens.md](tokens.md), [components.md](components.md), [accessibility-audit.md](accessibility-audit.md), [parity-report.md](parity-report.md), [CHANGELOG.md](../CHANGELOG.md), root [performance.md](../../doc/performance.md).

## Phase 1 additions — composable collections and lookup fields (2026-12-16)

These additions target the w2ui feature inventory's data-entry/display gaps and the
Framework7-informed mobile track; see [parity-framework7.md](parity-framework7.md).

- **Collection contract**: `nextui.collections.ItemState` and `CollectionHandle`; shared internal
  `VirtualWindow` for fixed or measured heights, prefix offsets, overscan, scroll-to-key/index,
  ensure-visible and page steps.
- **Virtual list**: scroll-driven generic `VirtualList<T>` with custom `renderItem` markup,
  measured variable heights, controlled active/selection, activation and `CollectionHandle`;
  replaces the controlled-window 0.1 API.
- **Embeddable grid**: `VirtualGrid<T>` (typed columns/formatters/renderers, pinned header,
  horizontal overflow, virtual rows, optional row detail, checkbox selection, active row,
  activation, handle) for lookups and custom compositions. `DataTable` stays the complete
  query/edit/column-layout widget and now shares `VirtualWindow`, including measured virtual
  `rowDetail`.
- **Composable `ComboBox`**: `panel` slot, `renderOption`, `trailing`, keyboard relay callbacks,
  `activeDescendantId`, controlled `open`; focus stays in the input with
  `aria-activedescendant`.
- **`LookupField<T>`**: grid/list lookup on `DataSource<T>` with selected-key value, label,
  clear, debounced remote loading (stale-response protection), loading/error/no-match states.
- **Platform**: `observeSize` (browser ResizeObserver + native post-layout size comparison).
- **Fixture coverage**: native **628 checks**, browser **617 checks** at 800px, **614 mobile
  checks** at 360×640; deterministic browser CSS (68,314 bytes); markup lookup, grid/list lookup,
  remote loading/stale/error, 300-row variable-height list and grid with row detail, virtual
  `DataTable` row detail, `observeSize` and 360px popup fit.
- **Gallery**: added the **Lookups** story (16 native visual checks / 4 captures — now including
  `native-lookup.png` — 19-check interactive smoke, 43 browser checks, 4/4 baselines); the data
  story also includes a virtual row-detail grid.

## Phase 2 additions — list family and composable accordion (2026-12-16)

- **Generic `List<T>`**: legacy `ListItem`/`selected`/`onSelect` compatibility plus custom
  `renderItem`, controlled single/multiple selection, active key, activation and
  `CollectionHandle`; media avatars, `inset`, empty/loading states.
- **Sections and index**: `ListSection<T>` sticky headers, `showIndex` index rail, keyboard
  navigation that skips headers/index buttons.
- **Swipe and reorder**: `ListAction` / `swipeActions` with an always-available actions toggle
  (Tab/Escape path) and pointer swipe; `reorderable` drag-handle and ArrowUp/ArrowDown reorder.
- **`VirtualList<T>` sections**: measured header/row heights, pinned sticky header overlay,
  `scrollToKey(sectionId)`, `onEndReached` (re-armed when scrolling away or rows grow), swipe
  actions and reorder.
- **Composable `AccordionItem`**: `render` body markup and `renderTitle`; nested inputs/buttons
  do not toggle.
- **Fixture/gallery coverage**: native **688 checks**, browser **677 checks** at 800px, **674
  mobile checks** at 360×640, deterministic browser CSS (73,373 bytes); `ListDemoView` and the
  **Lists** gallery story (20 native visual checks / 5 captures, 46 browser checks, 4/4 baselines).

## Phase 3 additions — mobile overlays and selection controls (2026-12-16)

- **Sheet**: `overlays.Sheet` with fractional detents or measured auto-height, pointer-following
  grabber/header drag, nearest-detent snap, drag-down dismissal, grabber keys, backdrop/Escape/back,
  focus trap/restore, scroll lock, safe-area footer and reduced motion.
- **ActionSheet / Picker**: `ActionSheet` + `ActionSheetItem` (icon/destructive/disabled rows,
  arrow/Home/End + Enter/Space, cancel) and multi-column wheel `Picker`/`PickerColumn` (drag +
  arrow/Home/End, snap, Done), both composed on Sheet.
- **Controls**: `SearchBar`, `SmartSelect` (single/multiple, search, groups, Auto Popover/Sheet),
  `Stepper` (bounds, keys, invalid/disabled), `SegmentedControl` (radiogroup, roving tabindex,
  arrows/Home/End) and `Chip` (selectable/removable, tone/size).
- **LookupField Auto presentation**: Sheet with its own search below 720px, Popover otherwise;
  `Presentation.Popover` forces the anchored panel. `List.isItemDisabled` added for generic rows.
- **Tokens**: `--nextui-safe-top` / `--nextui-safe-bottom` (0px default; Sheet footer uses the
  bottom inset).
- **Fixture/gallery coverage**: native **763 checks**, browser **740 checks** at 800px, **746
  mobile checks** at 360×640, deterministic browser CSS (89,389 bytes); `MobileDemoView` and the
  **Mobile** gallery story (24 native visual checks / 6 captures, 48 browser checks, 4/4 baselines).

## Phase 4 additions — shell patterns and close-out (2026-12-16, 0.2.0)

- **Navbar**: `nav.Navbar` with back button (click/Enter/Space), title/subtitle, left/right slots, transparent mode and top safe-area inset.
- **Tabbar**: `nav.Tabbar` + `TabbarItem` with icons/labels/badges, roving tabindex, arrows/Home/End, Enter/Space, bottom safe-area inset; optional `AppShell` `tabbar` slot.
- **Fab**: `primitives.Fab` + `FabPosition` (inline, fixed bottom-left/right with safe-area offsets; icon/extended label, aria-label fallback, Enter/Space).
- **Timeline**: `nav.Timeline` + `TimelineItem` (time/title/content or `renderContent`, tone/icon dots, connectors, active step `aria-current="step"`).
- **PullToRefresh**: `feedback.PullToRefresh` (pointer pull with threshold/release/refreshing states, live status, Refresh button + Enter/Space, accessible scroll region, reduced motion).
- **Full-screen Modal**: `Modal.fullScreen` fills the viewport with safe-area header/body/footer and a scrollable body while keeping focus trap/restore and Escape/back/backdrop.
- **Safe-area tokens**: `--nextui-safe-top/right/bottom/left` adopted by Sheet footer, Navbar, Tabbar, Fab, full-screen Modal and AppShell horizontal insets.
- **Close-out**: `docs/selection-guide.md`, Framework7 parity close-out, 0.2.0 version bump in `haxelib.json`.
- **Fixture/gallery coverage**: native **799 checks**, browser **774 checks** at 800px, **782 mobile checks** at 360×640, deterministic browser CSS (100,946 bytes); `MobileDemoView` and the **Mobile** story extend to the phase 4 controls (24 native visual checks / 6 captures, 48 browser checks, 4/4 baselines).

## Follow-up — sticky index rail (2026-12-16)

- Grouped-list index rails are sticky within their nearest vertical scroll container (or the page
  viewport) and capped to that scrollport height, so they stay visible while the list scrolls and
  scroll independently when there are more shortcuts than fit. Added `Platform.scrollParent`.
- Added a 20-section rail fixture and native/browser/mobile assertions; final counts: native
  **806 checks**, browser **781 checks** at 800px, **789 mobile checks** at 360×640, CSS 101,047
  bytes; gallery 24 native visual checks / 6 captures, 48 browser checks, 4/4 baselines.

## Follow-up — locale-aware inputs / input i18n (2026-12-16)

- **Locale presets (21)**: en-US (default), en-GB, de-DE/AT/CH, fr-FR/CH, es-ES, it-IT, nl-NL,
  pt-PT, pl-PL, sv-SE, nb-NO, da-DK, fi-FI, cs-CZ, hu-HU, ro-RO, el-GR, tr-TR; `Locale.all()` and
  `Locale.forCode` with language fallback.
- **Numbers/money/percent**: decimal/thousands separators, currency symbol/placement, space/NBSP
  grouping, Swiss apostrophe grouping, currency symbol/code/override parsing, percent spacing.
- **Dates/times**: per-locale patterns, validation, ISO fallback, localized month/weekday names,
  first day of week, 12/24-hour time, localized picker labels.
- **Fields**: `DateField`/`TimeField`/`DateTimeField` default to localized text inputs and
  parsers with `nativeInput` escape hatch; `NumericInput` reformats when locale/kind/decimals/
  currency changes.
- **Fixture/gallery coverage**: `I18nDemoView` + locale-aware Forms story; native **842 checks**,
  browser **817 checks** at 800px, **825 mobile checks** at 360×640, deterministic browser CSS
  (101,804 bytes); gallery 24 native visual checks / 6 captures, 49 browser checks, 4/4 baselines.

## Follow-up — multi-select for collections (2026-12-17)

- **Shared rules** (`SelectionOps`): non-checkbox plain click selects only; checkbox mode toggles
  and keeps (Model B); Ctrl/Cmd toggles; Shift replaces with the visible range; Ctrl/Cmd+Shift
  delta-toggles the range; hidden/stale anchor falls back to the clicked row.
- **Checkbox mode** (`checkboxSelection`): leading checkboxes on List/VirtualList/VirtualGrid/
  DataTable, grid header select-all/deselect-visible with indeterminate state; defaults false for
  lists and true for grids; no checkbox column in Single/None.
- **Keep selection** (`keepSelection`, default false): view-bound selection clears on query/visible
  changes when off; persists hidden selections when on. DataSource adds `setKeepSelection`,
  `keepSelectionEnabled` and `deselectVisible`.
- **CollectionHandle** adds `selectedKeys`, `selectAllVisible`, `clearVisibleSelection`,
  `clearSelection` for app-mounted list controls; `Platform.setIndeterminate` added native+browser.
- **Keyboard/touch**: Space (toggle in checkbox mode, select-only otherwise), Ctrl/Cmd+Space,
  Shift+navigation ranges (Ctrl/Cmd+Shift delta), Ctrl/Cmd+A visible, Escape clear; no Shift or
  long-press touch range (checkbox mode + tap toggles + app/header select-all).
- **Fixture/coverage**: `SelectionDemoView` + `story-selection`; native **948 checks**, browser
  **923 checks** at 800px, **931 mobile checks** at 360×640, deterministic browser CSS (101,918
  bytes); gallery 24 native visual checks / 6 captures, 50 browser checks, 4/4 baselines.
