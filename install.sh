#!/usr/bin/env bash
# Install the Pinkscale Noctalia rice on Arch Linux.
#
# Copies the Hyprland, Noctalia, helper-script, wallpaper and optional app
# configs for the current user, installs the SDDM greeter theme and applies the
# LibreWolf theme when a profile is present. Every existing config directory is
# backed up as <dir>.bak-<timestamp> first.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
XDG_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
STAMP="$(date +%Y%m%d-%H%M%S)"
SKIP_DEPS=0
ASSUME_YES=0
SKIP_LIBREWOLF=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --no-deps        Do not install missing Arch packages with pacman
  --no-librewolf   Skip the LibreWolf profile theme
  -y, --yes        Do not ask before installing packages
  -h, --help       Show this help

The installer backs up and replaces ~/.config/hypr, ~/.config/noctalia and the
appearance extras, installs helper scripts into ~/.local/bin, copies the
wallpaper to ~/Pictures/wallpapers (only when missing), installs the pink SDDM
theme when root access is available and enables SDDM on a fresh Arch install.
EOF
}

while [ $# -gt 0 ]; do
    case "$1" in
        --no-deps) SKIP_DEPS=1 ;;
        --no-librewolf) SKIP_LIBREWOLF=1 ;;
        -y|--yes) ASSUME_YES=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "unknown option: $1" >&2; usage >&2; exit 2 ;;
    esac
    shift
done

log() { printf '\033[1;35m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }

# ── 1. Arch package dependencies ─────────────────────────────────────────────
PACKAGES=(
    hyprland hypridle hyprlock
    xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
    polkit-gnome gnome-keyring
    wl-clipboard cliphist ydotool trash-cli
    geoclue gammastep bluez-utils
    kitty dolphin
    hyprpicker grim slurp wf-recorder jq libpulse pavucontrol
    noctalia sddm
    ttf-jetbrains-mono-nerd noto-fonts imagemagick
)
# de-duplicate while keeping order
mapfile -t PACKAGES < <(printf '%s\n' "${PACKAGES[@]}" | awk '!seen[$0]++')

install_deps() {
    command -v pacman >/dev/null 2>&1 || {
        warn "pacman not found; this installer targets Arch Linux."
        warn "Install these packages with your distro's package manager:"
        printf '  %s\n' "${PACKAGES[*]}"
        return 0
    }

    local missing=() pkg
    for pkg in "${PACKAGES[@]}"; do
        pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
    done

    if [ "${#missing[@]}" -eq 0 ]; then
        log "Arch dependencies already installed."
        return 0
    fi

    log "Missing packages: ${missing[*]}"
    if [ "$SKIP_DEPS" -eq 1 ]; then
        warn "Skipping package installation (--no-deps). Install them with:"
        echo "    sudo pacman -S --needed ${missing[*]}"
        return 0
    fi

    if ! command -v sudo >/dev/null 2>&1; then
        warn "sudo not found. As root run:"
        echo "    pacman -S --needed ${missing[*]}"
        return 0
    fi

    if [ "$ASSUME_YES" -eq 0 ] && [ -t 0 ]; then
        printf 'Install the missing packages with pacman now? [Y/n] '
        read -r answer || answer=""
        case "${answer:-y}" in
            n|N|no|NO) warn "Continuing without installing packages."; return 0 ;;
        esac
    elif [ "$ASSUME_YES" -eq 0 ]; then
        warn "Non-interactive shell; skipping pacman. Run as root if needed:"
        echo "    pacman -S --needed ${missing[*]}"
        return 0
    fi

    sudo pacman -S --needed "${missing[@]}"
}

install_deps

# ydotool needs read/write access to /dev/uinput via the input group.
if command -v usermod >/dev/null 2>&1 && command -v sudo >/dev/null 2>&1 && [ "$SKIP_DEPS" -eq 0 ]; then
    if ! id -nG "$USER" 2>/dev/null | tr ' ' '\n' | grep -qx input; then
        log "Adding $USER to the input group (for ydotool)."
        if [ -t 0 ]; then
            sudo usermod -aG input "$USER" || warn "Could not add $USER to input; paste-latest may not work."
        fi
    fi
fi

# ── 2. Back up and install configs ───────────────────────────────────────────
install_dir() {
    local src="$1" dest="$2"
    if [ -e "$dest" ]; then
        cp -a "$dest" "$dest.bak-$STAMP"
        log "backed up $dest -> $dest.bak-$STAMP"
        rm -rf "$dest"
    fi
    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest"
    log "installed $dest"
}

install_dir "$REPO/config/hypr" "$XDG_CONFIG/hypr"
install_dir "$REPO/config/noctalia" "$XDG_CONFIG/noctalia"

