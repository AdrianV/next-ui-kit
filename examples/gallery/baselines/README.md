# Gallery visual baselines

Recorded reference images for the gallery example, one per backend and viewport:

- `native-desktop.png`, `native-mobile.png` — Helder `Page` + `SoftCanvas` captures (`examples/gallery/native-visual`). The interactive native app is `examples/gallery/native` (`UiWindow`); it is smoke-tested by `check-gallery` when a display is available and is not part of the screenshot baseline.
- `browser-desktop.png`, `browser-mobile.png` — Chromium CDP captures at 1280×900 and 390×844 (`examples/gallery/browser`).

Regenerate and update them after an intentional visual change from the `next-ui` workspace root:

```sh
node tests/scripts/check-gallery.mjs --update-baselines
```

Normal runs compare the current screenshot hashes to these files and record the result in `bin/gallery/report.json`; a mismatch is reported as `GALLERY_BASELINE_DIFF` rather than a hard failure so the lane stays portable across Chromium/font versions. Additional story screenshots (`browser-data.png`, `browser-mobile-data.png`, `browser-lookup.png`, `browser-mobile-lookup.png`, `browser-lists.png`, `browser-mobile-lists.png`, `browser-controls.png`, `browser-mobile-controls.png`, `native-data.png`, `native-lookup.png`, `native-lists.png`, `native-controls.png`, ...) are generated under `bin/gallery/` for review.
