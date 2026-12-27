# rofi

Minimal rofi setup — one config, one palette, native `clipboard` and `dict`
script modes plus two online dictionary API modes (`dictapi`, `tapdict`).
Managed by home-manager (`home/default.nix` copies `home/files/` into
`~/.config/`), so edit here and rebuild rather than touching
`~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: `drun,clipboard,dict,dictapi,tapdict`, `storm` palette, 620px window |
| `storm.rasi` | Color variables loaded by `config.rasi` via `@theme "storm"` |
| `scripts/clipboard` | `cliphist` clipboard history mode (paste, delete, wipe) |
| `scripts/dict` | `Shroudmoa/deutsch` DE/EN dictionary mode |
| `scripts/dictapi` | `dictionaryapi.dev` English dictionary API mode |
| `scripts/tapdict` | `tapdict.com/api/v1` dictionary API mode |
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
rofi -show dict          # local DE/EN
rofi -show dictapi       # dictionaryapi.dev (EN)
rofi -show tapdict       # tapdict.com/api/v1
rofimoji --selector-args='-theme ~/.config/rofi/emoji.rasi'
```

### Clipboard mode

`cliphist` watchers (systemd user services `cliphist` on Wayland and
`cliphist-x11` on X11 in `home/desktop.nix`) populate the history on both
niri and oxwm, sharing one database. Select an entry to paste it (`wl-copy` on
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

### Dictapi mode

Queries the free [dictionaryapi.dev](https://dictionaryapi.dev) API
(`GET /api/v2/entries/en/<word>`, no key) for English definitions, phonetics,
examples, synonyms and antonyms. Type a word and press Enter (or select a
recent lookup) to see its definitions; select a definition for the detail view
and `📋 Copy definition`. Lookups are cached at
`$XDG_CACHE_HOME/rofi/dictapi-cache.json` so past searches work offline.

### Tapdict mode

Queries [tapdict.com/api/v1](https://tapdict.com/api/v1) (no key). Type a word
and press Enter for an exact lookup; if there is no exact hit, it falls back to
`/search` suggestions. `📚 Switch dictionary` picks from the online dictionaries
returned by `/dictionaries` and persists the choice in
`$XDG_CACHE_HOME/rofi/tapdict-slug`; `TAPDICT_SLUG` overrides it (for example
`TAPDICT_SLUG=swedish-english rofi -show tapdict`). Entry details can be copied
or opened on tapdict.com; the dictionary list and lookups are cached under
`$XDG_CACHE_HOME/rofi/tapdict-*.json`.

Note: tapdict currently publishes Norwegian Bokmål and Swedish dictionaries
(nb/sv → en/de/pl/es/uk), so there is no German↔English slug yet. If
`german-english` or `english-german` becomes available it is preferred
automatically; use the local `dict` mode or `dictapi` for German/English.

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` / niri `Mod+D` | App launcher (`drun` / `fuzzel`) |
| oxwm `Mod+V` | Rofi clipboard |
| oxwm `Mod+W` | Rofi dict (local `deutsch`) |
| oxwm `Mod+E` | Rofi dictapi (`dictionaryapi.dev`) |
| oxwm `Mod+T` | Rofi tapdict (`tapdict.com/api/v1`) |
| niri `Mod+Alt+V` | Rofi clipboard (`Mod+Shift+V` is DMS clipboard) |
| niri `Mod+Shift+W` | Rofi dict (`Mod+W` is tabbed display) |
| niri `Mod+E` | Rofi dictapi (`dictionaryapi.dev`) |
| niri `Mod+Alt+T` | Rofi tapdict (`Mod+T` opens kitty) |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `rofimoji`, `kitty`,
`python3`, and `GoMono Nerd Font`; `deutsch` for the local dictionary mode.
The two API modes need network access to `api.dictionaryapi.dev` and
`tapdict.com` respectively.
