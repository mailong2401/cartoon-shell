# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==12.0.0"]
# ///
"""Exercise Pacman travel and bar integration without changing real workspaces."""

import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from PIL import Image


ROOT = Path(__file__).resolve().parent.parent


def check_sprite_rendering(shell, temporary, env):
    """Check the actual silhouette, including the GPU path used by desktop bars."""
    shutil.copyfile(ROOT / "scripts/tests/pacman-rendering.qml", shell / "shell.qml")
    preview = os.environ.get("PACMAN_RENDER_PREVIEW_DIR")
    if preview:
        Path(preview).mkdir(parents=True, exist_ok=True)
    for backend in ("software", "opengl"):
        for scale in (1, 1.5):
            capture = temporary / f"sprites-{backend}-{scale}.png"
            ghost_capture = temporary / f"ghosts-{backend}-{scale}.png"
            empty_capture = temporary / f"empty-{backend}-{scale}.png"
            render_env = dict(env, QSG_RHI_BACKEND=backend, QT_SCALE_FACTOR=str(scale),
                              QT_QPA_PLATFORM="wayland" if backend == "opengl" and os.environ.get("WAYLAND_DISPLAY") else "offscreen",
                              PACMAN_RENDER_CAPTURE=str(capture), GHOST_RENDER_CAPTURE=str(ghost_capture),
                              EMPTY_RENDER_CAPTURE=str(empty_capture))
            result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=render_env,
                                    stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=10)
            assert "PACMAN_RENDER_PASS" in result.stdout, result.stdout
            assert not any(marker in result.stdout for marker in ("WARN scene:", "ERROR", "PACMAN_FAIL")), result.stdout
            if preview:
                shutil.copyfile(capture, Path(preview) / capture.name)
                shutil.copyfile(ghost_capture, Path(preview) / ghost_capture.name)
                shutil.copyfile(empty_capture, Path(preview) / empty_capture.name)
            pacman_bounds = []
            with Image.open(capture).convert("RGBA") as rendered:
                ratio = rendered.width / 512
                for index in range(48):
                    column, row = index % 8, index // 8
                    cell = rendered.crop(tuple(round(value * ratio) for value in (
                        column * 64, row * 64, (column + 1) * 64, (row + 1) * 64)))
                    yellow = Image.new("L", cell.size)
                    yellow.putdata([255 if r > 180 and g > 120 and b < 140 and a > 32 else 0 for r, g, b, a in cell.getdata()])
                    extent = (22 if index % 2 == 0 else 32) * ratio
                    area = sum(value > 0 for value in yellow.getdata())
                    assert area > extent ** 2 * 0.30, (
                        f"Clipped Pacman silhouette: backend={backend}, scale={scale}, sample={index}, "
                        f"area={area / extent ** 2:.2%}")
                    bounds = yellow.getbbox()
                    pacman_bounds.append(cell.getchannel("A").point(lambda value: 255 if value > 32 else 0).getbbox())
                    assert bounds and min(bounds[2] - bounds[0], bounds[3] - bounds[1]) > extent * 0.60, (
                        f"Incomplete Pacman bounds: {backend}, {scale}, sample={index}, bounds={bounds}")
            with Image.open(ghost_capture).convert("RGBA") as rendered:
                ratio = rendered.width / 512
                for index in range(48):
                    column, row = index % 8, index // 8
                    cell = rendered.crop(tuple(round(value * ratio) for value in (
                        column * 64, row * 64, (column + 1) * 64, (row + 1) * 64)))
                    white = Image.new("L", cell.size)
                    white.putdata([255 if min(r, g, b) > 165 and a > 32 else 0 for r, g, b, a in cell.getdata()])
                    bounds = white.getbbox()
                    extent = (22 if index % 2 == 0 else 32) * ratio
                    assert sum(value > 0 for value in white.getdata()) > extent ** 2 * 0.38, (
                        f"Clipped ghost silhouette: {backend}, {scale}, sample={index}")
                    assert bounds, f"Missing ghost: {backend}, {scale}, sample={index}"
                    bounds = cell.getchannel("A").point(lambda value: 255 if value > 32 else 0).getbbox()
                    # Compare body diameters; opening Pacman's mouth removes pixels
                    # from its front edge without changing its intended sprite size.
                    pacman = pacman_bounds[index % 16]
                    for axis in (0, 1):
                        ghost_extent = bounds[axis + 2] - bounds[axis]
                        pacman_extent = pacman[axis + 2] - pacman[axis]
                        assert 0.90 <= ghost_extent / pacman_extent <= 1.10, (
                            f"Mismatched ghost/Pacman size: {backend}, {scale}, sample={index}, "
                            f"axis={axis}, ghost={ghost_extent}, Pacman={pacman_extent}")
            with Image.open(empty_capture).convert("RGBA") as rendered:
                ratio = rendered.width / 512
                areas = []
                for index in range(12):
                    column, row = index % 8, index // 8
                    cell = rendered.crop(tuple(round(value * ratio) for value in (
                        column * 64, row * 64, (column + 1) * 64, (row + 1) * 64)))
                    core = Image.new("L", cell.size)
                    core.putdata([255 if r > 180 and g > 120 and b < 140 and a > 200 else 0
                                  for r, g, b, a in cell.getdata()])
                    bounds = core.getbbox()
                    extent = (22 if index % 2 == 0 else 32) * ratio
                    assert bounds and min(bounds[2] - bounds[0], bounds[3] - bounds[1]) >= extent * 0.38, (
                        f"Empty-workspace icon is too small: {backend}, {scale}, sample={index}, bounds={bounds}")
                    envelope = cell.getchannel("A").point(lambda value: 255 if value > 32 else 0).getbbox()
                    assert envelope and min(envelope[2] - envelope[0], envelope[3] - envelope[1]) >= extent * 0.65, (
                        f"Missing empty-workspace halo: {backend}, {scale}, sample={index}")
                    areas.append(sum(value > 0 for value in core.getdata()))
                for index in range(4):
                    assert areas[index + 8] > areas[index] * 1.08, (
                        f"Pellet breathing does not change its rendered size: {backend}, {scale}, sample={index}")
    print("PASS: complete Pacman silhouettes at 22/32px, all four directions and three mouth angles, software/OpenGL and 100%/150% scaling.")
    print("PASS: ghost and Pacman bodies have matching visible dimensions across sizes, themes, animation poses and renderers.")
    print("PASS: empty-workspace power pellets stay large and visibly pulse at both sizes, themes and display scales.")


