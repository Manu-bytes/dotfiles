#!/usr/bin/env bash
# Waybar cava audio visualizer
# Pipes cava output to stdout for waybar custom module consumption.
# Inspired by JaKooLit, rewritten by Manu-Bytes.
#
# Usage: WaybarCava.sh

set -euo pipefail

# 1. Esperar a que el nodo físico de ALSA esté listo y capturar su nombre directamente
HW_NAME=""
until [ -n "$HW_NAME" ]; do
  HW_NAME=$(wpctl status -n | grep -oE "alsa_output\.[a-zA-Z0-9_.-]+" | head -n1 || true)
  if [ -z "$HW_NAME" ]; then
    sleep 0.5
  fi
done

# 2. Configurar el objetivo añadiendo .monitor para el backend de PulseAudio
source_target="${HW_NAME}.monitor"

# --- Bar characters ---
BAR="▁▂▃▄▅▆▇█"
dict="s/;//g"

bar_length=${#BAR}
for ((i = 0; i < bar_length; i++)); do
  dict+=";s/$i/${BAR:$i:1}/g"
done

# --- Create cava config ---
config_file="/tmp/bar_cava_config"
cat >"$config_file" <<EOF
[general]
bars = 12

[input]
method = pulse
source = $source_target
channels = 6
sample_rate = 48000

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOF

# --- Kill existing cava ---
pkill -f "cava -p $config_file" || true

# --- Run cava and transform output ---
cava -p "$config_file" | sed -u "$dict"
