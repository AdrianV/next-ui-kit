# next-ui-kit (`nextui`)

A portable, composable business UI library for Coconut. One component source compiles for native Helder (`coconut-helder` + hxmc) and the browser (`coconut-vdom` + hxmc js-gen), with no backend `#if` in components.

The design is informed by [w2ui](https://github.com/vitmalina/w2ui)'s feature set, but not its JavaScript usage: components are typed Coconut Views with HXX markup, explicit state/callbacks, slots and typed descriptors instead of DOM strings or global widget registries. See [docs/parity-w2ui.md](docs/parity-w2ui.md) for the feature inventory and [docs/design.md](docs/design.md) for conventions.

## Components

- **Primitives**: `Box`, `Stack`, `Surface`, `Card` (named `header`/`body`/`footer` slots), `Text`, `Heading`, `Icon`, `Divider`, `Spacer`, `ScrollArea`, `Button`, `IconButton`, `Link`.
- **Forms**: `TextField`, `TextArea`, `Checkbox`, `Toggle`.
- **Feedback**: `Alert`, `Badge`, `Progress`, `Spinner`, `Skeleton`, `EmptyState`.
- **Overlays**: `OverlayController` + `OverlayHost` (confirm/alert/prompt promises, toasts), `Modal`, `Drawer`, `Popover`, `Tooltip`, `Menu`/`MenuItem`, `Dropdown`, `ContextMenu`. Focus trap, focus return, Escape/back/backdrop dismissal and body scroll lock are built in.
- **Styling**: semantic CSS custom properties (light/dark/density), component CSS modules, typed scoped class names.
- **Portable platform capabilities** (`portable.Platform`): viewport, element rects, focus/active element, focusable tab order, scrollIntoView, resize and focus-within subscriptions, dark/reduced-motion preferences, clipboard, scroll lock and back interception — implemented for native Helder and the browser.

## Usage

```haxe
import nextui.Space;
import nextui.Variant;
import nextui.primitives.Button;
import nextui.primitives.Stack;
import nextui.forms.TextField;

class Example extends coconut.ui.View {
	@:state var name = "";

	function render()
		<Stack gap={Space.Md} direction={Row}>
			<TextField id="name" value={name} onChange={v -> name = v} placeholder="Name" />
			<Button variant={Variant.Primary} onPress={save}>Save</Button>
		</Stack>;
}
```

Components use typed `enum abstract` values (`Variant`, `Size`, `Tone`, `Space`, `Direction`, `Align`, `Justify`, `TextVariant`, `HeadingLevel`, `IconName`, `ButtonType`, `TextInputType`). Inputs are controlled: pass `value`/`checked` and `onChange`; buttons expose `onPress`; pass app classes through `className` (structural classes are kept).

## Styling

All visuals come from `src/nextui/css/tokens.css`:

- `--nextui-color-*`, `--nextui-space-*`, `--nextui-radius-*`, `--nextui-font-*`, `--nextui-control-*`, `--nextui-focus-ring`, `--nextui-shadow-*`, `--nextui-z-*`.
- Override tokens to restyle the kit; no component source changes are needed.
- Light is the default. Dark follows `prefers-color-scheme: dark` unless `data-theme` is set on an ancestor; `data-theme="dark"` / `data-theme="light"` force a theme. `data-density="compact"` gives the desktop density while the default is comfortable/touch-sized.
- Component CSS lives in `src/nextui/css/components/*.module.css`. Structural selectors are single scoped classes plus `data-*` state attributes; application classes are added through `className`.

### CSS pipeline (`nextui.css.UiCss`)

`UiCss.load("nextui/css/components/button.module.css")` returns typed, scoped class names from the same `CssScope` implementation on both targets:

- **native (`target.name == "hxmc"`)**: delegates to Helder's `CssModule` (build-time registration and development swaps);
- **browser (`target.name == "js"`)**: generates the names type and writes one deterministic stylesheet after typing to `-D nextui.css.out=<path>` (default `nextui.css` in the working directory). There is no runtime stylesheet injection.

Loading any module also registers `tokens.css` and `base.css`. Scoped names hash the CSS path from the project root; set the same root on both lanes with `-D helder.root=<path>` (native) and `-D nextui.css.root=<path>` (browser). The kit's fixtures do this so builds are reproducible.

## Testing

The cross-backend fixture lives in the next-ui workspace:

```sh
node tests/scripts/check-kit.mjs
```

It builds the shared fixture for native and browser: 187 native checks and 185 browser checks at 800px, run again under a 360×640 mobile emulation (Chrome DevTools Protocol) covering the bottom drawer's fit. It asserts DOM structure, ARIA/state attributes, controlled input behavior, computed styles, tokens/themes/density, platform capabilities, feedback components, focus traps/return focus, Escape/back/backdrop dismissal, scroll lock, controller-driven confirm/alert/prompt flows, toasts, context menus, media/clipboard/resize, and anchored popup flip/shift placement. It also checks deterministic browser CSS and compiles negative fixtures (misspelt class name, unsupported CSS with source location). Reports and screenshots are written under `bin/kit/`: native `native/screenshot.png` (1100×900, captured by painting the shared fixture through Helder `Page` + `SoftCanvas`), browser `browser/screenshot.png` (1100×900, CDP device metrics) and `browser/mobile.png` (360×640). Native style checks use Helder's computed-style cascade while interaction/geometry tests run against a native Helder `Page`.

### Overlays

Create one `OverlayController` per application and render one `<OverlayHost controller={...} />`; dialogs/toasts are explicit app state, not globals:

```haxe
final overlays = new OverlayController();
// <OverlayHost controller={overlays} />
overlays.confirm({title: "Delete?", message: "This cannot be undone."})
  .handle(outcome -> { /* true when confirmed, false on cancel/Escape/backdrop */ });
```

`Modal` and `Drawer` are declarative (`open`, `onClose`, named `body`/`footer` slots) with focus trap, focus return, Escape/back/backdrop dismissal and body scroll lock. `Popover` (`trigger` + `content` slots), `Dropdown`, `ContextMenu` and `Tooltip` measure viewport geometry and clamp/flip inside the viewport; `Tooltip` opens on hover and keyboard focus.
