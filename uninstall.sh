#!/usr/bin/env bash
# Roll back the Pinkscale Noctalia config installed by install.sh.
# Keeps the noctalia package, wallpapers, SDDM theme and backups.
set -euo pipefail

XDG_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"

log() { printf '==> %s\n' "$*"; }

# Undo the LibreWolf profile theme while the helper is still installed.
if [ -x "$HOME/.local/bin/setup-librewolf" ]; then
    python3 "$HOME/.local/bin/setup-librewolf" --uninstall || true
fi

# Restore the newest install backup for a config directory, or move the
# installed copy aside when there was no previous directory.
restore_dir() {
    local dest="$1" newest
    newest="$(ls -1dt "$dest".bak-* 2>/dev/null | head -1 || true)"
    if [ -n "$newest" ]; then
        if [ -e "$dest" ]; then
            mv "$dest" "$dest.removed-$STAMP"
        fi
        cp -a "$newest" "$dest"
        log "restored $dest from $(basename "$newest")"
    elif [ -e "$dest" ]; then
        mv "$dest" "$dest.removed-$STAMP"
        log "moved $dest -> $dest.removed-$STAMP"
    fi
}

for dir in hypr noctalia kitty qtengine btop spicetify; do
    restore_dir "$XDG_CONFIG/$dir"
done

# Remove the helper scripts installed from bin/.
for name in \
    dash-start noctalia-bundle-install noctalia-dashboard-sync noctalia-dispatch \
    noctalia-start pinkscale-paste-latest pinkscale-record sddm-sync \
    setup-dashboard setup-librewolf spt-music; do
    rm -f "$HOME/.local/bin/$name"
done

if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl reload >/dev/null 2>&1 || true
    log "Hyprland reloaded."
fi

cat <<EOF

Pinkscale Noctalia config removed.

Previous configs were restored from their newest *.bak-* backups; when there
was no backup, the installed directory was moved to *.removed-$STAMP.
Package, wallpapers and SDDM theme were left in place.

To remove the package as well:
    sudo pacman -Rns noctalia
To remove the per-user Noctalia bundle:
    rm -rf ~/.local/opt/noctalia ~/.local/bin/noctalia
To remove the SDDM theme:
    sudo rm -f /etc/sddm.conf.d/99-pink-theme.conf
    sudo rm -rf /usr/share/sddm/themes/pink
EOF
