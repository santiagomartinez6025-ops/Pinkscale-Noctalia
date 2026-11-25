# Pinkscale Noctalia — setup guide

This guide covers the moving parts behind the repo: what each file does, how the
palette was derived, how Caelestia is retired, and how to reverse every change.

## 1. Relationship to Pink Caelestia

The Caelestia repo (`~/Pink-Caelestia`) remains the source of truth for:

- Hyprland variables (`~/.config/caelestia/hypr-vars.lua`)
- Window rules, workspace layout and autostart (`~/.config/caelestia/hypr-user.lua`)
- Spotify TUI, dashboard scripts, SDDM theme, kitty and cava configs

This repo replaces the **shell layer** and retires the Caelestia shell:

| Layer | Before | Now |
| --- | --- | --- |
| Bar | Caelestia shell (vertical left) | Noctalia top bar |
| Launcher | `caelestia:launcher` | Noctalia launcher |
| Notifications | Caelestia | Noctalia |
| Tray | Caelestia | Noctalia |
| Wallpaper | hyprpaper | Noctalia wallpaper surface |
| Lock | Caelestia lock | Noctalia lock |
| Login shell | `caelestia shell -d` | `noctalia --daemon` |
| Shell keybinds | `caelestia:*` | `noctalia msg …` |
| Window rules | Hyprland | Hyprland (unchanged) |

The Caelestia **packages** stay installed so the old setup can be restored, but
nothing starts them any more.

## 2. Files

```
config/noctalia/config.toml              declarative Noctalia config
config/noctalia/palettes/Pinkscale.json  pink palette (dark + light)
config/noctalia/hypr-binds.lua           optional extra keybinds
bin/noctalia-start                       start Noctalia now
bin/noctalia-stop                        rollback: stop Noctalia, start Caelestia
bin/noctalia-dispatch                    IPC forwarder, no-op without Noctalia
bin/noctalia-bundle-install              per-user install without root
bin/retire-caelestia                     patch Hyprland autostart + keybinds
bin/setup-dashboard                      workspace 1 widget dashboard + hooks
bin/noctalia-dashboard-sync              apply widget visibility for current ws
install.sh                               copy config, palette, scripts, patch Hyprland
uninstall.sh                             remove the Noctalia config and scripts
sddm/pink/                               SDDM greeter theme (bundled icon font)
wallpapers/pink-sunset.png               wallpaper used by the config
```

## 3. Palette derivation

The palette comes from the live Caelestia scheme:

```bash
jq '.colours | {primary, onPrimary, secondary, onSecondary, tertiary,
                onTertiary, error, onError, surface, onSurface,
                surfaceVariant, onSurfaceVariant, outline, shadow}' \
   ~/.local/state/caelestia/scheme.json
```

Noctalia expects `mPrimary`, `mOnPrimary`, … and a `terminal` object. The mapping
is:

```
primary              -> mPrimary
onPrimary            -> mOnPrimary
secondary            -> mSecondary
onSecondary          -> mOnSecondary
tertiary             -> mTertiary
onTertiary           -> mOnTertiary
error                -> mError
onError              -> mOnError
surface              -> mSurface
onSurface            -> mOnSurface
surfaceVariant       -> mSurfaceVariant
onSurfaceVariant     -> mOnSurfaceVariant
outline              -> mOutline
shadow               -> mShadow
surfaceContainerHigh -> mHover
onSurface            -> mOnHover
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

## 5. Workspace 1 dashboard

The old workspace 1 was a 2×2 grid of floating kitty windows (`dash-fetch`,
`dash-btop`, `dash-cava`). It is now a Noctalia desktop-widget dashboard:

- clock and date, large, top left
- calendar, bottom left
- system monitor (CPU usage + temperature graph), top right
- media player, below it, hidden while nothing is playing
- audio visualizer along the bottom, idle when silent

The declarative layout is the `[desktop_widgets]` block in
`config/noctalia/config.toml`. Noctalia writes the merged layout back to
`~/.local/state/noctalia/settings.toml`, which wins over `config.toml`. After
editing the config, run `bin/setup-dashboard` (it removes the stale
`[desktop_widgets]` block) and restart Noctalia.

Because desktop widgets are layer surfaces, Hyprland draws them on every
workspace. `bin/setup-dashboard` appends a hook to
`~/.config/caelestia/hypr-user.lua`:

```lua
hl.on("workspace.active", function(ws)
    local id = ws and ws.id or (hl.get_active_workspace() and hl.get_active_workspace().id)
    if id == 1 then
        hl.exec_cmd(noctalia .. " msg desktop-widgets-show")
    else
        hl.exec_cmd(noctalia .. " msg desktop-widgets-hide")
    end
end)

