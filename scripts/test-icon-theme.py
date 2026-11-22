# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Check asset integrity, mappings and live Quickshell theme persistence."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent
PIXEL = ROOT / "assets/icons/pixel"


class IconThemeTest(unittest.TestCase):
    @unittest.skipUnless(shutil.which("quickshell"), "Quickshell is needed for runtime checks")
    def test_complete_retro_theme(self):
        with tempfile.TemporaryDirectory(prefix="cartoon-retro-test-") as directory:
            temporary = Path(directory)
            shell = temporary / "shell"
            shell.mkdir()
            for name in ("components", "commons", "modules", "utils", "assets"):
                (shell / name).symlink_to(ROOT / name, target_is_directory=True)
            services = shell / "services"
            services.mkdir()
            for path in (ROOT / "services").iterdir():
                if path.name not in {"WallpaperService.qml", "SoundService.qml"}:
                    (services / path.name).symlink_to(path, target_is_directory=path.is_dir())
            (services / "SoundService.qml").write_text(
                'pragma Singleton\nimport Quickshell\nSingleton { function playSound(name) {} }\n'
            )
            (services / "WallpaperService.qml").write_text(
                'pragma Singleton\nimport Quickshell\nSingleton { signal wallpaperChanged(); function getWallpaper(name) { return ""; } }\n'
            )
            shutil.copyfile(ROOT / "scripts/tests/retro-theme.qml", shell / "shell.qml")
            settings_path = temporary / "config/cartoon-shell/settings.json"
            settings_path.parent.mkdir(parents=True)
            previous = {"theme": "nord", "mode": "dark", "dynamic": False,
                        "font": "DejaVu Sans", "iconTheme": "classic", "styleIcons": "icon",
                        "radius1": 21, "radius2": 15, "radius3": 7, "enableBorder": False}
            settings_path.write_text(json.dumps({"appearance": previous, "general": {"lang": "vi"}}))
            env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software",
                       QT_QUICK_CONTROLS_STYLE="Basic", XDG_CONFIG_HOME=str(temporary / "config"),
                       XDG_STATE_HOME=str(temporary / "state"), XDG_CACHE_HOME=str(temporary / "cache"),
                       RETRO_THEME_SCREENSHOT=str(temporary / "preview.png"))
            for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET"):
                env.pop(name, None)
            for expected, marker in (("apply", "RETRO_THEME_APPLY_PASS"), ("restore", "RETRO_THEME_RESTORE_PASS")):
                env["RETRO_THEME_EXPECT"] = expected
                result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                        text=True, timeout=15)
                self.assertIn(marker, result.stdout, result.stdout)
                for error in ("RETRO_THEME_FAIL", "Binding loop", "ReferenceError", "TypeError", "Unable to assign"):
                    self.assertNotIn(error, result.stdout, result.stdout)
                appearance = json.loads(settings_path.read_text())["appearance"]
                if expected == "apply":
                    self.assertEqual(appearance["theme"], "retro-pixel")
                    self.assertEqual(appearance["retroPrevious"], previous)
                else:
                    self.assertEqual({key: appearance[key] for key in previous}, previous)
            preview = os.environ.get("RETRO_THEME_TEST_PREVIEW")
            if preview:
                shutil.copyfile(temporary / "preview.png", preview)

    def test_pixel_asset_integrity(self):
        manifest = json.loads((PIXEL / "manifest.json").read_text())
        self.assertEqual(len(manifest["icons"]), 76)
        self.assertEqual(len(set(manifest["icons"])), 76)
        for name in manifest["icons"]:
            with self.subTest(icon=name), Image.open(PIXEL / (name + ".png")) as icon:
                self.assertEqual(icon.size, (64, 64))
                self.assertEqual(icon.mode, "RGBA")
                self.assertIsNotNone(icon.getbbox())
                self.assertEqual(icon.getchannel("A").getextrema()[0], 0)
                self.assertGreaterEqual(icon.getchannel("A").getextrema()[1], 240)
                self.assertLessEqual(len({p[:3] for p in icon.getdata() if p[3]}), 64)
                x0, y0, x1, y1 = icon.getbbox()
                self.assertGreaterEqual(min(x0, y0), 4)
                self.assertLessEqual(max(x1, y1), 60)

    @unittest.skipUnless(shutil.which("node"), "Node.js is needed for JavaScript mapping checks")
    def test_mappings_and_direction(self):
        mapping = (ROOT / "utils/IconTheme.js").read_text().removeprefix(".pragma library")
        script = mapping + r'''
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
for (const name of [...Object.values(assets), ...Object.values(glyphs)]) {
    assert.ok(fs.existsSync(path.join(process.argv[1], name + '.png')), name);
}
assert.equal(assetName('file:///test/assets/system/setting.png', '/test/assets'), 'settings');
assert.equal(assetName('/test/assets//system/poweroff.png', '/test/assets'), 'power');
assert.equal(assetName('/other/assets/system/setting.png', '/test/assets'), '');
assert.equal(assetName('image://icon/firefox', '/test/assets'), '');
assert.equal(assetName('/test/assets/battery/battery-2.png', '/test/assets'), '');
assert.equal(glyphName('unknown-symbol'), '');
assert.equal(glyphRotation('keyboard_arrow_up'), 180);
assert.equal(glyphRotation('chevron_left'), 90);
assert.equal(glyphRotation('chevron_right'), -90);
'''
        subprocess.run(["node", "-e", script, str(PIXEL)], check=True)

    @unittest.skipUnless(shutil.which("quickshell"), "Quickshell is needed for runtime checks")
    def test_live_switch_and_persistence(self):
        with tempfile.TemporaryDirectory(prefix="cartoon-icon-test-") as directory:
            temporary = Path(directory)
            shell = temporary / "shell"
            shell.mkdir()
            for name in ("components", "commons", "modules", "utils", "assets"):
                (shell / name).symlink_to(ROOT / name, target_is_directory=True)
            services = shell / "services"
            services.mkdir()
            for path in (ROOT / "services").iterdir():
                if path.name not in {"ThemeService.qml", "SoundService.qml"}:
                    (services / path.name).symlink_to(path, target_is_directory=path.is_dir())
            # Keep runtime checks isolated from wallpaper generation and audio.
            (services / "SoundService.qml").write_text(
                'pragma Singleton\nimport QtQuick\nimport Quickshell\nSingleton { function playSound(name) {} }\n'
            )
            palette = json.loads((ROOT / "assets/themes/matugen.json").read_text())
            (services / "ThemeService.qml").write_text(
                'pragma Singleton\nimport QtQuick\nimport Quickshell\nSingleton { readonly property var theme: ('
                + json.dumps(palette) + ') }\n'
            )
            shutil.copyfile(ROOT / "scripts/tests/icon-theme.qml", shell / "shell.qml")
            settings_path = temporary / "config/cartoon-shell/settings.json"
            settings_path.parent.mkdir(parents=True)
            # An existing config without iconTheme must keep its icon/font choice.
            settings_path.write_text(json.dumps({"appearance": {"styleIcons": "icon"}, "general": {"lang": "vi"}}))
            env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software",
                       QT_QUICK_CONTROLS_STYLE="Basic", XDG_CONFIG_HOME=str(temporary / "config"),
                       XDG_STATE_HOME=str(temporary / "state"), XDG_CACHE_HOME=str(temporary / "cache"),
                       ICON_THEME_SCREENSHOT=str(temporary / "preview.png"),
                       ICON_THEME_SCREENSHOT_CLASSIC=str(temporary / "preview-classic.png"))
            for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "ICON_THEME_EXPECT"):
                env.pop(name, None)
            for expected, marker in (("classic", "ICON_THEME_SWITCH_PASS"), ("pixel", "ICON_THEME_RESTORE_PASS")):
                env["ICON_THEME_EXPECT"] = expected
                result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                        stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                        text=True, timeout=15)
                self.assertIn(marker, result.stdout, result.stdout)
                self.assertNotIn("ICON_THEME_FAIL", result.stdout, result.stdout)
                self.assertNotIn("Binding loop", result.stdout, result.stdout)
                self.assertNotIn("ReferenceError", result.stdout, result.stdout)
                self.assertNotIn("WARN scene:", result.stdout, result.stdout)
            settings = json.loads((temporary / "config/cartoon-shell/settings.json").read_text())
            self.assertEqual(settings["appearance"]["iconTheme"], "pixel")
            self.assertEqual(settings["appearance"]["styleIcons"], "icon")
            # Optional export for visual inspection, outside the isolated test home.
            preview = os.environ.get("ICON_THEME_TEST_PREVIEW")
            if preview:
                shutil.copyfile(temporary / "preview.png", preview)
            classic_preview = os.environ.get("ICON_THEME_CLASSIC_TEST_PREVIEW")
            if classic_preview:
                shutil.copyfile(temporary / "preview-classic.png", classic_preview)


if __name__ == "__main__":
    unittest.main(verbosity=2)
