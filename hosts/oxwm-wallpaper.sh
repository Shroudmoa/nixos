#!/usr/bin/env bash
# Set the X11/oxwm root wallpaper with feh, before the WM starts.
#
# Wallpapers live in ~/main/github/wallpapers/walls/ (outside this public repo).
# Override the image with OXWM_WALLPAPER=/path/to/image, or the feh mode with
# OXWM_WALLPAPER_MODE=bg-fill|bg-scale|bg-tile (default: bg-tile, which tiles
# small images cleanly across all three monitors without stretching).
set -uo pipefail
[[ "${XDG_SESSION_TYPE:-x11}" == wayland ]] && exit 0

FEH=${FEH:-feh}
command -v "$FEH" >/dev/null 2>&1 || exit 0
mode="${OXWM_WALLPAPER_MODE:-bg-tile}"

wall_dir="${HOME}/main/github/wallpapers/walls"
candidates=(
    "${OXWM_WALLPAPER:-}"
    "${wall_dir}/Minimal_Squares.png"
    "${wall_dir}/40.jpeg"
    "${wall_dir}/50.png"
)

for file in "${candidates[@]}"; do
    [[ -n "$file" && -f "$file" ]] || continue
    if "$FEH" "--$mode" "$file" 2>/dev/null; then
        printf 'oxwm-wallpaper: %s %s\n' "--$mode" "$file" >&2
        exit 0
    fi
done
exit 0
