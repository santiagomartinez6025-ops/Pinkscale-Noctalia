#!/usr/bin/env bash
# Remove the Pinkscale Noctalia config and helper scripts.
# Keeps the noctalia package installed.
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/noctalia"
STAMP="$(date +%Y%m%d-%H%M%S)"

if pgrep -x noctalia >/dev/null 2>&1; then
    "$HOME/.local/bin/noctalia-stop" || true
fi

if [ -f "$CONFIG/config.toml" ]; then
    mv "$CONFIG/config.toml" "$CONFIG/config.toml.removed-$STAMP"
fi
rm -f "$CONFIG/palettes/Pinkscale.json" "$CONFIG/hypr-binds.lua"

rm -f "$HOME/.local/bin/noctalia-start" \
      "$HOME/.local/bin/noctalia-stop" \
      "$HOME/.local/bin/noctalia-dispatch" \
      "$HOME/.local/bin/setup-dashboard" \
      "$HOME/.local/bin/noctalia-dashboard-sync"

# Restore the dashboard files touched by setup-dashboard.
restore_pinkscale() {
    local file="$1"
    local newest
    newest="$(ls -1t "$file".bak-pinkscale-* "$file".bak-noctalia-* 2>/dev/null | head -1 || true)"
    if [ -n "$newest" ]; then
        cp -a "$file" "$file.removed-$STAMP"
        cp -a "$newest" "$file"
        echo "Restored $file from $(basename "$newest")"
    fi
}

restore_pinkscale "$HOME/.local/bin/dash-start"
restore_pinkscale "$HOME/.config/caelestia/hypr-user.lua"

# Undo the autostart/keybind patch, otherwise the next login would start a
# Noctalia that no longer has a config.
restore_hypr() {
    local file="$1"
    local newest
    newest="$(ls -1t "$file".bak-noctalia-* 2>/dev/null | head -1 || true)"
    if [ -z "$newest" ]; then
        return 0
    fi
    if grep -q 'noctalia' "$file" 2>/dev/null; then
        cp -a "$file" "$file.removed-$STAMP"
        cp -a "$newest" "$file"
        echo "Restored $file from $(basename "$newest")"
    fi
}

HYPR="${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hyprland"
restore_hypr "$HYPR/execs.lua"
restore_hypr "$HYPR/keybinds.lua"
if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 || true
fi

echo "Removed the Pinkscale config and scripts."
echo "Hyprland autostart/keybinds restored from their backups."
echo "Package, wallpaper and backups were left in place."
echo "To remove the package:  sudo pacman -Rns noctalia"
echo "To remove the per-user bundle:  rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia"
