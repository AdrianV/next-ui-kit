# Styling and token guide

Everything visible in `nextui` is driven by semantic CSS custom properties in
[`src/nextui/css/tokens.css`](../src/nextui/css/tokens.css). Component rules live in
`src/nextui/css/components/*.module.css`; `base.css` sets the page defaults. Override tokens
or add application classes through `className` — no component source changes are required.

## Token reference

### Colour

| Token | Default (light) | Use |
| --- | --- | --- |
| `--nextui-color-bg` | `#f4f6f9` | App/page background |
| `--nextui-color-surface` | `#ffffff` | Cards, panels, popovers, inputs |
| `--nextui-color-surface-muted` | `#eef2f7` | Table headers, skeleton blocks, subtle fills |
| `--nextui-color-text` | `#1a2029` | Primary text |
| `--nextui-color-text-muted` | `#5a6472` | Hints, captions, metadata |
| `--nextui-color-border` | `#d3dae3` | Default borders and separators |
| `--nextui-color-border-strong` | `#aeb8c4` | Hover/active borders, emphasized dividers |
| `--nextui-color-primary` / `-hover` | `#1f5fd6` / `#194fb4` | Primary actions, focus accents, selected states |
| `--nextui-color-on-primary` | `#ffffff` | Text/icons on primary fills |
| `--nextui-color-danger` / `-hover` | `#c62828` / `#a61e1e` | Destructive actions, errors |
| `--nextui-color-success` | `#1b7a4b` | Success badges/alerts/progress |
| `--nextui-color-warning` | `#a85f00` | Warning states |
| `--nextui-color-info` | `#0066b3` | Informational emphasis |
| `--nextui-color-focus` | `#3b82f6` | Focus outlines and active rings |
| `--nextui-color-disabled-bg` / `-text` | `#e9edf3` / `#8b95a3` | Disabled controls |
| `--nextui-color-backdrop` | `rgba(15, 23, 42, 0.45)` | Modal/drawer backdrop |
| `--nextui-color-scrollbar-track` / `-thumb` / `-thumb-hover` | light/dark token pairs | Browser scrollbar track/thumb colours |

### Typography

| Token | Default | Use |
| --- | --- | --- |
| `--nextui-font-sans` | system UI stack | All text by default |
| `--nextui-font-size-xs` … `-2xl` | 12, 13, 14, 16, 20, 26 px | Captions through page headings |
| `--nextui-line-height-normal` / `-tight` | 1.4 / 1.2 | Body / headings |
| `--nextui-font-weight-normal` / `-medium` / `-bold` | 400 / 500 / 600 | Labels / emphasis / headings |

### Spacing, radius and borders

| Token | Default | Use |
| --- | --- | --- |
| `--nextui-space-0` … `-6` | 0, 4, 8, 12, 16, 24, 32 px | `Space` enum and internal gaps/padding |
| `--nextui-radius-none` … `-pill` | 0, 4, 6, 10, 999 px | Corners, pills/badges |
| `--nextui-border-width` | 1px | Borders and separators |

### Controls, focus and elevation

| Token | Default | Use |
| --- | --- | --- |
| `--nextui-control-height-sm` / `-md` / `-lg` | 28 / 34 / 42 px | Inputs and buttons by `Size` |
| `--nextui-control-padding-sm` / `-md` / `-lg` | 6px 8px / 8px 12px / 10px 14px | Control padding |
| `--nextui-focus-ring` | 3px blue halo | `:focus-visible` rings |
| `--nextui-shadow-sm` / `-md` | soft raise / popover shadow | Cards, menus, popovers |
| `--nextui-z-modal` / `-drawer` / `-popover` / `-tooltip` / `-toast` | 1000 / 1000 / 1100 / 1200 / 1300 | Overlay stacking |
| `--nextui-safe-top` / `-right` / `-bottom` / `-left` | 0px | Host-set safe-area insets (notch/home indicator); 0px by default so native does not depend on `env()`. Consumed by Navbar (top), Tabbar/Fab/Sheet footer/full-screen Modal (bottom), Fab/Modal (sides) and AppShell horizontal insets. Set them on `:root` or a theme container in the host. |

## Themes and density

- **Light** is the default (`:root`).
- **Dark** follows the OS via `@media (prefers-color-scheme: dark)` unless `data-theme` is set on
  an ancestor (`:root:not([data-theme])`). `data-theme="dark"` and `data-theme="light"` force a
  theme on any container. In the fixtures the attribute is set on the document root; the gallery
  header switches System/Light/Dark through `nextui.Theme`. The same theme blocks set
  `color-scheme` and the scrollbar token colours (`scrollbar-color` on `html`) so native and
  WebKit/Chromium scrollbars follow the selected theme.
- **Density**: `data-density="compact"` on a container tightens control heights, padding and the
  middle font size; the default is comfortable/touch-sized. Place it on the app root (not on
  `:root` only) so all descendants inherit.
- **Reduced motion**: `.spinner` animation stops and Sheet/Picker/PullToRefresh/list transitions
  are disabled under `@media (prefers-reduced-motion: reduce)`; the gallery captures emulate that
  preference.

Example override in application CSS:

```css
:root {
  --nextui-color-primary: #0f766e;
  --nextui-color-primary-hover: #115e59;
  --nextui-focus-ring: 0 0 0 3px rgba(15, 118, 110, 0.35);
  --nextui-radius-md: 8px;
}
[data-theme="dark"] {
  --nextui-color-primary: #5eead4;
  --nextui-color-primary-hover: #99f6e4;
  --nextui-color-on-primary: #042f2e;
}
```

## CSS modules and deterministic output

```haxe
import nextui.css.UiCss;
static final css = UiCss.load("nextui/css/components/button.module.css");
```

- `UiCss.load(...)` returns typed scoped class names from a single `CssScope` implementation on
  both targets; a misspelt `css.*` name is a compile error.
- **Native** (`hxmc`): delegates to Helder's `CssModule` and computed-style cascade.
- **Browser** (`js`): generates the class-name type and writes one deterministic stylesheet to
  `-D nextui.css.out=<path>` after typing — no runtime stylesheet injection. Two clean builds
  produce byte-identical CSS (checked by `check-kit` and `check-gallery`).
- Loading any module registers `tokens.css` and `base.css`. Set the project root with
  `-D helder.root=<path>` (native) and `-D nextui.css.root=<path>` (browser); the fixtures do.
- Structural class names are scoped; application classes passed through `className` are joined
  after them and are never rewritten.

## Adding a component style

1. Put the rules in `src/nextui/css/components/<name>.module.css`; use only `--nextui-*` tokens
   (or component-local custom properties defined from tokens).
2. Use structural selectors: the scoped class plus `data-*` state attributes (`data-tone`,
   `data-size`, `data-selected`, ...). Do not rely on element tag selectors for app-facing style.
3. Load the module once via `UiCss.load` in the component; `className` should be appended with
   `Classes.join(css.root, className)`.
4. Run `node tests/scripts/check-kit.mjs` (and the gallery lane for visual changes) so the CSS
   determinism and negative compile fixtures stay green.
