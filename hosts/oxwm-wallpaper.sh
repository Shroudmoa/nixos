#!/usr/bin/env bash
# Set the X11/oxwm wallpaper with feh before the WM starts.
set -uo pipefail
[[ "${XDG_SESSION_TYPE:-x11}" == wayland ]] && exit 0

wall="${HOME}/main/github/wallpapers/walls/Rainy Neon City Watcher.png"
[[ -f "$wall" ]] || exit 0
exec "${FEH:-feh}" --bg-fill "$wall"
