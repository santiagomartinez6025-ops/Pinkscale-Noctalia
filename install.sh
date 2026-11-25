#!/usr/bin/env bash
# Install the Pinkscale Noctalia config for the current user.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/noctalia"
WALLDIR="$HOME/Pictures/wallpapers"
STAMP="$(date +%Y%m%d-%H%M%S)"

if ! command -v noctalia >/dev/null 2>&1; then
    cat >&2 <<'EOF'
Noctalia is not installed.

On Arch:
    sudo pacman -S noctalia

No root? Use the per-user bundle instead:
    ./bin/noctalia-bundle-install
EOF
    exit 1
fi

if [ -d "$CONFIG" ]; then
    cp -a "$CONFIG" "$CONFIG.bak-$STAMP"
    echo "backed up $CONFIG -> $CONFIG.bak-$STAMP"
fi

mkdir -p "$CONFIG/palettes" "$WALLDIR" "$HOME/.local/bin"

cp "$REPO/config/noctalia/config.toml" "$CONFIG/config.toml"
cp "$REPO/config/noctalia/palettes/Pinkscale.json" "$CONFIG/palettes/Pinkscale.json"
cp "$REPO/config/noctalia/hypr-binds.lua" "$CONFIG/hypr-binds.lua"

# Keep the user's existing pink-sunset.png; only add it when it is missing.
if [ ! -f "$WALLDIR/pink-sunset.png" ]; then
    cp "$REPO/wallpapers/pink-sunset.png" "$WALLDIR/pink-sunset.png"
fi

install -m 755 "$REPO/bin/noctalia-start" "$HOME/.local/bin/noctalia-start"
install -m 755 "$REPO/bin/noctalia-stop" "$HOME/.local/bin/noctalia-stop"
install -m 755 "$REPO/bin/noctalia-dispatch" "$HOME/.local/bin/noctalia-dispatch"
install -m 755 "$REPO/bin/retire-caelestia" "$HOME/.local/bin/retire-caelestia"

# Make Noctalia the login shell and repoint the shell keybinds. Caelestia's
# files are backed up next to themselves as *.bak-noctalia-<timestamp>.
if [ -f "$HOME/.config/hypr/hyprland/execs.lua" ]; then
    python3 "$REPO/bin/retire-caelestia" || true
    if command -v hyprctl >/dev/null 2>&1; then
        hyprctl reload >/dev/null 2>&1 || true
    fi
fi

echo
echo "Installed. Noctalia is now the login shell."
echo "    noctalia-start    # start Noctalia now (stops Caelestia if present)"
echo "    noctalia-stop     # emergency rollback to Caelestia"
echo
echo "Optional keybinds: append this line to ~/.config/caelestia/hypr-user.lua"
echo '    pcall(dofile, os.getenv("HOME") .. "/.config/noctalia/hypr-binds.lua")'
echo "then run: hyprctl reload"
