# Pinkscale Noctalia — setup guide

This guide covers the moving parts behind the repo: what each file does, how the
palette was derived, and how to reverse every change.

## 1. Relationship to Pink Caelestia

The Caelestia repo (`~/Pink-Caelestia`) remains the source of truth for:

- Hyprland variables (`~/.config/caelestia/hypr-vars.lua`)
- Window rules, workspace layout and autostart (`~/.config/caelestia/hypr-user.lua`)
- Spotify TUI, dashboard scripts, SDDM theme, kitty and cava configs

This repo only replaces the **shell layer**:

| Layer | Caelestia | Pinkscale Noctalia |
| --- | --- | --- |
| Bar | Caelestia shell (vertical left) | Noctalia top bar |
| Launcher | `caelestia:launcher` | Noctalia launcher |
| Notifications | Caelestia | Noctalia |
| Tray | Caelestia | Noctalia |
| Wallpaper | hyprpaper | Noctalia wallpaper surface |
| Lock | Caelestia lock | Noctalia lock |
| Window rules | Hyprland | Hyprland (unchanged) |

Because both shells claim `org.freedesktop.Notifications` and the tray host, they
must not run simultaneously. The switch scripts stop one before starting the
other.

## 2. Files

```
config/noctalia/config.toml              declarative Noctalia config
config/noctalia/palettes/Pinkscale.json  pink palette (dark + light)
config/noctalia/hypr-binds.lua           optional global keybinds
bin/noctalia-start                       Caelestia -> Noctalia
bin/noctalia-stop                        Noctalia -> Caelestia
bin/noctalia-dispatch                    IPC forwarder, no-op without Noctalia
bin/noctalia-bundle-install              per-user install without root
install.sh                               copy config, palette, scripts
uninstall.sh                             remove them again
wallpapers/pink-sunset.png               wallpaper used by the config
```

## 3. Palette derivation

The palette comes from the live Caelestia scheme, not from a screenshot:

```bash
jq '.colours | {primary, onPrimary, secondary, onSecondary, tertiary,
                onTertiary, error, onError, surface, onSurface,
                surfaceVariant, onSurfaceVariant, outline, shadow}' \
   ~/.local/state/caelestia/scheme.json
```

Noctalia expects `mPrimary`, `mOnPrimary`, … and a `terminal` object. The mapping
is:

```
primary            -> mPrimary
onPrimary          -> mOnPrimary
secondary          -> mSecondary
onSecondary        -> mOnSecondary
tertiary           -> mTertiary
onTertiary         -> mOnTertiary
error              -> mError
onError            -> mOnError
surface            -> mSurface
onSurface          -> mOnSurface
surfaceVariant     -> mSurfaceVariant
onSurfaceVariant   -> mOnSurfaceVariant
outline            -> mOutline
shadow             -> mShadow
surfaceContainerHigh -> mHover
onSurface          -> mOnHover
```

Terminal colours use `term0`–`term15` from the same scheme.

To regenerate after a wallpaper change, run the Caelestia theme command first
(so `scheme.json` is current), then update `palettes/Pinkscale.json` and reload:

```bash
noctalia msg config-reload   # or just save the file; it hot-reloads
```

## 4. Bar and shell choices

- `shell.corner_radius_scale = 0` — square corners, like the Caelestia rice.
- `shell.panel.transparency_mode = "solid"`, `shadow = false` — flat surfaces.
- `bar.main` — top, 30 px, opaque, no border, no blur, full width.
- `widget.workspaces` — square pills, labels from workspace ids, primary pink for
  the focused workspace, secondary for the rest.
- `dock` and `desktop_widgets` disabled — the dashboard still comes from the
  Caelestia `dash-start` windows.
- `idle` behaviours disabled — hypridle already owns idle handling.
- `theme.templates` disabled — Caelestia keeps managing kitty/cava/GTK colours,
  so Noctalia does not fight it for the same files.

## 5. Install and switch

```bash
cd ~/Pinkscale-Noctalia
./install.sh
noctalia-start
```

`install.sh` is idempotent. It backs up `~/.config/noctalia` once per run, copies
the config and palette, installs the three helper scripts and adds the wallpaper
only when it is missing.

Switch back at any time:

```bash
noctalia-stop
```

## 6. Undo everything

```bash
cd ~/Pinkscale-Noctalia
./uninstall.sh
```

Then, if you also want the package gone:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
rm -rf ~/.local/state/noctalia ~/.cache/noctalia
```

Restore the pre-install config from the timestamped backup if needed:

```bash
mv ~/.config/noctalia.bak-<timestamp> ~/.config/noctalia
```

The Hyprland config was never modified, so no compositor rollback is required.

## 7. Troubleshooting

| Symptom | Check |
| --- | --- |
| Bar missing | `pgrep -x noctalia`, then `tail ~/.cache/noctalia/noctalia.log` |
| Wrong colours | `noctalia msg config-get theme.source`; delete `~/.local/state/noctalia/settings.toml` |
| Hand-edited config ignored | `settings.toml` overrides `~/.config/noctalia/*.toml` |
| Launcher key does nothing | Add the `hypr-binds.lua` line to `hypr-user.lua`, then `hyprctl reload` |
| Lock screen rejects the password | Use the packaged install (`sudo pacman -S noctalia`) so PAM runs from `/usr` |
| Notifications duplicated | Caelestia is still running; use `noctalia-start`, not a bare `noctalia` |
