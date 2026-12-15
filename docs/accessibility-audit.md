# Accessibility audit — 0.1

Scope: the 0.1 component surface, audited from source, the shared kit fixture (native, browser
desktop and 360px mobile; 462/453/450 checks) and the gallery/story app (1280×900, 768×900 and
390×844; 12 native visual, 7 interactive native window and 30 browser checks). The audit is assertion-based rather than an axe scan:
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
| Select / MultiSelect / ComboBox | Trigger `aria-haspopup="listbox"`/`aria-expanded`, listbox `role=listbox`, options `role=option` + `aria-selected` | Arrows, Home/End, Enter/Space, Escape; trigger focus restored | Kit form and combobox tests | Popup panel is not in the tab order |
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
| Tooltip | Panel `role=tooltip`; trigger hover/focus/Escape | Hover/focus show, Escape hide | Kit feedback/overlay tests | Trigger `aria-describedby` is not auto-wired on arbitrary children; pass `aria-label` or wire it in app code — follow-up |
| Toast | `role=status`, labelled dismiss button | Dismiss button; auto-dismiss timer | Kit + gallery toast tests | `duration: 0` keeps a toast until dismissed |
| DataTable | `role=grid`, `aria-label`, `aria-rowcount`/`aria-colcount`, `scope=col` headers, `aria-sort`, `role=gridcell`, `aria-selected`, button labels, filter/operator labels | Arrow/Home/End cell navigation; Enter/F2 edit; Escape cancel; Tab reaches controls; range/copy/paste | Kit grid tests (desktop + mobile), gallery data story | Row count is the filtered total; keyboard editing is limited to editable columns |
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

## Known gaps / follow-ups

1. **Tooltip trigger association**: arbitrary child triggers are not automatically wired with
   `aria-describedby`; a `Tooltip` wrapper that clones/annotates the trigger is future work.
2. **TreeNav roving tabindex**: all visible treeitems are tabbable; keep one tab stop and move
   with arrows for strict tree-pattern conformance.
3. **Modal/Drawer accessible description**: callers should supply a labelled title (`aria-label`
   is wired from `title`); a dedicated `aria-describedby` link to body content is not automatic.
4. **DataTable filter/operator controls** are reachable by Tab and labelled, but the arrow-key
   cell grid does not include filter-row controls in its roving model.
5. **Automated axe/WCAG conformance audit** and screen-reader passes on real hardware are not part
   of the fixture gate; run axe-core against the gallery HTML before a public release if required.
6. **Native file picker** (browser-only `FileField`) and custom calendar popovers remain open
   platform/component gaps; native date/time inputs use the platform controls, which provide
   their own accessibility.
