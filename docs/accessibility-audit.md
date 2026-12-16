# Accessibility audit — 0.1 + phases 1-4 (0.2.0)

Scope: the 0.1 component surface plus the phase 1 collections/lookup additions, audited from source,
the shared kit fixture (native, browser desktop and 360px mobile; see the kit report for the
current check counts) and the gallery/story app (1280×900, 768×900 and 390×844; see the gallery
report for the current counts). The audit is assertion-based rather than an axe scan: roles,
accessible names, controlled state, keyboard paths, focus trap/return, focus-visible styles and
reduced motion are exercised directly.

## Summary

- No unnamed buttons in the kit or gallery fixtures; no duplicate ids.
- Dialogs/drawers/popovers/menus trap or restore focus; Escape/back/backdrop dismissal is tested
  on both backends; body scroll is locked while modal overlays are open.
- Every interactive composite has a keyboard path: buttons/inputs (native), Tabs (arrows/Home/
  End/Delete), TreeNav (arrows/Home/End/Enter/Space/typeahead/filter), MenuBar/Menu (arrows/
  Escape/Enter), Toolbar (arrows/Enter/Escape), Accordion (arrows/Home/End), List/VirtualList
  (arrows skip section headers; Home/End, measured PageUp/PageDown; Enter selects/activates;
  Space toggles; reorder handle ArrowUp/Down; Escape closes an open swipe action tray), VirtualGrid
  (ArrowUp/Down, PageUp/PageDown, Home/End, Enter/Space), LookupField/ComboBox (focus stays in the
  input; arrows/Home/End/PageUp/PageDown/Enter/Escape drive the active row through
  `aria-activedescendant`), DataTable (arrows/Home/End/Enter/F2/Ctrl+C/V, Escape cancels edits),
  Splitter (arrows/Home/End/Enter), Modal/Drawer/Sheet (Tab trap, Escape), ActionSheet
  (ArrowUp/Down/Home/End, Enter/Space), Picker columns (ArrowUp/Down/Home/End and wheel/trackpad),
  SmartSelect (SearchBar typing, List arrows/Enter, Escape), Stepper (ArrowUp/Down/Home/End),
  SegmentedControl (arrows/Home/End, Enter/Space), Chip (button/Space; remove button), Navbar
  (back button Enter/Space), Tabbar (arrows/Home/End select + focus, Enter/Space), Fab
  (Enter/Space) and PullToRefresh (Refresh button Enter/Space; pull-down pointer path).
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
| Select / MultiSelect / ComboBox | Trigger `aria-haspopup`/`aria-expanded`; built-in listbox `role=listbox`, options `role=option` + `aria-selected`; full-width trigger/input. ComboBox (`role=combobox`, `aria-autocomplete=list`, `aria-controls`, `aria-activedescendant`) can host a custom `panel` slot with `hasPopup="grid"` | Arrows, Home/End, PageUp/PageDown, Enter/Space, Escape; Tab closes; outside click closes; trigger focus restored unless focus moved elsewhere. ComboBox keeps focus in the input and exposes the active option/row with `aria-activedescendant` | Kit form and combobox tests including filtering, selection, outside click, sizing, active-descendant; markup lookup and LookupField tests | Popup panel is not in the tab order. ComboBox's keyboard model changed from moving focus into options to input-focus + `aria-activedescendant` |
| LookupField / Lookup panel | Input `role=combobox`, `aria-haspopup="grid"`/`"listbox"` (or `"dialog"` in Sheet mode), `aria-expanded`, `aria-controls`, `aria-activedescendant` pointing at the active row/item; `VirtualGrid`/`VirtualList` inside the popup or Sheet; loading/no-match/error `role=status`/`role=alert`; Sheet contains a labelled SearchBar whose `aria-controls` targets the grid/list and `aria-activedescendant` follows the active row | Popover: focus remains in the input; arrows/Page keys/Home/End move the active row, Enter selects, Escape closes and returns/keeps focus, outside click closes, clear button empties the value. Sheet: Sheet focus trap/restore; search ArrowDown/Up/Enter relays to the collection; the grid/list is focusable for its own arrow/Enter model; Escape/backdrop closes | Kit grid lookup, list lookup, remote loading/stale/error, markup-composed lookup and Auto Sheet tests (wide + 360px), plus forced-popover mobile fit | Single-select only; Auto switches to a Sheet below 720px (`presentation={Presentation.Popover}` forces anchored); custom panel keyboard relay is wired through the composer's `CollectionHandle` callbacks |
| SearchBar | `role=searchbox` input with `aria-label`, optional `aria-controls`/`aria-activedescendant`; clear button labelled "Clear search" | Native input editing; Enter submits (`onSubmit`); Escape/clear empties and keeps focus | Kit SearchBar tests (value, clear, Enter, Escape) and SmartSelect/Lookup Sheet usage | Search field inside SmartSelect/Lookup Sheet relays to the collection |
| SmartSelect | Trigger `role=combobox`, `aria-haspopup=listbox` (Popover) or `dialog` (Sheet), `aria-expanded`/`aria-controls`; options are `List` rows `role=option` + `aria-selected`; multiple shows a check glyph (aria-hidden), Done button; optional SearchBar | Trigger ArrowDown/Up/Enter/Space opens; Popover focuses SearchBar/first option; Sheet focuses SearchBar; List handles arrows/Home/End/Enter/Space; Escape/outside/backdrop closes; trigger focus restored; disabled options skipped by List `isItemDisabled` | Kit SmartSelect single (search + groups) and multiple (toggle, search, Done) tests in both Popover (wide) and Sheet (360px) modes | Done closes multiple; no "select all" or free-text create |
| Stepper | `input type=number` with min/max/step, `aria-label`, `aria-invalid`; minus/plus buttons labelled "Decrease"/"Increase" | Typed value clamps to min/max; ArrowUp/Down step, Home/End jump to bounds; buttons disable at bounds | Kit stepper value/bounds/keyboard tests | No long-press repeat |
| SegmentedControl | `role=radiogroup` + `aria-label`; options `role=radio` + `aria-checked`; roving `tabIndex` | Click/Space/Enter select; ArrowLeft/Right/Up/Down, Home/End move focus and selection; disabled options skipped | Kit segmented click/arrow/Home/End tests | Single selection only |
| Chip | Selectable chip is a button with `aria-pressed`; removable chip has a labelled remove button (`Remove …`) that stops propagation | Native button activation; remove button reachable independently | Kit chip select/remove tests | Non-selectable chips are presentational spans; disabled chips are inert |
| Sheet | `role=dialog`, `aria-modal="true"`, `aria-label`; grabber `role=button` labelled "Resize sheet"; body/footer focus trap; `data-detent`/`data-dragging`; backdrop `{id}-backdrop` dismisses only on a press that starts and ends on the backdrop; close button labelled "Close" | Initial focus first body/footer control; Tab trap; Escape/back/backdrop close; grabber ArrowUp/Down/Home/End changes detent; drag down past half dismisses; focus returned to the opener; scroll locked | Kit Sheet detent keyboard/drag/backdrop/dismiss/focus/scroll tests; gallery Mobile story | Height snap animates unless reduced motion or dragging; auto-height sheets snap back after an incomplete drag |
| ActionSheet | Sheet dialog semantics; menu `role=menu` labelled; rows `role=menuitem`, disabled rows native `disabled`; cancel button | Focus first row; ArrowUp/Down/Home/End skip disabled; Enter/Space activate; Escape/backdrop/cancel close; trigger focus restored | Kit action sheet keyboard selection, disabled skip, Escape and Cancel tests | Choosing closes the sheet |
| Picker | Sheet dialog with one `role=listbox` per column (`aria-label` from PickerColumn.label); rows `role=option` + `aria-selected`; Done button | Focus first column; ArrowUp/Down/Home/End change the column; mouse wheel/trackpad moves a row per notch (accumulated for smooth deltas, ends clamped); pointer drag follows and snaps to the nearest row; Done closes; Escape/backdrop close; focus restored | Kit picker keyboard, wheel/trackpad, drag-follow/snap, release-over-backdrop guard, second column and Done/focus tests | Fixed 40px row height and all items rendered per column (intended for short option lists); no looping wrap; wheel is consumed by a column so the underlying scroll region does not move |
| Toggle / Checkbox / RadioGroup | Native checkbox/radio or `role=switch` + `aria-checked`; group label | Space/Enter/arrow keys | Kit forms | |
| Tabs | `role=tablist`, `role=tab`, `aria-selected`, `aria-controls`, close button label | Roving `tabIndex`; arrows/Home/End; close restores focus | Kit nav tests | |
| TreeNav | `role=tree`, `role=treeitem`, `aria-level`/`expanded`/`selected`; search input labelled | Arrows/Home/End/Enter; filter; Escape closes mobile drawer | Kit nav tests (desktop + mobile drawer) | All rows currently `tabIndex=0`; roving single tab stop is a follow-up |
| MenuBar / Menu | `role=menubar`/`menuitem`, `aria-haspopup`, `aria-expanded`, `role=menu`/`menuitem` | Arrows, Enter/Space, Escape restores trigger focus | Kit nav tests | |
| Toolbar | `role=toolbar`, `aria-label`; overflow button `aria-haspopup`/`aria-expanded` | Arrows, Enter, Escape; overflow menu focus | Kit desktop + mobile overflow tests | |
| Breadcrumbs | `<nav aria-label="Breadcrumb">`, current item `aria-current="page"` | Links/buttons focusable | Kit nav tests | |
| Pagination | `<nav aria-label="Pagination">`, current `aria-current="page"`; prev/next labels | Buttons; disabled boundary states | Kit + grid tests | |
| Accordion | Trigger `aria-expanded`/`aria-controls`; panel `role=region` labelled by trigger; `render` body and `renderTitle` inline content | Arrows/Home/End, Enter/Space; embedded inputs/buttons keep their own keyboard path and do not toggle the section | Kit nav tests + ListDemoView embedded TextField/Button and custom title tests | `renderTitle` is inline content, not a second interactive region |
| List | `role=listbox`/`option`, `aria-selected`, `aria-disabled`; section headers `role=presentation` with items in `role=group` + `aria-labelledby`; index rail buttons labelled "Jump to …" in a sticky `role=navigation` rail that stays pinned to the scroll viewport and scrolls independently (focused shortcuts scroll into view); swipe actions toggle `aria-expanded` and revealed actions are buttons; reorder handle labelled "Reorder …"; swipeable rows use `user-select: none` and `touch-action: pan-y` so a mouse drag does not start text selection | Arrow/Home/End move DOM focus over options only (headers/index skipped); Enter selects+activates, Space selects/toggles; swipe actions toggle is a button (Tab reaches revealed actions), Escape closes the tray; reorder handle ArrowUp/Down; content follows pointer drag and snaps only at full-swipe (open) / half-swipe (close), with reduced-motion transitions disabled | Kit media/custom/grouped-index/swipe/reorder/empty-loading list tests, 360px fit; gallery Lists story | Reorder is flat-list only; swipe gestures are pointer/mouse-driven while the actions toggle is the keyboard/touch-safe alternative; headers sticky within a scrolling ancestor |
| VirtualList | `role=list` (default) or `role=listbox`; rows `role=listitem`/`option`, `aria-posinset`/`aria-setsize` across sections, `data-active`/`data-selected`, optional `aria-activedescendant`; custom rows via `renderItem` receive `ItemState`; section headers `role=presentation`, sticky overlay `aria-hidden` | Arrows, measured PageUp/PageDown, Home/End skip headers, Enter activate; Space toggles selection; `scrollToKey(sectionId)`; `onEndReached` fires once per end approach; swipe toggle/actions and reorder handle have the same keyboard paths as List; `CollectionHandle` for external focus owners | Kit 300-row variable list, 48-row grouped variable list (sticky overlay, end-reached, click/Enter/Space, Home/End), flat virtual swipe/reorder and mobile tests; gallery Lists story | Sticky header is a single pinned overlay; appending rows keeps scroll, replacing/reordering resets; reorder flat-list only; swipe gestures pointer/mouse-driven with toggle alternative |
| VirtualGrid | `role=grid`, `aria-label`, `aria-rowcount`/`aria-colcount`, header/row/cell roles, `aria-selected`, `aria-expanded` on row-detail buttons, `aria-activedescendant`; optional selection checkboxes | Arrows/PageUp/PageDown/Home/End move the active row, Enter activates, Space toggles selection; header pinned while scrolling; `CollectionHandle` for ComboBox/LookupField | Kit variable-height grid (300 rows, row detail, selection, activation, keyboard, scroll-to-row, pinned header) and lookup tests | Row-level keyboard model (no cell-range/copy/edit); full cell model stays in DataTable |
| AppShell / Sidebar | `<header>`, `<aside>`, `<main>` landmarks; mobile toggle `aria-label`, `aria-expanded`; drawer `role=dialog` + `aria-modal` | Drawer focus trap/Escape/back, toggle focus restored | Kit + gallery mobile tests | |
| Splitter | Separator `role=separator`, `aria-valuenow/min/max`, `aria-orientation`; collapse button label | Arrows/Home/End/Enter | Kit layout tests | |
| Modal | `role=dialog`, `aria-modal`, `aria-label`, labelled close button; `fullScreen` fills the viewport with safe-area header/body/footer padding and scrollable body | Initial focus, Tab trap, Escape/back/backdrop, focus return | Kit overlay + gallery modal tests + full-screen viewport/focus/Escape/Done tests (wide + mobile) | Full-screen mode ignores `size`; backdrop is outside the card only |
| Navbar | `<header aria-label>`; title `{id}-title`, subtitle `{id}-subtitle`, back button labelled `backLabel` (`{id}-back`), left/right slots | Back button click or Enter/Space; slot controls keep their own keyboard path | Kit navbar title/back/action/Enter tests; gallery Mobile story | Top safe-area inset is owned by Navbar; avoid double padding inside another safe-area wrapper |
| Tabbar | `<nav aria-label>`; items are buttons with `aria-current="page"` on active, badge-aware accessible labels and `aria-hidden` badge glyph | Roving tabindex; ArrowLeft/Right/Up/Down and Home/End select + move focus; Enter/Space selects | Kit tabbar click/arrow/Home/End/Enter/badge tests; gallery Mobile story | No sliding indicator or hide-on-scroll; disabled items are skipped |
| Fab | Button with icon + optional label; `aria-label` (explicit or label fallback) | Click; Enter/Space | Kit fab click/Enter/disabled tests | Fixed positions use safe-area offsets; app decides whether a fixed FAB overlaps content |
| Timeline | `<ol aria-label>`; items with tone `data-tone`, `aria-current="step"` on active, decorative rail/dots `aria-hidden` | Presentational (no interaction); content or `renderContent` can host controls | Kit timeline items/tones/active/aria tests; gallery Mobile story | Vertical only; no horizontal variant |
| PullToRefresh | `{id}-viewport` is a labelled scroll region (`role=region`, `tabIndex=0`); `{id}-status` `role=status`/`aria-live=polite`; Refresh button labelled "Refresh"; indicator `aria-hidden` spinner while refreshing | Refresh button click or Enter/Space; pointer/mouse pull at scroll top follows pointer, releases at threshold, keeps shifted while `refreshing`; region focus allows keyboard scrolling | Kit short/full pull, early reset, trigger/complete, button Enter and inner-button tests (wide + mobile); gallery Mobile story | Pull gesture is pointer/mouse driven (button is the keyboard/touch-safe path); fixed `height` viewport | |
| Drawer | Same dialog semantics, `data-side`; backdrop click close | Focus trap, Escape/back, scroll lock | Kit bottom/left drawer tests, gallery mobile | |
| Popover / Dropdown / ContextMenu | Trigger `aria-haspopup`/`aria-expanded`; panel role; menu roles for menu content | Focus into panel, Escape restore, viewport flip/shift | Kit overlay tests | |
| Tooltip | Panel `role=tooltip`; trigger hover/focus/Escape | Hover/focus show, Escape hide; outside click closes | Kit feedback/overlay tests | Trigger `aria-describedby` is not auto-wired on arbitrary children; pass `aria-label` or wire it in app code — follow-up |
| Toast | `role=status`, labelled dismiss button | Dismiss button; auto-dismiss timer | Kit + gallery toast tests | `duration: 0` keeps a toast until dismissed |
| DataTable | `role=grid`, `aria-label`, `aria-rowcount`/`aria-colcount`, `scope=col` headers, `aria-sort`, `role=gridcell`, `aria-selected`, button labels, filter/operator labels, column move handle label ("Move column X", arrow keys), frozen headers/cells; roving `tabIndex` (active cell 0, others -1; first cell 0 when no active cell) | Arrows with minimal auto-scroll and paged-boundary page turns; Home/End; Ctrl+Home/End; Ctrl+Up/Down; PageUp/PageDown; Ctrl+Left/Right column paging; Shift+arrows/Home/End/PageUp/PageDown extend range; Space/Shift+Space row selection; Ctrl+A; Enter/F2 edit; Escape cancel; Tab reaches controls; range/copy/paste; column move handle ArrowLeft/ArrowRight; virtual grid scrolls with keyboard/wheel | Kit grid tests (desktop + mobile) including 5,000-row virtual grid, fixed columns, drag/keyboard column moving, read-only, add/delete, modifier selection and all navigation keys; gallery data story + interactive native scroll | Row count is the filtered total; virtual rows with `rowDetail` are measured and virtualised through the shared `VirtualWindow`; drag handle has no drag-and-drop ARIA beyond keyboard moving; single selection follows focus, multiple selection is explicit; touch range selection/long-press and additive keyboard ranges are not implemented |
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
- Phase 4: full-screen `Modal` keeps dialog semantics and focus trap/restore while filling the viewport with safe-area padding; `Navbar` has a labelled `<header>` and keyboard-activatable back button; `Tabbar` is a labelled `<nav>` with `aria-current`, roving tabindex and arrow selection; `Fab` has an aria-label and Enter/Space; `Timeline` marks the active step with `aria-current="step"` and hides decorative rails; `PullToRefresh` exposes a labelled scroll region, live status, Refresh button (Enter/Space) and reduced-motion transitions.
- Phase 3: `Sheet` backdrop dismissal is press-origin aware so a wheel/column/sheet drag that ends outside the panel does not close it; `Picker` wheel input and keyboard both update selection without scrolling the underlying sheet. `Sheet` reuses the dialog focus trap/return, scroll lock, back/Escape and backdrop rules, adds a labelled resize grabber with detent keys and a pointer-following drag/dismiss; `ActionSheet` rows add explicit Enter/Space activation and skip disabled rows; `Picker` columns are labelled listboxes with `aria-selected` and keyboard/drag control; `SmartSelect` composes `List` + `SearchBar` + Popover/Sheet with focus into search and return to the trigger; `LookupField` Auto Sheet provides its own search focus and relay; `SearchBar`, `Stepper`, `SegmentedControl` and `Chip` have explicit labels/roles and keyboard paths; safe-area footer padding uses host tokens.
- Phase 2: `List<T>` sections expose group labels via `aria-labelledby` and sticky headers; the index rail is a labelled navigation region that stays pinned to its scroll viewport and is independently scrollable (tested pinned at 190px/140px scrollers with 20 shortcuts); swipe actions have an always-focusable toggle and Escape close; reorder handles are labelled buttons with ArrowUp/ArrowDown and focus restoration; `VirtualList` sections announce global `aria-posinset`/`aria-setsize` and skip headers in keyboard navigation; `AccordionItem.render` panels keep embedded controls independent of the trigger. Sticky section headers were verified on native Helder and the browser in a scrolling container (the inset wrapper no longer clips them).
- Phase 1: `VirtualList<T>`/`VirtualGrid<T>` expose `ItemState`, controlled active/selection keys and
  `CollectionHandle`; `ComboBox` keeps focus in the input and uses `aria-activedescendant` for both
  its built-in listbox and custom panels; `LookupField<T>` wires the same ARIA to a grid or list
  panel and reports loading/error/no-match state; keyed rows/spacers keep virtual window changes
  stable in DOM tables; `Platform.observeSize` is fixture-tested on both backends.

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
8. **VirtualGrid keyboard model** is row-level (active row, activation, selection); cell-by-cell
   navigation, editing and copy/paste remain DataTable features. LookupField is single-select, and
   its mobile Sheet presentation depends on the phase-3 Sheet.
9. **Sheet drag**: pointer drag targets the grabber and header; body content scrolls independently. Height snaps animate on detent changes (disabled while dragging and under reduced motion); initial measurement does not animate.
10. **Picker**: columns render all items and snap to the nearest fixed row; very long columns are not virtualised and there is no wrap-around. SmartSelect adds no select-all/free-text create. Stepper has no press-and-hold repeat.
11. **PullToRefresh and Timeline**: pull-to-refresh is a pointer/mouse gesture at the top of a fixed-height scroll region (the Refresh button is the keyboard/touch-safe alternative); Timeline is vertical and presentational. Navbar/Tabbar/Fab own safe-area insets; safe-area tokens default to 0px and are host-set.
12. **List swipe/reorder**: swipe-out is a pointer/mouse gesture that follows the drag and snaps
   at full-swipe/half-swipe thresholds (the actions toggle is the keyboard-accessible equivalent
   and the touch-safe path); swipeable rows disable mouse text selection (`user-select: none`)
   and use `touch-action: pan-y`; reorder is disabled while sections are present; VirtualList
   sticky headers are an overlay, so the in-flow header scrolls away under it.
