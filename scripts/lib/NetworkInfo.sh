#!/usr/bin/env bash
# Network interface widget for waybar.
# Shows the selected interface's IP in the bar with an icon per link type
# (wired, wireless, virtual/VPN), lists every non-loopback interface and its
# global addresses in the tooltip, and cycles the selected interface on left
# click. Address presence replaces the old ping probes: an interface counts as
# connected when it holds a global address, which also covers VPN tunnels and
# container bridges.
# Written by Manu-Bytes.
#
# Usage: NetworkInfo.sh [status|cycle|tooltip]
#   (no argument)  render loop: one waybar JSON line per poll (default)
#   status         render a single line (debugging/scripting)
#   cycle          select the next interface holding an address, redraw now
#   tooltip        print the tooltip body only (pango markup)

set -u

RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp}"
SEL_FILE="${RUNTIME_DIR}/networkinfo-selected"
PID_FILE="${RUNTIME_DIR}/networkinfo-pid"

# Icons (Nerd Fonts; already present in the waybar asset set)
ICON_WIRED='󰈀 '  # nf-md-ethernet
ICON_WIFI=' '   # nf-fa-wifi
ICON_VIRT='󰩠'    # nf-md-shield-lock: VPN, tunnels, bridges
ICON_NONE='󰈂 󰖪 ' # wired-off + wifi-off

# Bar colours per link type
COL_WIRED='#347aeb'
COL_WIFI='#43eb34'
COL_VIRT='#c6a0f6'

