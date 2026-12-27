# rofi

Minimal rofi setup — one config, one palette, native `clipboard` and `dict`
script modes. Managed by home-manager (`home/default.nix` copies `home/files/`
into `~/.config/`), so edit here and rebuild rather than touching
`~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: `drun,clipboard,dict`, `storm` palette, 620px window |
| `storm.rasi` | Color variables loaded by `config.rasi` via `@theme "storm"` |
| `scripts/clipboard` | `cliphist` clipboard history mode (paste, delete, wipe) |
| `scripts/dict` | `Shroudmoa/deutsch` DE/EN dictionary mode |
| `clipboard.rasi`, `clipboard-menu` | Legacy `cliphist` picker theme + thin `rofi -show clipboard` wrapper |
| `emoji.rasi` | `rofimoji` picker (hides element icons) |

The `.rasi` helpers `@import "config.rasi"` relative to their own directory,
so they pick up the same theme. Rofi 2.x auto-detects the executables in
`~/.config/rofi/scripts/`, so the two modes are available to `-show` and to
mode cycling (`Ctrl+Tab`).

## Usage

```sh
rofi -show drun
rofi -show clipboard     # also: ~/.config/rofi/clipboard-menu
rofi -show dict
rofimoji --selector-args='-theme ~/.config/rofi/emoji.rasi'
```

### Clipboard mode

`cliphist` watchers (systemd user service `cliphist` in `home/desktop.nix`)
populate the history on Wayland. Select an entry to paste it (`wl-copy` on
Wayland, `xclip` on X11); `Shift+Delete` removes the highlighted entry, and
the permanent `🗑 Clear clipboard history` row runs `cliphist wipe`.

### Dict mode

Queries a checkout of [Shroudmoa/deutsch](https://github.com/Shroudmoa/deutsch)
via `app.py --json --limit 0` (DE and EN entries, cached at
`$XDG_CACHE_HOME/rofi/deutsch-entries.json`). Search matches lemmas,
translations, synonyms and definitions; with `normalize-match` enabled, typing
`o` also finds `ö`. Selecting a row shows its detail view with options to copy
the translation, open the entry in the `deutsch` TUI (`kitty -e ... --tui`),
or go back. Set `DEUTSCH_DIR` to point at your checkout if it is not in
`~/shroud/deutsch`, `~/main/github/deutsch`,
`~/Desktop/project/main/deutsch`, or `~/deutsch`.

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` / niri `Mod+D` | App launcher (`drun` / `fuzzel`) |
| oxwm `Mod+V` | Rofi clipboard |
| oxwm `Mod+W` | Rofi dict |
| niri `Mod+Alt+V` | Rofi clipboard (`Mod+Shift+V` is DMS clipboard) |
| niri `Mod+Shift+W` | Rofi dict (`Mod+W` is tabbed display) |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `rofimoji`, `kitty`,
`python3`, and `GoMono Nerd Font`; `deutsch` for the dictionary mode.
