#!/usr/bin/env bash
# sync.sh — copy the current dotfiles from THIS machine into the repo.
# Run it after you tweak something, then commit + push.
#
#   ./sync.sh && git add -A && git commit -m "update" && git push
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)

# Paths relative to ~/.config
CONFIGS=(
    hypr/hyprland.lua
    hypr/hypridle.conf
    hypr/hyprlock.conf
    hypr/hyprsunset.conf
    waybar/config.jsonc
    waybar/style.css
    waybar/scripts/cava.sh
    kitty/kitty.conf
    rofi/config.rasi
    rofi/theme.rasi
    rice/colors.css
    rice/colors.rasi
    rice/hyprlock-colors.conf
    rice/kitty-colors.conf
    rice/waybar-calendar.jsonc
    matugen/config.toml
    matugen/static
    matugen/templates
    waypaper/config.ini
    waypaper/style.css
    deskclock/style.css
    gtk-3.0/gtk.css
    gtk-3.0/settings.ini
)

# Scripts in ~/.local/bin
BINS=(screenrec deskclock rice-colors livewall)

# Wallpapers that the configs point at (lock screen + current palette)
WALLPAPERS=(wallhaven-6lml66.jpg wallhaven-6l5emq.png)

for p in "${CONFIGS[@]}"; do
    src=~/.config/$p
    dst=$REPO/config/$p
    [[ -e $src ]] || { echo "skip (missing): ~/.config/$p"; continue; }
    mkdir -p "$(dirname "$dst")"
    rm -rf "$dst"
    cp -rL "$src" "$dst"
done

mkdir -p "$REPO/local/bin"
for b in "${BINS[@]}"; do
    cp -L ~/.local/bin/"$b" "$REPO/local/bin/$b"
done

mkdir -p "$REPO/wallpapers"
for w in "${WALLPAPERS[@]}"; do
    [[ -f ~/Pictures/wallpapers/$w ]] && cp ~/Pictures/wallpapers/"$w" "$REPO/wallpapers/$w"
done

# GTK theme (Thunar etc.), hand-installed in ~/.themes on this machine
THEMES=(Orchis-Dark-Compact)
mkdir -p "$REPO/themes"
for t in "${THEMES[@]}"; do
    rm -rf "$REPO/themes/$t"
    [[ -d ~/.themes/$t ]] && cp -rL ~/.themes/"$t" "$REPO/themes/$t"
done

echo "Synced into $REPO"