def main():
    with tempfile.TemporaryDirectory(prefix="cartoon-pacman-") as directory:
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
        # Theme and audio stay isolated; the real workspace adapter uses a fake backend.
        (services / "ThemeService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { readonly property var theme: ('
            + json.dumps(palette) + ') }\n'
        )
        (services / "SoundService.qml").write_text(
            'pragma Singleton\nimport Quickshell\nSingleton { function playSound(name) {} }\n'
        )
        shutil.copyfile(ROOT / "scripts/tests/workspace-animation.qml", shell / "shell.qml")
        config = temporary / "config/cartoon-shell"
        config.mkdir(parents=True)
        (config / "settings.json").write_text(json.dumps({
            "appearance": {"iconTheme": "classic", "font": "DejaVu Sans"},
            "bar": {"style": "style1", "styleWorkspace": "image", "iconWorkspace": "pacman", "workspaceCount": 7},
        }))
        captures = temporary / "frames"
        captures.mkdir()
        env = dict(os.environ, QT_QPA_PLATFORM="offscreen", QSG_RHI_BACKEND="software",
                   QT_QUICK_CONTROLS_STYLE="Basic", XDG_CONFIG_HOME=str(temporary / "config"),
                   XDG_STATE_HOME=str(temporary / "state"), XDG_CACHE_HOME=str(temporary / "cache"),
                   PACMAN_CAPTURE_DIR=str(captures))
        for name in ("HYPRLAND_INSTANCE_SIGNATURE", "NIRI_SOCKET", "SWAYSOCK"):
            env.pop(name, None)
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=env,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                text=True, timeout=20)
        failures = [line for line in result.stdout.splitlines() if any(marker in line for marker in (
            "PACMAN_FAIL", "WARN scene:", "ERROR", "ReferenceError", "TypeError", "Binding loop"))]
        if failures or "PACMAN_PASS" not in result.stdout:
            raise SystemExit(result.stdout)
        print("PASS: travel, chomping, pellets, reversal, rapid switching, both orientations, click/scroll, resizing and style changes.")
        preview = os.environ.get("PACMAN_TEST_PREVIEW")
        if preview:
            paths = sorted(captures.glob("frame-*.png"))
            assert len(paths) >= 8, "Expected multiple rendered animation frames"
            frames = [Image.open(path).convert("RGB") for path in paths]
            frames[0].save(preview, save_all=True, append_images=frames[1:], duration=60, loop=0)
            print("Animation preview:", preview)
        shutil.copyfile(ROOT / "scripts/tests/workspace-interactions.qml", shell / "shell.qml")
        interaction_captures = temporary / "interactions"
        interaction_captures.mkdir()
        interaction_env = dict(env, WORKSPACE_INTERACTION_CAPTURE_DIR=str(interaction_captures))
        result = subprocess.run(["quickshell", "--no-color", "-p", str(shell)], env=interaction_env,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=25)
        assert "WORKSPACE_INTERACTION_PASS" in result.stdout, result.stdout
        assert not any(marker in result.stdout for marker in (
            "WORKSPACE_INTERACTION_FAIL", "WARN scene:", "ERROR", "ReferenceError", "TypeError", "Binding loop")), result.stdout
        print("PASS: real pointer hover, press/release, click and keyboard feedback, ghost gaze, stable input targets and wheel navigation across workspace styles.")
        interaction_preview = os.environ.get("WORKSPACE_INTERACTION_PREVIEW")
        if interaction_preview:
            frames = [Image.open(path).convert("RGB") for path in sorted(interaction_captures.glob("frame-*.png"))]
            frames[0].save(interaction_preview, save_all=True, append_images=frames[1:], duration=70, loop=0)
            print("Interaction preview:", interaction_preview)
        check_sprite_rendering(shell, temporary, env)


if __name__ == "__main__":
    main()
