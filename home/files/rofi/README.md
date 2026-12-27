# rofi

Minimal rofi setup: app launcher, clipboard history, and one dictionary mode.
Managed by home-manager (`home/default.nix` copies `home/files/` into
`~/.config/`), so edit here and rebuild rather than touching `~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: `drun,clipboard,dictapi`, `storm` palette, 620px window |
| `storm.rasi` | Color variables loaded via `@theme "storm"` |
| `dict.rasi` | Roomy dictionary theme: 1000px window, wrapped entries in the message box |
| `scripts/clipboard` | `cliphist` clipboard history (paste, delete, wipe) |
| `scripts/dictapi` | `dictionaryapi.dev` English dictionary mode |

Rofi 2.x auto-detects executables in `~/.config/rofi/scripts/`, so both script
modes are available to `-show` and mode cycling (`Ctrl+Tab`).

## Usage

```sh
rofi -show drun
rofi -show clipboard
rofi -show dictapi -theme ~/.config/rofi/dict.rasi
```

### Navigation

| Key | Action |
| --- | --- |
| `Up`/`Down`, `Ctrl+k`/`Ctrl+j`, `Ctrl+p`/`Ctrl+n`, `Shift+Tab` | Move selection |
| `Enter` | Accept selected row |
| `Ctrl+u` / `Ctrl+w` | Delete to start of line / clear line |
| `Esc` / `Ctrl+g` | Close |

`Ctrl+j`/`Ctrl+k` replace rofi's default accept-entry / delete-to-eol, and
`Shift+Tab` (`ISO_Left_Tab`) replaces `kb-element-prev` — rofi aborts startup
with a duplicate-binding error dialog if a key is bound to two actions.

### Clipboard mode

`cliphist` watchers (`cliphist` on Wayland, `cliphist-x11` on X11 in
`home/desktop.nix`) share one history database. Select an entry to paste it
(`wl-copy` on Wayland, `xclip` on X11); `Shift+Delete` deletes the selected
row, and `🗑 Clear clipboard history` runs `cliphist wipe`.

### Dictionary mode

Queries [dictionaryapi.dev](https://dictionaryapi.dev) (`GET /api/v2/entries/en/<word>`,
no API key). Type a word and press Enter: phonetic, numbered definitions,
examples, synonyms and antonyms appear in the wrapped message box in one step.
Action rows copy the first definition or the whole entry, start a new lookup,
or revisit recent words. Lookups are cached at
`$XDG_CACHE_HOME/rofi/dictapi-cache.json` (last 50 words) so past searches work
offline.

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` | App launcher (`drun`) |
| oxwm `Mod+V` / niri `Mod+Alt+V` | Clipboard history |
| oxwm `Mod+E` / niri `Mod+E` | Dictionary (`dictapi`) |
| niri `Mod+D` | `fuzzel` |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `kitty`, `python3`,
`GoMono Nerd Font`, and network access to `api.dictionaryapi.dev`.