# Appearance extras (kitty, qtengine, btop, spicetify). Safe to install even if
# the app is not present yet; uninstall restores the backups.
install_dir "$REPO/config/kitty" "$XDG_CONFIG/kitty"
install_dir "$REPO/config/qtengine" "$XDG_CONFIG/qtengine"
install_dir "$REPO/config/btop" "$XDG_CONFIG/btop"
install_dir "$REPO/config/spicetify" "$XDG_CONFIG/spicetify"

# Helper scripts
mkdir -p "$HOME/.local/bin"
for f in "$REPO"/bin/*; do
    [ -f "$f" ] || continue
    install -m 755 "$f" "$HOME/.local/bin/$(basename "$f")"
done
log "installed helper scripts in ~/.local/bin"

# Wallpaper: keep an existing image, only add the repo copy when missing.
WALLDIR="$HOME/Pictures/wallpapers"
mkdir -p "$WALLDIR"
for img in pink-sunset.png lock.png; do
    if [ ! -f "$WALLDIR/$img" ]; then
        cp "$REPO/wallpapers/$img" "$WALLDIR/$img"
        log "installed wallpaper $WALLDIR/$img"
    fi
done

# ── 3. SDDM theme ───────────────────────────────────────────────────────────
log "Installing the pink SDDM theme."
if [ -t 0 ] && command -v sudo >/dev/null 2>&1; then
    if "$REPO/bin/sddm-sync"; then
        log "SDDM theme installed."
    else
        warn "SDDM theme setup failed. Re-run: $REPO/bin/sddm-sync"
    fi
elif [ -w /usr/share/sddm/themes ] 2>/dev/null; then
    mkdir -p /usr/share/sddm/themes/pink
    cp -a "$REPO/sddm/pink/." /usr/share/sddm/themes/pink/
    log "SDDM theme installed at /usr/share/sddm/themes/pink"
else
    echo
    echo "SDDM theme needs root. Install it with:"
    echo "    $REPO/bin/sddm-sync"
    echo "or manually:"
    echo "    sudo mkdir -p /usr/share/sddm/themes/pink"
    echo "    sudo cp -a $REPO/sddm/pink/. /usr/share/sddm/themes/pink/"
    echo "    printf '[Theme]\\nCurrent=pink\\n' | sudo tee /etc/sddm.conf.d/99-pink-theme.conf"
fi

# On a fresh Arch install, make SDDM the display manager (takes effect on reboot).
if command -v systemctl >/dev/null 2>&1 && [ -t 0 ] && command -v sudo >/dev/null 2>&1; then
    if systemctl list-unit-files sddm.service >/dev/null 2>&1; then
        if [ "$(systemctl is-enabled sddm.service 2>/dev/null || true)" != "enabled" ]; then
            log "Enabling SDDM (takes effect on the next reboot)."
            sudo systemctl enable sddm.service || warn "Could not enable sddm.service."
        fi
    fi
fi

# ── 4. Optional LibreWolf theme ────────────────────────────────────────────
if [ "$SKIP_LIBREWOLF" -eq 0 ]; then
    if python3 "$REPO/bin/setup-librewolf"; then
        log "LibreWolf theme step finished."
    else
        warn "LibreWolf theme step failed; run: python3 $REPO/bin/setup-librewolf"
    fi
fi

# Start/reload the current session when Hyprland is already running.
if command -v hyprctl >/dev/null 2>&1 && [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl reload >/dev/null 2>&1 || true
    log "Hyprland reloaded."
fi

# ── 5. Summary ──────────────────────────────────────────────────────────────
cat <<EOF

Pinkscale Noctalia installed.

    configs   : ~/.config/hypr, ~/.config/noctalia
    extras    : ~/.config/kitty, ~/.config/qtengine, ~/.config/btop, ~/.config/spicetify
    scripts   : ~/.local/bin/{dash-start,noctalia-start,noctalia-dispatch,noctalia-dashboard-sync,pinkscale-record,pinkscale-paste-latest,spt-music,sddm-sync,setup-dashboard,setup-librewolf}
    wallpaper : ~/Pictures/wallpapers/pink-sunset.png
    backups   : *.bak-$STAMP

Next steps:
  - Log out and choose the Hyprland session at SDDM (or reboot).
  - Optional apps referenced by the layout: zen-browser-bin, vscodium-bin,
    spotify-tui (spt), zapfast, librewolf, discord/vesktop.
  - Paste-latest needs an input-group login; re-login after the first install.
  - Run $REPO/uninstall.sh to roll back the config changes.
EOF
