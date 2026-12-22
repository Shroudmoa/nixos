# oxwm

X11 window manager session, selected from GDM. Niri remains available in the
session menu for Wayland.

## Launcher

Fuzzel is Wayland-only, so it does not work in the X11 oxwm session. Use:

- `Super+D` — rofi (`-show drun`), the X11 launcher
- `Super+Return` — alacritty
- `Super+B` — browser via `xdg-open` (zen-browser is the default handler)
- `Super+Shift+/` — keybind overlay
- `Super+Shift+R` — reload `config.lua`

All default dwm-style bindings are also configured (tags 1–9, focus/move with
`J`/`K`, layouts with `F`/`C`/`N`, gaps with `A`, etc.).

## Displays

Xorg uses **one screen with RandR**, not classic Xinerama. `Screen-gpu` uses the
GPU `card0` (`PCI:1:0:0`); motherboard/iGPU `card1` (`PCI:0:2:0`) is left
unconfigured so Xorg adds it as a GPU screen and `AutoBindGPU` exposes its
output on `:0`. Two active `modesetting` screens plus Xinerama crashed Xorg
21.1 on VT switch and disabled RandR, which also made alacritty panic with
`UnsupportedExtension`.

Before oxwm starts, GDM's `sessionCommands` runs
`modules/hosts/my-machine/oxwm-monitors.sh`. It binds the second RandR provider
if needed, then enables every connected output left-to-right.

**Do not run `xrandr` from oxwm.** oxwm 0.12.0 panics in `updateGeom()`
(`SIGABRT`, Zig `integerOverflow`) when xrandr changes the root geometry after
startup, which made the session exit immediately at login. There is no
`monitors.sh` autostart or `Super+M` binding for that reason — monitor changes
must happen before the WM starts.

Fish no longer forces `DISPLAY=:99` in X11 sessions, so browsers launched from
here get GDM's real display (usually `:0`).

Useful checks:

```sh
DISPLAY=:0 xrandr --query
xdpyinfo | grep -A2 dimensions
for f in /sys/class/drm/card*/card*-*/status; do echo "$f $(cat "$f")"; done
```
