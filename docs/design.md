# next-ui-kit design

## Objective

One composable UI library for business applications on every target the Coconut stack supports: native Helder via hxmc and the browser via coconut-vdom/js-gen. Components are typed, portable and themeable; w2ui is a feature reference, not an implementation model.

## Layers

- **`coconut-portable`**: thin compile-time backend interface (`Ui`, HXX forwarding, DOM aliases). Any capability the kit needs beyond markup belongs here or in a portable capability module with implementations in `coconut-helder` and `coconut-vdom`.
- **`nextui.css`**: tokens, `UiCss.load`/`include`, component CSS modules. Native uses Helder's `CssModule`; browser emits a deterministic static stylesheet through `CssScope`.
- **`nextui.primitives`**: layout and display primitives, buttons and links. No backend imports.
- **`nextui.forms`**: controlled input controls, fields and forms (fields/form/validation arrive in later phases).
- **Later phases**: `nextui.overlays`, `nextui.nav`, `nextui.data`, `nextui.feedback`, `nextui.util` (format/parse/i18n/validation) as laid out in `plans/004-nextui-business-kit.md`.

## API conventions

- **Composition first.** Free-form content uses Coconut `children` (and optional named slots such as Card's `header`/`footer`); data-heavy widgets (table columns, toolbar items, tree nodes, tabs) use typed descriptor arrays and return `coconut.ui.RenderResult` from render callbacks.
- **Typed descriptors, no magic strings.** Use `enum abstract` types for closed sets (variant, size, tone, alignment, icon name, input type) and typed accessors for data; avoid `Dynamic` in public component APIs.
- **Controlled-first.** Inputs take `value`/`checked` and `onChange`; transient interaction state is internal. Overlays and widgets with open/active state use `open`/`active` plus change callbacks.
- **Handles for imperative needs.** Focus, scroll-into-view, validation/submit, close and export are exposed through typed handles passed via `coconut.ui.Ref<Handle>`; there is no singleton widget registry.
- **Backend neutrality.** Components never import `helder.*` or `js.*`; event handlers use the portable `Dom.*` aliases. Any new DOM capability needed by a component is added to the portable layer with both implementations and a fixture.
- **Accessibility.** Semantic elements, `aria-*` state, accessible names for icon-only controls, focus-visible styling and keyboard activation are part of component acceptance.

## Styling

- Semantic CSS custom properties are the theming contract (`tokens.css`); light/dark/density are selected with `prefers-color-scheme` and `data-*` attributes.
- Component CSS modules contain structure and state styling; application classes are additive.
- The web browser output is static, deterministic CSS; no runtime style injection. Native CSS uses Helder's CSS engine, so rules must stay inside the subset both backends support (gated by fixtures).
- `@layer`/container queries/advanced features are introduced only after a two-backend fixture proves them.

## Testing model

- Shared fixture views (`tests/kit/shared`) render the same tree on both backends.
- Native assertions use Helder DOM and `CssCascade` computed styles; browser assertions use DOM APIs and `getComputedStyle`.
- `check-kit` also verifies deterministic browser CSS and compile-time failures (misspelt typed class names, unsupported CSS with source locations).
- Per-backend screenshots are kept when possible; native visual capture currently records the known Coconut-mount/SoftCanvas limitation.
