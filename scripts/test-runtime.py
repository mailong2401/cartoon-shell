"""Exercise startup, wallpaper, launcher and settings navigation on Wayland.

Uses isolated settings, caches, themes and a private D-Bus session. Does not
change the user's settings, audio or wallpaper files. Requires WAYLAND_DISPLAY.
"""

import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parent.parent


def main():
    if not os.environ.get("WAYLAND_DISPLAY"):
        raise SystemExit("A Wayland session is required for PanelWindow tests.")
    with tempfile.TemporaryDirectory(prefix="cartoon-runtime-") as directory:
        temporary = Path(directory)
        shell = temporary / "shell"
        shell.mkdir()
        for name in ("components", "commons", "modules", "utils", "shaders", "scripts"):
            (shell / name).symlink_to(ROOT / name, target_is_directory=True)
        assets = shell / "assets"
        assets.mkdir()
        for path in (ROOT / "assets").iterdir():
            if path.name == "themes":
                shutil.copytree(path, assets / path.name)
            else:
                (assets / path.name).symlink_to(path, target_is_directory=path.is_dir())
        services = shell / "services"
        services.mkdir()
        for path in (ROOT / "services").iterdir():
            if path.name != "SoundService.qml":
                (services / path.name).symlink_to(path, target_is_directory=path.is_dir())
        (services / "SoundService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { function playSound(name) {} }\n'
        )
        source = (ROOT / "shell.qml").read_text()
        driver = (ROOT / "scripts/tests/runtime-driver.qml.inc").read_text()
        (shell / "shell.qml").write_text(source[:source.rfind("}")] + driver + "}\n")
        config = temporary / "config/cartoon-shell"
        config.mkdir(parents=True)
        wallpaper = str(ROOT / "assets/icons/pixel/folder.png")
        classic = os.environ.get("RUNTIME_TEST_THEME") == "classic"
        (config / "settings.json").write_text(json.dumps({
            "appearance": {"theme": "nord" if classic else "retro-pixel", "dynamic": False,
                           "mode": "dark" if classic else "light", "font": "ComicShannsMono Nerd Font" if classic else "VT323",
                           "iconTheme": "classic" if classic else "pixel"},
            "bar": {"iconWorkspace": "pac_man",
                    "style": os.environ.get("RUNTIME_TEST_BAR_STYLE", "style1"),
                    "position": os.environ.get("RUNTIME_TEST_BAR_POSITION", "top")},
            "wallpaper": {"enabled": True, "defaultWallpaper": wallpaper, "directory": str(temporary)},
            "weather": {"keyApi": ""},
        }))
        # No service activation directories: portal daemons stay outside this test bus.
        bus_config = temporary / "bus.conf"
        bus_config.write_text('''<!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN" "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
<busconfig><type>session</type><listen>unix:tmpdir=/tmp</listen>
<policy context="default"><allow send_destination="*"/><allow eavesdrop="true"/><allow own="*"/></policy></busconfig>''')
        env = dict(os.environ, QT_QPA_PLATFORM="wayland", QT_QUICK_CONTROLS_STYLE="Basic",
                   QT_ACCESSIBILITY="0", NO_AT_BRIDGE="1",
                   XDG_CONFIG_HOME=str(temporary / "config"), XDG_CACHE_HOME=str(temporary / "cache"),
                   XDG_STATE_HOME=str(temporary / "state"))
        for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "SWAYSOCK"):
            env.pop(name, None)
        process = subprocess.Popen(["dbus-run-session", "--config-file=" + str(bus_config), "--",
                                    "quickshell", "--no-color", "-p", str(shell)], env=env,
                                   stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
                                   start_new_session=True)
        try:
            output = process.communicate(timeout=25)[0]
        except subprocess.TimeoutExpired:
            os.killpg(process.pid, signal.SIGTERM)
            output = process.communicate(timeout=5)[0]
        log = Path(os.environ.get("RUNTIME_TEST_LOG", "/tmp/cartoon-runtime-test.log"))
        log.write_text(output)
        failures = [line for line in output.splitlines() if any(marker in line for marker in (
            "WARN scene:", "ERROR", "RUNTIME_FAIL", "OpenType support missing", "qt.svg.draw:",
            "qt.qpa.wayland.textinput:", "Binding loop", "dropped operation"))]
        print("\n".join(dict.fromkeys(failures))[:7000] if failures else "No QML, layout, font, SVG or Wayland text-input warnings.")
        print("Log:", log)
        if failures or "RUNTIME_PASS" not in output:
            raise SystemExit(1)
        print("PASS: startup, wallpaper, all appearance tabs, native language labels, system info and launcher reload.")


if __name__ == "__main__":
    main()
