# Pinkscale — SDDM theme

A Qt 6 / QML greeter that mirrors the Pinkscale desktop: a 16:9 card at 70% of
the screen height, split hours/minutes clock, system and session side panels,
pill password field, square power buttons, and Google Sans Flex typography.

![Pinkscale SDDM](preview.png)

## Preview

```bash
QML_XHR_ALLOW_FILE_READ=1 sddm-greeter-qt6 --test-mode --theme ./sddm/pink
```

`QML_XHR_ALLOW_FILE_READ=1` enables the kernel and uptime rows, which read
`/proc`. Without it those rows stay hidden.

## Install

The theme is self-contained: it bundles **Google Sans Flex** for text and
**Material Symbols Rounded** for the icons, both loaded with `FontLoader`. No
system font installation is needed.

```bash
sudo mkdir -p /usr/share/sddm/themes/pink
sudo cp -a sddm/pink/. /usr/share/sddm/themes/pink/
printf '[Theme]\nCurrent=pink\n' | sudo tee /etc/sddm.conf.d/99-pink-theme.conf
```

The theme appears on the next logout or reboot. SDDM does not need a restart.

`./install.sh` in the repo root copies the theme automatically when the current
user owns `/usr/share/sddm/themes/pink`; otherwise it prints the commands above.

## Why the bundled font

The greeter uses Material Symbols ligature names (`person`, `lock`,
`arrow_forward`, …). If the font is not available, Qt renders the ligature names
as literal text, which looks like this:

```
person  username
lock    Enter your password   arrow_forward
bedtime power_settings_new
```

`Main.qml` loads `assets/MaterialSymbolsRounded.ttf` with a `FontLoader` and
passes its family to every component, so the icons render even on a machine
without Material Symbols installed.

## Files

| File | Purpose |
|---|---|
| `Main.qml` | layout, login flow, clock/system timers, font loaders |
| `components/Clock.qml` | split hours/minutes display |
| `components/PasswordField.qml` | username pill + password pill |
| `components/SystemPanel.qml` | host, user, session, kernel, uptime |
| `components/SessionPanel.qml` | session picker + power actions |
| `components/ConfirmDialog.qml` | suspend/restart/shutdown confirmation |
| `components/InfoRow.qml`, `PowerButton.qml` | small building blocks |
| `theme.conf` | palette and font |
| `assets/GoogleSansFlex.ttf` | UI font |
| `assets/MaterialSymbolsRounded.ttf` | icon font (ligatures) |
| `background.png` | wallpaper, pixel-for-pixel |

## Attribution

- Layout inspired by [Caelestia](https://github.com/caelestia-dots/shell)
  (MIT), using its lock-screen geometry and tokens.
- Google Sans Flex is licensed under the SIL Open Font License; see
  [`assets/LICENSE-GoogleSansFlex.txt`](assets/LICENSE-GoogleSansFlex.txt).
- Material Symbols Rounded is licensed under the Apache License 2.0; see
  [`assets/LICENSE-MaterialSymbols.txt`](assets/LICENSE-MaterialSymbols.txt).
- The Arch Linux mark in `assets/arch.svg` comes from
  [Simple Icons](https://simpleicons.org/) (CC0). Arch Linux is a trademark of
  its respective owners.
