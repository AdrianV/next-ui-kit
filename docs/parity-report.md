# 0.1 parity report

Release: **nextui 0.1.0** (2026-12-15)  
Scope: portable business UI kit for native Helder (hxmc) and browser (coconut-vdom/js-gen).  
Detailed per-feature checklist: [parity-w2ui.md](parity-w2ui.md).

## Verification snapshot

| Lane | Result |
| --- | --- |
| Shared kit fixture (`check-kit`) | **462 native checks**, **453 browser checks** at 800px, **450 mobile checks** at 360×640; deterministic browser CSS; native/browser/mobile screenshots |
| Gallery/story app (`check-gallery`) | **12 native visual checks** + 3 captures; **interactive native app** (`UiWindow`, `--smoke`: 7 checks / 12 frames when a display is available); **30 browser checks** at 1280×900, 768×900 and 390×844; 4/4 visual baselines matched; overlay/modal/toolbar/mobile-drawer/story-switch smoke; a11y audit clean |
| Existing gates | native, browser, PDF render + softCanvas, plugin (91 checks), HXX probe (30 checks), core aggregate — all green (`check-all --plugin`) |
| Styling output | 55,079 bytes deterministic static browser CSS; no runtime stylesheet injection |
| Gallery browser bundle | 937,779 bytes (unminified ES modules for the 0.1 dev fixture) |
| Platforms verified | native Linux via hxmc/Helder; Chromium headless (desktop, 768px and 390px mobile emulation) |

## w2ui parity summary

| Area | 0.1 status | Covered | Deferred / follow-up |
| --- | --- | --- | --- |
| Layout (`w2layout`) | **done** core | `AppShell` responsive sidebar drawer, `Layout`/`Pane`, nested `Splitter` with drag/keyboard/collapse/min-max | explicit resize-to-fit handle, pane show/hide helper, automatic drawer side switching |
| Toolbar (`w2toolbar`) | **done** core | buttons/toggles/menus/separators/spacers, measured overflow menu, keyboard, ARIA | item tooltips; custom content slots |
| Tabs (`w2tabs`) | **done** core | active/disabled, icons/badges, close callbacks, scrollable strip, roving keyboard | add/remove by controlled descriptors is app-owned; tooltips and drag reorder deferred |
| Sidebar/tree (`w2sidebar`) | **done** core | nested nodes, expand/collapse, selection, keyboard tree navigation, icons/badges/disabled, search/filter | context menu, expand/collapse-all, flat mode, sorting, drag reorder, lazy children |
| Forms (`w2form`/`w2field`) | **done** core | `Form`/`Field`/`FormState`/`ModelFormState`, all listed field controls, `Locale` format/parse, `Rules` sync/async/cross-field, dirty/reset/getChanges, focus-first-error | schema-driven form generation, grid/sections/label positions, form lock/error summary, input masks, custom calendar/time popovers, native file picker |
| Data grid (`w2grid`) | **done** core + most advanced | typed columns, formatters/renderers, sort/search/filter operators, paging, selection, inline editing, cell range/copy/paste, CSV, state save/restore, column show/hide/resize/reorder, frozen attrs, row detail, row reorder, summary, keyboard grid, remote loader with stale protection, 1,200-row paged fixture | column groups, column menu, tree/group rows, scroll-driven virtualization, row drag reorder, remote query-change auto-reload |
| Popups/overlays (`w2popup`) | **done** core | controller confirm/alert/prompt/toast, `Modal`/`Drawer`/`Popover`/`Dropdown`/`ContextMenu`/`Tooltip`/`Menu`, focus trap/return, Escape/back/backdrop, scroll lock, flip/shift anchoring | loading/progress dialog, multi-dialog ordering fixture, automatic viewport side switching |
| Navigation additions | **done** | `MenuBar`, `Breadcrumbs`, `Pagination`, `Accordion`, `List`, controlled-window `VirtualList` | scroll-offset-driven virtual windowing |
| Utilities (`w2utils`) | **done** core | `Locale`, `Rules`, clipboard helpers, grid CSV export, portable platform capabilities | additional locales/format masks as needed |

## Behaviour notes for integrators

- **Controlled inputs**: `value`/`checked` are controlled; update them from `onChange`/`onInput`
  callbacks. The browser overlay reconciles DOM `value`/`checked` on every update so rejected model
  updates do not leave stale text.
- **Data flow**: `DataSource<T>` owns query, selection, edits, cell range and column layout state.
  `DataTable<T>` is a view over it; apps can drive or inspect the source directly. `saveState()` /
  `restoreState()` round-trip grid state; `toCsv()` exports the filtered/sorted rows in visible
  column order.
- **Remote data**: pass `loader` to `DataSource`; `load()` resolves with success boolean, sets
  `loading`/`error`, and ignores responses from superseded request sequences.
- **Backend wiring**: shared kit sources import only `coconut.ui.*`, `portable.*` and `nextui.*`.
  Browser builds link `coconut.vdom` + `coconut-portable/overlays/coconut_vdom`; native builds link
  `coconut-helder`; see [coconut-portable/README.md](../../coconut-portable/README.md).
- **Styling**: tokens, themes, density and CSS-module rules are documented in
  [tokens.md](tokens.md); component API summaries are in [components.md](components.md).
- **Accessibility**: audit matrix and known gaps are in
  [accessibility-audit.md](accessibility-audit.md).

## Known limitations carried into 0.1

1. **Grid advanced slices**: column groups and column menu; tree rows and grouping; scroll-driven
   virtualization (paging + 1,200-row fixture cover large data); drag reorder; automatic remote
   reload on query changes.
2. **Forms/media**: native file picker (browser `FileField` works); custom calendar/time popovers
   (native platform inputs are used); schema-driven form generation; form lock/error summary.
3. **Navigation**: TreeNav context menu, expand/collapse-all, flat/sort/drag; roving tabindex in
   TreeNav; toolbar/tab tooltips; splitter resize-to-fit; automatic drawer side switching;
   scroll-offset-driven `VirtualList`.
4. **Overlays**: loading/progress dialog, multi-dialog ordering fixture; tooltip trigger
   `aria-describedby` auto-wiring.
5. **Platforms**: only native Linux (hxmc/Helder) and Chromium are fixture-gated in this workspace.
6. **TIM migration**: plan 002 phase 2/phase 6 remains separate; 0.1 is the library foundation, not
   a TIM compatibility layer.

## Reproduce

```sh
node tests/scripts/check-kit.mjs
node tests/scripts/check-gallery.mjs
node tests/scripts/run-gallery-native.mjs   # interactive native window (needs a display)
node tests/scripts/check-all.mjs --plugin
```

Reports: `bin/kit/report.json`, `bin/gallery/report.json`, `bin/summary.json`. Gallery references:
[tests/gallery/baselines](../../tests/gallery/baselines/README.md).
