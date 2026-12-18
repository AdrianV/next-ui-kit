# next-ui-kit (`nextui`)

Portable, composable business UI components for Coconut. One Haxe source compiles for native Helder (`coconut-helder` + hxmc) and the browser (`coconut-vdom`): typed `View`s with HXX markup, explicit state/callbacks, slots and typed descriptors instead of DOM strings or global widget registries.

[Live demo](https://adrianv.github.io/next-ui-kit/) · [Example gallery](examples/gallery) · [Components](docs/components.md) · [Design](docs/design.md) · [Tokens](docs/tokens.md) · [Changelog](CHANGELOG.md)

![next-ui gallery example](examples/gallery/baselines/browser-desktop.png)

## Example gallery

The gallery app in [examples/gallery](examples/gallery) is the quickest way to see the kit assembled: Overview, Forms (including locale-aware inputs), Navigation, Data grid, Lookups, Lists, Selection and Mobile stories.

- `examples/gallery/src/gallery` — gallery shell and overview story
- `examples/gallery/src/kit` — reusable demo stories used by the gallery
- `examples/gallery/native` — interactive Helder window app (`UiWindow`)
- `examples/gallery/browser` — browser entry and build config
- `examples/live` — committed browser build served as the live demo
- `examples/gallery/native-visual` — headless Helder visual capture for baselines

The gallery header has a theme picker (`System`, `Light`, `Dark`), backed by `nextui.Theme` and the CSS token themes in `src/nextui/css/tokens.css`.

## Dependencies

- Haxe 5 preview / hxmc toolchain and haxelib.
- Haxe libraries: `tink_hxx`, `tink_domspec` 0.5.0, `coconut.diffing`, `coconut.data`. Browser builds also need `xDOM` and `coconut.vdom`.
- Workspace layout (sibling repositories):

```text
next-ui/
  coconut-helder/
  coconut-portable/
  helder/
  next-ui-kit/
```

- Native builds need the hxmc runtime objects for the target (for example `windows-x86_64`, installed with hxmc).
- Node.js is only needed for the Helder CLI and the workspace test scripts; the example's `build.hxml` and `browser.hxml` invoke the compiler directly.

## Build the example gallery app

### Native app (Windows x86-64)

From `examples/gallery`, using hxmc's `haxe` (or `hxmc`):

```sh
haxe build.hxml
```

This writes `examples/gallery/bin/gallery-app.exe` (`-D helder.soft`, CPU rasterizer, no GPU required). On other hosts use the Helder CLI from the `next-ui` workspace root:

```sh
node helder/helder/tools/cli/run.mjs build next-ui-kit/examples/gallery/native -o bin/gallery-app
```

On Windows, give the output an `.exe` suffix (`-o bin\gallery-app.exe`).

### Browser app and live demo

From `examples/gallery/browser`, with the hxmc JS generator that supports `-D js.mode=modules`:

```sh
haxe browser.hxml
```

The build writes `app.js`, its ES modules and `nextui.css` into `examples/live`; `examples/live/index.html` is the page (the folder includes `.nojekyll` so GitHub Pages serves `_hx.js`). Serve that folder with any static file server to run it locally.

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

Components use typed `enum abstract` values (`Variant`, `Size`, `Tone`, `Space`, `Direction`, `Align`, `Justify`, `TextVariant`, `HeadingLevel`, `IconName`, `ButtonType`, `TextInputType`). Inputs are controlled: pass `value`/`checked` and `onChange`; buttons expose `onPress`; pass app classes through `className`. All visuals come from CSS tokens in `src/nextui/css/tokens.css`; load component CSS through `nextui.css.UiCss`.

## Documentation

- [docs/components.md](docs/components.md) — component catalog and API notes
- [docs/design.md](docs/design.md) — architecture and backend wiring
- [docs/selection-guide.md](docs/selection-guide.md) — which collection/control to use
- [docs/tokens.md](docs/tokens.md) — design tokens and theming
- [docs/accessibility-audit.md](docs/accessibility-audit.md) — roles, labels, keyboard behavior
- [docs/parity-w2ui.md](docs/parity-w2ui.md), [docs/parity-framework7.md](docs/parity-framework7.md) — feature inventories
- [CHANGELOG.md](CHANGELOG.md) — release history
