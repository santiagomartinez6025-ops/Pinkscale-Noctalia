# Pinkscale Noctalia

A pink **Noctalia** shell for the existing **Pink Caelestia** Hyprland setup.
Same wallpaper, same workspace rules, same colour language — a different shell
layer.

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

[Noctalia](https://github.com/noctalia-dev/noctalia) is a native Wayland desktop
shell: bar, launcher, notifications, tray, lock screen, wallpaper and settings in
one process. This repo drops it on top of the existing Caelestia rice without
touching the compositor config.

- **Palette:** `Pinkscale`, generated from the live Caelestia scheme
  (`~/.local/state/caelestia/scheme.json`) — dark surfaces, `#f4b5cc` primary,
  `#debec8` secondary, `#fab894` tertiary.
- **Wallpaper:** `~/Pictures/wallpapers/pink-sunset.png` (the current one).
- **Bar:** one solid top bar, hard corners, no blur, no shadow, pink workspace
  pills.
- **Layout:** unchanged. Workspaces 1–4 and the `special:communication` /
  `special:music` rules still come from Caelestia's `hypr-user.lua`.
- **Isolation:** Caelestia stays installed and is the default shell. Noctalia is
  started on demand and stopped with one command.

## Requirements

- Arch Linux (or an Arch-based distro) with Hyprland 0.57+
- `noctalia` 5.6+
- The existing Caelestia setup, for the workspace rules and keybinds

```bash
sudo pacman -S noctalia
```

No root? Use the per-user bundle instead:

```bash
./bin/noctalia-bundle-install
```

That downloads the official Arch packages into `~/.local/opt/noctalia` and writes
`~/.local/bin/noctalia`. Remove it with:

```bash
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
```

## Install

```bash
git clone https://github.com/santiagomartinez6025-ops/Pinkscale-Noctalia.git
cd Pinkscale-Noctalia
./install.sh
```

`install.sh` backs up an existing `~/.config/noctalia` to
`~/.config/noctalia.bak-<timestamp>`, then installs:

| Source | Destination |
| --- | --- |
| `config/noctalia/config.toml` | `~/.config/noctalia/config.toml` |
| `config/noctalia/palettes/Pinkscale.json` | `~/.config/noctalia/palettes/Pinkscale.json` |
| `config/noctalia/hypr-binds.lua` | `~/.config/noctalia/hypr-binds.lua` |
| `bin/noctalia-{start,stop,dispatch}` | `~/.local/bin/` |
| `wallpapers/pink-sunset.png` | `~/Pictures/wallpapers/` (only if missing) |

## Switch shells

```bash
noctalia-start   # stop Caelestia's shell, start Noctalia
noctalia-stop    # stop Noctalia, start Caelestia again
```

`noctalia-start` waits until Noctalia's IPC socket answers, so `noctalia msg ...`
works immediately afterwards. `noctalia-stop` leaves the wallpaper daemon and
the rest of the Caelestia setup untouched.

Caelestia still autostarts at login. To make Noctalia the default, add
`noctalia --daemon` to your Hyprland startup **instead of** `caelestia shell -d`;
this repo deliberately does not edit `~/.config/hypr/`.

## Keybinds

The bar is fully clickable: launcher, workspaces, clock, media, tray,
notifications, volume, network, battery and control centre.

Optional global binds are in `config/noctalia/hypr-binds.lua`. They only fire
while Noctalia runs (`noctalia-dispatch` is a no-op otherwise), so they do not
shadow Caelestia:

| Key | Action |
| --- | --- |
| `SUPER + Space` | Launcher |
| `SUPER + SHIFT + Space` | Control centre |
| `SUPER + Escape` | Session panel |
| `SUPER + SHIFT + Escape` | Lock screen |
| `SUPER + B` | Wallpaper picker |
| `SUPER + SHIFT + B` | Clipboard |

Enable them by appending one line to `~/.config/caelestia/hypr-user.lua`:

```lua
pcall(dofile, os.getenv("HOME") .. "/.config/noctalia/hypr-binds.lua")
```

Then reload the compositor:

```bash
hyprctl reload
```

## Palette

`config/noctalia/palettes/Pinkscale.json` maps the Caelestia roles onto
Noctalia's 16 palette roles.

| Noctalia role | Dark value | Source |
| --- | --- | --- |
| `mPrimary` | `#f4b5cc` | `primary` |
| `mOnPrimary` | `#4d2235` | `onPrimary` |
| `mSecondary` | `#debec8` | `secondary` |
| `mOnSecondary` | `#3f2a32` | `onSecondary` |
| `mTertiary` | `#fab894` | `tertiary` |
| `mOnTertiary` | `#4e260c` | `onTertiary` |
| `mError` | `#ffb4ab` | `error` |
| `mOnError` | `#690005` | `onError` |
| `mSurface` | `#171214` | `surface` |
| `mOnSurface` | `#eae0e2` | `onSurface` |
| `mSurfaceVariant` | `#504347` | `surfaceVariant` |
| `mOnSurfaceVariant` | `#d4c2c7` | `onSurfaceVariant` |
| `mOutline` | `#9d8d91` | `outline` |
| `mShadow` | `#000000` | `shadow` |
| `mHover` | `#2e292a` | `surfaceContainerHigh` |
| `mOnHover` | `#eae0e2` | `onSurface` |

Terminal colours use the scheme's `term0`–`term15` values. A light variant is
included for when `theme.mode = "light"`; the default is dark.

Noctalia's Settings GUI writes overrides to
`~/.local/state/noctalia/settings.toml`, which wins over `config.toml`. If a
hand-edited value seems ignored, delete that file (or remove the key) and
restart Noctalia.

## Undo

```bash
noctalia-stop
./uninstall.sh
```

`uninstall.sh` stops Noctalia, restores Caelestia, moves `config.toml` aside and
removes the palette and helper scripts. The package and wallpaper are left in
place. Full removal:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
```

Backups created by the installer stay at `~/.config/noctalia.bak-<timestamp>`.

## Notes

- Noctalia and Caelestia both own notifications and the system tray. They are
  never meant to run at the same time; `noctalia-start` / `noctalia-stop` handle
  the hand-off.
- The lock screen authenticates through PAM. The per-user bundle works for most
  sessions, but if unlocking fails, install the packaged version
  (`sudo pacman -S noctalia`).
- Tested with Noctalia 5.6.0, Hyprland 0.57.2 and the Caelestia 2.5 setup.
