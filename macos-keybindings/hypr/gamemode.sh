#!/usr/bin/env sh
# Turn Hyprland's visual effects off for gaming.
# Usage: gamemode.sh [on|off|toggle]. The default is toggle.
# macos.lua runs "on" and "off" when a game gains and loses focus.

main() {
  case "${1:-toggle}" in
    on) effects_off ;;
    off) hyprctl reload ;;
    toggle)
      if [ "$(hyprctl -j getoption animations:enabled | jq -r '.bool')" = "true" ]; then
        effects_off
      else
        hyprctl reload
      fi
      ;;
    *) echo "usage: $0 [on|off|toggle]" >&2; exit 2 ;;
  esac
}

effects_off() {
  hyprctl eval 'hl.config({
    animations = { enabled = false },
    decoration = {
      shadow = { enabled = false },
      blur = { enabled = false },
      rounding = 0,
    },
    general = {
      gaps_in = 0,
      gaps_out = 0,
      border_size = 1,
    },
  })'
}

main "$@"
