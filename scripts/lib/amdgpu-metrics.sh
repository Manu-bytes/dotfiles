#!/usr/bin/env bash
# AMD GPU metrics for waybar
# Reads GPU usage via amdgpu_top in a continuous loop to prevent SIGCHLD spam.
# Written by Manu-Bytes.
#
# Usage: amdgpu-metrics.sh

set -euo pipefail

# --- Dependency check ---
command -v amdgpu_top >/dev/null 2>&1 || {
  echo '{"text":"?","tooltip":"amdgpu_top not found"}'
  exit 1
}
command -v jq >/dev/null 2>&1 || {
  echo '{"text":"?","tooltip":"jq not found"}'
  exit 1
}

# --- Continuous polling loop ---
while true; do
  # Suppress errors if amdgpu_top fails momentarily
  METRICS=$(amdgpu_top --json -n 1 2>/dev/null || true)

  if [[ -n "$METRICS" ]]; then
    GFX_USAGE=$(echo "$METRICS" | jq -r '.devices[0]."Total fdinfo".GFX.value // "?"' 2>/dev/null || echo "?")

    # Output single line JSON for Waybar
    printf '{"text": "<span>%s%%</span><span> 󰡂 </span>", "tooltip": "GPU Usage: %s%%", "class": "gpu"}\n' "$GFX_USAGE" "$GFX_USAGE"
  fi

  # Internal interval (replaces Waybar's interval property)
  sleep 2
done
