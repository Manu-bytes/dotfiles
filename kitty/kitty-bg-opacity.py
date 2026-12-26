#!/usr/bin/env python3
# kitty kitten: bg_opacity (uses boss / fast_data_types)
# Commands: toggle|increase|decrease|set <value>|show
import os
import sys
import kitty.fast_data_types as f
from kitty.boss import Boss

# configuración
STEP = 0.05
MIN = 0.0
MAX = 1.0
DEFAULT = 0.8
TOGGLE_TARGET = 0.0  # valor con el que alternar desde DEFAULT (ajusta si quieres)


def clamp(v):
    return max(MIN, min(MAX, v))


def focused_window_id():
    # devuelve el os_window_id de la ventana enfocada o None
    try:
        return f.current_focused_os_window_id()
    except Exception:
        return None


def get_current_opacity(os_win_id):
    try:
        return f.background_opacity_of(os_win_id)
    except Exception:
        return None


def set_opacity(boss, os_win_id, value):
    # boss.set_background_opacity acepta "default" o valor numérico (float)
    # usar string para "default"
    if value == "default":
        boss.set_background_opacity("default")
    else:
        boss.set_background_opacity(float(value))


def usage_and_exit():
    # print("Usage: bg_opacity.py toggle|increase|decrease|set <value>|show")
    sys.exit(1)


def main(argv):
    if len(argv) < 2:
        usage_and_exit()

    cmd = argv[1]
    os_win = focused_window_id()
    if os_win is None:
        # print("No focused window id")
        sys.exit(1)

    cur = get_current_opacity(os_win)
    boss = Boss()

    if cmd == "toggle":
        # si current es cercano a TOGGLE_TARGET, restaurar DEFAULT, sino poner TOGGLE_TARGET
        if cur is None:
            # print("No opacity info")
            sys.exit(1)
        # comparación con tolerancia
        tol = 0.01
        if abs(cur - TOGGLE_TARGET) <= tol:
            set_opacity(boss, os_win, DEFAULT)
            out = DEFAULT
        else:
            set_opacity(boss, os_win, TOGGLE_TARGET)
            out = TOGGLE_TARGET

    elif cmd == "increase":
        val = clamp((cur if cur is not None else DEFAULT) + STEP)
        set_opacity(boss, os_win, val)
        out = val

    elif cmd == "decrease":
        val = clamp((cur if cur is not None else DEFAULT) - STEP)
        set_opacity(boss, os_win, val)
        out = val

    elif cmd == "set":
        if len(argv) < 3:
            usage_and_exit()
        if argv[2] == "default":
            set_opacity(boss, os_win, "default")
            out = "default"
        else:
            try:
                v = clamp(float(argv[2]))
            except ValueError:
                print("Invalid value")
                sys.exit(1)
            set_opacity(boss, os_win, v)
            out = v

    elif cmd == "show":
        print(f"{cur}")
        sys.exit(0)

    else:
        usage_and_exit()

    print(f"background_opacity -> {out}")


if __name__ == "__main__":
    main(sys.argv)
