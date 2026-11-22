# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Exercise launcher idle, pointer, keyboard and rapid-click feedback in isolation."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from PIL import Image, ImageChops


ROOT = Path(__file__).resolve().parent.parent


def main():
    with tempfile.TemporaryDirectory(prefix="cartoon-launcher-") as directory:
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
        palette = json.loads((ROOT / "assets/themes/retro-pixel.json").read_text())
        (services / "ThemeService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { readonly property var theme: ('
            + json.dumps(palette) + ') }\n'
        )
        (services / "SoundService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { function playSound(name) {} }\n'
        )
        shutil.copyfile(ROOT / "scripts/tests/launcher-animation.qml", shell / "shell.qml")
        config = temporary / "config/cartoon-shell"
        config.mkdir(parents=True)
        (config / "settings.json").write_text(json.dumps({
            "appearance": {"iconTheme": "classic", "font": "DejaVu Sans"},
        }))
        captures = temporary / "frames"
        captures.mkdir()
        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software",
                   QT_QUICK_CONTROLS_STYLE="Basic", XDG_CONFIG_HOME=str(temporary / "config"),
                   XDG_STATE_HOME=str(temporary / "state"), XDG_CACHE_HOME=str(temporary / "cache"),
                   LAUNCHER_CAPTURE_DIR=str(captures))
        for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "SWAYSOCK"):
            env.pop(name, None)
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=15)
        failures = any(marker in result.stdout for marker in (
            "LAUNCHER_FAIL", "WARN scene:", "ERROR", "ReferenceError", "TypeError", "Binding loop"))
        if failures or "LAUNCHER_PASS" not in result.stdout:
            raise SystemExit(result.stdout)
        paths = sorted(captures.glob("frame-*.png"))
        frames = [Image.open(path).convert("RGB") for path in paths]
        assert len(frames) >= 40, "Expected idle, hover and click captures"
        # Compare the artwork itself, excluding changing captions.
        idle = frames[2].crop((125, 65, 190, 140))
        hover = frames[13].crop((125, 65, 190, 140))
        assert ImageChops.difference(idle, hover).getbbox(), "Hover did not change the rendered icon"
        preview = os.environ.get("LAUNCHER_TEST_PREVIEW")
        if preview:
            frames[0].save(preview, save_all=True, append_images=frames[1:], duration=70, loop=0)
            print("Animation preview:", preview)
        print("PASS: idle, real pointer hover, press/release, click feedback, keyboard, rapid clicks, hidden/disabled states and pixel theme.")
        shutil.copyfile(ROOT / "scripts/tests/launcher-panel-animation.qml", shell / "shell.qml")
        panel_captures = temporary / "panel-frames"
        panel_captures.mkdir()
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)],
                                env=dict(env, LAUNCHER_PANEL_CAPTURE_DIR=str(panel_captures)),
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=25)
        if "LAUNCHER_PANEL_PASS" not in result.stdout or any(marker in result.stdout for marker in (
            "LAUNCHER_PANEL_FAIL", "WARN scene:", "ERROR", "ReferenceError", "TypeError", "Binding loop")):
            raise SystemExit(result.stdout)
        print("PASS: launcher panel sidebar/app/search idle, pointer feedback, confirmations, immediate app launch, keyboard, filtering, viewport culling and hidden-window pause.")
        panel_preview = os.environ.get("LAUNCHER_PANEL_TEST_PREVIEW")
        if panel_preview:
            frames = [Image.open(path).convert("RGB") for path in sorted(panel_captures.glob("frame-*.png"))]
            frames[0].save(panel_preview, save_all=True, append_images=frames[1:], duration=70, loop=0)
            print("Panel animation preview:", panel_preview)


if __name__ == "__main__":
    main()
