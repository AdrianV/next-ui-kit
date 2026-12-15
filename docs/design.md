# next-ui-kit design

## Objective

One composable UI library for business applications on every target the Coconut stack supports: native Helder via hxmc and the browser via coconut-vdom/js-gen. Components are typed, portable and themeable; w2ui is a feature reference, not an implementation model.

## Layers

- **`coconut-portable`**: thin compile-time backend interface (`Ui`, HXX forwarding, DOM aliases). Any capability the kit needs beyond markup belongs here or in a portable capability module with implementations in `coconut-helder` and `coconut-vdom`.
- **`nextui.css`**: tokens, `UiCss.load`/`include`, component CSS modules. Native uses Helder's `CssModule`; browser emits a deterministic static stylesheet through `CssScope`.
- **`nextui.primitives`**: layout and display primitives, buttons, links, `Card` with named slots. No backend imports.
- **`nextui.forms`**: `Field`, `Form`, `FormState`/`ModelFormState`, all field controls, validation rules and listbox/combobox interactions. `nextui.util.Locale` is the format/parse/i18n layer.
- **`nextui.feedback`**: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- **`nextui.overlays`**: app-owned `OverlayController`/`OverlayHost` (confirm/alert/prompt promises, toasts), declarative `Modal`/`Drawer`, anchored `Popover`/`Dropdown`/`Tooltip`, `Menu` and `ContextMenu`. Focus traps, focus return, Escape/back/backdrop dismissal, scroll lock and viewport-clamped flip/shift/pointer positioning are built in.
- **`nextui.data`**: `Column<T>`, `DataSource<T>`, `DataTable<T>` with local/remote query pipeline, selection, edits, cell range, column layout, state save/restore, CSV and row detail.
- **`nextui.layout`**: `AppShell` (responsive sidebar Drawer), `Layout`, `Pane`, `Splitter` (drag/keyboard, collapse, nested).
- **`nextui.nav`**: `Toolbar`, `Tabs`, `Sidebar`/`TreeNav`, `MenuBar`, `Breadcrumbs`, `Pagination`, `Accordion`, `List`, `VirtualList`.
- **0.1 release + parity/grid update**: gallery/story app (`tests/gallery`) and per-backend visual baselines, accessibility audit, component/token docs, performance pass and parity report; the follow-up update adds portable temporal pickers, system file dialog, outside-click dismissal, select sizing, 5,000-row virtual scrolling, drag/keyboard column moving and the editable/paged/virtual/fixed grid story. See [parity-report.md](parity-report.md), [components.md](components.md), [tokens.md](tokens.md), [accessibility-audit.md](accessibility-audit.md) and [../CHANGELOG.md](../CHANGELOG.md).
- **Later work**: phase 6 TIM migration on the kit; data-grid column groups/tree-group rows, native multi-file selection, virtual+row-detail, row drag reorder, schema-driven form generation, and remaining TreeNav/overlay polish.

## API conventions

- **Composition first.** Free-form content uses Coconut `children`; components with multiple regions use named slots (`Card`: `header`/`body`/`footer`; `Modal`/`Drawer`: `body`/`footer`; `Popover`: `trigger`/`content`). Named slots work through HXX complex attributes, so slot tags contain arbitrary composition. Data-heavy widgets (table columns, toolbar items, tree nodes, tabs) use typed descriptor arrays and return `coconut.ui.RenderResult` from render callbacks.
- **Portable capabilities.** `portable.Platform` provides viewport/rect geometry, focus/active element, focusable tab order, `scrollIntoView`, resize and focus-within subscriptions, dark/reduced-motion preferences, clipboard, scroll lock and back interception; native uses the Helder document host and `App`, browser uses the DOM and history. Components only use `portable.Dom.*` types. File picking is deferred to phase 2 with `FileField` because native uses Helders' window dialog and browser a File input.
- **Typed descriptors, no magic strings.** Use `enum abstract` types for closed sets (variant, size, tone, alignment, icon name, input type) and typed accessors for data; avoid `Dynamic` in public component APIs.
- **Controlled-first.** Inputs take `value`/`checked` and `onChange`; transient interaction state is internal. Overlays and widgets with open/active state use `open`/`active` plus change callbacks.
- **Handles for imperative needs.** Focus, scroll-into-view, validation/submit, close and export are exposed through typed handles passed via `coconut.ui.Ref<Handle>`; there is no singleton widget registry.
- **Backend neutrality.** Components never import `helder.*`, `js.*` or `coconut.vdom`; event handlers use the portable `Dom.*` aliases. Any new DOM capability needed by a component is added to the portable layer with both implementations and a fixture. `coconut-portable` is a compile-time interface over the selected backend: browser builds link `coconut.vdom` (+ the `coconut-portable/overlays/coconut_vdom` patch modules), native builds link `coconut-helder`; see `coconut-portable/README.md` for the wiring.
- **Accessibility.** Semantic elements, `aria-*` state, accessible names for icon-only controls, focus-visible styling and keyboard activation are part of component acceptance; tooltips open on hover and focus, context menus focus their panel, and dialogs/drawers trap and restore focus.

## Styling

- Semantic CSS custom properties are the theming contract (`tokens.css`); light/dark/density are selected with `prefers-color-scheme` and `data-*` attributes.
- Component CSS modules contain structure and state styling; application classes are additive.
- The web browser output is static, deterministic CSS; no runtime style injection. Native CSS uses Helder's CSS engine, so rules must stay inside the subset both backends support (gated by fixtures).
- `@layer`/container queries/advanced features are introduced only after a two-backend fixture proves them.

## Testing model

- Shared fixture views (`tests/kit/shared`) render the same tree on both backends; the gallery (`tests/gallery/shared`) composes the kit as a story app, including the complete grid story (editable, paged, 5,000-row virtual and fixed-column read-only grids).
- Portable capabilities used by the parity/grid update: `Platform.onOutsideClick` (popover dismissal), `Platform.scrollTop`/`setScrollTop`/`scrollLeft`/`setScrollLeft`/`onScroll` (virtual grid and fixed-column tests), `Platform.startPointerDrag` (header column moving), `Platform.pickFiles`/`hasSystemFileDialog` (system file dialog) and `Platform.startPointerDrag`-based column reordering.
- Native assertions use Helder DOM and `CssCascade` computed styles; browser assertions use DOM APIs and `getComputedStyle`.
- `check-kit` verifies deterministic browser CSS, controlled behavior, keyboard/focus/ARIA and compile-time failures (misspelt typed class names, unsupported CSS with source locations).
- `check-gallery` builds the interactive native gallery (`tests/gallery/native`, a real `UiWindow` app; smoke-run when a display exists), the headless native visual lane (`tests/gallery/native-visual`, Page + SoftCanvas) and the browser lane (CDP) at 1280×900, 768×900 and 390×844; runs overlay/modal/toolbar/mobile-drawer/story-switch and ARIA/id checks, records perf samples and compares committed per-backend visual baselines (`tests/gallery/baselines`). Backends are not cross-compared pixel-for-pixel.
- All fixture and gallery runs honor `prefers-reduced-motion: reduce` for deterministic visual captures; the spinner stops animating under that preference.
