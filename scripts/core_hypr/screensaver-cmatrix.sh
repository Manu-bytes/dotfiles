#!/usr/bin/env bash
# cmatrix screensaver launched by hypridle.
# Self-terminates on input. Triggers session lock if duration exceeds threshold.

set -euo pipefail

if pgrep -f "kitty.*class screensaver" >/dev/null; then
  exit 0
fi

exec kitty --single-instance --class screensaver bash -c '
  # Set threshold in seconds to trigger session lock.
  # Evaluated from the moment the screensaver starts.
  LOCK_AFTER_SEC=600

  cmatrix -a -b -u 2 < /dev/null &
  CMATRIX_PID=$!

  START_TIME=$(date +%s)

  # Monitor locker execution (hyprlock on Hyprland, swaylock on sway).
  # Terminate screensaver silently to prevent double-lock upon unlock.
  (
    while true; do
      if pidof -q hyprlock swaylock; then
          kill $CMATRIX_PID 2>/dev/null || true
          kill $$ 2>/dev/null || true
          exit 0
      fi
      sleep 1
    done
  ) &
  WATCHDOG_PID=$!

  # Delay to bypass initial Wayland events
  sleep 0.5
  read -t 0.1 -n 10000 -s || true

  # Enable mouse tracking
  echo -ne "\e[?1003h"

  # Block until input
  read -r -n 1 -s || true

  # Disable mouse tracking
  echo -ne "\e[?1003l"

  kill $WATCHDOG_PID 2>/dev/null || true
  kill $CMATRIX_PID 2>/dev/null || true

  END_TIME=$(date +%s)
  ELAPSED=$((END_TIME - START_TIME))

  # Evaluate duration and dispatch lock-session
  if [ "$ELAPSED" -ge "$LOCK_AFTER_SEC" ]; then
    loginctl lock-session
  fi
'
