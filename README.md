# next-ui-kit (`nextui`)

A portable, composable business UI library for Coconut. One component source compiles for native Helder (`coconut-helder` + hxmc) and the browser (`coconut-vdom` + hxmc js-gen), with no backend `#if` in components.

The design is informed by [w2ui](https://github.com/vitmalina/w2ui)'s feature set and, for mobile-oriented controls, by [Framework7](https://framework7.io/docs/), but not by their JavaScript usage: components are typed Coconut Views with HXX markup, explicit state/callbacks, slots and typed descriptors instead of DOM strings or global widget registries. **0.2.0** is the current release (0.1.0 was the first tagged release); see [CHANGELOG.md](CHANGELOG.md) and the [0.1 parity report](docs/parity-report.md). Feature inventories: [docs/parity-w2ui.md](docs/parity-w2ui.md) and [docs/parity-framework7.md](docs/parity-framework7.md); conventions: [docs/design.md](docs/design.md); component catalog: [docs/components.md](docs/components.md); control chooser: [docs/selection-guide.md](docs/selection-guide.md); tokens: [docs/tokens.md](docs/tokens.md); accessibility audit: [docs/accessibility-audit.md](docs/accessibility-audit.md).

## Components

- **Primitives**: `Box`, `Stack`, `Surface`, `Card` (named `header`/`body`/`footer` slots), `Text`, `Heading`, `Icon`, `Divider`, `Spacer`, `ScrollArea`, `Button`, `IconButton`, `Link`.
- **Data**: `Column<T>`, `DataSource<T>`, `DataTable<T>`, `VirtualGrid<T>`, `GridState` — typed columns with formatters/renderers, sort/search/filter operators, paging, scroll-driven virtual scrolling (including measured virtual row detail), multi-select (checkbox mode, Shift range, Ctrl toggle, Ctrl+Shift delta, header visible-only select-all with indeterminate, opt-in keep selection), inline editing/change tracking, add/remove rows, cell range/copy/paste, CSV export, state save/restore, drag/keyboard column moving, resize, frozen columns, row detail and row reorder, plus remote loader contract with stale-response protection. `VirtualGrid<T>` is the embeddable read/select grid for lookups and custom compositions.
- **Layout**: `AppShell` (responsive sidebar drawer), `Layout`, `Pane`, `Splitter` (drag/keyboard resize, collapse, nested).
- **Overlays**: `Modal` (including `fullScreen` viewport dialogs), `Drawer`, `Sheet` (detents, drag/snap/dismiss, auto-height), `ActionSheet`, `Picker` (multi-column wheel), `Popover`, `Tooltip`, `Menu`, `Dropdown`, `ContextMenu`, plus the `OverlayController`/`OverlayHost` confirm/alert/prompt/toast stack.
- **Mobile selection controls**: `SearchBar`, `SmartSelect` (single/multiple, search, groups, Auto Popover/Sheet), `Stepper`, `SegmentedControl`, `Chip`; `LookupField` switches to a searchable Sheet below 720px.
- **Shell & navigation**: `AppShell` (header/sidebar/body/tabbar), `Navbar`, `Tabbar`, `Toolbar`, `Tabs`, `Sidebar`, `TreeNav`, `MenuBar`, `Breadcrumbs`, `Pagination`, `Timeline`, `Fab`, composable `Accordion` (body/title renderers), generic `List<T>` (custom rows, sections/sticky headers, inset, media avatars, sticky independently scrollable index rail, swipe actions with actions toggle, drag/keyboard reorder, empty/loading), and `VirtualList<T>` (scroll-driven, measured variable heights, sections with pinned sticky header overlay, end-reached, swipe/reorder, `CollectionHandle`).
- **Feedback & gestures**: `Alert`, `Badge`, `EmptyState`, `Progress`, `Skeleton`, `Spinner`, `PullToRefresh` (pointer pull + Refresh button/Enter/Space).
- **Collections**: `nextui.collections.ItemState`, `CollectionHandle` (including `selectedKeys`/`selectAllVisible`/`clearVisibleSelection`/`clearSelection`), `SelectionOps` (shared multi-select rules), `ListSection<T>` and `ListAction`; shared internal `VirtualWindow` for fixed/measured virtual windows.
- **Forms**: `Field`, `Form`, `FormState`/`ModelFormState`, `TextField`, `TextArea`, `Checkbox`, `Toggle`, `NumberField`, `MoneyField`, `PercentField`, `DateField`/`TimeField`/`DateTimeField` (portable calendar/time popover selection), `ColorField`, `Select`/`MultiSelect`/`ComboBox` (outside-click dismissal, full-width sizing; ComboBox panel slot + keyboard relay for custom content), `LookupField<T>` (composable grid/list lookup on `DataSource<T>` with local/remote search), `RadioGroup`, `Slider`, `FileField` (system file dialog on native, browser file picker), `HiddenField`; `Locale` (21 US/European presets: decimal/thousands separators, currency, date/time patterns, month/weekday names, first day, 12/24h pickers, format/parse helpers) and `Rules` validation (sync/async/cross-field). `NumberField`/`MoneyField`/`PercentField` format/parse with the locale's separators; `DateField`/`TimeField`/`DateTimeField` show and parse localized date/time text by default (or native inputs with `nativeInput`).
- **Feedback**: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- **Overlays**: `OverlayController` + `OverlayHost` (confirm/alert/prompt promises, toasts), `Modal`, `Drawer`, `Popover`, `Tooltip`, `Menu`/`MenuItem`, `Dropdown`, `ContextMenu`. Focus trap, focus return, Escape/back/backdrop dismissal and body scroll lock are built in.
- **Styling**: semantic CSS custom properties (light/dark/density), component CSS modules, typed scoped class names.
- **Portable platform capabilities** (`portable.Platform`): viewport, element rects, focus/active element, focusable tab order, scrollIntoView, scroll offsets/events, element size observation (`observeSize`), resize and focus-within subscriptions, dark/reduced-motion preferences, clipboard, scroll lock and back interception — implemented for native Helder and the browser.

## Usage

```haxe
import nextui.Space;
import nextui.Variant;
import nextui.primitives.Button;
import nextui.primitives.Stack;
import nextui.forms.TextField;

class Example extends coconut.ui.View {
	@:state var name = "";

	function render()
		<Stack gap={Space.Md} direction={Row}>
			<TextField id="name" value={name} onChange={v -> name = v} placeholder="Name" />
			<Button variant={Variant.Primary} onPress={save}>Save</Button>
		</Stack>;
}
```

Components use typed `enum abstract` values (`Variant`, `Size`, `Tone`, `Space`, `Direction`, `Align`, `Justify`, `TextVariant`, `HeadingLevel`, `IconName`, `ButtonType`, `TextInputType`). Inputs are controlled: pass `value`/`checked` and `onChange`; buttons expose `onPress`; pass app classes through `className` (structural classes are kept).

## Styling

All visuals come from `src/nextui/css/tokens.css`:

- `--nextui-color-*`, `--nextui-space-*`, `--nextui-radius-*`, `--nextui-font-*`, `--nextui-control-*`, `--nextui-focus-ring`, `--nextui-shadow-*`, `--nextui-z-*`.
- Override tokens to restyle the kit; no component source changes are needed.
- Light is the default. Dark follows `prefers-color-scheme: dark` unless `data-theme` is set on an ancestor; `data-theme="dark"` / `data-theme="light"` force a theme. `data-density="compact"` gives the desktop density while the default is comfortable/touch-sized.
- Component CSS lives in `src/nextui/css/components/*.module.css`. Structural selectors are single scoped classes plus `data-*` state attributes; application classes are added through `className`.

### CSS pipeline (`nextui.css.UiCss`)

`UiCss.load("nextui/css/components/button.module.css")` returns typed, scoped class names from the same `CssScope` implementation on both targets:

- **native (`target.name == "hxmc"`)**: delegates to Helder's `CssModule` (build-time registration and development swaps);
- **browser (`target.name == "js"`)**: generates the names type and writes one deterministic stylesheet after typing to `-D nextui.css.out=<path>` (default `nextui.css` in the working directory). There is no runtime stylesheet injection.

Loading any module also registers `tokens.css` and `base.css`. Scoped names hash the CSS path from the project root; set the same root on both lanes with `-D helder.root=<path>` (native) and `-D nextui.css.root=<path>` (browser). The kit's fixtures do this so builds are reproducible.

## Gallery

The gallery/story app lives in `tests/gallery` and reuses the shared kit fixture views:

- Stories: **Overview** (primitives, feedback, toolbar, confirm/toast/modal overlay demos), **Forms**, **Navigation**, **Data grid** (editable orders + 1,200-row paged dataset), **Lookups** (grid/list lookups, markup-composed lookup, remote lookup, Auto Sheet lookup, variable-height virtual list/grid), **Lists** (media/custom/grouped/index/swipe/reorder lists, embedded accordion, virtual sections with sticky headers and end-reached) and **Mobile** (sheet, action sheet, search bar, smart select single/multiple, stepper, segmented control, chips and wheel picker).
- Both backends: the native gallery is a real interactive Helder window (`helder.app.ui.UiWindow`) — run it with `node tests/scripts/run-gallery-native.mjs` (pass `--smoke` for a self-closing 12-frame check). Browser is served locally and driven by Chromium CDP at 1280×900, 768×900 and 390×844. Headless native visual captures come from the separate `tests/gallery/native-visual` (`Page` + `SoftCanvas`) project.
- Run `node tests/scripts/check-gallery.mjs`; it builds the native interactive app and visual lane plus the browser lane, runs the native `UiWindow` smoke when a display is available (19 checks, 22 frames), asserts 24 visual native checks / 6 captures and 50 browser checks (overlay/modal/toolbar/mobile drawer/story switching/virtual scroll/fixed columns/lookup story/lists story/selection story/mobile controls story/locale-aware inputs/ARIA/id audit), records perf samples, and compares screenshots against the committed baselines in `tests/gallery/baselines/`. Use `--update-baselines` after an intentional visual change. Reports and screenshots are written under `bin/gallery/`; see [tests/gallery/README.md](../tests/gallery/README.md) and [tests/gallery/baselines/README.md](../tests/gallery/baselines/README.md).

## Testing

The cross-backend fixture lives in the next-ui workspace:

```sh
node tests/scripts/check-kit.mjs
```

It builds the shared fixture for native and browser: 948 native checks and 923 browser checks at 800px, run again under a 360×640 mobile emulation (Chrome DevTools Protocol, 931 checks) covering responsive shell, toolbar overflow, sidebar drawer, grid fit, bottom-drawer and form fit, plus the parity fixes, 5,000-row virtual grid / fixed-column grid / column-drag fixtures, the phase 1 collections/lookup fixture (markup-composed lookup, grid/list `LookupField`, remote loading/stale/error, variable-height list/grid with row detail, `Platform.observeSize`, 360px popup fit) the phase 2 list/accordion fixture (media/custom rows, grouped index rail, sticky headers in a scroller, swipe actions (drag-follow partial/full/close gestures, no text selection), drag/keyboard reorder, empty/loading states, embedded accordion controls, virtual sections/additional sticky overlay/end-reached, virtual swipe/reorder) the phase 3/4 mobile fixture (SearchBar clear/submit/Escape, Sheet detent keys/drag/backdrop/dismiss/focus/scroll, ActionSheet keyboard selection, SmartSelect single/multiple search and Auto Popover/Sheet, LookupField Auto Sheet with search, Stepper bounds, SegmentedControl arrows, Chip select/remove, Picker drag/keyboard/wheel/snap and backdrop-drag guard, Navbar back/action, Tabbar badge/arrows/Enter, Fab click/Enter, Timeline items/tones/active, PullToRefresh pull/threshold/refresh/complete/keyboard and the full-screen Modal viewport/focus/Escape/Done) the input-i18n fixture (21-locale round-trips, en-US/de-DE reformatting, localized numeric/date/time typing and blur, German/English calendars and 24h/12h pickers, localized labels, invalid/ISO fallbacks and native date mode) and the selection fixture (List/VirtualList/VirtualGrid/DataTable non-checkbox and checkbox-mode clicks, Shift ranges, Ctrl toggles, Ctrl+Shift delta add/remove, Model B toggles, grid header select-all/deselect with hidden retention and indeterminate state, keep-selection off/on across filters/sorts/pages, hidden-anchor fallback, app select-all/clear, Shift+Arrow/Ctrl+Space/Ctrl+A/Escape keyboard and DataTable paging/filter/sort). The gallery lane adds 24 native visual checks / 6 captures, a 19-check interactive native window smoke (when a display exists) and 50 browser checks at 1280×900, 768×900 and 390×844. It asserts DOM structure, ARIA/state attributes, controlled input behavior, computed styles, tokens/themes/density, platform capabilities, feedback components, focus traps/return focus, Escape/back/backdrop dismissal, scroll lock, controller-driven confirm/alert/prompt flows, toasts, context menus, media/clipboard/resize, anchored popup flip/shift placement, locale format/parse, form validation (sync/async/cross-field), field controls, dirty/reset/submit, focus-first-error, coconut.data model binding, shell/layout/splitter, toolbar overflow/menus, tabs, tree navigation/filtering, menubar, breadcrumbs, pagination, accordion with embedded controls, media/grouped/swipe/reorder lists and scroll-driven virtual lists with sections, mobile controls (sheets, action sheet, smart select, picker, stepper, segmented, chips), locale-aware numeric/date/time inputs, plus multi-select semantics on all four collections, data-grid sorting/filtering/operators/paging/selection/editing/cell range/copy/paste/columns/state/CSV/row-detail/1,200-row paging/remote loader contract, 5,000-row virtual scrolling, fixed columns, drag/keyboard column moving, row add/delete, temporal pickers, file-dialog hooks, popover outside-click dismissal, select sizing and the Lookups/Lists/Selection/Mobile stories. It also checks deterministic browser CSS and compiles negative fixtures (misspelt class name, unsupported CSS with source location). Reports and screenshots are written under `bin/kit/`: native `native/screenshot.png` (1100×900, captured by painting the shared fixture through Helder `Page` + `SoftCanvas`), browser `browser/screenshot.png` (1100×900, CDP device metrics) and `browser/mobile.png` (360×640). Native style checks use Helder's computed-style cascade while interaction/geometry tests run against a native Helder `Page`.

### Data grid

`DataSource<T>` owns the local/remote pipeline and table state; `DataTable<T>` renders it:

```haxe
final columns = [
  new Column("id", "Order", (row:OrderRow) -> row.id, 90),
  new Column("amount", "Amount", (row:OrderRow) -> row.amount, 120)
];
columns[1].formatter = (value, row) -> Locale.English.formatMoney(cast value, null, 2);
final source = new DataSource(rows, columns, {rowKey: row -> row.id, pageSize: 20});
// <DataTable id="orders" source={source} selectionMode={SelectionMode.Multiple} editable={true} />
```

`Column` supports formatter/renderer, width/align, sortable/filterable/editable, frozen, filter operators and summary footer cells. `DataSource` supports single/multi sort, quick search, per-column filters with cycling operators, paging, scroll-driven virtualization (all filtered rows in the source, windowed DOM), single/multiple/checkbox selection, inline edits with `getChanges`/cancel/clear, `addRow`/`removeRows`/`removeSelected`, cell and range selection, row-detail expansion, column show/hide/resize/reorder, row reorder, `GridState` save/restore and CSV export. Passing a `loader` option switches to remote mode with request sequence stale-protection, loading and error state. `DataTable` adds grid keyboard navigation (arrows with minimal auto-scroll, Home/End, Ctrl+Home/End, Ctrl+Up/Down, PageUp/PageDown by visible rows or page, Ctrl+Left/Right column paging, Enter/F2 edit), the shared selection model (Single = selection follows focus; Multiple = checkbox mode toggles/keeps by default or plain click selects only without checkboxes, Ctrl/Cmd toggles, Shift replaces with the visible range, Ctrl/Cmd+Shift delta-toggles the range, header select-all/deselect acts on visible rows with indeterminate state, Space/Shift+Space/Ctrl+Space/Ctrl+A/Escape; cell ranges via Shift+navigation; keep selection is opt-in and defaults off), Ctrl/Cmd+C/V copy/paste, drag or arrow-key column moving, transform-pinned headers and frozen columns, `virtual`/`virtualHeight`/`rowHeight` windowing, and 1,200-row paged + 5,000-row virtual fixtures; the gallery grid story also demonstrates editable add/delete, read-only fixed columns and single/multiple selection. Headers/frozen columns are pinned with scroll-driven transforms rather than CSS table-cell sticky (which native Helder does not move vertically); virtual scrolling disables browser scroll anchoring so the window does not chase spacer heights. Column groups and tree/group rows remain planned slices.

### Gallery and stories

The 0.1 gallery is in [tests/gallery](../tests/gallery): `GalleryView` composes the shared `FormDemoView`, `NavigationDemoView` and `GridDemoView` with an `OverviewView`, an `AppShell` sidebar story list and an `OverlayHost`. The native build opens a real window (`UiWindow`) and runs the app loop; the browser build is the same source served as a page. It is the quickest way to see the kit assembled as an app on both backends. Visual references and the baseline workflow are in [tests/gallery/baselines/README.md](../tests/gallery/baselines/README.md).

### Layout and navigation

`AppShell` takes named `header`/`sidebar`/`body` slots and collapses the sidebar into a left `Drawer` below `breakpoint` (default 720px). `Splitter` takes `<first>`/`<second>` slots and is controlled through `ratio`/`onRatioChange` plus `collapsed`/`onCollapsedChange`; drag the separator or use arrow/Home/End/Enter keys. `Toolbar` uses `ToolbarItem` descriptors (including `separator()`, `spacer()` and menu items) and moves its actions into an overflow menu when the measured container is narrower than `overflowBelow`. `TreeNav` uses `TreeNode` descriptors with `expanded`/`onExpandedChange`, `selected`/`onSelect`; it supports keyboard tree navigation and filtering. `MenuBar`, `Breadcrumbs`, `Pagination`, `Accordion`, `List` and `VirtualList` all use typed descriptors and controlled state. `VirtualList` renders a window of `windowSize` rows from a controlled `start` (keyboard/button paging); scroll-offset-driven windowing is planned.

### Forms and validation

`FormState` owns observable values, errors and touched flags; `Form` renders the layout and attaches the root for focus-first-error. Create fields in order and bind controls with `value`/`onChange`:

```haxe
final form = new FormState(["name", "email"], ["name" => "", "email" => ""], [
  Rules.required("name", "Name is required"),
  Rules.email("email", "Enter a valid email"),
  Rules.custom("email", (value, ctx) -> ...) // cross-field via ctx.value("name")
]);
form.submit(values -> { /* valid */ }, () -> { /* errors shown; first error focused */ });
```

`Field` renders labels, hints and errors with ids `<fieldId>-hint` / `<fieldId>-error`; controls use the same id as the form field (so focus-first-error finds them) and reference the message ids through `aria-describedby`. `Rules.async` returns a `tink.core.Promise<Null<String>>`; submit waits for async rules. `ModelFormState` binds to a `coconut.data` model through explicit field readers/writers. `Locale` (21 US/European presets) formats/parses numbers, money, percent, dates and times; `NumberField`/`MoneyField`/`PercentField` and the temporal fields use it. `Select`, `MultiSelect` and `ComboBox` are keyboard-navigable listbox/combobox controls built on `Popover`; outside clicks close them and they fill their field width. `DateField`/`TimeField`/`DateTimeField` show and parse localized date/time text by default and add a portable localized calendar/time popover (`nativeInput` keeps the native input type and ISO value). `FileField` keeps the HTML file input plus a "Choose file" button; the browser button opens the file input dialog, while native apps use `helder.app.os.FileDialog` (Linux via xdg-desktop-portal, Windows IFileOpenDialog, macOS NSOpenPanel; single file).

### Overlays

Create one `OverlayController` per application and render one `<OverlayHost controller={...} />`; dialogs/toasts are explicit app state, not globals:

```haxe
final overlays = new OverlayController();
// <OverlayHost controller={overlays} />
overlays.confirm({title: "Delete?", message: "This cannot be undone."})
  .handle(outcome -> { /* true when confirmed, false on cancel/Escape/backdrop */ });
```

`Modal` and `Drawer` are declarative (`open`, `onClose`, named `body`/`footer` slots) with focus trap, focus return, Escape/back/backdrop dismissal and body scroll lock. `Popover` (`trigger` + `content` slots), `Dropdown`, `ContextMenu` and `Tooltip` measure viewport geometry and clamp/flip inside the viewport; `Tooltip` opens on hover and keyboard focus.
