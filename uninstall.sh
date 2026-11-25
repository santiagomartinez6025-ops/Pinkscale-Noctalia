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
      "$HOME/.local/bin/noctalia-dispatch"

echo "Removed the Pinkscale config and scripts."
echo "Package, wallpaper and backups were left in place."
echo "To remove the package:  sudo pacman -Rns noctalia"
echo "To remove the per-user bundle:  rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia"
