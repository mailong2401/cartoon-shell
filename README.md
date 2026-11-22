# 🎨 Cartoon Shell - QuickShell Panel for Hyprland

<div align="center">

[Cartoon Shell Screenshot](https://github.com/user-attachments/assets/315049eb-89f6-47e3-8890-e7c2b4364025)

*A modern, feature-rich Wayland panel built with QuickShell for Hyprland*

[![Hyprland](https://img.shields.io/badge/Hyprland-Compatible-blue)](https://hyprland.org/)
[![QuickShell](https://img.shields.io/badge/QuickShell-Wayland-green)](https://github.com/outfoxxed/quickshell)

</div>

---

## 🎯 Introduction

**Cartoon Shell** is a modern Wayland panel built entirely with **QuickShell** (QML) specifically for **Hyprland window manager**. The panel provides a smooth user experience with highly customizable interface, multi-language support, and multi-resolution display compatibility.


## 💻 System Requirements

### Operating System
- **Linux** (developed on Arch Linux)
- **Wayland** compositor (X11 not supported)
- **Hyprland(Lua)** window manager (required)

## 🔧 Installation

### 1. Install dependencies (Arch Linux)

#### Full setup with dotfiles
```bash
cd ~
git clone https://github.com/mailong2401/dotfiles-hyprland
cd dotfiles-hyprland
chmod +x setup.sh
./setup.sh
```

#### Or manual installation
```bash
# Install main packages (Arch Linux)
sudo pacman -S hyprland networkmanager brightnessctl \
               bluez bluez-utils pipewire wireplumber curl python \
               jq ffmpeg qt6-multimedia bc 

# Install AUR packages
yay -S quickshell-git cava sysstat qt6-5compat ttf-comicshannsmono-nerd ttf-material-symbols-variable-git
```

### 2. Clone Cartoon Shell
```bash
# Clone to QuickShell config directory
git clone https://github.com/mailong2401/cartoon-shell.git \
    ~/.config/quickshell/cartoon-shell

cd ~/.config/quickshell/cartoon-shell
```

### 3. Run QuickShell
```bash
# Run directly
quickshell --path ~/.config/quickshell/cartoon-shell

# Or add to Hyprland config
echo "quickshell --path ~/.config/quickshell/cartoon-shell" \
    >> ~/.config/hypr/hyprland.conf
```


---

## Pixel icon theme

Open **Settings → Appearance → Icons → Icon theme** and choose **Original** or
**Pixel** (Vietnamese: **Bộ biểu tượng → Gốc / Pixel**). The selection applies
immediately throughout the shell and is saved automatically. The existing
image/font icon style and workspace choices remain independent.

The Pixel theme includes 76 transparent 64×64 masters in a classic desktop style.
Smooth downscaling preserves fine outlines at small sizes and fractional display
scales. Flags, workspace mascots, desktop applications and tray icons retain their
original resolution. Assets and provenance are in `assets/icons/pixel/`.

## Animated Pacman workspaces

Choose Pacman under **Settings → Appearance → Icons → Icon Workspace** in either
image or font mode. When focus changes, Pacman travels to the selected workspace,
turns toward it and chomps through the pellets. Ghosts mark occupied workspaces
with the same visible body size as Pacman. They float gently, shuffle their feet,
glance around while idle and look toward Pacman as it approaches.
Empty workspaces use larger gold power pellets with a soft breathing halo.
Icons shrink as Pacman eats them and return immediately after it passes, even
during long jumps. There are no connecting dots between workspaces.
Workspace hover uses a gentle lift, small scale change and pointer-following
ghost eyes. Pressing squashes the icon and clicking gives a brief rebound;
hover has no background. Image, glyph and number styles share the same feedback,
with stable input targets while compositor data refreshes.
Both horizontal and vertical bars support the animation, including workspace
shortcuts, clicks and mouse-wheel navigation. Pacman rests when travel ends;
ghost animation stops when hidden. Rapid changes retarget from Pacman's current position.

Verify travel, input forwarding and style changes with an isolated compositor
backend (real workspaces are unchanged):

```bash
uv run scripts/test-workspace-animation.py
```

## Animated launcher button

The launcher uses four pastel tiles with staggered idle movement, a slight spread
and tilt on hover, and press/rebound feedback on click. Opening the panel pauses
idle motion; hiding or disabling the button stops it too. The same control supports
keyboard activation and both cartoon and pixel icon themes across bar styles.

Inside the launcher panel, sidebar, app and search icons use the same gentle
hover/press feedback plus staggered idle motion driven by one shared clock.
Hidden panels and cached app rows outside the viewport stop animating. Apps launch
immediately; the panel closes after a 130 ms rebound, and repeated clicks during
that feedback do not launch the app twice. Keyboard activation uses the same path.

```bash
uv run scripts/test-launcher-animation.py
```

## Style 1 bar interactions

Style 1 uses stable button targets, subtle motion suited to each icon, native
keyboard activation and a small indicator for the open panel. A shared idle clock
pauses when hidden; media controls slide in their direction, weather and flags
sway gently, and system indicators breathe without moving their readouts.

The bar adapts its information density to available space, keeps CPU/RAM values
when room allows and provides scrolling on exceptionally narrow/short screens.
System visibility/style preferences and live charging/network/audio states are
respected. Music actions check player capabilities; without a player the music
button opens the music panel safely.

Scroll volume/brightness in 5% steps; precision wheel deltas accumulate. Right-click
volume to mute. Brightness click shows its OSD; unsupported backlights are disabled.
Backlight requests are coalesced, clamped to 2–100% and sent as absolute commands
without shell/IPC round trips. Test against fake devices (no real audio, brightness
or playback changes):

```bash
uv run scripts/test-bar1-animation.py
```

## Complete Retro Pixel theme

Open **Settings → Appearance → Theme → Apply Retro Pixel** (Vietnamese:
**Bộ giao diện hoàn chỉnh → Áp dụng bộ Retro Pixel**). This applies the icons,
bundled VT323 font with Vietnamese accents, warm gray panels, blue accents,
square corners and beveled controls together. The selection is saved immediately.
Wallpaper colors no longer override this static preset.

**Restore previous** brings back the previous palette, font, icons and corners,
including after restarting the shell. Choosing another theme also restores the
previous appearance settings. **Fonts** offers bundled **VT323** and **Pixelify
Sans** without a system installation; their OFL licenses are included.

[Preview the complete theme](assets/themes/retro-pixel-preview.png).

Verify the assets, mappings, live switching and saved preferences with:

```bash
uv run scripts/test-icon-theme.py
```

## Runtime checks and performance

Theme refreshes are debounced. Matugen runs once for a wallpaper/mode/scheme,
reuses the cached colors and discards stale results after a mode change.
Wallpapers decode at the output's physical size; SVG icons use bounded size
buckets. Settings pages load on demand, and the launcher keeps its window after
first use so reopening does not recreate its input surface.

Ambient motion defaults to off to avoid continuous rendering while idle.
**Appearance → Effects → Ambient motion** enables it again. Decorative animations
and wave timers pause when their containing window is hidden.

On this Fcitx5 setup, the shell defaults to the Fcitx Qt input context to avoid
Wayland text-input focus races while retaining Vietnamese input. An explicit
`QT_IM_MODULE` environment setting takes precedence; restart the shell after
changing input-context settings. The System page works without fastfetch by using
the bundled Python fallback.

Verify matugen without calling the real program or changing user settings:

```bash
python3 scripts/test-theme-refresh.py
```

Inside a Wayland session, exercise startup, wallpaper, launcher reuse, settings
tabs, fonts and notification actions with isolated configuration and D-Bus:

```bash
python3 scripts/test-runtime.py
RUNTIME_TEST_THEME=classic python3 scripts/test-runtime.py
```

These checks briefly show test windows. They preserve the user's configuration
and files; the detailed runtime log defaults to `/tmp/cartoon-runtime-test.log`.

## Code knowledge graph (Graphify)

Install [uv](https://docs.astral.sh/uv/) and run from the project root:

```bash
uv run scripts/graphify-project.py
xdg-open graphify-out/graph.html
```

The script pins its dependencies and builds the graph locally without an API key.
It includes all QML components, their imported singleton references and literal
Loader paths, plus Python and shell scripts. Outputs are generated in
`graphify-out/` (ignored by Git): `graph.html`, `graph.json`, and `GRAPH_REPORT.md`.
The report documents extraction limits and parser warnings.

With the Graphify CLI installed (`uv tool install graphifyy==0.9.103`):

```bash
graphify query "How does LoaderService load MusicPanel?"
graphify explain "ThemeService"
graphify path "shell" "MusicPanel"
graphify affected "Settings" --relation depends_on
```

After editing, adding, renaming or deleting source files, rerun
`uv run scripts/graphify-project.py`. Use this project command to refresh QML dependencies;
upstream `graphify update .` and its standard Git hooks do not index QML.

To check the QML extractor's import resolution and rebuild behavior:

```bash
uv run --with graphifyy==0.9.103 --with tree-sitter-qmljs==0.3.1 python -m unittest discover -s scripts/tests -v
```

## Contributors

<table>
  <tbody>
    <tr>
      <td align="center" valign="top" width="25%"><a href="https://github.com/crystalforceix"><img src="https://avatars.githubusercontent.com/u/171352546?v=4?s=100" width="100px;" alt="Anh Ba Phu"/><br /><sub><b>Anh Ba Phu</b></sub></a><br /></td>
    </tr>
  </tbody>
</table>

## Star History

<a href="https://www.star-history.com/?repos=mailong2401%2Fcartoon-shell&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=mailong2401/cartoon-shell&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=mailong2401/cartoon-shell&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=mailong2401/cartoon-shell&type=date&legend=top-left" />
 </picture>
</a>
