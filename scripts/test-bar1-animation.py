# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Exercise style 1 against fake audio/player/network/backlight devices."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent


def main():
    with tempfile.TemporaryDirectory(prefix="cartoon-bar1-") as directory:
        temporary = Path(directory)
        shell = temporary / "shell"
        shell.mkdir()
        for name in ("components", "commons", "modules", "utils", "assets"):
            (shell / name).symlink_to(ROOT / name, target_is_directory=True)
        services = shell / "services"
        services.mkdir()
        for path in (ROOT / "services").iterdir():
            if path.name not in {"ThemeService.qml", "SoundService.qml", "WeatherService.qml"}:
                (services / path.name).symlink_to(path, target_is_directory=path.is_dir())
        palette = json.loads((ROOT / "assets/themes/retro-pixel.json").read_text())
        (services / "ThemeService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { readonly property var theme: (' + json.dumps(palette) + ') }\n')
        (services / "SoundService.qml").write_text('pragma Singleton\nimport Quickshell\nSingleton { function playSound(name) {} }\n')
        (services / "WeatherService.qml").write_text('''pragma Singleton
import Quickshell
Singleton {
    property var dataModel: ({current: {temp_c: 27, is_day: true, condition: {code: 1000, text: "Trời nắng"}}})
    function getWeatherIcon(code, day) { return "weather/icon_weather_status/sun.png"; }
}
''')
        shutil.copyfile(ROOT / "scripts/tests/bar1-animation.qml", shell / "shell.qml")
        config = temporary / "config/cartoon-shell"
        config.mkdir(parents=True)
        (config / "settings.json").write_text(json.dumps({
            "appearance": {"iconTheme": "pixel", "font": "DejaVu Sans"},
            "bar": {"style": "style1", "styleWorkspace": "image", "iconWorkspace": "pacman", "workspaceCount": 7},
            "weather": {"keyApi": ""},
        }))
        binary = temporary / "bin"
        binary.mkdir()
        state = temporary / "brightness"
        state.write_text("50")
        fake = binary / "brightnessctl"
        fake.write_text('''#!/usr/bin/env python3
import os
from pathlib import Path
import sys
import time
state = Path(os.environ["BAR1_BRIGHTNESS_STATE"])
if "set" in sys.argv:
    value = int(sys.argv[-1].rstrip("%"))
    assert 2 <= value <= 100
    time.sleep(0.04)
    state.write_text(str(value))
else:
    value = state.read_text()
    time.sleep(0.12)
    print(f"test,backlight,{value},{value}%,100")
''')
        fake.chmod(0o755)
        captures = temporary / "frames"
        captures.mkdir()
        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software",
                   QT_QUICK_CONTROLS_STYLE="Basic", XDG_CONFIG_HOME=str(temporary / "config"),
                   XDG_STATE_HOME=str(temporary / "state"), XDG_CACHE_HOME=str(temporary / "cache"),
                   PATH=str(binary) + os.pathsep + os.environ["PATH"], BAR1_BRIGHTNESS_STATE=str(state),
                   BAR1_CAPTURE_DIR=str(captures))
        for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "SWAYSOCK"):
            env.pop(name, None)
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=26)
        if "BAR1_PASS" not in result.stdout or any(marker in result.stdout for marker in (
            "BAR1_FAIL", "WARN scene:", "ERROR", "ReferenceError", "TypeError", "Binding loop")):
            raise SystemExit(result.stdout)
        assert state.read_text() == "100", "Backlight did not reach the final clamped target"
        print("PASS: style 1 idle/hover/click, panel routing, keyboard, audio gestures, queued brightness, player capabilities, charging, preferences, restored layout and distinct functional motion profiles.")
        preview = os.environ.get("BAR1_TEST_PREVIEW")
        if preview:
            frames = [Image.open(path).convert("RGB").resize((1536, 928)) for path in sorted(captures.glob("frame-*.png"))]
            frames[0].save(preview, save_all=True, append_images=frames[1:], duration=100, loop=0)
            print("Animation preview:", preview)


if __name__ == "__main__":
    main()
