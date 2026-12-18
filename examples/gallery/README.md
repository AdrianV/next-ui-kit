# next-ui gallery example

An example story app composed from the nextui kit and used for desktop/mobile
visual baselines, keyboard/mouse smoke and the accessibility/id audit.

## Stories

- **Overview** — primitives, feedback, toolbar, `OverlayController` confirm/toast and a declarative `Modal`. The header theme picker switches the document between System, Light and Dark (`nextui.Theme` / `data-theme`).
- **Forms** — the shared business form (`FormDemoView`) and locale-aware inputs (`I18nDemoView`: 21 US/European locales, numeric/date/time formatting and parsing, localized picker).
- **Navigation** — the shared shell/splitter/toolbar/tabs/tree demo (`NavigationDemoView`).
- **Data grid** — the complete grid story (`GridDemoView`): editable orders grid with add/delete toolbar, 1,200-row paged grid, 5,000-row scroll-driven virtual grid (frozen Order/Customer columns, sort, filter, resize, drag/keyboard column moving, single selection, read-only) and a read-only fixed-column grid (two frozen columns + horizontal scroll, single selection).
- **Lookups** — the phase 1 collections story (`LookupDemoView`): `LookupField` in grid and list modes, a lookup composed in markup from `ComboBox` + `VirtualGrid`, a remote lookup with loading/stale/error states, a variable-height `VirtualList`, and a variable-height `VirtualGrid` with row detail.
- **Lists** — the phase 2 list/accordion story (`ListDemoView`): media rows, a custom `renderItem` list, grouped contacts with sticky headers and an index rail, swipe actions with an actions toggle, drag/keyboard reorder, empty/loading states, an accordion with embedded controls and a custom title renderer, a virtual list with sections and a pinned sticky header, end-reached, and virtual swipe/reorder.
- **Selection** — the multi-select story (`SelectionDemoView`): shared click/Ctrl/Shift/Ctrl+Shift delta selection, Model B checkbox mode, app-mounted select-all for lists, grid header select-all, keep-selection toggles and filter/sort/paging behavior on List, VirtualList, VirtualGrid and DataTable.
- **Mobile** — the phase 3/4 mobile controls story (`MobileDemoView`): SearchBar, Sheet (detents, grabber/keyboard, backdrop/drag dismiss), ActionSheet, SmartSelect single (search + groups) and multiple, Stepper, SegmentedControl, selectable/removable Chips, the wheel Picker, Navbar (back/action), Tabbar (badge, arrows/Enter), Fab, Timeline, PullToRefresh and the full-screen Modal variant. Lookup's Auto field is in the Lookups story and opens a Sheet in the 390px mobile lane.

## Layout

| Path | What it is |
| --- | --- |
| `src/gallery` | Gallery shell (`GalleryView`) and overview story |
| `src/kit` | Reusable demo story views and data fixtures |
| `native` | Interactive native app: a real Helder OS window (`helder.app.ui.UiWindow`); runs the event loop until the window closes. Built with `-D helder.soft` (CPU rasterizer) so it needs no GPU. |
| `native-visual` | Headless visual capture: `Page` + `SoftCanvas` entry (with `-D helder.headless`) that writes `native-desktop.png`, `native-mobile.png`, `native-data.png`, `native-lookup.png`, `native-lists.png` and `native-controls.png` into `bin/gallery/native/` for baselines and review. |
| `browser` | Browser entry and `browser.hxml`; built output goes to `../live`. |
| `baselines` | Committed visual baselines and their regeneration notes. |

## Build

The workspace layout is `next-ui/{coconut-helder,coconut-portable,helder,next-ui-kit}`.

Native app on Windows x86-64:

```sh
cd examples/gallery
haxe build.hxml
# -> bin/gallery-app.exe
```

Native app with the Helder CLI, from the `next-ui` workspace root:

```sh
node helder/helder/tools/cli/run.mjs build next-ui-kit/examples/gallery/native -o bin/gallery-app
```

Browser app / live output, from `examples/gallery/browser` (needs hxmc's modules JS generator):

```sh
haxe browser.hxml
# -> ../live/app.js, ../live/nextui.css and modules
```

In the `next-ui` workspace the full gallery lane builds both native projects, the
browser lane, runs checks and compares baselines:

```sh
node tests/scripts/run-gallery-native.mjs
node tests/scripts/check-gallery.mjs
```

`run-gallery-native.mjs --smoke` opens the interactive window, checks the overview
rendered, clicks the Data grid story through the window's DOM, verifies the grids
mounted, prints `GALLERY_INTERACTIVE_OK checks=N frames=M` and closes. Without
`--smoke`, the app stays open until you close the window.

Reports and screenshots go to `bin/gallery/`; committed baselines are in
[`baselines/`](baselines/README.md) (`native-desktop.png`, `native-mobile.png`,
`browser-desktop.png`, `browser-mobile.png`). Use `--update-baselines` after an intentional
visual change.
