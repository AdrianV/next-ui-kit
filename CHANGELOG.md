# Changelog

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
