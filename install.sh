#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPONENTS=(hypr waybar rofi kitty gtk-3.0 gtk-4.0 matugen swaync cava)
BACKUP="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
ASSUME_YES=0
WITH_PACKAGES=0

for arg in "$@"; do
    case "$arg" in
        -y|--yes)        ASSUME_YES=1 ;;
        --with-packages) WITH_PACKAGES=1 ;;
        -h|--help)       printf '%s\n' "Usage: ./install.sh [--yes] [--with-packages]" "  --yes            non-interactive" "  --with-packages  install packages.txt"; exit 0 ;;
        *)               echo "Unknown option: $arg"; exit 1 ;;
    esac
done

say()  { printf '\033[1;38;5;117m%s\033[0m\n' "$*"; }
warn() { printf '\033[1;31m%s\033[0m\n' "$*"; }

ask() {
    if [ "$ASSUME_YES" = 1 ]; then
        return 0
    fi
    local a
    read -r -p "$1 [Y/n] " a
    if [ -z "$a" ] || [[ "$a" =~ ^[yYsS] ]]; then
        return 0
    fi
    return 1
}

if [ "$HOME" = "/" ]; then
    warn "Invalid HOME: aborting."
    exit 1
fi
if [ ! -f "$ROOT/config/hypr/hyprland.lua" ]; then
    warn "Run this script from the repository root (missing config/hypr/hyprland.lua)."
    exit 1
fi

SELECTED=()
if [ "$ASSUME_YES" = 0 ] && command -v gum >/dev/null 2>&1; then
    mapfile -t SELECTED < <(printf '%s\n' "${COMPONENTS[@]}" | gum choose --no-limit \
        --header "Components to install (space = select, enter = confirm)")
else
    if ask "Install all components (hypr, waybar, rofi, kitty, gtk)?"; then
        SELECTED=("${COMPONENTS[@]}")
    fi
fi

if [ ${#SELECTED[@]} -eq 0 ]; then
    warn "No component selected (in the menu: Space to select, Enter to confirm)."
    exit 0
fi

GENERATED=(
    waybar/style.css
    rofi/config.rasi
    rofi/power-menu.rasi
    swaync/style.css
    cava/config
    gtk-3.0/gtk.css
    gtk-4.0/gtk.css
    gtk-4.0/gtk-dark.css
    kitty/theme.conf
)

link_file() {
    local src="$1" dst="$2"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
        cp -a "$dst" "$BACKUP/${dst#$HOME/}"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -sfn "$src" "$dst"
}

copy_file() {
    local src="$1" dst="$2"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
        mkdir -p "$BACKUP/$(dirname "${dst#$HOME/}")"
        cp -a "$dst" "$BACKUP/${dst#$HOME/}"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -f "$src" "$dst"
}

is_generated() {
    local rel="$1" g
    for g in "${GENERATED[@]}"; do
        [ "$g" = "$rel" ] && return 0
    done
    return 1
}

COUNT=0

link_tree() {
    local src="$1" rel="$2" f name
    for f in "$src"/*; do
        [ -e "$f" ] || continue
        name="$(basename "$f")"
        if [ -d "$f" ] && [ ! -L "$f" ]; then
            mkdir -p "$HOME/.config/$rel/$name"
            link_tree "$f" "$rel/$name"
        elif is_generated "$rel/$name"; then
            copy_file "$f" "$HOME/.config/$rel/$name"
            COUNT=$((COUNT + 1))
        else
            link_file "$f" "$HOME/.config/$rel/$name"
            COUNT=$((COUNT + 1))
        fi
    done
}

for c in "${SELECTED[@]}"; do
    src="$ROOT/config/$c"
    if [ ! -d "$src" ]; then
        warn "Component not found: $c"
        continue
    fi
    say "→ $c"
    link_tree "$src" "$c"
done

say "→ .zshrc"
link_file "$ROOT/home/.zshrc" "$HOME/.zshrc"
COUNT=$((COUNT + 1))

current_shell="$(getent passwd "$USER" | cut -d: -f7)"
if [ "$(basename "$current_shell")" != "zsh" ]; then
    say "Default shell is $current_shell, not zsh."
    say "To use this config: chsh -s /usr/bin/zsh"
fi

if [ -f "$ROOT/wallpapers/sunset.png" ]; then
    mkdir -p "$HOME/wallpapers"
    if [ ! -f "$HOME/wallpapers/sunset.png" ]; then
        cp "$ROOT/wallpapers/sunset.png" "$HOME/wallpapers/sunset.png"
        say "→ wallpaper copied to ~/wallpapers/sunset.png"
    fi
fi

if [ "$WITH_PACKAGES" = 1 ] || { [ "$ASSUME_YES" = 0 ] && ask "Install packages from packages.txt?"; }; then
    mapfile -t PKGS < <(grep -vE '^[[:space:]]*(#|$)' "$ROOT/packages.txt")
    if [ ${#PKGS[@]} -gt 0 ]; then
        say "→ sudo pacman -S --needed ${PKGS[*]}"
        sudo pacman -S --needed "${PKGS[@]}"
    fi
fi

say "Done, $COUNT files installed."
say "Backup of replaced files: $BACKUP"
say "Log out and back in, or run: hyprctl reload"
