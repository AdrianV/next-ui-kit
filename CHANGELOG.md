# Changelog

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
