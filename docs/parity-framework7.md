# Framework7 feature parity inventory (phases 1-4; 0.2.0)

Framework7 ([framework7.io/docs](https://framework7.io/docs/)) is a feature-inspiration reference for next-ui-kit, alongside w2ui ([parity-w2ui.md](parity-w2ui.md)); it is not an implementation model. next-ui-kit exposes a portable, typed Haxe/Coconut API (Coconut `View`s and typed descriptors) that compiles the same sources for native Helder and the browser. No Framework7 runtime code, CSS, DOM helpers, router or assets are copied or depended on; the names below are only a control-by-control gap map. This complements [components.md](components.md) (current APIs) and [design.md](design.md) (architecture).

Statuses are as of Phase 4 completion (2026-12-16, 0.2.0), not a release manifest: **Existing** = the kit already has it; **Existing-needs-composition** = it exists but is descriptor-only/shallow and later phases will make it composable; **New** = planned in this plan; **Composition** = no standalone component, assembled from other kit controls (phase note where the underlying behavior is still planned); **Out-of-scope** = not planned (reason given). Rows marked **Framework utility** are F7 platform pages listed as out-of-scope/framework. P1-P4 abbreviate the plan phases. All 89 pages in the 2026-12-16 Framework7 docs sitemap are covered: 64 control/behavior pages below and 25 styling, platform, docs and tooling pages in the second table.

**Phase 1 delivered (2026-12-16):** `nextui.collections.{ItemState, CollectionHandle}`, internal `VirtualWindow`, scroll-driven generic `VirtualList<T>`, `data.VirtualGrid<T>`, a composable `ComboBox` panel, `forms.LookupField<T>`, `DataTable` virtualization moved to `VirtualWindow` (virtual `rowDetail`), `Platform.observeSize`, kit/gallery fixtures and docs.

**Phase 4 delivered (2026-12-16, 0.2.0):** `nav.Navbar`, `nav.Tabbar`/`TabbarItem`, `primitives.Fab`/`FabPosition`, `nav.Timeline`/`TimelineItem`, `feedback.PullToRefresh`, full-screen `Modal` variant, `AppShell` `tabbar` slot, left/right safe-area tokens adopted across bars/Fab/Modal/AppShell, [selection-guide.md](selection-guide.md), parity close-out and the 0.2.0 version bump.

**Phase 3 delivered (2026-12-16):** `overlays.Sheet` (detents, pointer-following drag/snap/dismiss, auto-height, focus trap/restore, safe-area footer), `overlays.ActionSheet`/`ActionSheetItem`, `overlays.Picker`/`PickerColumn` (wheel columns in a Sheet, drag/keyboard/snap), `forms.SearchBar`, `forms.SmartSelect` (single/multiple, search, groups, Auto Popover/Sheet), `forms.Stepper`, `forms.SegmentedControl`, `primitives.Chip`, `LookupField` Auto-to-Sheet presentation with its own SearchBar, safe-area tokens, `MobileDemoView` and the **Mobile** gallery story.

**Phase 2 delivered (2026-12-16):** generic composable `List<T>` (custom `renderItem`, `ListSection` sticky headers, inset/list groups, media avatars, index rail, empty/loading states, swipe actions with an always-available actions toggle, drag/keyboard reorder, handle); `ListAction`; `VirtualList<T>` sections with a pinned sticky header overlay, variable heights, `scrollToKey(sectionId)`, end-reached callback, swipe actions and reorder; composable `AccordionItem` body/title renderers with nested controls; `ListDemoView` fixture and **Lists** gallery story. P4 is summarised under "Follow-ups".

## Controls and behaviors

| Framework7 control | next-ui-kit equivalent (or planned component/behavior) | Status | Notes |
| --- | --- | --- | --- |
| accordion | `Accordion`, `AccordionItem` | Existing | Single/multiple open, keyboard and ARIA expansion; Phase 2 added `render` body markup (string content fallback) and `renderTitle`; inputs/buttons inside a panel do not toggle. |
| action-sheet | `overlays.ActionSheet` + `ActionSheetItem` | Composition | Phase 3 delivered: auto-height Sheet with title/message, action rows (icon/destructive/disabled), ArrowUp/Down/Home/End and Enter/Space, cancel footer; composed on Sheet, no standalone platform chrome. |
| app-layout | `AppShell`, `Layout`, `Pane`, `Splitter` | Existing | header/sidebar/body; sidebar becomes a left `Drawer` below the breakpoint; splitter drag, keyboard, collapse and nesting. |
| area-chart | — | Out-of-scope | Charts deferred (area, pie, gauge); not in P1-P4. |
| autocomplete | `LookupField<T>`, composable `ComboBox` panel, `SearchBar` | Existing | Phase 1: `ComboBox` panel/trailing/keyboard-relay and typed `LookupField<T>` (grid and list modes); markup-only ComboBox + VirtualGrid composition is fixture-tested. Phase 3: `LookupField` `Presentation.Auto` opens a Sheet below 720px with its own `SearchBar` and arrow/Enter relay (`Presentation.Popover` forces the anchored panel). Single-select. |
| badge | `Badge` | Existing | Static status label with `tone`. |
| block | `Box`, `Stack`, `Surface` | Composition | No `Block` wrapper; content blocks compose layout primitives with spacing/surface tokens. |
| breadcrumbs | `Breadcrumbs`, `BreadcrumbItem` | Existing | `nav` landmark, links/buttons, `aria-current`. |
| button | `Button`, `IconButton` | Existing | Variants, sizes, disabled/loading, icon; `IconButton` requires a label. |
| calendar | `DateField`/`DateTimeField` picker popover | Existing | Portable month/day and hour/minute popover (Today/Now/Clear/Apply); standalone Calendar page or control is out of scope. |
| cards | `Card` | Existing | Named `header`/`body`/`footer` slots. |
| checkbox | `Checkbox` | Existing | Controlled `checked`/`onChange`, label children. |
| chips | `primitives.Chip` | Existing | Phase 3 delivered selectable (`onSelect` + `aria-pressed`) and removable (`onRemove`) chips with icon/tone/size; `Badge` remains for static status labels. |
| color-picker | `ColorField` | Existing | Native `input type=color` + hex label; lighter than F7 (no palette grid or sheet). |
| contacts-list | grouped `List` + index rail + sticky headers | Composition | Phase 2 delivered: `List` sections with sticky headers, sticky independently scrollable `showIndex` rail, inset styling and avatar rows; no standalone ContactsList. |
| data-table | `DataTable<T>`, `data.VirtualGrid<T>` | Existing | Sort/filter/search/page, selection, inline edit, column move, keyboard, virtual rows. Phase 1 delivered `VirtualGrid<T>` and moved virtualization to the shared `VirtualWindow`; virtual rows with `rowDetail` are measured and virtualised. |
| dialog | `Modal`, `OverlayController`/`OverlayHost` | Existing | Promise confirm/alert/prompt, focus trap/restore, Escape/back/backdrop, scroll lock. |
| floating-action-button | `primitives.Fab` + `FabPosition` | Existing | Phase 4 delivered: icon/extended-label FAB, inline or fixed bottom-left/right with safe-area offsets, aria-label fallback, Enter/Space and disabled state. |
| form | `Form`, `Field`, `FormState`, `ModelFormState`, `Rules` | Existing | Validation (sync/async/cross-field), dirty/reset/`getChanges`, focus-first-error, model binding. |
| gauge | — | Out-of-scope | Charts deferred (area, pie, gauge); not in P1-P4. |
| grid | — | Out-of-scope | Responsive layout Grid is not planned; layout uses `Stack`/`Box`/`Surface` and `AppShell`. |
| icons | `Icon`, `IconName` | Existing | Typed `IconName` set rendered as inline SVG; no icon font or F7 Icons dependency. |
| infinite-scroll | `VirtualList` `onEndReached` + `DataSource` paging/loader | Composition | Phase 2 delivered the end-reached callback (re-armed when scrolling away or items grow); the app appends rows and can use the `DataSource` loader. No standalone component. |
| inputs | text/date/number/color/file/hidden controls | Existing | `TextField`, `TextArea`, `NumberField`, `MoneyField`, `PercentField`, `DateField`, `TimeField`, `DateTimeField`, `ColorField`, `FileField`, `HiddenField`; with `Field`, `Form`, `Locale`. Select/radio/slider/checkbox/toggle are listed separately. |
| link | `Link` | Existing | `href` and/or `onClick`; renders an anchor; app navigation stays app-owned. |
| list-button | `List`/`VirtualList` row with `onActivate` / `activateOnClick` | Composition | Phase 2: generic `List<T>` rows are options and activate on Enter/click (plus custom markup); no standalone ListButton. |
| list-index | `List` `showIndex` rail | Composition | Phase 2 delivered the built-in index rail over grouped sections (buttons have "Jump to …" labels); the rail is sticky within its scroll container, capped to the scrollport height and scrolls independently when long; no standalone component. |
| list-view | `List<T>`, `VirtualList<T>` | Existing | Phase 2: generic `List<T>` with custom `renderItem`, `ListSection` sticky headers, inset, media avatars, index rail, swipe actions, reorder, empty/loading; `VirtualList<T>` adds sections/sticky overlay/end-reached/swipe/reorder. Legacy `ListItem` + `selected`/`onSelect` callers still work. |
| login-screen | — | Out-of-scope | Deferred; not planned. |
| menu-list | `List` menu rows, `Sidebar`/`TreeNav` | Composition | F7 `menu-list` is a List appearance variant; use generic `List` rows (avatars/icons/badges/custom markup) or nav components; popup menus are `Menu`/`MenuItem`. |
| messagebar | — | Out-of-scope | Messages/messagebar deferred; no chat/messaging controls. |
| messages | — | Out-of-scope | Deferred with messagebar. |
| navbar | `nav.Navbar` | Existing | Phase 4 delivered a header bar with back button (click/Enter/Space), title/subtitle, left/right slots, transparent mode and top safe-area inset; compose inside `AppShell`'s header. |
| notification | Toast via `OverlayController`/`OverlayHost`; `Alert` | Existing | `toast(message, options)` with tone/duration; inline `Alert`; no swipe-to-dismiss or notification centre. |
| panel | `Drawer` | Existing | Left/right/bottom slide-in modal panel; `AppShell` sidebar becomes a left Drawer below the breakpoint. |
| photo-browser | — | Out-of-scope | Deferred; not planned. |
| picker | `overlays.Picker` + `PickerColumn` | Existing | Phase 3 delivered a multi-column wheel in an auto-height Sheet: pointer drag follows and snaps to the nearest 40px row, mouse wheel/trackpad (one row per notch, smooth accumulation, ends clamped), ArrowUp/Down/Home/End, `aria-selected`, Done. Temporal fields keep their own popovers (no wheel date picker). |
| pie-chart | — | Out-of-scope | Charts deferred (area, pie, gauge); not in P1-P4. |
| popover | `Popover` | Existing | Trigger/content slots, placement/flip/shift, outside-click/Escape close, focus restore. |
| popup | `Modal` `fullScreen` variant / `Sheet` | Composition | No separate F7 Popup; Phase 4 delivered the full-screen `Modal` variant (safe-area header/body/footer, scrollable body) alongside `Sheet`. |
| preloader | `Spinner` | Existing | `role=status`, label/size, reduced motion. |
| progressbar | `Progress` | Existing | Determinate progressbar: value/max/tone and ARIA value attributes. |
| pull-to-refresh | `feedback.PullToRefresh` | Existing | Phase 4 delivered a pointer pull-down scroll region with threshold/release/refreshing states, status live region and a Refresh button (Enter/Space) as the keyboard/touch-safe path. |
| radio | `RadioGroup`, `RadioOption` | Existing | Controlled value/onChange, name, keyboard. |
| range-slider | `Slider` | Existing | Single thumb (min/max/step, value output); dual-thumb range slider is out of scope. |
| searchbar | `forms.SearchBar` | Existing | Phase 3 delivered controlled search input with icon, clear button, Enter submit and Escape clear; used by SmartSelect and LookupField Sheet mode. `DataTable` keeps its own search box. |
| segmented | `forms.SegmentedControl` | Existing | Phase 3 delivered controlled radiogroup with roving tabindex, arrows/Home/End and Enter/Space; `Tabs` remains the navigation strip. |
| sheet-modal | `overlays.Sheet` | Existing | Phase 3 delivered bottom sheet with fractional detents or auto-height, pointer-following grabber/header drag, nearest-detent snap, drag-down dismiss, press-origin-aware backdrop dismissal (a drag ending outside does not close)/Escape/back, focus trap/restore, scroll lock, safe-area footer and reduced motion; composed by ActionSheet/Picker/SmartSelect/LookupField. |
| skeleton | `Skeleton` | Existing | Text/rect/circle placeholders, `aria-hidden`. |
| smart-select | `forms.SmartSelect` | Existing | Phase 3 delivered single/multiple select on `List` with search, groups, disabled options, Done for multiple, and Auto Popover/Sheet presentation. |
| sortable-list | `List`/`VirtualList` `reorderable` | Composition | Phase 2 delivered drag-handle and ArrowUp/ArrowDown reorder with `onReorder`; flat lists only (not across sections); no standalone component. |
| stepper | `forms.Stepper` | Existing | Phase 3 delivered bounded numeric stepper with dec/inc buttons, min/max/step and ArrowUp/Down/Home/End; `NumberField` remains for free numeric entry. |
| subnavbar | `Toolbar` composition | Composition | No standalone Subnavbar; use a secondary `Toolbar` row. |
| swipeout | `List`/`VirtualList` `swipeActions` + actions toggle | Composition | Phase 2 delivered the continuous drag-follow swipe (opens only at full action width, early release animates closed, open rows drag closed past half width), an always-available "Actions for …" toggle, revealed action buttons in the tab order and Escape close; swipeable rows use `user-select: none` / `touch-action: pan-y` so mouse drags do not select text. No standalone component. |
| swiper | — | Out-of-scope | Deferred; not planned. |
| tabs | `Tabs`, `TabItem` | Existing | Controlled active, icons/badges, close, scrollable strip, roving tabindex and keyboard. |
| text-editor | — | Out-of-scope | Deferred; `TextArea` exists, rich-text editor not planned. |
| timeline | `nav.Timeline` + `TimelineItem` | Existing | Phase 4 delivered a vertical timeline with time, title, content/`renderContent`, tone/icon dots, connectors and active step (`aria-current="step"`). |
| toast | Toast via `OverlayController`/`OverlayHost` | Existing | `toast(message, options)`, `dismissToast`, `aria-live` stack; `Alert` covers persistent messages. F7 Toast and Notification both map to the kit toast. |
| toggle | `Toggle` | Existing | Controlled, `role=switch`. |
| toolbar-tabbar | `Toolbar`; `nav.Tabbar` | Existing | `Toolbar` covers command bars (items/toggles/menus, overflow, keyboard); Phase 4 added bottom `Tabbar` with icons/labels/badges, roving tabindex, arrows/Home/End, Enter/Space and an optional `AppShell` `tabbar` slot. |
| tooltip | `Tooltip` | Existing | Hover/focus, delay, `role=tooltip`, Escape; trigger association is app-wired for now. |
| treeview | `TreeNav`, `TreeNode` | Existing | Nested expand/collapse, selection, keyboard, search/filter, icons/badges; context menu, expand-all and reorder are later follow-ups. |
| virtual-list | `VirtualList<T>` | Existing | Phase 1: scroll-driven generic `VirtualList<T>` with measured variable heights, custom row markup, `ItemState`/`CollectionHandle`, keyboard paging. Phase 2 adds sections with a pinned sticky header overlay, `scrollToKey(sectionId)`, end-reached, swipe actions and reorder. |

## Styling, platform, docs, and framework pages

| Framework7 control | next-ui-kit equivalent (or planned component/behavior) | Status | Notes |
| --- | --- | --- | --- |
| color-themes | token themes (`tokens.css`) | Existing | Light/dark via `prefers-color-scheme` and `data-theme`, plus `data-density`; no F7 theme classes. |
| css-variables | `tokens.css` semantic custom properties | Existing | Tokens are the theming contract; F7 variable names are not mirrored. |
| custom-build | — | Out-of-scope | Tooling: no F7 build; kit CSS is emitted through `UiCss`. |
| device | — | Out-of-scope | Framework utility: device detection; use `portable.Platform` capabilities (viewport, dark scheme, reduced motion) and app code. |
| dom7 | — | Out-of-scope | Framework utility: DOM library; kit uses `portable.Dom`/`Platform`. |
| events | — | Out-of-scope | Framework utility: event bus; kit uses callbacks/Coconut state. |
| init-app | — | Out-of-scope | Framework utility: F7 app bootstrap; there is no F7 runtime to initialise. |
| installation | — | Out-of-scope | Docs/tooling: kit is a Haxe/haxelib package; see the kit README. |
| kitchen-sink | — | Out-of-scope | Docs/demo: the kit's story gallery lives in `examples/gallery`. |
| lazy-modules | — | Out-of-scope | Framework/tooling: bundling concern, not a kit control. |
| page | — | Out-of-scope | Framework utility: F7 page container/router view; kit uses `AppShell`/body and app-owned navigation. |
| plugins-api | — | Out-of-scope | Framework utility: no plugin API; kit extensions are Haxe/Coconut components. |
| router-component | — | Out-of-scope | Framework utility: router components are app-owned. |
| routes | — | Out-of-scope | Framework utility: routing is app-owned; no router in the kit. |
| rtl-layout | — | Out-of-scope | Not planned; RTL layout is not in P1-P4 and `Direction` only selects row/column. |
| safe-areas | `--nextui-safe-top/right/bottom/left` tokens | Existing | Phase 3/4 added host-settable tokens (0px default so native does not depend on `env()`); Sheet footer, Navbar, Tabbar, Fab, full-screen Modal and AppShell horizontal insets consume them. No F7 runtime CSS. |
| statusbar | — | Out-of-scope | Framework utility: OS/window status bar; not a kit control. |
| store | — | Out-of-scope | Framework utility: global store; use `coconut.data`/state and app models. |
| support | — | Out-of-scope | Docs: no component mapping. |
| tap-hold | — | Out-of-scope | Framework touch gesture utility (long tap); not planned. |
| theme-based-rendering | — | Out-of-scope | Framework utility: render content per theme; kit themes with tokens/CSS, no conditional-render helper. |
| touch-ripple | — | Out-of-scope | Deferred; no ripple-effect system planned. |
| typography | `Text`, `Heading`, tokens | Out-of-scope | Framework utility: F7 typography classes; kit uses `Text`/`Heading` variants and the token scale. |
| utils | — | Out-of-scope | Framework utility: F7 helper collection; kit provides `Locale`, `Rules`, `Classes` and `Platform` only. |
| view | — | Out-of-scope | Framework utility: router view; no F7 router/view in the kit. |

## Composition recipes

Framework7 list-view features map onto kit primitives rather than dedicated widgets. Phases 1-3 delivered the scroll-driven `VirtualList<T>`/`CollectionHandle`, generic `List<T>`, the list behaviors and the sheet/selection controls below.

- **Media list:** `List`/`VirtualList<T>` with a custom `renderItem`, or `ListItem.avatar` initials for the built-in row.
- **Contacts list:** grouped `List` with `sections` + `showIndex` rail + sticky headers + avatars.
- **List button:** `List`/`VirtualList` row with `onActivate`/`activateOnClick` + custom row markup.
- **Swipeout:** `List`/`VirtualList` `swipeActions` with the always-available actions toggle (keyboard path).
- **Sortable list:** `List`/`VirtualList` `reorderable` drag handle + ArrowUp/ArrowDown.
- **Virtual list:** `VirtualList<T>` with measured variable heights, custom `renderItem`, `sections` + sticky header overlay + `onEndReached`.
- **Autocomplete:** `ComboBox` panel (P1 composable) or `LookupField<T>` list mode (P1).
- **Smart select:** `SmartSelect` (search, groups, single/multiple), presented as a `Popover` on wide widths and a `Sheet` on narrow widths.
- **Action sheet / picker:** `ActionSheet` and wheel `Picker` compose the same `Sheet`; `SearchBar` is reusable on its own or inside a Sheet.

## Follow-ups

All planned phases (P1-P4) are delivered in 0.2.0. Remaining items are the explicitly out-of-scope controls below or optional follow-ups noted in the rows (for example sliding tabbar indicator, pull-to-refresh touch pointer events, picker virtualization). See [selection-guide.md](selection-guide.md) for when to use each control.

- **Not planned:** charts (area/pie/gauge), messages/messagebar, photo-browser, swiper, text-editor, login-screen, touch-ripple, dual-thumb range slider, standalone Calendar, responsive layout Grid, F7 Popup, and the F7 framework utilities above.
