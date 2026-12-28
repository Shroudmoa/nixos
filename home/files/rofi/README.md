# rofi

Minimal rofi setup: app launcher, clipboard history, and three dictionary modes
(offline DE↔EN plus online EN and DE). Managed by home-manager
(`home/default.nix` copies `home/files/` into `~/.config/`), so edit here and
rebuild rather than touching `~/.config/rofi`.

| File | Purpose |
| --- | --- |
| `config.rasi` | Main config + theme: only `drun` in `modes` (fast startup), `storm` palette, 620px window |
| `storm.rasi` | Color variables loaded via `@theme "storm"` |
| `dict.rasi` | Roomy dictionary theme: 1000px window, wrapped entries in the message box |
| `api_dict.py` | Shared helpers for the Python script modes (not a mode itself) |
| `scripts/clipboard` | `cliphist` clipboard history (paste, delete, wipe) |
| `scripts/dict` | Offline DE↔EN dictionary backed by [Shroudmoa/deutsch](https://github.com/Shroudmoa/deutsch) |
| `scripts/dictapi` | Online English dictionary via [dictionaryapi.dev](https://dictionaryapi.dev) |
| `scripts/deutschapi` | Online German dictionary via [de.wiktionary.org](https://de.wiktionary.org) |

Rofi 2.x auto-detects executables in `~/.config/rofi/scripts/`, so all four
script modes are available to `-show`. They are deliberately left out of
`modes`: rofi runs every listed mode's script before the window appears, which
added ~0.8s to every launch. The trade-off is no `Ctrl+Tab` cycling into them.

## Usage

```sh
rofi -show drun
rofi -show clipboard
rofi -show dict -theme ~/.config/rofi/dict.rasi
rofi -show dictapi -theme ~/.config/rofi/dict.rasi
rofi -show deutschapi -theme ~/.config/rofi/dict.rasi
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

### Dictionary modes

- **`dict`** (offline DE↔EN): reads the local `deutsch` data via
  `app.py --json --limit 0`, looked up in `$DEUTSCH_DIR`, `~/shroud/deutsch`,
  `~/main/github/deutsch`, `~/Desktop/project/main/deutsch` or `~/deutsch`.
  `app.py` is only rerun when `app.py` or a `data/*.json` file is newer than
  the cache (or via the reload row).
  Type to filter lemmas/translations; select a row for full details, copy the
  top translation, or open the entry in the `deutsch` TUI. Data is cached at
  `$XDG_CACHE_HOME/rofi/deutsch-entries.json`.
- **`dictapi`** (online EN): queries
  `GET /api/v2/entries/en/<word>` on [dictionaryapi.dev](https://dictionaryapi.dev)
  (no API key). Type a word and press Enter: phonetic, numbered definitions,
  examples, synonyms and antonyms appear in the wrapped message box in one step.
  Cached at `$XDG_CACHE_HOME/rofi/dictapi-cache.json` (last 50 words).
- **`deutschapi`** (online DE): queries the `de.wiktionary.org` MediaWiki
  extracts API (`action=query&prop=extracts&explaintext=1`) for German
  definitions, IPA, examples, synonyms and antonyms, trimmed to dictapi size
  (5 definitions, 2 short examples, 8 terms each); `📋 Copy all` has the full
  entry including etymology. Same one-step UX and a link to the full
  Wiktionary entry. Cached at
  `$XDG_CACHE_HOME/rofi/deutschapi-cache.json` (last 50 words).

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` | App launcher (`drun`) |
| oxwm `Mod+V` / niri `Mod+Alt+V` | Clipboard history |
| oxwm `Mod+E` / niri `Mod+E` | English dictionary (`dictapi`) |
| oxwm `Mod+G` / niri `Mod+G` | German online dictionary (`deutschapi`) |
| oxwm `Mod+Shift+G` / niri `Mod+Shift+G` | Offline DE↔EN dictionary (`dict`) |
| niri `Mod+D` | `fuzzel` |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `kitty`, `python3`,
`GoMono Nerd Font`, a checkout of `Shroudmoa/deutsch` (for `dict`), and
network access to `api.dictionaryapi.dev` and `de.wiktionary.org` (for the
online modes).
