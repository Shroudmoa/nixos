# rofi

Minimal rofi setup — one config, one palette, native `clipboard`, local `dict`
and online `dictapi` dictionary modes. Managed by home-manager
(`home/default.nix` copies `home/files/` into `~/.config/`), so edit here and
rebuild rather than touching `~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: `drun,clipboard,dict,dictapi`, vim-ish keybinds, `storm` palette, 620px window |
| `dict.rasi` | Roomy dictionary theme: 1000px window, 19pt font, wrapped full entries in the message box |
| `storm.rasi` | Color variables loaded by `config.rasi` via `@theme "storm"` |
| `scripts/clipboard` | `cliphist` clipboard history mode (paste, delete, wipe) |
| `scripts/dict` | `Shroudmoa/deutsch` DE/EN dictionary mode |
| `scripts/dictapi` | `dictionaryapi.dev` English dictionary API mode |
| `api_dict.py` | Shared HTTP/cache/rofi-protocol helpers (outside `scripts/` so rofi does not list it as a mode) |
| `clipboard.rasi`, `clipboard-menu` | Legacy `cliphist` picker theme + thin `rofi -show clipboard` wrapper |
| `emoji.rasi` | `rofimoji` picker (hides element icons) |

The `.rasi` helpers `@import "config.rasi"` relative to their own directory,
so they pick up the same theme. Rofi 2.x auto-detects the executables in
`~/.config/rofi/scripts/`, so the modes are available to `-show` and to
mode cycling (`Ctrl+Tab`).

## Usage

```sh
rofi -show drun
rofi -show clipboard     # also: ~/.config/rofi/clipboard-menu
rofi -show dict -theme ~/.config/rofi/dict.rasi     # local DE/EN
rofi -show dictapi -theme ~/.config/rofi/dict.rasi  # dictionaryapi.dev (EN)
rofimoji --selector-args='-theme ~/.config/rofi/emoji.rasi'
```

### Navigation

Vim-ish keys are set globally in `config.rasi` and work in every mode:

| Key | Action |
| --- | --- |
| `Ctrl+j` / `Ctrl+k` | Move down / up (`Ctrl+n` / `Ctrl+p` also work) |
| `Enter` | Accept selected row |
| `Esc` / `Ctrl+g` | Close |
| `Page_Up` / `Page_Down` | Page through rows |

Typing to filter still works normally; `Ctrl+j`/`Ctrl+k` were removed from
accept-entry / delete-to-eol so they never conflict.

### Clipboard mode

`cliphist` watchers (systemd user services `cliphist` on Wayland and
`cliphist-x11` on X11 in `home/desktop.nix`) populate the history on both
niri and oxwm, sharing one database. Select an entry to paste it (`wl-copy` on
Wayland, `xclip` on X11); `Shift+Delete` removes the highlighted entry, and
the permanent `🗑 Clear clipboard history` row runs `cliphist wipe`.

### Dictapi mode

Queries the free [dictionaryapi.dev](https://dictionaryapi.dev) API
(`GET /api/v2/entries/en/<word>`, no key). Type a word and press Enter: the
whole entry (phonetic, numbered definitions, examples, synonyms, antonyms)
appears in rofi's wrapped message box in one step — no drill-down through
option lists, no cut-off rows. Action rows below let you copy the first
definition, copy the full entry, start a new lookup or revisit recent ones;
typing another word and pressing Enter looks it up immediately. Errors
(unknown word, network/API failure) are shown in the message box with a
`🔄 Retry` row. Lookups are cached at
`$XDG_CACHE_HOME/rofi/dictapi-cache.json` so past searches work offline.

### Dict mode

Queries a checkout of [Shroudmoa/deutsch](https://github.com/Shroudmoa/deutsch)
via `app.py --json --limit 0` (DE and EN entries, cached at
`$XDG_CACHE_HOME/rofi/deutsch-entries.json`). Search matches lemmas,
translations, synonyms and definitions; with `normalize-match` enabled, typing
`o` also finds `ö`. Selecting a row shows its detail view with options to copy
the translation, open the entry in the `deutsch` TUI (`kitty -e ... --tui`),
or go back. Typing a word without a matching row searches the cached entries
directly; missing data, failed loads and empty entries are reported in the
message bar with a `🔄 Retry` action when applicable. Set `DEUTSCH_DIR` to
point at your checkout if it is not in `~/shroud/deutsch`,
`~/main/github/deutsch`, `~/Desktop/project/main/deutsch`, or `~/deutsch`.

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` / niri `Mod+D` | App launcher (`drun` / `fuzzel`) |
| oxwm `Mod+V` | Rofi clipboard |
| oxwm `Mod+W` | Rofi dict (local `deutsch`, roomy theme) |
| oxwm `Mod+E` | Rofi dictapi (`dictionaryapi.dev`, roomy theme) |
| niri `Mod+Alt+V` | Rofi clipboard (`Mod+Shift+V` is DMS clipboard) |
| niri `Mod+Shift+W` | Rofi dict (`Mod+W` is tabbed display) |
| niri `Mod+E` | Rofi dictapi (`dictionaryapi.dev`) |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `rofimoji`, `kitty`,
`python3`, and `GoMono Nerd Font`; `deutsch` for the local dictionary mode.
`dictapi` needs network access to `api.dictionaryapi.dev`.
