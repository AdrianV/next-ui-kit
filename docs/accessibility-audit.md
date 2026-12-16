# Accessibility audit — 0.1

Scope: the 0.1 component surface, audited from source, the shared kit fixture (native, browser
desktop and 360px mobile; 561/550/547 checks) and the gallery/story app (1280×900, 768×900 and
390×844; 12 native visual, 19 interactive native window and 40 browser checks). The audit is assertion-based rather than an axe scan:
roles, accessible names, controlled state, keyboard paths, focus trap/return, focus-visible
styles and reduced motion are exercised directly.

## Summary

- No unnamed buttons in the kit or gallery fixtures; no duplicate ids.
- Dialogs/drawers/popovers/menus trap or restore focus; Escape/back/backdrop dismissal is tested
  on both backends; body scroll is locked while modal overlays are open.
- Every interactive composite has a keyboard path: buttons/inputs (native), Tabs (arrows/Home/
  End/Delete), TreeNav (arrows/Home/End/Enter/Space/typeahead/filter), MenuBar/Menu (arrows/
  Escape/Enter), Toolbar (arrows/Enter/Escape), Accordion (arrows/Home/End), List (arrows/Enter),
  VirtualList (PageUp/PageDown/Home/End), DataTable (arrows/Home/End/Enter/F2/Ctrl+C/V, Escape
  cancels edits), Splitter (arrows/Home/End/Enter), Modal/Drawer (Tab trap, Escape).
- Focus is visible via the shared `--nextui-focus-ring` token; inputs/selects/buttons expose
  disabled and invalid state; `aria-describedby` links hints and errors to fields.
- `prefers-reduced-motion: reduce` disables the spinner animation. The gallery visual captures
  emulate reduced motion so baselines are stable.

## Component matrix

| Area | Semantics / labels | Keyboard / focus | Fixture coverage | Notes |
| --- | --- | --- | --- | --- |
| Primitive buttons/links | `<button>`, labels from children/`aria-label`; disabled state | Native button activation; focus ring | Kit + gallery buttons all named; disabled button tested | Icon-only controls use `IconButton` with required `label` → `aria-label` |
| Form fields | `<label for>`, `aria-describedby` hint/error, `aria-invalid`, `required`, `role=alert` errors | Native input editing; focus-first-error; Enter submits | Kit forms: every field control, validation sync/async/cross-field, error focus | Error ids are `<fieldId>-error` |
| Temporal fields | Input keeps date/time/datetime-local semantics; picker button `aria-haspopup="dialog"`/`aria-expanded`/`aria-controls`, day/hour/minute buttons with labels and `aria-pressed`, panel `role="dialog"` | Picker focuses selected/first day or hour; Tab through buttons; Escape and outside click close; native input typing remains | Kit pickers: date/month nav/day, time hour/minute, datetime apply, outside click; gallery visual | Day buttons are labelled by ISO date; keyboard arrow grid inside the calendar is not implemented (buttons/tab + native input remain the keyboard path) |
| File fields | `<input type=file>` with label/accept/aria; "Choose file" button | Browser opens file input; native opens system dialog; change/selection updates names | Kit file browse (browser click hook, native `testFilePick` hook), gallery | Native `FileDialog` is single-file; Linux needs xdg-desktop-portal |
| Select / MultiSelect / ComboBox | Trigger `aria-haspopup="listbox"`/`aria-expanded`, listbox `role=listbox`, options `role=option` + `aria-selected`; full-width trigger/input | Arrows, Home/End, Enter/Space, Escape; outside click closes; trigger focus restored unless focus moved elsewhere | Kit form and combobox tests including outside click and sizing parity | Popup panel is not in the tab order |
| Toggle / Checkbox / RadioGroup | Native checkbox/radio or `role=switch` + `aria-checked`; group label | Space/Enter/arrow keys | Kit forms | |
| Tabs | `role=tablist`, `role=tab`, `aria-selected`, `aria-controls`, close button label | Roving `tabIndex`; arrows/Home/End; close restores focus | Kit nav tests | |
| TreeNav | `role=tree`, `role=treeitem`, `aria-level`/`expanded`/`selected`; search input labelled | Arrows/Home/End/Enter; filter; Escape closes mobile drawer | Kit nav tests (desktop + mobile drawer) | All rows currently `tabIndex=0`; roving single tab stop is a follow-up |
| MenuBar / Menu | `role=menubar`/`menuitem`, `aria-haspopup`, `aria-expanded`, `role=menu`/`menuitem` | Arrows, Enter/Space, Escape restores trigger focus | Kit nav tests | |
| Toolbar | `role=toolbar`, `aria-label`; overflow button `aria-haspopup`/`aria-expanded` | Arrows, Enter, Escape; overflow menu focus | Kit desktop + mobile overflow tests | |
| Breadcrumbs | `<nav aria-label="Breadcrumb">`, current item `aria-current="page"` | Links/buttons focusable | Kit nav tests | |
| Pagination | `<nav aria-label="Pagination">`, current `aria-current="page"`; prev/next labels | Buttons; disabled boundary states | Kit + grid tests | |
| Accordion | Trigger `aria-expanded`/`aria-controls`; panel `role=region` labelled by trigger | Arrows/Home/End, Enter/Space | Kit nav tests | |
| List / VirtualList | `role=listbox`/`option` + `aria-selected`; VirtualList `role=list` + `role=listitem` + `aria-posinset`/`setsize` | Arrows/Enter; VirtualList PageUp/PageDown/Home/End | Kit nav tests | VirtualList is a controlled window (scroll-driven windowing planned) |
| AppShell / Sidebar | `<header>`, `<aside>`, `<main>` landmarks; mobile toggle `aria-label`, `aria-expanded`; drawer `role=dialog` + `aria-modal` | Drawer focus trap/Escape/back, toggle focus restored | Kit + gallery mobile tests | |
| Splitter | Separator `role=separator`, `aria-valuenow/min/max`, `aria-orientation`; collapse button label | Arrows/Home/End/Enter | Kit layout tests | |
| Modal | `role=dialog`, `aria-modal`, `aria-label`, labelled close button | Initial focus, Tab trap, Escape/back/backdrop, focus return | Kit overlay + gallery modal tests | |
| Drawer | Same dialog semantics, `data-side`; backdrop click close | Focus trap, Escape/back, scroll lock | Kit bottom/left drawer tests, gallery mobile | |
| Popover / Dropdown / ContextMenu | Trigger `aria-haspopup`/`aria-expanded`; panel role; menu roles for menu content | Focus into panel, Escape restore, viewport flip/shift | Kit overlay tests | |
| Tooltip | Panel `role=tooltip`; trigger hover/focus/Escape | Hover/focus show, Escape hide; outside click closes | Kit feedback/overlay tests | Trigger `aria-describedby` is not auto-wired on arbitrary children; pass `aria-label` or wire it in app code — follow-up |
| Toast | `role=status`, labelled dismiss button | Dismiss button; auto-dismiss timer | Kit + gallery toast tests | `duration: 0` keeps a toast until dismissed |
| DataTable | `role=grid`, `aria-label`, `aria-rowcount`/`aria-colcount`, `scope=col` headers, `aria-sort`, `role=gridcell`, `aria-selected`, button labels, filter/operator labels, column move handle label ("Move column X", arrow keys), frozen headers/cells; roving `tabIndex` (active cell 0, others -1; first cell 0 when no active cell) | Arrows with minimal auto-scroll and paged-boundary page turns; Home/End; Ctrl+Home/End; Ctrl+Up/Down; PageUp/PageDown; Ctrl+Left/Right column paging; Shift+arrows/Home/End/PageUp/PageDown extend range; Space/Shift+Space row selection; Ctrl+A; Enter/F2 edit; Escape cancel; Tab reaches controls; range/copy/paste; column move handle ArrowLeft/ArrowRight; virtual grid scrolls with keyboard/wheel | Kit grid tests (desktop + mobile) including 5,000-row virtual grid, fixed columns, drag/keyboard column moving, read-only, add/delete, modifier selection and all navigation keys; gallery data story + interactive native scroll | Row count is the filtered total; virtual + row detail falls back to non-virtual; drag handle has no drag-and-drop ARIA beyond keyboard moving; single selection follows focus, multiple selection is explicit; touch range selection/long-press and additive keyboard ranges are not implemented |
| Feedback | `role=alert` (Alert), `role=status` (Spinner), `role=progressbar` with values; Skeleton `aria-hidden` | N/A | Kit feedback + gallery smoke | EmptyState is presentational with optional action |

