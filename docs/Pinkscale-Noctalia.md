# Pinkscale Noctalia — setup guide

This guide covers the moving parts behind the repo: how the Hyprland and
Noctalia layers fit together, how the palette is applied, what `install.sh`
changes, and how to reverse every change.

## 1. Architecture

| Layer | Owner | Files |
| --- | --- | --- |
| Compositor | Hyprland 0.57+ (Lua config) | `~/.config/hypr/` |
| Shell | Noctalia | `~/.config/noctalia/config.toml` |
| Launcher / panels / lock / wallpaper | Noctalia IPC (`noctalia msg …`) | keybinds in `hyprland/keybinds.lua` |
| Window rules / workspaces / autostart | `~/.config/hypr/user.lua` | installed from `config/hypr/user.lua` |
| Variables and keybinds | `hyprland.lua` → `variables.lua` + `user-vars.lua` | `~/.config/hypr/` |
| Special-workspace apps | `~/.config/noctalia/cli.json` | read by `utils/functions.lua` |
| Greeter | SDDM `pink` theme | `/usr/share/sddm/themes/pink/` |
| Browser | LibreWolf profile theme | `bin/setup-librewolf` |

### Hyprland loading order

`~/.config/hypr/hyprland.lua` is the entry point:

1. Ensures `~/.config/hypr/scheme/current.lua` exists (copied from
   `scheme/default.lua` when missing).
2. Loads `~/.config/hypr/user-vars.lua` and merges it over `variables.lua`.
   `variables.lua` holds defaults; `user-vars.lua` pins the Pinkscale values
   (apps, gaps, keybind overrides).
3. Registers the default monitor.
4. Loads `hyprland/env.lua` (environment, including `~/.local/bin` on `PATH`),
   then `general`, `input`, `misc`, `animations`, `decoration`, `group`,
   `execs`, `rules`, `gestures`, `keybinds`.
5. Loads `~/.config/hypr/user.lua`: workspace rules, special-workspace apps,
   dashboard visibility hooks and startup commands.

`hyprland/env.lua` adds `~/.local/bin` to `PATH` because an SDDM session does
not include it by default; every keybind that calls `noctalia`, `pinkscale-*`
or another helper depends on that.

### Config layering

- `variables.lua` = base defaults.
- `user-vars.lua` = user overrides merged on top at load time.
- `user.lua` = user rules and event handlers.
- `~/.config/noctalia/config.toml` = declarative Noctalia config.
- `~/.local/state/noctalia/settings.toml` = GUI-written overrides that win over
  `config.toml`. Delete a key there (or the file) and restart Noctalia if a
  hand-edited value is ignored.

## 2. File map

| Repo path | Installed path | Purpose |
| --- | --- | --- |
| `config/hypr/` | `~/.config/hypr/` | Hyprland Lua config, hypridle/hyprlock |
| `config/noctalia/config.toml` | `~/.config/noctalia/config.toml` | Noctalia shell config |
| `config/noctalia/palettes/Pinkscale.json` | `~/.config/noctalia/palettes/` | Noctalia palette |
| `config/noctalia/hypr-binds.lua` | `~/.config/noctalia/hypr-binds.lua` | optional extra binds |
| `config/noctalia/cli.json` | `~/.config/noctalia/cli.json` | active special-workspace apps |
| `config/noctalia/scheme.json` | `~/.config/noctalia/scheme.json` | flat palette for nvim/SDDM |
| `config/noctalia/sequences.txt` | `~/.config/noctalia/sequences.txt` | fish terminal colours |
| `config/kitty/` | `~/.config/kitty/` | terminal appearance |
| `config/qtengine/` | `~/.config/qtengine/` | Qt theme config |
| `config/btop/` | `~/.config/btop/` | btop config + pinkscale theme |
| `config/spicetify/` | `~/.config/spicetify/` | spicetify config + pinkscale theme |
| `bin/` | `~/.local/bin/` | helper scripts |
| `wallpapers/` | `~/Pictures/wallpapers/` | `pink-sunset.png`, `lock.png` |
| `sddm/pink/` | `/usr/share/sddm/themes/pink/` | SDDM greeter |
| `librewolf/` | LibreWolf profile | userChrome/userContent/user.js |

### Helper scripts

