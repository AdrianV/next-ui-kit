# w2ui feature parity checklist

Reference: [w2ui](https://github.com/vitmalina/w2ui) master (2.0 development line, MIT), reviewed for feature ideas only. No w2ui source or assets are used. Status values: **done** (phase-0 fixture covers it), **planned** (roadmap slice), **deferred** (not required initially).

## Widgets to next-ui components

| w2ui | next-ui component(s) | Status |
| --- | --- | --- |
| `w2layout` | `AppShell`/`Layout`, `Pane`, `Splitter` | planned (phase 3) |
| `w2toolbar` | `Toolbar` | planned (phase 3) |
| `w2tabs` | `Tabs` | planned (phase 3) |
| `w2sidebar` | `Sidebar`, `TreeNav` | planned (phase 3) |
| `w2form` | `Form`, `Field`, `FormGrid`/`FormSection`/`FormActions` | planned (phase 2) |
| `w2field` | `TextField`, `TextArea`, `PasswordField`, `NumberField`, `MoneyField`, `PercentField`, `DateField`, `TimeField`, `DateTimeField`, `ColorField`, `Select`, `MultiSelect`, `ComboBox`, `RadioGroup`, `Checkbox`, `Toggle`, `Slider`, `FileField`, `HiddenField` | `TextField`, `TextArea`, `Checkbox` **done**; `Toggle` **done** (switch); rest planned (phase 2) |
| `w2grid` | `DataTable<T>`, `DataSource<T>`, `Column<T>`, `Pagination`, `Toolbar` composition | planned (phase 4) |
| `w2popup` | `OverlayHost`/`OverlayController`, `Modal`, `Drawer`, `Popover`, `Menu`, `Dropdown`, `ContextMenu`, `Tooltip`, `Toast`; confirm/alert/prompt through the controller | **done** (loading/progress dialog, multi-dialog ordering fixture planned) |
| `w2tooltip` | `Tooltip`, `Popover` | **done** (hover and focus activation) |
| `w2utils` | `Format`, `Parse`, `I18n`, `Validation`, clipboard/export helpers | i18n/format planned (phase 2); clipboard/export in phase 1/4 |

## Fields (`w2field` types / behaviors)

| Feature | Status |
| --- | --- |
| text, textarea | **done** (controlled value, disabled, readonly, invalid, size, placeholder) |
| checkbox | **done** (controlled checked, label children, disabled) |
| toggle/switch | **done** (role=switch, controlled, disabled, label children/aria) |
| password, email, search, tel, url | **done** through `TextField` `TextInputType` |
| int, float, money/currency, percent | planned (phase 2; locale-aware format/parse) |
| date, time, datetime (calendar/time popover) | planned (phase 2, needs overlay/geometry phase 1) |
| color (palette + hex) | planned (phase 2) |
| list, combo, enum (single/multi select, searchable) | planned (phase 2) |
| file field (platform file picker) | planned (phase 2; needs portable file capability) |
| radio group, slider, hidden | planned (phase 2) |
| formats/masks | planned (phase 2) |

## Form (`w2form`) features

| Feature | Status |
| --- | --- |
| field labels, hints, errors, required markers | planned (phase 2) |
| layout: columns, sections, label position, action bar | planned (phase 2) |
| validation (required/min/max/pattern/custom, async, cross-field) | planned (phase 2) |
| dirty tracking, `getChanges`, reset | planned (phase 2) |
| async submit, lock/disabled state, error summary, focus first error | planned (phase 2) |
| coconut.data model binding; schema-driven generation as later sugar | planned (phase 2) |
| tabs/groups inside a form | planned (phase 2/3) |

## Data grid (`w2grid`) features

Phase 4 core (first slice):

| Feature | Status |
| --- | --- |
| typed columns: accessor, header, width, align, hidden, cell renderer/formatter | planned |
| row rendering, empty/loading/error states, stable keys | planned |
| single/multi-column sorting | planned |
| quick search, per-column filters and operators | planned |
| paging | planned |
| row selection (single/multi/checkbox) | planned |
| data source: local sort/filter/page and explicit remote contract, stale-request protection | planned |
| inline editing, commit/cancel, change tracking | planned (second slice) |

Advanced parity slices:

| Feature | Status |
| --- | --- |
| column show/hide / column menu | planned |
| column resize, reorder, frozen columns, column groups | planned |
| expandable rows, tree rows, grouping | planned |
| summary/footer | planned |
| cell/range selection | planned |
| keyboard cell navigation (ARIA grid pattern) | planned |
| copy/paste, CSV export | planned |
| state save/restore (column layout, sort, search, page) | planned |
| row reorder | planned |
| virtualization for large row sets | planned |

## Layout (`w2layout`)

| Feature | Status |
| --- | --- |
| resize, collapse, min/max sizes | planned (phase 3) |
| nested layouts | planned (phase 3) |
| show/hide/toggle, resize to fit | planned (phase 3) |
| responsive collapse: sidebar/panel to drawer | planned (phase 3) |
| toolbar/tabs per pane | planned (phase 3) |

## Toolbar (`w2toolbar`)

| Feature | Status |
| --- | --- |
| buttons, toggles/checks, icons + labels, disabled | planned |
| separators, spacers, right-aligned items, custom content | planned |
| menus/dropdowns | planned |
| overflow into a menu on narrow containers | planned |
| keyboard navigation/focus, tooltips | planned |

## Tabs (`w2tabs`)

| Feature | Status |
| --- | --- |
| add/remove/active, disabled, scrollable overflow | planned |
| close buttons, close callback | planned |
| tooltips, icons | planned |
| reorder/drag | planned (later slice) |

## Sidebar / tree (`w2sidebar`)

| Feature | Status |
| --- | --- |
| nested nodes, expand/collapse, expand/collapse all | planned |
| selection, keyboard navigation | planned |
| icons/badges, counts, disabled nodes | planned |
| search/filter, hide/show, lazy children | planned |
| context menu | planned |
| flat mode, sorting, drag reorder | planned (later slice) |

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
| viewport resize subscription | **done** (`onResize`; used by anchored overlays) |
| dark scheme / reduced motion preferences | **done** (`darkScheme`, `reducedMotion`) |
| clipboard read/write | **done** (native document host memory clipboard; browser `navigator.clipboard` with fallback) |
| scroll lock | **done** (nested count; restores prior body style/overflow) |
| back interception | **done** (native Helders `App.onBack`/`backDepth`; browser history entry + `popstate`) |
| focus-within subscription | **done** (`focusin`/`focusout`; used by `Tooltip`) |
| file picker | deferred to phase 2 (`FileField`): native needs a Helders window dialog, browser a File input; the capability shape belongs with the field API |

## Utilities (`w2utils`) and base concepts

| Feature | Status |
| --- | --- |
| number/currency/date/time format and parse; locale bundles | planned (phase 2) |
| i18n messages and locale provider | planned (phase 2) |
| validation rules | planned (phase 2) |
| event hooks | replaced by typed attributes/callbacks; controlled components **done** for phase 0 |
| imperative widget methods (`refresh`, `set`, ...) | replaced by reactive props plus typed handles; no global registry |
| server URL/AJAX protocol | explicitly not provided; use an explicit `DataSource` / callbacks |
| JSON widget configuration | replaced by typed descriptors; composition preferred |

## Delivered surface (phase 0 + phase 1 core)

- Primitives: `Box`, `Stack` (direction/gap/align/justify/wrap), `Surface`, `Card` (named `header`/`body`/`footer` slots), `Text` (body/caption/label, tones), `Heading` (h1-h4), `Icon` (built-in SVG registry), `Divider`, `Spacer`, `ScrollArea`, `Button` (variants, sizes, disabled, press), `IconButton` (accessible label), `Link`.
- Forms: `TextField` (text/password/email/search/tel/url, placeholder, disabled, readonly, invalid, size), `TextArea`, `Checkbox` (controlled + label children), `Toggle` (role=switch).
- Feedback: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- Overlays: `OverlayController`/`OverlayHost` (confirm/alert/prompt promises, toasts), `Modal`, `Drawer`, `Popover`, `Tooltip`, `Menu`/`MenuItem`, `Dropdown`, `ContextMenu`; focus trap/return focus, Escape/back/backdrop, scroll lock, viewport-clamped anchor and pointer placement.
- Portable platform capabilities (`portable.Platform`): viewport, element rects, focus/active element, focusable tab order, `scrollIntoView`, resize and focus-within subscriptions, dark/reduced-motion preferences, clipboard, scroll lock and back interception; native uses the Helder document host/App, browser uses the DOM/history.
- Design tokens: light/dark/system, explicit `data-theme`, `data-density="compact"`, component tokens, z-index tokens.
- Fixture coverage: native 187 checks and an 1100×900 native `Page`/`SoftCanvas` screenshot; browser 185 checks at 800px and again at a 360×640 mobile emulation (CDP) covering bottom-drawer fit, with 1100×900 desktop and 360×640 mobile screenshots; computed styles, controlled interactions, focus/keyboard/Escape/back, scroll lock, overlay promise flows, context menus, anchor flip/shift geometry, clipboard/media/resize, additive classes, deterministic browser CSS, negative compile checks (typed class name, unsupported CSS).
