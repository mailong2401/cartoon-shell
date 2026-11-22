# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Normalize bold, simplified pixel atlases into consistent 64px icon masters."""

import json
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "assets/icons/pixel"
NAMES = [
    "settings", "power", "reboot", "sleep", "lock", "logout", "launcher", "search",
    "cpu", "memory", "disk", "wifi-full", "wifi-medium", "wifi-low", "wifi-off", "bluetooth",
    "volume-high", "volume-medium", "volume-low", "volume-mute", "brightness", "battery-full", "battery-low", "battery-charge",
    "home", "paint", "network", "mixer", "performance", "keyboard", "shortcuts", "wallpaper",
    "clock", "fonts", "icons", "effects", "panel", "cursor", "border", "layout",
    "folder", "file", "documents", "downloads", "pictures", "music", "video", "archive",
    "sun", "moon", "cloud", "sun-cloud", "rain", "thunder", "snow", "fog",
    "play", "pause", "previous", "next", "close", "plus", "check", "chevron",
]
SETTINGS_NAMES = [
    "language", "calendar", "startup", "behavior",
    "notifications", "privacy", "info", "minus",
    "trash", "warning", "refresh", "accessibility",
]


def grid_boundaries(alpha, axis, bands=8):
    """Find transparent gutters instead of trusting a generated uniform grid."""
    length = alpha.height if axis == "y" else alpha.width
    runs, start = [], None
    for position in range(length + 1):
        box = (0, position, alpha.width, position + 1) if axis == "y" else (position, 0, position + 1, alpha.height)
        count = sum(value >= 150 for value in alpha.crop(box).getdata()) if position < length else 0
        if count > 20 and start is None:
            start = position
        elif count <= 20 and start is not None:
            if position - start >= 20:
                runs.append((start, position - 1))
            start = None
    assert len(runs) == bands, f"Expected {bands} {axis} bands, found {runs}"
    return [0] + [(left[1] + right[0]) // 2 for left, right in zip(runs, runs[1:])] + [length]


def prepare_atlas(source, names, grid):
    atlas = Image.open(OUTPUT / source).convert("RGBA")
    assert atlas.getextrema()[3][0] == 0, "Atlas must have transparent background"
    columns = grid_boundaries(atlas.getchannel("A"), "x", grid[0])
    rows = grid_boundaries(atlas.getchannel("A"), "y", grid[1])
    for index, name in enumerate(names):
        column, row = index % grid[0], index // grid[0]
        bounds = (columns[column], rows[row], columns[column + 1], rows[row + 1])
        icon = atlas.crop(bounds)
        # Keep generated artwork cleanly separated from transparent gutters.
        icon.putalpha(icon.getchannel("A").point(lambda value: 0 if value < 32 else value))
        icon = icon.crop(icon.getbbox())
        icon.thumbnail((56, 56), Image.Resampling.NEAREST)
        canvas = Image.new("RGBA", (64, 64))
        canvas.paste(icon, ((64 - icon.width) // 2, (64 - icon.height) // 2))
        icon = canvas
        # A compact palette keeps the flat fills legible at small UI sizes.
        alpha = icon.getchannel("A")
        icon = icon.convert("RGB").quantize(colors=16, dither=Image.Dither.NONE).convert("RGBA")
        icon.putalpha(alpha)
        assert icon.getbbox(), f"Empty icon: {name}"
        icon.save(OUTPUT / f"{name}.png", optimize=True)


def prepare():
    prepare_atlas("source-atlas.png", NAMES, (8, 8))
    prepare_atlas("settings-atlas.png", SETTINGS_NAMES, (4, 3))
    all_names = NAMES + SETTINGS_NAMES
    manifest = {
        "name": "Retro Pixel", "icon_size": [64, 64], "grid": [8, 8],
        "source": "source-atlas.png", "generator": "OpenAI image_gen (built-in)",
        "reference": "Previous desktop atlases supply subject order; simplified pixel redraw with bold dark outlines",
        "normalization": "Detect transparent gutters, remove alpha residue, center 56px artwork at 64px, 16 colors",
        "filtering": "nearest-neighbor pixel rendering; no mipmaps", "icons": all_names,
        "supplemental_sources": [{"source": "settings-atlas.png", "grid": [4, 3], "icons": SETTINGS_NAMES}],
    }
    (OUTPUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(f"Prepared {len(all_names)} transparent 64x64 desktop icons in {OUTPUT}")


if __name__ == "__main__":
    prepare()