| Script | What it does |
| --- | --- |
| `noctalia-start` | Start `noctalia --daemon` if not running and wait for IPC |
| `noctalia-dispatch` | Forward args to `noctalia msg`, no-op if not running |
| `noctalia-dashboard-sync` | Show desktop widgets only on workspace 1 after login |
| `dash-start` | Launch the workspace 2/3 apps (`zen-browser`, `codium`) |
| `spt-music` | Launch or reveal Spotify TUI in `special:music` |
| `pinkscale-record` | Toggle wf-recorder recording (full / sound / region) |
| `pinkscale-paste-latest` | Type the newest clipboard text via ydotool |
| `sddm-sync` | Refresh theme files, palette and background for SDDM |
| `setup-dashboard` | Idempotent helper to clear stale Noctalia widget state |
| `setup-librewolf` | Install/uninstall the LibreWolf theme |
| `noctalia-bundle-install` | Per-user Noctalia bundle under `~/.local/opt/noctalia` |

## 3. Workspaces and special apps

Workspace rules live in `config/hypr/user.lua`:

- `codium` → workspace 3 (also moved on `window.open`).
- `zen*` → workspace 2.
- `virt-manager`, `virt-viewer`, `remote-viewer`, Packet/Tracer tools → 4.
- `zapfast` → `special:communication`.
- `spt-music` → `special:music`.

Special-workspace app toggles are read from `~/.config/noctalia/cli.json` by
`config/hypr/utils/functions.lua` and merged over built-in defaults:

| Special workspace | Key | App config |
| --- | --- | --- |
| `communication` | `SUPER + D` | `zapfast` enabled, `discord`/`whatsapp` disabled |
| `music` | `SUPER + M` | `spt` enabled (kitty `--class spt-music -e spt`), `spotify`/`feishin` disabled |
| `sysmon` | `CTRL + SHIFT + Escape` | built-in `btop` via foot |
| `todo` | `SUPER + R` | built-in `todoist` |

If `cli.json` is malformed, `functions.lua` posts a Noctalia notification and
falls back to the built-in defaults.

### Workspace 1 dashboard

Desktop widgets are layer surfaces, so Hyprland draws them on all workspaces.
`user.lua` registers a `workspace.active` hook that runs
`noctalia msg desktop-widgets-show` on workspace 1 and
`desktop-widgets-hide` elsewhere. At login the restored workspace exists before
Noctalia is ready, so `hyprland.start` also runs `noctalia-dashboard-sync`,
which waits for Noctalia IPC, hides the widgets, and shows them if workspace 1
is active.

`dash-start` starts only `zen-browser` and `codium`; workspace 1 is left to the
Noctalia widgets.

## 4. Palette

`config/noctalia/palettes/Pinkscale.json` maps the Pinkscale colour roles onto
Noctalia's palette roles:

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

A light variant is included for `theme.mode = "light"`; the default is dark.

The flat `scheme.json` holds the same colours in the format used by the nvim
colorscheme (`~/.config/nvim/colors/pinkscale.lua`) and `sddm-sync`.
`sequences.txt` holds the matching 16-colour terminal sequences for fish.

## 5. SDDM theme

`sddm/pink/` is a self-contained Qt 6 / QML greeter:

- Bundles **Google Sans Flex** (`assets/GoogleSansFlex.ttf`) and **Material
  Symbols Rounded** (`assets/MaterialSymbolsRounded.ttf`), loaded through
  `FontLoader` in `Main.qml`.
- `bin/sddm-sync` copies the theme to `/usr/share/sddm/themes/pink/`, writes
  the palette into `theme.conf` from `~/.config/noctalia/scheme.json`, copies
  `~/Pictures/wallpapers/pink-sunset.png` to `background.png` (resizing to
  1920×1080 if needed), writes `/etc/sddm.conf.d/99-pink-theme.conf`, and fixes
  ownership/permissions.
- `install.sh` runs `sddm-sync` when a terminal and `sudo` are available and
  enables `sddm.service` if it is not enabled yet.

Preview without logging out:

```bash
QML_XHR_ALLOW_FILE_READ=1 sddm-greeter-qt6 --test-mode --theme ./sddm/pink
```

## 6. LibreWolf theme

`bin/setup-librewolf` finds the default profile from `installs.ini` /
`profiles.ini` (searching `~/.config/librewolf/librewolf`, `~/.librewolf` and
the Flatpak path), then installs:

