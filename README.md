# hyprland-dot-files

My Hyprland setup (Lua config, Hyprland 0.57+) on CachyOS / Arch.

Colors follow the wallpaper: picking one in waypaper runs `rice-colors`, which
uses matugen to regenerate `~/.config/rice/*`. Waybar, rofi, kitty, hyprlock,
Thunar and the desk clock all read their colors from there.
`rice-colors static` switches to the fixed navy/beige/cyan palette, and `rice-colors dynamic`
switches back to following the wallpaper.

## Install on a new machine

```bash
git clone https://github.com/GitGhel/hyprland-dot-files.git
cd hyprland-dot-files
./install.sh                  # packages + dotfiles
# ./install.sh --packages-only
# ./install.sh --dotfiles-only
```

Anything it would overwrite is moved to `~/.dotfiles-backup-<date>/` first.
Then log out and start Hyprland.

## Update the repo from this machine

```bash
./sync.sh
git add -A && git commit -m "update dotfiles" && git push
```

## Layout

| Repo folder   | Goes to                 |
|---------------|-------------------------|
| `config/`     | `~/.config/`            |
| `local/bin/`  | `~/.local/bin/`         |
| `themes/`     | `~/.themes/` (Orchis-Dark-Compact GTK theme) |
| `wallpapers/` | `~/Pictures/wallpapers/` |

## Keybinds

| Keys | Action |
|---|---|
| SUPER + Q | kitty |
| SUPER + E | Thunar |
| SUPER + R | rofi app launcher |
| SUPER + B | Brave Origin Nightly |
| SUPER + A | Brave app window on localhost:7000 |
| SUPER + O | Obsidian |
| SUPER + Y | ytm-player (YouTube Music) |
| SUPER + W | waypaper (wallpaper + recolor) |
| SUPER + T | desk clock toggle |
| SUPER + S | screenshot region (hyprshot) |
| SUPER + SHIFT + R / CTRL + R | screen record region / full (again to stop) |
| SUPER + SHIFT + V | clipboard history |
| SUPER + ` | terminal scratchpad |
| SUPER + C / F / V / P / J | close / fullscreen / float / pseudo / toggle split |
| SUPER + M | exit Hyprland |
| SUPER + SPACE | switch keyboard layout (us / ro) |
| SUPER + 1-0, SHIFT + 1-0 | go to / move window to workspace |

## Machine-specific bits to check

- `config/hypr/hyprland.lua`: monitor scale `1.2` and the `HDMI-A-2` TV rule
- `config/waybar/config.jsonc`: backlight device `intel_backlight`
  (on AMD, check `ls /sys/class/backlight`)
- `local/bin/screenrec`: tries Intel VAAPI first, falls back to software encoding
