# Pinkscale Noctalia

A complete pink **Hyprland + Noctalia** desktop rice for Arch Linux: Hyprland
Lua config, Noctalia shell config and palette, workspace rules, helper scripts,
a self-contained SDDM greeter theme and a LibreWolf theme.

<p align="center">
  <img src="assets/screenshot.png" alt="Pinkscale Noctalia desktop" width="100%">
</p>

<p align="center">
  <img alt="Arch Linux" src="https://img.shields.io/badge/Arch_Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white">
  <img alt="Hyprland" src="https://img.shields.io/badge/Hyprland-0.57-58E1FF?style=flat-square&logo=hyprland&logoColor=black">
  <img alt="Noctalia" src="https://img.shields.io/badge/Noctalia-5.6-f4b5cc?style=flat-square">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-333333?style=flat-square">
</p>

## What this is

- **Shell:** [Noctalia](https://github.com/noctalia-dev/noctalia) — bar, launcher,
  notifications, tray, lock screen, wallpaper and settings in one process.
- **Compositor:** Hyprland 0.57+ with Lua config (`~/.config/hypr`).
- **Palette:** dark pink `Pinkscale` — `#171214` base, `#f4b5cc` primary,
  `#debec8` secondary, `#fab894` tertiary.
- **Wallpaper:** `~/Pictures/wallpapers/pink-sunset.png`.
- **Workspaces:** 1 dashboard, 2 web, 3 editor, 4 VMs / Cisco, plus
  `special:sysmon`, `special:music`, `special:communication` and
  `special:todo`.
- **Workspace 1:** a Noctalia desktop-widget dashboard (clock, date, calendar,
  system monitor, media player and audio visualizer); widgets hide themselves
  on every other workspace.
- **Login screen:** the `pink` SDDM theme with bundled fonts and icons.
- **Browser:** LibreWolf theme (toolbar, tabs, URL bar, menus, dark pages).
- **Extras:** matching kitty, btop, qtengine and spicetify themes.

## Requirements

- Arch Linux (or an Arch-based distro) with `pacman`
- Hyprland 0.57+
- Noctalia 5.6+ (`noctalia` is in the Arch `extra` repo)

`install.sh` installs the missing official packages for you, adds your user to
the `input` group (needed by ydotool), and then installs the rice. The packages
it installs are:

```
hyprland hypridle hyprlock xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
polkit-gnome gnome-keyring wl-clipboard cliphist ydotool trash-cli geoclue
gammastep bluez-utils kitty dolphin hyprpicker grim slurp wf-recorder jq
libpulse pavucontrol noctalia sddm ttf-jetbrains-mono-nerd noto-fonts imagemagick
```

Optional apps referenced by the layout (not installed automatically):

| App | Package / source | Used for |
| --- | --- | --- |
| Zen Browser | `zen-browser-bin` (AUR) | workspace 2 web browser |
| VSCodium | `vscodium-bin` (AUR) | workspace 3 editor |
| Spotify TUI | `spotify-tui` (AUR or `cargo install spotify-tui`) | `SUPER + M` music workspace |
| ZapFast | your local `~/.local/bin/zapfast` | `SUPER + D` communication workspace |
| LibreWolf | `librewolf-bin` (AUR) | themed browser profile |

### No root? Per-user Noctalia bundle

If you cannot install `noctalia` with pacman, fetch the official Arch packages
into `~/.local/opt/noctalia` and create `~/.local/bin/noctalia`:

```bash
./bin/noctalia-bundle-install
```

Remove it later with:

```bash
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
```

## Install on a fresh Arch system

```bash
git clone https://github.com/santiagomartinez6025-ops/Pinkscale-Noctalia.git
cd Pinkscale-Noctalia
./install.sh
```

The installer is idempotent and backs up anything it replaces as
`<name>.bak-<timestamp>`. It performs these steps:

1. Installs missing packages from the list above with `pacman` (prompts first;
   skip with `--no-deps`). Adds your user to the `input` group if needed.
2. Backs up and installs:
   - `config/hypr/` → `~/.config/hypr/`
   - `config/noctalia/` → `~/.config/noctalia/`
   - `config/kitty/`, `config/qtengine/`, `config/btop/`, `config/spicetify/`
     → `~/.config/…`
3. Installs every script in `bin/` to `~/.local/bin/` (executable).
4. Copies `wallpapers/pink-sunset.png` and `lock.png` to
   `~/Pictures/wallpapers/` only if they are missing.
5. Installs the SDDM theme to `/usr/share/sddm/themes/pink/`, writes
   `/etc/sddm.conf.d/99-pink-theme.conf`, and enables `sddm.service` when it is
   not enabled yet (using `bin/sddm-sync`).
6. Applies the LibreWolf theme when a LibreWolf profile is found
   (`--no-librewolf` skips it).

Other options: `./install.sh --yes` (no prompts), `./install.sh --help`.

After installation, log out and choose the **Hyprland** session at SDDM (or
reboot). If Hyprland is already running in the current session, the installer
reloads it; you can also run `hyprctl reload` and `noctalia-start`.

### First-login checklist

- `noctalia --daemon` starts from `~/.config/hypr/hyprland/execs.lua`.
- `ydotool` paste-latest needs the `input` group; log out and back in once
  after installation.
- Set your wallpaper if you replace `pink-sunset.png`: Noctalia reads
  `wallpaper.default.path` from `~/.config/noctalia/config.toml`.
- If you change `~/.config/noctalia/config.toml` and Noctalia ignores a value,
  Noctalia's GUI has saved an override in
  `~/.local/state/noctalia/settings.toml`; remove the key there and reload.

## Workspace 1 dashboard

Workspace 1 shows Noctalia desktop widgets instead of floating terminal
dashboards:

| Widget | Position | Type |
| --- | --- | --- |
| Clock | top left, large | `clock`, digital, `{:%H:%M}` |
| Date | under the clock | `clock`, `{:%A · %d %B}` |
| Calendar | bottom left | `calendar` |
| System monitor | top right | `sysmon`, CPU usage + temperature graph |
| Media player | below the system monitor | `media_player`, hidden when idle |
| Audio visualizer | bottom centre | `audio_visualizer`, idle when silent |

The layout lives under `[desktop_widgets]` in `config/noctalia/config.toml`.
Desktop widgets are layer surfaces, so `config/hypr/user.lua` shows them on
workspace 1 and hides them on all other workspaces. At login `user.lua` also
runs `noctalia-dashboard-sync`, which waits for Noctalia's IPC and applies the
correct visibility to the restored workspace.

## Keybinds

The shell binds read from `~/.config/hypr/variables.lua`, with user overrides
in `~/.config/hypr/user-vars.lua`.

### Launcher, panels and session

| Key | Action |
| --- | --- |
| `ALT + Space`, tap `SUPER` (`SUPER_L` release) | Toggle Noctalia launcher |
| `CTRL + ALT + Delete` | Session panel |
| `SUPER + N`, `SUPER + K` | Control centre |
| `CTRL + ALT + C` | Clear notifications |
| `SUPER + L` | Lock screen |
| `SUPER + ALT + L` | Lock screen (locked variant) |
| `SUPER + SHIFT + L` | Sleep / suspend |
| `CTRL + ALT + R` | Toggle full-screen recording |
| `SUPER + ALT + R` | Toggle recording with system sound |
| `SUPER + SHIFT + ALT + R` | Toggle region recording |
| `SUPER + SHIFT + V` | Clipboard history |
| `SUPER + ALT + V` | Clear clipboard history |
| `CTRL + SHIFT + ALT + V` | Type latest clipboard text (ydotool) |
| `SUPER + Period` | Emoji picker (launcher `/emo`) |
| `SUPER + SHIFT + C` | Colour picker |
| `SUPER + ALT + P` | Fullscreen screenshot (save + copy) |
| `SUPER + CTRL + P` | Screenshot annotate |
| `SUPER + SHIFT + P` | Region screenshot (save + copy) |
| `CTRL + SUPER + SHIFT + R` | Reload Noctalia config |
| `CTRL + SUPER + ALT + R` | Restart Noctalia |

### Apps

| Key | Action |
| --- | --- |
| `SUPER + Q` | Terminal (`kitty`) |
| `SUPER + W` | Browser (`zen-browser`) |
| `SUPER + E` | File explorer (`dolphin`) |
| `SUPER + ALT + C` | Editor (`codium`) |
| `CTRL + ALT + V` | Audio settings (`pavucontrol`) |

### Workspaces

| Key | Action |
| --- | --- |
| `SUPER + 1…0` | Focus workspace 1…10 |
| `SUPER + ALT + 1…0` | Move window to workspace 1…10 |
| `SUPER + SHIFT + 1…0` | Move window silently |
| `CTRL + SUPER + 1…0` | Focus workspace group |
| `CTRL + SUPER + ALT + 1…0` | Move window to group |
| `SUPER + Page_Down` / `Page_Up`, `SUPER + mouse wheel` | Next / previous workspace |
| `CTRL + SUPER + Right/Left` | Next / previous workspace |
| `SUPER + ALT + Page_Down/Up` | Move window to next / previous workspace |
| `CTRL + SUPER + SHIFT + Right/Left` | Move window to next / previous workspace |
| `SUPER + ALT + S`, `CTRL + SUPER + SHIFT + Up` | Move window to special workspace |
| `CTRL + SUPER + SHIFT + Down` | Move window out of special workspace |

Special workspaces:

| Key | Workspace | Apps |
| --- | --- | --- |
| `SUPER + S` | `special:special` | generic scratch workspace |
| `CTRL + SHIFT + Escape` | `special:sysmon` | `btop` |
| `SUPER + M` | `special:music` | Spotify TUI (`spt`) |
| `SUPER + D` | `special:communication` | ZapFast |
| `SUPER + R` | `special:todo` | Todoist |

### Windows and groups

| Key | Action |
| --- | --- |
| `SUPER + Z` (hold + drag) | Move window |
| `SUPER + X` (hold + drag) | Resize window |
| `SUPER + C` | Close window |
| `SUPER + V` | Toggle floating |
| `SUPER + F` / `SUPER + ALT + F` | Fullscreen / maximized fullscreen |
| `SUPER + P` | Pin window |
| `SUPER + ALT + Backslash` | Picture-in-picture |
| `SUPER + Left/Right/Up/Down` | Focus window in direction |
| `SUPER + SHIFT + Left/Right/Up/Down` | Move window in direction |
| `SUPER + ALT + Left/Right/Up/Down` | Resize window in direction |
| `SUPER + Minus` / `SUPER + Equal` | Decrease / increase width |
| `SUPER + SHIFT + Minus` / `SUPER + SHIFT + Equal` | Decrease / increase height |
| `CTRL + SUPER + Backslash` | Center window |
| `CTRL + SUPER + ALT + Backslash` | Normalize window (55 % × 70 %) |
| `ALT + TAB` / `SHIFT + ALT + TAB` | Next / previous window in group |
| `CTRL + ALT + TAB` / `CTRL + SHIFT + ALT + TAB` | Next / previous group |
| `SUPER + Comma` / `SUPER + SHIFT + Comma` | Toggle / lock group |
| `SUPER + U` | Ungroup window |

### Media, volume and brightness

| Key | Action |
| --- | --- |
| `CTRL + SUPER + Space` | Play / pause |
| `CTRL + SUPER + Equal` / `Minus` | Next / previous track |
| `CTRL + SUPER + Backspace` | Stop |
| `SUPER + SHIFT + M` | Mute |
| `XF86AudioPlay`, `XF86AudioPause`, `XF86AudioNext`, `XF86AudioPrev`, `XF86AudioStop` | Media via Noctalia |
| `XF86AudioRaiseVolume`, `XF86AudioLowerVolume`, `XF86AudioMute`, `XF86AudioMicMute` | Volume via Noctalia |
| `XF86MonBrightnessUp`, `XF86MonBrightnessDown` | Brightness via Noctalia |

`config/noctalia/hypr-binds.lua` contains optional extra Noctalia shortcuts
(`SUPER + Space`, `SUPER + Escape`, `SUPER + B`, …). Load it from
`~/.config/hypr/user.lua` with
`pcall(dofile, os.getenv("HOME") .. "/.config/noctalia/hypr-binds.lua")` if you
want them.

## SDDM theme

The `pink` SDDM theme in `sddm/pink/` is self-contained: Google Sans Flex and
Material Symbols Rounded are bundled and loaded with `FontLoader`.

```bash
sudo mkdir -p /usr/share/sddm/themes/pink
sudo cp -a sddm/pink/. /usr/share/sddm/themes/pink/
printf '[Theme]\nCurrent=pink\n' | sudo tee /etc/sddm.conf.d/99-pink-theme.conf
```

Preview without logging out:

```bash
QML_XHR_ALLOW_FILE_READ=1 sddm-greeter-qt6 --test-mode --theme ./sddm/pink
```

`./bin/sddm-sync` refreshes the theme, palette and background from
`config/noctalia/scheme.json` and `~/Pictures/wallpapers/pink-sunset.png`.

## LibreWolf theme

`bin/setup-librewolf` installs the matching theme into the active LibreWolf
profile (`chrome/userChrome.css`, `chrome/userContent.css`, `user.js`), backing
up existing files first:

```bash
./bin/setup-librewolf            # install into the default profile
./bin/setup-librewolf --restart  # install and restart LibreWolf
./bin/setup-librewolf --uninstall
```

## Palette and extras

| File | Purpose |
| --- | --- |
| `config/noctalia/palettes/Pinkscale.json` | Noctalia palette (dark + light) |
| `config/noctalia/scheme.json` | flat colour scheme used by nvim, SDDM |
| `config/noctalia/sequences.txt` | terminal colour sequences for fish |
| `config/noctalia/cli.json` | active special-workspace apps |
| `config/hypr/user.lua` | workspace rules, special apps, dashboard hooks, autostart |
| `config/hypr/user-vars.lua` | app commands, look overrides and keybind overrides |
| `config/hypr/hyprland/keybinds.lua` | all keybind definitions |
| `config/hypr/hyprland/execs.lua` | autostart (Noctalia, clipboard, ydotool, …) |

Noctalia's Settings GUI writes overrides to
`~/.local/state/noctalia/settings.toml`, which wins over
`~/.config/noctalia/config.toml`. If a hand-edited value seems ignored, remove
that key from `settings.toml` and restart Noctalia
(`pkill -x noctalia; noctalia --daemon`).

## Uninstall / rollback

```bash
cd ~/Pinkscale-Noctalia
./uninstall.sh
```

`uninstall.sh` restores the newest `*.bak-*` copies of the config directories,
moves an installed directory to `*.removed-<timestamp>` when there was no
previous config, removes the helper scripts and reloads Hyprland. The package,
wallpapers and SDDM theme are kept. To remove them too:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
sudo rm -f /etc/sddm.conf.d/99-pink-theme.conf
sudo rm -rf /usr/share/sddm/themes/pink
```

## Detailed guide

See [`docs/Pinkscale-Noctalia.md`](docs/Pinkscale-Noctalia.md) for the file
map, config layering, palette values, SDDM/LibreWolf details and
troubleshooting.

Tested with Hyprland 0.57.2 and Noctalia 5.6+.