- `chrome/userChrome.css` — toolbar, tabs, URL bar, menus.
- `chrome/userContent.css` — new tab and `about:blank`.
- a marked block in `user.js` — enables userChrome, compact density, dark
  pages.

Existing files are backed up as `*.bak-pinkscale-<timestamp>`.
`--uninstall` restores them and removes the marked block from `user.js`.
`--profile DIR` targets a specific profile, `--restart` restarts LibreWolf.

## 7. Fresh Arch install details

`install.sh` handles a fresh Arch system:

1. Checks package presence with `pacman -Q` and installs the missing packages
   from the list in the README using `sudo pacman -S --needed`.
2. Adds the invoking user to the `input` group when needed for ydotool/uinput
   access (takes effect at the next login).
3. Backs up each target config directory to `<dir>.bak-<timestamp>` and copies
   the repo configs in place.
4. Installs all `bin/` scripts with mode 755 into `~/.local/bin`.
5. Copies the wallpapers only when missing.
6. Runs `bin/sddm-sync` to install the SDDM theme and enables `sddm.service`.
7. Runs `bin/setup-librewolf` (no-op when no profile exists).

Non-interactive runs can pass `--no-deps` and `--no-librewolf`; `--yes` skips
the package-install prompt.

### Optional applications

The keybinds and autostart reference these optional apps; install them from
the AUR or manually if you want them:

- `zen-browser-bin` → `SUPER + W`, workspace 2.
- `vscodium-bin` → `SUPER + ALT + C`, workspace 3.
- `spotify-tui` (`spt`) → `SUPER + M`.
- `zapfast` at `~/.local/bin/zapfast` → `SUPER + D`.
- `librewolf-bin` → themed browser profile.

Missing apps do not break Hyprland: the startup commands are guarded with
`[ -x … ]` or `command -v …`.

`ydotool` (used by `pinkscale-paste-latest`) requires membership in the
`input` group and the `/dev/uinput` udev rule shipped by the `ydotool` package.

`pinkscale-record` uses `wf-recorder` from `PATH` (official Arch package) or a
bundled copy at `~/.local/bin/wf-recorder` if present. Recordings are saved to
`~/Videos/Recordings/`.

## 8. Undo

`uninstall.sh`:

- For each config directory (`hypr`, `noctalia`, `kitty`, `qtengine`, `btop`,
  `spicetify`), restores the newest `<dir>.bak-*` backup; if there is no
  backup, moves the installed directory to `<dir>.removed-<timestamp>`.
- Runs `setup-librewolf --uninstall`.
- Removes the helper scripts installed from `bin/`.
- Reloads Hyprland if it is running.

It does not remove packages, wallpapers or the SDDM theme. Remove those
manually if desired:

```bash
sudo pacman -Rns noctalia
rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
sudo rm -f /etc/sddm.conf.d/99-pink-theme.conf
sudo rm -rf /usr/share/sddm/themes/pink
```

## 9. Troubleshooting

| Symptom | Check |
| --- | --- |
| Hyprland does not start after install | `hyprctl configerrors` from a TTY session; check `~/.config/hypr/hyprland.lua` and `user.lua` exist |
| Keybind calling Noctalia does nothing | `command -v noctalia`; ensure `~/.local/bin` is on `PATH` (added by `hyprland/env.lua`); check `noctalia msg` answers |
| No bar/launcher | `pgrep -x noctalia`; start with `noctalia-start`; check `~/.cache/noctalia/noctalia.log` |
| Widgets show on every workspace | Workspace hook in `user.lua` not loaded or Noctalia IPC unavailable; run `noctalia-dashboard-sync` |
| Widget layout changes ignored | Remove `[desktop_widgets]` from `~/.local/state/noctalia/settings.toml` and restart Noctalia |
| Icons missing on SDDM | Verify `/usr/share/sddm/themes/pink/assets/MaterialSymbolsRounded.ttf` exists; re-run `bin/sddm-sync` |
| Paste-latest does nothing | User not in `input` group, or `ydotoold` not running (`pgrep -x ydotoold`); log out and back in |
| Recording fails | `command -v wf-recorder`; install `wf-recorder` |
| LibreWolf theme not applied | Profile not detected; run `bin/setup-librewolf --profile DIR`, check `user.js` has the pinkscale block |
