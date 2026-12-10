#!/usr/bin/env bash
# install.sh — set up this Hyprland rice on a fresh CachyOS / Arch install.
#
#   ./install.sh                  packages + dotfiles
#   ./install.sh --packages-only  just install packages
#   ./install.sh --dotfiles-only  just copy configs/scripts
#
# Existing configs that would be overwritten are moved to
# ~/.dotfiles-backup-<date>/ first.
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
DO_PKGS=1
DO_DOTS=1
case "${1:-}" in
    --packages-only) DO_DOTS=0 ;;
    --dotfiles-only) DO_PKGS=0 ;;
    "") ;;
    *) echo "usage: $0 [--packages-only|--dotfiles-only]" >&2; exit 1 ;;
esac

# ---------------------------------------------------------------- packages --

PACMAN_PKGS=(
    # Hyprland + hypr ecosystem
    hyprland hypridle hyprlock hyprsunset hyprshot
    xdg-desktop-portal-hyprland qt6-wayland polkit-gnome

    # Bar, launcher, notifications, terminal, files
    waybar rofi swaync kitty
    thunar thunar-volman gvfs tumbler

    # Wallpaper + colors from wallpaper
    awww matugen

    # Clipboard, screenshots, screen recording (SUPER+S, SUPER+SHIFT/CTRL+R)
    cliphist wl-clipboard wf-recorder slurp libnotify

    # Audio / media / brightness (waybar + media keys)
    pipewire-pulse wireplumber libpulse pavucontrol playerctl brightnessctl cava

    # Network (waybar network module)
    networkmanager

    # Apps on shortcuts
    obsidian                       # SUPER+O

    # deskclock (SUPER+T) is a Python GTK3 script
    python-gobject gtk3

    # Look: icons, fonts, GTK settings tool
    papirus-icon-theme ttf-jetbrains-mono-nerd ttf-fira-sans noto-fonts-cjk nwg-look
)

AUR_PKGS=(
    waypaper                       # SUPER+W, wallpaper picker
    swayosd-git                    # volume/brightness OSD
    ytm-player                     # SUPER+Y, YouTube Music TUI
    brave-origin-nightly-bin       # SUPER+B
    brave-bin                      # SUPER+A (brave --app=...)
    bibata-cursor-theme-bin        # Bibata-Modern-Ice cursor
    mpvpaper                       # livewall (video wallpapers)
)

install_packages() {
    echo ":: Installing repo packages with pacman"
    sudo pacman -Syu --needed --noconfirm "${PACMAN_PKGS[@]}"

    local aur=""
    if command -v paru >/dev/null; then
        aur=paru
    elif command -v yay >/dev/null; then
        aur=yay
    else
        echo ":: No AUR helper found, building yay"
        sudo pacman -S --needed --noconfirm base-devel git
        local tmp
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
        (cd "$tmp/yay-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
        aur=yay
    fi

    echo ":: Installing AUR packages with $aur"
    "$aur" -S --needed --noconfirm "${AUR_PKGS[@]}"

    # Network module in waybar needs NetworkManager running
    sudo systemctl enable --now NetworkManager.service || true
}

# ---------------------------------------------------------------- dotfiles --

BACKUP=~/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)

# copy SRC DST: back up DST if it exists, then copy
place() {
    local src=$1 dst=$2
    if [[ -e $dst || -L $dst ]]; then
        local rel=${dst#"$HOME"/}
        mkdir -p "$BACKUP/$(dirname "$rel")"
        mv "$dst" "$BACKUP/$rel"
    fi
    mkdir -p "$(dirname "$dst")"
    cp -r "$src" "$dst"
}

install_dotfiles() {
    echo ":: Copying configs into ~/.config"
    # Every file under config/ goes to the same path under ~/.config.
    # Files only (not whole folders), so other files you have there are kept.
    while IFS= read -r -d '' f; do
        rel=${f#"$REPO/config/"}
        place "$f" ~/.config/"$rel"
    done < <(find "$REPO/config" -type f -print0)

    echo ":: Copying scripts into ~/.local/bin"
    for f in "$REPO"/local/bin/*; do
        place "$f" ~/.local/bin/"$(basename "$f")"
        chmod +x ~/.local/bin/"$(basename "$f")"
    done
    chmod +x ~/.config/waybar/scripts/*.sh

    echo ":: Copying GTK theme into ~/.themes"
    for t in "$REPO"/themes/*/; do
        place "${t%/}" ~/.themes/"$(basename "$t")"
    done

    echo ":: Copying wallpapers into ~/Pictures/wallpapers"
    mkdir -p ~/Pictures/wallpapers ~/Videos/Recordings
    cp -n "$REPO"/wallpapers/* ~/Pictures/wallpapers/

    # A few files have this laptop's home folder written in them
    if [[ $HOME != /home/ang ]]; then
        grep -rlF /home/ang ~/.config/{hypr,rice,matugen,waypaper} 2>/dev/null \
            | xargs -r sed -i "s|/home/ang|$HOME|g"
    fi

    # Default cursor for apps that don't read the Hyprland env vars
    mkdir -p ~/.local/share/icons/default
    cat > ~/.local/share/icons/default/index.theme <<'EOF'
[Icon Theme]
Name=Default
Inherits=Bibata-Modern-Ice
EOF

    if [[ -f ~/.config/hypr/hyprland.conf ]]; then
        echo
        echo "!! ~/.config/hypr/hyprland.conf exists. This setup uses hyprland.lua"
        echo "!! (Hyprland 0.57+). Move hyprland.conf away if Hyprland still loads it."
    fi

    [[ -d $BACKUP ]] && echo ":: Old files backed up to $BACKUP"
}

[[ $DO_PKGS == 1 ]] && install_packages
[[ $DO_DOTS == 1 ]] && install_dotfiles

cat <<'EOF'

:: Done. Log out and pick Hyprland (or reboot).

Check these for the new laptop:
  - ~/.config/hypr/hyprland.lua: monitor scale (1.2) and the HDMI-A-2 rule
  - ~/.config/waybar/config.jsonc: backlight "device" is intel_backlight
    (AMD laptops use amdgpu_bl0/1, see: ls /sys/class/backlight)
  - ~/.local/bin/screenrec uses Intel VAAPI, falls back to software on its own
  - Add more wallpapers to ~/Pictures/wallpapers, then SUPER+W
EOF