hl.on("hyprland.start", function()
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/noctalia-dashboard-sync")
end)
```

The second handler covers login: the restored workspace is active before Noctalia's
IPC socket exists, so `noctalia-dashboard-sync` waits for it and then applies the
show/hide state for the current workspace.

The same script removes the three `launch dash-…` lines from
`~/.local/bin/dash-start`, leaving Zen and VSCodium. Both files are backed up as
`*.bak-pinkscale-<timestamp>`.

## 6. SDDM greeter

`/usr/share/sddm/themes/pink` is the Pinkscale greeter, kept in `sddm/pink/`.
It used to rely on a system-wide Material Symbols Rounded font that was not
installed, so every icon rendered as its ligature name (`person`, `lock`,
`arrow_forward`, `bedtime`, …). `Main.qml` now loads
`assets/MaterialSymbolsRounded.ttf` with a `FontLoader` and passes its family to
all components.

`install.sh` copies the theme when `/usr/share/sddm/themes/pink` is writable;
otherwise use:

```bash
sudo mkdir -p /usr/share/sddm/themes/pink
sudo cp -a sddm/pink/. /usr/share/sddm/themes/pink/
printf '[Theme]\nCurrent=pink\n' | sudo tee /etc/sddm.conf.d/99-pink-theme.conf
```

Preview without logging out:

```bash
QML_XHR_ALLOW_FILE_READ=1 sddm-greeter-qt6 --test-mode --theme ./sddm/pink
```

## 7. Install, retire Caelestia, switch

```bash
cd ~/Pinkscale-Noctalia
./install.sh
```

`install.sh` is idempotent. It backs up `~/.config/noctalia` once per run, copies
the config and palette, installs the helper scripts, adds the wallpaper only when
it is missing, runs `bin/setup-dashboard`, copies the SDDM theme when possible,
then runs `bin/retire-caelestia` and `hyprctl reload`.

`bin/retire-caelestia` makes these changes:

| File | Change |
| --- | --- |
| `~/.config/hypr/hyprland/execs.lua` | `caelestia shell -d` → `noctalia --daemon` |
| `~/.config/hypr/hyprland/keybinds.lua` | `caelestia:*` globals and `caelestia` CLI calls → `noctalia msg …` |

It writes `*.bak-noctalia-<timestamp>` next to each touched file and is safe to
run repeatedly. The mapping is:

| Caelestia | Noctalia |
| --- | --- |
| `caelestia:launcher` | `noctalia msg panel-toggle launcher` |
| `caelestia:session` | `noctalia msg panel-toggle session` |
| `caelestia:lock` | `noctalia msg session lock` |
| `caelestia:sidebar`, `caelestia:showall` | `noctalia msg panel-toggle control-center` |
| `caelestia:clearNotifs` | `noctalia msg notification-clear-active` |
| `caelestia:mediaToggle/Next/Prev/Stop` | `noctalia msg media toggle/next/previous/stop` |
| `caelestia:brightnessUp/Down` | `noctalia msg brightness-up/down` |
| `caelestia screenshot` | `noctalia msg screenshot-fullscreen` |
| `caelestia:screenshotFreeze` | `noctalia msg screenshot-annotate` |
| `caelestia:screenshot` (region) | `noctalia msg screenshot-region` |
| `caelestia clipboard` | `noctalia msg panel-toggle clipboard` |
| `caelestia emoji -p` | `noctalia msg panel-open launcher /emo` |
| `caelestia shell -k` | `noctalia msg config-reload` |
| `caelestia shell -r -d` | restart `noctalia --daemon` |
| `wpctl …` volume keys | `noctalia msg volume-*` / `mic-mute` |

Screen recording still calls the `caelestia record` CLI, which wraps
`wf-recorder` and does not need the Caelestia shell. If you remove
`caelestia-cli`, rebind those three keys to `wf-recorder` directly.

## 8. Undo everything

`uninstall.sh` restores the Hyprland files from their newest backups and removes
the Noctalia config and scripts:

```bash
cd ~/Pinkscale-Noctalia
./uninstall.sh
noctalia-stop
```

To restore the Hyprland files by hand instead:

```bash
cd ~/.config/hypr/hyprland
ls *.bak-noctalia-*
cp execs.lua.bak-noctalia-<timestamp> execs.lua
cp keybinds.lua.bak-noctalia-<timestamp> keybinds.lua
hyprctl reload
```

Then bring Caelestia back for the current session:

```bash
noctalia-stop
```

Remove the package and state too, if you want it gone:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
rm -rf ~/.local/state/noctalia ~/.cache/noctalia
```

Restore the pre-install config from the timestamped backup if needed:

```bash
mv ~/.config/noctalia.bak-<timestamp> ~/.config/noctalia
```

## 9. Troubleshooting

| Symptom | Check |
| --- | --- |
| Bar missing at login | `pgrep -x noctalia`, then `tail ~/.cache/noctalia/noctalia.log` |
| Caelestia starts anyway | `grep -n 'caelestia shell' ~/.config/hypr/hyprland/execs.lua`; re-run `retire-caelestia` |
| Widget layout changes ignored | Remove `[desktop_widgets]` from `~/.local/state/noctalia/settings.toml`, restart Noctalia |
| Desktop widgets on every workspace | Add the `workspace.active` hook from section 5 to `hypr-user.lua`, `hyprctl reload` |
| SDDM icons show as words | The theme's `assets/MaterialSymbolsRounded.ttf` is missing; copy the whole `sddm/pink/` directory |
| Wrong colours | `noctalia msg config-get theme.source`; delete `~/.local/state/noctalia/settings.toml` |
| Hand-edited config ignored | `settings.toml` overrides `~/.config/noctalia/*.toml` |
| Launcher key does nothing | `hyprctl reload`, then check `keybinds.lua` for `noctalia msg panel-toggle launcher` |
| Lock screen rejects the password | Use the packaged install (`sudo pacman -S noctalia`) so PAM runs from `/usr` |
| Notifications duplicated | An old Caelestia instance is still running; `pkill -f 'qs -c caelestia'` |
