"""Verify matugen coalescing, caching and stale-result handling without external effects."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parent.parent


def main():
    with tempfile.TemporaryDirectory(prefix="cartoon-refresh-") as directory:
        temporary = Path(directory)
        shell = temporary / "shell"
        shell.mkdir()
        for name in ("commons", "components", "modules", "utils", "scripts", "shaders"):
            (shell / name).symlink_to(ROOT / name)
        assets = shell / "assets"
        assets.mkdir()
        shutil.copytree(ROOT / "assets/themes", assets / "themes")
        for path in (ROOT / "assets").iterdir():
            if path.name != "themes": (assets / path.name).symlink_to(path)
        services = shell / "services"
        services.mkdir()
        for path in (ROOT / "services").iterdir():
            if path.name != "WallpaperService.qml":
                (services / path.name).symlink_to(path)
        (services / "WallpaperService.qml").write_text('''pragma Singleton
import Quickshell
Singleton {
    signal wallpaperChanged(string screenName, string path)
    function getWallpaper(name) { return "/tmp/wallpaper with spaces.png"; }
}''')
        shutil.copyfile(ROOT / "scripts/tests/theme-refresh.qml", shell / "shell.qml")
        config = temporary / "config/cartoon-shell"
        config.mkdir(parents=True)
        (config / "settings.json").write_text(json.dumps({"appearance": {
            "theme": "nord", "mode": "dark", "dynamic": False, "matugenType": "scheme-expressive"
        }}))
        binary = temporary / "bin"
        binary.mkdir()
        matugen = binary / "matugen"
        matugen.write_text("#!" + sys.executable + '''
import json, os, sys, time
with open(os.environ["MATUGEN_TEST_LOG"], "a") as output:
    output.write(json.dumps(sys.argv[1:]) + "\\n")
time.sleep(0.7)
keys = "primary on_primary primary_container on_primary_container secondary on_secondary tertiary on_tertiary background on_background surface on_surface surface_variant on_surface_variant surface_container surface_container_low surface_container_high surface_container_highest surface_tint outline shadow error on_error error_container on_error_container".split()
print(json.dumps({"colors": {key: {"dark": {"color": "#112233"}, "light": {"color": "#abcdef"}} for key in keys}}))
''')
        matugen.chmod(0o755)
        calls_path = temporary / "matugen-calls.jsonl"
        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software", QT_ACCESSIBILITY="0", NO_AT_BRIDGE="1",
                   XDG_CONFIG_HOME=str(temporary / "config"), XDG_CACHE_HOME=str(temporary / "cache"),
                   XDG_STATE_HOME=str(temporary / "state"), PATH=str(binary) + os.pathsep + os.environ["PATH"],
                   MATUGEN_TEST_LOG=str(calls_path))
        for key in ("WAYLAND_DISPLAY", "HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "SWAYSOCK"):
            env.pop(key, None)
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=15)
        assert "REFRESH_PASS" in result.stdout, result.stdout
        assert not any(marker in result.stdout for marker in ("REFRESH_FAIL", "ERROR", "WARN scene:", "Binding loop")), result.stdout
        calls = [json.loads(line) for line in calls_path.read_text().splitlines()]
        assert len(calls) == 2, calls
        assert [args[args.index("-m") + 1] for args in calls] == ["dark", "light"], calls
        assert all(args[1] == "/tmp/wallpaper with spaces.png" and args[args.index("-t") + 1] == "scheme-expressive" for args in calls), calls
        palette = json.loads((assets / "themes/matugen.json").read_text())
        assert palette["primary"]["background"] == "#112233", palette
        print("PASS: repeated refreshes run matugen once per mode; stale output is discarded and the cached dark palette is restored.")


if __name__ == "__main__":
    main()
