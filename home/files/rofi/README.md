# rofi

Minimal rofi setup: app launcher, clipboard history, three dictionary modes
(offline DE↔EN plus online EN and DE), mirador notes, a calculator, and
system menus for power, audio, Wi-Fi and Bluetooth. Managed by home-manager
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
| `scripts/power` | Lock, suspend, log out, reboot, shut down (last three ask to confirm) |
| `scripts/audio` | Pick the default output / input (`wpctl`); the volume keys follow it |
| `scripts/wifi` | Wi-Fi via `nmcli`: connect, disconnect, rescan, radio on/off |
| `scripts/bluetooth` | Bluetooth via `bluetoothctl`: connect, disconnect, pair, scan, power |
| `scripts/notes` | mirador notes: copy a note's body, read it, edit or create notes in `$EDITOR` |
| `../scripts/rofi-calc.sh` | Calculator launcher for the `rofi-calc` plugin |

Rofi 2.x auto-detects executables in `~/.config/rofi/scripts/`, so all script
modes are available to `-show`. They are deliberately left out of
`modes`: rofi runs every listed mode's script before the window appears, which
added ~0.8s to every launch. The trade-off is no `Ctrl+Tab` cycling into them.

## Usage

```sh
rofi -show drun
rofi -show clipboard
rofi -show dict -theme ~/.config/rofi/dict.rasi
rofi -show dictapi -theme ~/.config/rofi/dict.rasi
rofi -show deutschapi -theme ~/.config/rofi/dict.rasi
rofi -show power
rofi -show audio
rofi -show wifi
rofi -show bluetooth
rofi -show notes -theme ~/.config/rofi/dict.rasi
~/.config/scripts/rofi-calc.sh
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

### System menus

All four are plain bash and only run when opened, so `drun` startup is
unaffected. The current network, connected device and default audio device
are shown as "active" rows (accent color).

- **`power`**: lockers and session commands run detached after rofi closes
  (they need its keyboard grab). Lock is `i3lock.sh` on X11 and
  `dms ipc call lock lock` on niri; suspend locks first.
- **`audio`**: lists the sinks and sources from `wpctl status` with volume;
  select one to make it the default.
- **`wifi`**: opens instantly from NetworkManager's cached scan; `Rescan`
  waits for a fresh one. Select the connected network to disconnect, a saved
  or open one to connect (result shown in the message bar). New secured
  networks close the menu and ask for the password in a separate
  `rofi -dmenu -password` prompt, then report the result with `rofi -e`.
- **`bluetooth`**: select a device to connect or disconnect; `new` devices
  are paired and trusted first. `Scan` searches for 8 seconds.

### Notes mode

Reads mirador's `~/.local/share/mirador/notes.toml`, most recently updated
first. Typing also matches the start of each note's body. Enter on a title
copies the body to the clipboard and shows the whole note (first 30 lines)
in the message box. Notes whose title looks sensitive (`pass`, `secret`,
`token`, `key`, …) show no preview in the list, but copied text still lands in
cliphist.

`Edit` closes rofi and opens the note in `nvim` (then `vim`, then `$EDITOR`)
in `$TERMINAL`/`alacritty`/`kitty`. The first line is the title and the body
starts after the blank line. Saving writes it back with today's `updated`
date; quitting without changes writes nothing. `New note` asks for a title,
then opens the editor the same way.

Saving re-reads `notes.toml` right before writing, serializes it in mirador's
exact layout (an unchanged file round-trips byte for byte), parses the result
and compares it with the intended notes, keeps the previous file as
`notes.toml.rofi-bak`, then replaces it atomically. If anything fails, nothing
is written and the edited text stays in `$XDG_RUNTIME_DIR/rofi-notes-*`. Close
mirador (or reload it) before editing, or it may later save its older copy
over yours.

### Calculator

`rofi-calc.sh` opens the `rofi-calc` plugin (libqalculate, results update
as you type, units and currencies work). Enter copies the result without
qalc's `approx.` prefix. rofi is built with the plugin in
`home/desktop.nix`; it only adds a mode, so `drun` startup is unchanged
(measured the same with and without).

## Key bindings

| Combo | Action |
| --- | --- |
| oxwm `Mod+D` | App launcher (`drun`) |
| oxwm `Mod+V` / niri `Mod+Alt+V` | Clipboard history |
| oxwm `Mod+T` / niri `Mod+E` | English dictionary (`dictapi`) |
| oxwm `Mod+G` / niri `Mod+G` | German online dictionary (`deutschapi`) |
| oxwm `Mod+Shift+G` / niri `Mod+Shift+G` | Offline DE↔EN dictionary (`dict`) |
| `Mod+X` | Power menu |
| `Mod+Shift+O` | Audio output / input |
| `Mod+Shift+W` | Wi-Fi |
| `Mod+Shift+B` | Bluetooth |
| `Mod+Shift+N` | Notes (mirador) |
| `Mod+Shift+C` | Calculator |
| niri `Mod+D` | `fuzzel` |

## Needs

`rofi` (2.x), `cliphist`, `wl-clipboard`, `xclip`, `kitty`, `python3`,
`wpctl` (PipeWire), `nmcli` (NetworkManager), `bluetoothctl` (BlueZ),
`rofi-calc`, mirador (for `notes`),
`GoMono Nerd Font`, a checkout of `Shroudmoa/deutsch` (for `dict`), and
network access to `api.dictionaryapi.dev` and `de.wiktionary.org` (for the
online modes).
