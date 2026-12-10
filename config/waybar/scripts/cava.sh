#!/usr/bin/env bash
# Mini audio visualizer for waybar (waybar's built-in cava module isn't compiled in)
bars="▁▂▃▄▅▆▇█"
dict="s/;//g"
for i in $(seq 0 7); do dict="$dict;s/$i/${bars:$i:1}/g"; done

conf="${XDG_RUNTIME_DIR:-/tmp}/waybar-cava.conf"
cat > "$conf" <<CONF
[general]
bars = 10
framerate = 30
sleep_timer = 3
[input]
method = pipewire
source = auto
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
CONF

pkill -f "cava -p $conf" 2>/dev/null
exec cava -p "$conf" | sed -u "$dict"
