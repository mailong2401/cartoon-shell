# Retro Pixel icons

76 icons generated with OpenAI's built-in `image_gen` tool using the project's
classic desktop reference and the existing shell subjects as visual references.
The source is retained in `source-atlas.png`; individual PNGs are the runtime
assets. The 12 additional Settings subjects are retained in `settings-atlas.png`;
their prompt is in `settings-generation-prompt.txt`, and their row-major order
is recorded in `manifest.json` under `supplemental_sources`.
No third-party icon pack was downloaded.

Art direction: silver controls, blue networking, green hardware and gold folders;
fine dark outlines, restrained bevels and small highlights. Each icon is centered
in a 64×64 transparent canvas, with at most 64 RGB colors and fractional edge alpha.
Smooth downscaling preserves thin outlines without coarse, jagged pixel blocks.
Mipmaps are disabled.

The generation prompt requested a transparent 8×8 atlas with 64 separate,
centered icons, matching the classic desktop reference, without labels or grid
lines. The retained prompt is in `generation-prompt.txt`. The exact
row-major subjects are recorded in `manifest.json` under `icons`.

Regenerate normalized files from the retained atlas:

```sh
uv run scripts/prepare-pixel-icons.py
```

`utils/IconTheme.js` maps original shell asset paths and named Material glyphs to
these icons. Settings navigation and controls use `SettingsIcon.qml` for equal
padding, square bounds and centered artwork in both image and font modes. In the
Pixel theme, both modes use the same colored assets. Font/workspace style cards
still show the actual selectable artwork. Unmapped images (flags, mascots and desktop/tray provider icons) keep
their original resolution. Unmapped font symbols keep native text rendering.
Wallpaper, album art, avatars and file photo thumbnails retain normal rendering.
