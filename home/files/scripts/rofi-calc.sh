#!/usr/bin/env sh
# Calculator via the rofi-calc plugin (results update as you type).
# Enter copies the result. Only this launcher loads calc, so drun stays fast.
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    copy="wl-copy"
else
    copy="xclip -selection clipboard"
fi
exec rofi -show calc -modes calc -no-show-match -no-sort -no-history \
    -calc-command "printf %s '{result}' | sed 's/^approx\. //' | $copy" "$@"