## Fixes made during this audit

- `Spinner` now respects `prefers-reduced-motion: reduce`; gallery captures emulate the
  preference, making visual baselines deterministic.
- `DataTable` exposes `aria-rowcount` (filtered total) and `aria-colcount` (data columns).
- `Breadcrumbs` no longer duplicates its structural class on `<nav>`/`<ol>`; the list class and
  application `className` are merged on `<ol>`.
- The gallery caught a fixture id collision between a toolbar item and a modal (`gallery-modal`);
  ids are unique and the gallery audit asserts no duplicate ids.
- `Toolbar` overflow item ids are the item id (no unused `inMenu` suffix path).
- Temporal pickers use dialog/button semantics with labelled day/hour/minute buttons, focus the
  selected control on open, and close on Escape/outside click; file fields gained a labelled
  "Choose file" button and native dialog path; popovers gained outside-click dismissal for
  select/multiselect/combobox/tooltip/menu/dropdown.
- `DataTable` virtual scrolling reports the full filtered row count in `aria-rowcount` while
  rendering only the window; column move handles are labelled buttons with keyboard support.
- Grid keyboard and selection model: one roving tab stop, full navigation/auto-scroll, Shift range
  extension, Space/Shift+Space row selection, Ctrl+A filtered select-all, and mouse modifiers
  (Ctrl/Cmd toggles, Shift ranges, Ctrl/Cmd+Shift additive ranges). Documented in
  [components.md](components.md#grid-keyboard-and-selection-model).
- Virtual headers/filter rows and frozen/action columns are pinned with transforms driven by
  `scrollTop`/`scrollLeft`; this keeps them in view on native Helder (sticky table cells do not move
  vertically) and the browser, and the interactive native smoke asserts the header/frozen geometry
  after real scrolls.

## Known gaps / follow-ups

1. **Tooltip trigger association**: arbitrary child triggers are not automatically wired with
   `aria-describedby`; a `Tooltip` wrapper that clones/annotates the trigger is future work.
2. **Temporal calendar keyboard grid**: arrow-key day navigation inside the picker is not
   implemented; the picker provides Tab-able buttons and the native input remains editable.
3. **TreeNav roving tabindex**: all visible treeitems are tabbable; keep one tab stop and move
   with arrows for strict tree-pattern conformance.
4. **Modal/Drawer accessible description**: callers should supply a labelled title (`aria-label`
   is wired from `title`); a dedicated `aria-describedby` link to body content is not automatic.
5. **DataTable filter/operator controls** are reachable by Tab and labelled, but the arrow-key
   cell grid does not include filter-row controls in its roving model.
6. **Automated axe/WCAG conformance audit** and screen-reader passes on real hardware are not part
   of the fixture gate; run axe-core against the gallery HTML before a public release if required.
7. **Native file picker on Linux** depends on xdg-desktop-portal; native multiple-file selection
   remains browser-only.
