#!/usr/bin/env bash
# Carla virtual 5.1 surround sink launcher (causal version, removes the
# `until pactl list sinks short | grep virtual_sink_51` polling loop that
# used to race PulseAudio's transient view of a not-yet-negotiated node).
#
# PipeWire ordering is delegated to the systemd `carla-backend.service`:
#   After=pipewire-virtual-sink.service pipewire.service wireplumber.service
# so by the time we `exec carla` the `virtual_sink_51` sink and
# `virtual_source_51` source are already in the graph.
#
# Usage: carla-virtual-5.1-sink.sh

export QT_QPA_PLATFORM=offscreen

CARLA_CONFIG="$HOME/.SettingsAudio/SoundSetting2CHto6CH.carxp"
VENV_PATH="$HOME/.local/share/.virtualenvs/carla"

if [[ ! -f "$CARLA_CONFIG" ]]; then
  printf 'carla: config not found: %s\n' "$CARLA_CONFIG" >&2
  exit 1
fi

case "$1" in
--patch)
  # Carla records every external port by node.description (pretty name) while
  # pw-link resolves them by node.name, so raw XML identifiers do not exist in
  # the graph: "Built-in Audio Analog Surround 5.1" is
  # "alsa_output.pci-0000_00_14.2.analog-surround-51" and "Virtual_5.1_Sink" is
  # "virtual_sink_51". Each endpoint is therefore resolved against the live
  # registry before linking, and whatever cannot be resolved is reported
  # instead of being swallowed.
  declare -A port_out=() port_in=() sink_seen=() link_seen=()

  while IFS= read -r p; do
    [ -n "$p" ] || continue
    port_out["$p"]=1
  done < <(pw-link -o 2>/dev/null)

  while IFS= read -r p; do
    [ -n "$p" ] || continue
    port_in["$p"]=1
    # A node exposing playback_* inputs is a sink, and sinks are the only
    # legitimate fallback for an unresolved endpoint.
    case "${p##*:}" in
    playback_*) sink_seen["${p%%:*}"]=1 ;;
    esac
  done < <(pw-link -i 2>/dev/null)

  # Existing links, so a repeated patch never stacks duplicate connections.
  while IFS= read -r p; do
    [ -n "$p" ] && link_seen["$p"]=1
  done < <(pw-link -l 2>/dev/null | awk '
      /^[^[:space:]]/ { focus = $0; next }
      /\|->/ { p = $0; sub(/^[[:space:]]*\|[->]+[[:space:]]*/, "", p); print focus " => " p }
      /\|<-/ { p = $0; sub(/^[[:space:]]*\|[<-]+[[:space:]]*/, "", p); print p " => " focus }')

  # Candidate sinks for an unresolved endpoint, hardware first. Our own sink is
  # excluded: its monitor feeds the mixers, so falling back to it would close a
  # feedback loop.
  hw_nodes=() other_nodes=()
  while IFS= read -r n; do
    case "$n" in
    "" | virtual_sink_51) ;;
    alsa_output.*) hw_nodes+=("$n") ;;
    *) other_nodes+=("$n") ;;
    esac
  done < <(printf '%s\n' "${!sink_seen[@]}" | sort)

  has_out() { [ -n "${port_out[$1]:-}" ]; }
  has_in() { [ -n "${port_in[$1]:-}" ]; }

  resolve() {
    # resolve <endpoint> <has_out|has_in> -> live port, or fail
    local ep="$1" check="$2" node="${1%:*}" port="${1##*:}" cand
    "$check" "$ep" && { printf '%s' "$ep"; return 0; }
    # Carla's alias for the sink built by virtual-5.1-sink.sh
    if [ "$node" = "Virtual_5.1_Sink" ]; then
      "$check" "virtual_sink_51:$port" && { printf '%s' "virtual_sink_51:$port"; return 0; }
    fi
    for cand in "${hw_nodes[@]}" "${other_nodes[@]}"; do
      "$check" "$cand:$port" && { printf '%s' "$cand:$port"; return 0; }
    done
    return 1
  }

  linked=0 already=0 unresolved=0
  while IFS='|' read -r src tgt; do
    rsrc="$(resolve "$src" has_out || true)"
    rtgt="$(resolve "$tgt" has_in || true)"

    if [ -z "$rsrc" ] || [ -z "$rtgt" ]; then
      printf 'patch: unresolved %s -> %s (origin:%s destination:%s)\n' \
        "$src" "$tgt" "${rsrc:-missing}" "${rtgt:-missing}" >&2
      unresolved=$((unresolved + 1))
      continue
    fi

    key="$rsrc => $rtgt"
    if [ -n "${link_seen[$key]:-}" ]; then
      already=$((already + 1))
      continue
    fi

    if pw-link "$rsrc" "$rtgt"; then
      linked=$((linked + 1))
    else
      printf 'patch: pw-link failed %s -> %s\n' "$rsrc" "$rtgt" >&2
      unresolved=$((unresolved + 1))
    fi
  done < <(awk -F'[<>]' '/<Source>/{src=$3} /<Target>/{tgt=$3; printf "%s|%s\n", src, tgt}' "$CARLA_CONFIG")

  printf 'patch: linked %d, already linked %d, unresolved %d\n' \
    "$linked" "$already" "$unresolved"

  # Disconnect cava monitoring channels
  for ch in FL FR FC LFE RL RR; do
    pw-link -d "virtual_sink_51:monitor_$ch" "cava:input_$ch" 2>/dev/null || true
  done
  ;;

*)
  export PIPEWIRE_NODE="${PIPEWIRE_NODE:-virtual_source_51}"

  # shellcheck disable=SC1090
  source "${VENV_PATH}/bin/activate"

  exec carla -n "$CARLA_CONFIG"
  ;;
esac
