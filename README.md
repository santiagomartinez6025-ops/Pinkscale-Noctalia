# Pinkscale Noctalia

A pink **Noctalia** shell for the existing **Pink Caelestia** Hyprland rice.
Same wallpaper, same workspace rules, same colour language — Noctalia is now the
login shell and Caelestia is retired.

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
one process. This repo drops it on top of the existing Caelestia rice and turns
off the Caelestia shell.

- **Palette:** `Pinkscale`, generated from the live Caelestia scheme
  (`~/.local/state/caelestia/scheme.json`) — dark surfaces, `#f4b5cc` primary,
  `#debec8` secondary, `#fab894` tertiary.
- **Wallpaper:** `~/Pictures/wallpapers/pink-sunset.png` (the current one).
- **Bar:** one solid top bar, hard corners, no blur, no shadow, pink workspace
  pills.
- **Layout:** unchanged. Workspaces 1–4 and the `special:communication` /
  `special:music` rules still come from Caelestia's `hypr-user.lua`.
- **Shell:** Noctalia starts at login. Caelestia is not started, and its
  shell-dependent keybinds are repointed to `noctalia msg`.

## Requirements

- Arch Linux (or an Arch-based distro) with Hyprland 0.57+
- `noctalia` 5.6+
- The existing Caelestia setup, for the workspace rules and the Hyprland base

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
`~/.config/noctalia.bak-<timestamp>`, installs the config, palette, wallpaper and
helper scripts, then runs `bin/retire-caelestia`:

| Source | Destination |
| --- | --- |
| `config/noctalia/config.toml` | `~/.config/noctalia/config.toml` |
| `config/noctalia/palettes/Pinkscale.json` | `~/.config/noctalia/palettes/Pinkscale.json` |
| `config/noctalia/hypr-binds.lua` | `~/.config/noctalia/hypr-binds.lua` |
| `bin/noctalia-{start,stop,dispatch}` | `~/.local/bin/` |
| `bin/retire-caelestia` | `~/.local/bin/` |
| `wallpapers/pink-sunset.png` | `~/Pictures/wallpapers/` (only if missing) |

## Retiring Caelestia

`bin/retire-caelestia` edits exactly two Hyprland files, and only the lines that
start or talk to the Caelestia shell:

| File | Change |
| --- | --- |
| `~/.config/hypr/hyprland/execs.lua` | `caelestia shell -d` → `noctalia --daemon` |
| `~/.config/hypr/hyprland/keybinds.lua` | `caelestia:*` globals and `caelestia` CLI calls → `noctalia msg …` |

Every touched file is backed up next to itself as
`*.bak-noctalia-<timestamp>`. The script is idempotent and prints what it changed.
After patching, it runs `hyprctl reload`.

The Caelestia **packages** stay installed. Nothing starts them; they are only
kept so the old setup can be restored in one step.

## Switch shells

```bash
noctalia-start   # start Noctalia now (stops Caelestia if it is running)
noctalia-stop    # emergency rollback: stop Noctalia, start Caelestia
```

At login, Hyprland now starts Noctalia directly. `noctalia-stop` is the manual
escape hatch, not part of the normal flow.

## Keybinds

The bar is fully clickable: launcher, workspaces, clock, media, tray,
notifications, volume, network, battery and control centre.

The existing Caelestia shortcuts keep their keys and now call Noctalia (values
read from `~/.config/hypr/variables.lua` and `hypr-vars.lua`):

| Key | Action |
| --- | --- |
| `ALT + Space`, `SUPER + SUPER_L` | Launcher |
| `CTRL + ALT + Delete` | Session panel |
| `SUPER + L` | Lock screen |
| `SUPER + SHIFT + V` | Clipboard |
| `SUPER + ALT + V` | Clear clipboard |
| `SUPER + Period` | Emoji (launcher `/emo`) |
| `SUPER + K`, `SUPER + N` | Control centre |
| `SUPER + ALT + P` | Screenshot |
| `SUPER + CTRL + P` | Annotate screenshot |
| `SUPER + SHIFT + P` | Region screenshot |
| `CTRL + SUPER + Space` | Media play/pause |
| `SUPER + SHIFT + M` | Mute |
| `XF86Audio*` | Noctalia media / volume with OSD |
| `XF86MonBrightness*` | Noctalia brightness with OSD |
| `CTRL + SUPER + SHIFT + R` | Reload Noctalia config |
| `CTRL + SUPER + ALT + R` | Restart Noctalia |

The optional `config/noctalia/hypr-binds.lua` adds a few Noctalia-only keys
(`SUPER + Space`, `SUPER + Escape`, `SUPER + B`, …). Load it from
`~/.config/caelestia/hypr-user.lua` if you want them:

```lua
pcall(dofile, os.getenv("HOME") .. "/.config/noctalia/hypr-binds.lua")
```

Then run `hyprctl reload`. `noctalia-dispatch` is a no-op when Noctalia is not
running, so the binds never fire into an empty shell.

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

`uninstall.sh` restores the newest `*.bak-noctalia-*` copies of `execs.lua` and
`keybinds.lua`, then removes the Noctalia config and helper scripts:

```bash
cd ~/Pinkscale-Noctalia
./uninstall.sh
noctalia-stop
```

`noctalia-stop` is still there to bring Caelestia back for the current session.
If you prefer to restore by hand:

```bash
cd ~/.config/hypr/hyprland
ls *.bak-noctalia-*
cp execs.lua.bak-noctalia-<timestamp> execs.lua
cp keybinds.lua.bak-noctalia-<timestamp> keybinds.lua
hyprctl reload
```

Full removal:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
```

## Notes

- Noctalia and Caelestia both own notifications and the system tray. Only
  Noctalia runs now; `noctalia-start` / `noctalia-stop` still handle a manual
  hand-off if you ever start Caelestia again.
- The lock screen authenticates through PAM. The per-user bundle works for most
  sessions, but if unlocking fails, install the packaged version
  (`sudo pacman -S noctalia`).
- Screen recording still uses the `caelestia record` CLI, which wraps
  `wf-recorder` and does not need the Caelestia shell. Replace those three binds
  if you remove `caelestia-cli`.
- Tested with Noctalia 5.6.0, Hyprland 0.57.2 and the Caelestia 2.5 setup.
