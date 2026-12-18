# 0.1 parity report

Release: **nextui 0.1.0** (2026-12-15) + parity/grid update (same day)
Scope: portable business UI kit for native Helder (hxmc) and browser (coconut-vdom/js-gen).  
Detailed per-feature checklist: [parity-w2ui.md](parity-w2ui.md).

> This file is the **0.1 + parity/grid snapshot** (2026-12-15). The phase 1-4 additions in **0.2.0**
> (composable collections, lookup fields, shared virtualizer, list family and composable
> accordion, mobile overlays and selection controls, shell patterns and close-out; 2026-12-16) and current check counts are recorded in
> [CHANGELOG.md](../CHANGELOG.md), the kit [README](../README.md) and
> [parity-framework7.md](parity-framework7.md).

## Verification snapshot

| Lane | Result |
| --- | --- |
| Shared kit fixture (`check-kit`) | **561 native checks**, **550 browser checks** at 800px, **547 mobile checks** at 360×640; deterministic browser CSS (63,210 bytes); native/browser/mobile screenshots |
| Gallery/story app (`check-gallery`) | **12 native visual checks** + 3 captures; **interactive native app** (`UiWindow`, `--smoke`: 19 checks / 22 frames when a display is available, including scrolling the 5,000-row virtual grid and verifying pinned headers/frozen columns after real scrolls); **40 browser checks** at 1280×900, 768×900 and 390×844; 4/4 visual baselines matched; overlay/modal/toolbar/mobile-drawer/story-switch/virtual-scroll/fixed-column smoke; a11y audit clean |
| Existing gates | native, browser, PDF render + softCanvas, plugin (91 checks), HXX probe (30 checks), core aggregate — all green (`check-all --plugin`) |
| Styling output | 63,210 bytes deterministic static browser CSS; no runtime stylesheet injection |
| Gallery browser bundle | 1,018,898 bytes (unminified ES modules for the dev fixture) |
| Platforms verified | native Linux via hxmc/Helder; Chromium headless (desktop, 768px and 390px mobile emulation) |

## w2ui parity summary

| Area | 0.1 status | Covered | Deferred / follow-up |
| --- | --- | --- | --- |
| Layout (`w2layout`) | **done** core | `AppShell` responsive sidebar drawer, `Layout`/`Pane`, nested `Splitter` with drag/keyboard/collapse/min-max | explicit resize-to-fit handle, pane show/hide helper, automatic drawer side switching |
| Toolbar (`w2toolbar`) | **done** core | buttons/toggles/menus/separators/spacers, measured overflow menu, keyboard, ARIA | item tooltips; custom content slots |
| Tabs (`w2tabs`) | **done** core | active/disabled, icons/badges, close callbacks, scrollable strip, roving keyboard | add/remove by controlled descriptors is app-owned; tooltips and drag reorder deferred |
| Sidebar/tree (`w2sidebar`) | **done** core | nested nodes, expand/collapse, selection, keyboard tree navigation, icons/badges/disabled, search/filter | context menu, expand/collapse-all, flat mode, sorting, drag reorder, lazy children |
| Forms (`w2form`/`w2field`) | **done** core | `Form`/`Field`/`FormState`/`ModelFormState`, all listed field controls, `Locale` format/parse, `Rules` sync/async/cross-field, dirty/reset/getChanges, focus-first-error, portable calendar/time pickers, native system file dialog + browser file browse, popover outside-click dismissal, full-width select/combo sizing | schema-driven form generation, grid/sections/label positions, form lock/error summary, input masks, native multiple-file selection |
| Data grid (`w2grid`) | **done** core + advanced | typed columns, formatters/renderers, sort/search/filter operators, paging, selection, inline editing + row add/delete, cell range/copy/paste, CSV, state save/restore, column show/hide/resize, drag/keyboard column moving, transform-pinned headers and frozen columns, row detail, row reorder, summary, keyboard grid, remote loader with stale protection, 1,200-row paged fixture, 5,000-row scroll-driven virtual grid, read-only fixed-column grid | column groups, column menu, tree/group rows, row drag reorder, remote query-change auto-reload, virtual+row-detail combination |
| Popups/overlays (`w2popup`) | **done** core | controller confirm/alert/prompt/toast, `Modal`/`Drawer`/`Popover`/`Dropdown`/`ContextMenu`/`Tooltip`/`Menu`, focus trap/return, Escape/back/backdrop, outside-click dismissal, scroll lock, flip/shift anchoring | loading/progress dialog, multi-dialog ordering fixture, automatic viewport side switching |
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

1. **Grid advanced slices**: column groups and column menu; tree rows and grouping; row drag
   reorder; automatic remote reload on query changes; virtual scrolling combined with row detail
   (rowDetail falls back to non-virtual); native multi-file selection (native `FileDialog` picks
   one file, browser supports `multiple`). The keyboard/selection model covers the common desktop
   scheme; touch range selection/long-press and additive keyboard ranges (Ctrl+Shift+click adds a
   range; Ctrl+Shift+Arrow extends to an edge/page instead) remain future work, and Ctrl+Left/Right
   is intentionally column paging rather than data-edge jumping.
2. **Forms/media**: schema-driven form generation; form lock/error summary; input masks; native
   file dialog on Linux requires an xdg-desktop-portal session; temporal picker min/max ranges are
   enforced by validation/native input rather than disabling individual day/hour buttons.
3. **Navigation**: TreeNav context menu, expand/collapse-all, flat/sort/drag; roving tabindex in
   TreeNav; toolbar/tab tooltips; splitter resize-to-fit; automatic drawer side switching;
   scroll-offset-driven `VirtualList` (the grid uses Platform scroll offsets now).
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
[examples/gallery/baselines](../examples/gallery/baselines/README.md).
