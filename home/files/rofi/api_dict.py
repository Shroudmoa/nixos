"""Shared helpers for the rofi API dictionary script modes.

Lives in ~/.config/rofi (not in scripts/) because rofi treats every entry in
scripts/ as a selectable mode. The scripts in scripts/ import this module via
XDG_CONFIG_HOME/rofi.
"""

from __future__ import annotations

import html
import json
import os
import subprocess
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any

CACHE_DIR = Path(os.environ.get("XDG_CACHE_HOME") or Path.home() / ".cache") / "rofi"
TIMEOUT = 6.0
USER_AGENT = "rofi-api-dict/1.0"


def cache_path(name: str) -> Path:
    return CACHE_DIR / name


def read_json(path: Path, default: Any) -> Any:
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return default


def write_json(path: Path, data: Any) -> None:
    try:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
    except OSError:
        pass


def fetch_json(url: str, *, timeout: float = TIMEOUT) -> Any:
    req = urllib.request.Request(
        url,
        headers={"User-Agent": USER_AGENT, "Accept": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=timeout) as response:
        return json.loads(response.read().decode("utf-8", errors="replace"))


def urlencode(params: dict[str, str]) -> str:
    return urllib.parse.urlencode(params)


def error_text(exc: Exception) -> str:
    if isinstance(exc, urllib.error.HTTPError):
        if exc.code == 404:
            return "No entry found"
        if exc.code == 429:
            return "Rate limited — try again shortly"
        return f"API error {exc.code}"
    if isinstance(exc, urllib.error.URLError):
        return f"Network error: {exc.reason}"
    if isinstance(exc, TimeoutError):
        return "Request timed out"
    if isinstance(exc, ValueError):
        return f"Bad API response: {exc}"
    return str(exc)


def clean(text: Any) -> str:
    return " ".join(str(text or "").split())


def markup(text: Any) -> str:
    """Escape text for rofi's pango message box, keeping line breaks."""
    return html.escape(str(text or ""), quote=False).replace("\n", "&#10;")


def header(**options: str) -> None:
    for key, value in options.items():
        print(f"\0{key}\x1f{clean(value)}")


def row(
    text: str,
    *,
    info: str | None = None,
    meta: str | None = None,
    nonselectable: bool = False,
    permanent: bool = False,
) -> None:
    line = clean(text)
    extras: list[tuple[str, str]] = []
    if info is not None:
        extras.append(("info", info))
    if meta is not None:
        extras.append(("meta", meta))
    if nonselectable:
        extras.append(("nonselectable", "true"))
    if permanent:
        extras.append(("permanent", "true"))
    for key, value in extras:
        line += f"\0{key}\x1f{clean(value)}"
    print(line)


def retv() -> int:
    try:
        return int(os.environ.get("ROFI_RETV", "0"))
    except ValueError:
        return 0


def env_info() -> str:
    return os.environ.get("ROFI_INFO", "")


def env_data() -> str:
    return os.environ.get("ROFI_DATA", "")


def env_input() -> str:
    # In rofi script mode the typed input arrives as argv[1]; ROFI_INPUT is
    # only set by dmenu mode.
    return os.environ.get("ROFI_INPUT", "") or " ".join(sys.argv[1:])


def copy_to_clipboard(text: str) -> None:
    if os.environ.get("WAYLAND_DISPLAY"):
        cmd = ["wl-copy"]
    elif os.environ.get("DISPLAY"):
        cmd = ["xclip", "-selection", "clipboard"]
    else:
        return
    subprocess.run(cmd, input=text.encode("utf-8"), check=False)


def open_url(url: str) -> None:
    subprocess.Popen(
        ["xdg-open", url],
        start_new_session=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def recent_queries(store: dict, limit: int = 12) -> list[str]:
    """Read a cache mapping query -> payload, most-recently-inserted first."""
    if not isinstance(store, dict):
        return []
    return list(store.keys())[-limit:][::-1]


def keep_recent(store: dict, limit: int = 50) -> dict:
    if not isinstance(store, dict):
        return {}
    return dict(list(store.items())[-limit:])
