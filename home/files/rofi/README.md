# rofi

Minimal rofi setup — one config, one palette, two small helpers. Managed by
home-manager (`home/default.nix` copies `home/files/` into `~/.config/`), so
edit here and rebuild rather than touching `~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: `drun` only, `storm` palette, 500px window |
| `storm.rasi` | Color variables loaded by `config.rasi` via `@theme "storm"` |
| `clipboard.rasi`, `clipboard-menu` | `cliphist` picker (no inputbar, 700px, 6 lines) |
| `emoji.rasi` | `rofimoji` picker (hides element icons) |

The `.rasi` helpers `@import "config.rasi"` relative to their own directory,
so they pick up the same theme.

## Usage

```sh
rofi -show drun
~/.config/rofi/clipboard-menu
rofimoji --selector-args='-theme ~/.config/rofi/emoji.rasi'
```

## Needs

`rofi`, `cliphist`, `wl-copy`, `rofimoji`, `kitty`, and `GoMono Nerd Font`.