# Interface inventory: one "name<TAB>type<TAB>ipv4<TAB>ipv6" record per
# non-loopback interface, ordered wired > wireless > virtual, then by name.
# The type comes from sysfs (wireless dir = wifi, device symlink = physical
# NIC) with ip's link_type as the ethernet hint; virtual therefore covers
# wg/tun/tap, veth, docker, bridge and VLAN interfaces. Only addresses with
# global scope count (link-local fe80:: and host-scope are ignored).
inventory() {
  ip -json addr show 2>/dev/null | jq -r '
    [.[] | select(.flags | index("LOOPBACK") | not)]
    | map({
        name: .ifname,
        link: .link_type,
        v4: ([.addr_info[]? | select(.scope == "global" and .family == "inet")  | .local] | first // ""),
        v6: ([.addr_info[]? | select(.scope == "global" and .family == "inet6") | .local] | first // "")
      })
    | .[] | [.name, .link, .v4, .v6] | @tsv' |
    while IFS=$'\t' read -r name link v4 v6; do
      [ -n "$name" ] || continue
      local type rank
      if [ -d "/sys/class/net/${name}/wireless" ]; then
        type=wifi
        rank=2
      elif [ "${link}" = "ether" ] && [ -e "/sys/class/net/${name}/device" ]; then
        type=wired
        rank=1
      else
        type=virtual
        rank=3
      fi
      printf '%s\t%s\t%s\t%s\t%s\n' "$rank" "$name" "$type" "$v4" "$v6"
    done | sort -t$'\t' -k1,1n -k2,2 | cut -f2-
}

# Inventory rows holding at least one global address (cycle candidates).
candidates() {
  inventory | awk -F'\t' '$3 != "" || $4 != ""'
}

# Currently selected interface name ('' when unset).
selected() {
  cat "$SEL_FILE" 2>/dev/null || true
}

# Persist the selection and wake the polling instance so the bar flips
# instantly. The USR1 signal is only sent when the recorded pid really is a
# NetworkInfo process — a stale pidfile must never signal a stranger.
cycle() {
  local names cur next n pid i=0
  names="$(candidates | cut -f1)"
  [ -n "$names" ] || return 0
  cur="$(selected)"
  next="$(printf '%s\n' "$names" | head -1)"
  while IFS= read -r n; do
    i=$((i + 1))
    if [ "$n" = "$cur" ]; then
      next="$(printf '%s\n' "$names" | sed -n "$((i + 1))p")"
      [ -n "$next" ] || next="$(printf '%s\n' "$names" | head -1)"
      break
    fi
  done <<<"$names"
  printf '%s\n' "$next" >"$SEL_FILE"

  if [ -r "$PID_FILE" ]; then
    pid="$(cat "$PID_FILE")"
    if [ -r "/proc/${pid}/cmdline" ] &&
      [[ "$(tr '\0' ' ' <"/proc/${pid}/cmdline")" == *NetworkInfo* ]]; then
      kill -USR1 "$pid" 2>/dev/null || true
    fi
  fi
}

# Tooltip body: pango table of every interface, marker on the selected row.
tooltip_body() {
  local inv="$1" total="$2" cur="$3" name type v4 v6 mark
  printf '<b>network · %s</b>\n<tt>\n' "$total"
  printf '  %-14s %-7s %-15s %s\n' "INTERFACE" "TYPE" "IPV4" "IPV6"
  while IFS=$'\t' read -r name type v4 v6; do
    [ -n "$name" ] || continue
    mark=' '
    [ "$name" = "$cur" ] && mark='▸'
    printf '%s %-13s %-6s %-15s %s\n' "$mark" "$name" "$type" "${v4:--}" "${v6:--}"
  done <<<"$inv"
  printf '</tt>'
}

# One waybar JSON line: bar text for the selection + full tooltip.
render_json() {
  local inv cands cur total name type v4 v6 icon col cls text body
  inv="$(inventory)"
  cands="$(printf '%s\n' "$inv" | awk -F'\t' '$3 != "" || $4 != ""')"
  total="$(printf '%s\n' "$inv" | grep -c .)"

  cur="$(selected)"
  if [ -n "$cands" ] && ! printf '%s\n' "$cands" | cut -f1 | grep -qxF -- "$cur"; then
    cur="$(printf '%s\n' "$cands" | head -1 | cut -f1)"
    printf '%s\n' "$cur" >"$SEL_FILE"
  fi

  body="$(tooltip_body "$inv" "$total" "$cur")"
  body="${body//$'\n'/\\n}"

  if [ -z "$cands" ]; then
    text="<span font='11'>${ICON_NONE}</span>"
    cls="disconnected"
  else
    IFS=$'\t' read -r name type v4 v6 <<<"$(printf '%s\n' "$cands" | awk -F'\t' -v c="$cur" '$1 == c')"
    case "$type" in
    wired)
      icon="$ICON_WIRED"
      col="$COL_WIRED"
      cls="ethernet"
      ;;
    wifi)
      icon="$ICON_WIFI"
      col="$COL_WIFI"
      cls="wifi"
      ;;
    virtual)
      icon="$ICON_VIRT"
      col="$COL_VIRT"
      cls="virtual"
      ;;
    esac
    text="<span foreground='${col}'font='12'>${icon} </span><span foreground='white' font='11'>${v4:-$v6}</span>"
  fi

  printf '{"text": "%s", "class": "%s", "tooltip": "%s"}\n' "$text" "$cls" "$body"
}

# Polling loop: one render per iteration (waybar reads every stdout line) and
# an immediate re-render when cycle() signals this instance. The sleep runs in
# the background so the USR1 trap interrupts `wait` right away — a trap set
# during a foreground `sleep` would only run once it times out.
loop() {
  local sleeper=""
  printf '%s\n' "$$" >"$PID_FILE"
  trap 'kill "$sleeper" 2>/dev/null' USR1
  trap 'kill "$sleeper" 2>/dev/null; [ "$(cat "$PID_FILE" 2>/dev/null)" = "$$" ] && rm -f "$PID_FILE"' EXIT
  while true; do
    render_json
    sleep 5 &
    sleeper=$!
    wait "$sleeper" 2>/dev/null || true
  done
}

case "${1:-}" in
status) render_json ;;
cycle) cycle ;;
tooltip)
  body="$(tooltip_body "$(inventory)" "$(inventory | grep -c .)" "$(selected)")"
  printf '%s\n' "${body//$'\n'/\\n}"
  ;;
*) loop ;;
esac
