#!/usr/bin/env python3
"""Save the selection, the current Chrome tab or the clipboard to an Obsidian note.

Usage:
  obsidian-capture [TEXT]        what to save, first match wins:
                                   1. TEXT (the selection, passed in by Alfred),
                                      with page title and link if Chrome is in front
                                   2. the current page, if Chrome is in front
                                   3. the clipboard
  obsidian-capture --clipboard   always save the clipboard

The note's path is read from the first line of ~/.config/obsidian-inbox, which is
kept out of the repo. Entries are appended straight to the file, so Obsidian
doesn't need to be running. A notification shows what was saved, or what failed.

setup.sh links this to ~/.local/bin/obsidian-capture. It only uses the standard
library and has to run on the Python 3.9 that ships with macOS's developer tools.
"""

import json
import os
import re
import subprocess
import sys
import textwrap
from datetime import datetime
from pathlib import Path
from urllib.parse import unquote_plus, urlsplit, urlunsplit

CONFIG = Path.home() / ".config" / "obsidian-inbox"

# Query parameters that only track where a click came from
TRACKING = re.compile(
    r"(utm_.*|fbclid|gclid|gbraid|wbraid|dclid|msclkid|yclid|twclid|ttclid"
    r"|igshid|li_fat_id|mc_cid|mc_eid|mkt_tok|_hsenc|_hsmi)",
    re.IGNORECASE,
)

# JavaScript for Automation: the frontmost app and, if it's Chrome, its current tab
FRONT_APP_JXA = """
ObjC.import("AppKit");
const app = ObjC.unwrap($.NSWorkspace.sharedWorkspace.frontmostApplication.bundleIdentifier);
const out = { app: app };
if (app === "com.google.Chrome") {
  try {
    const tab = Application("com.google.Chrome").windows[0].activeTab;
    out.url = tab.url();
    out.title = tab.title();
  } catch (e) {
    out.error = String(e);
  }
}
JSON.stringify(out);
"""


class CaptureError(Exception):
    """Something the user has to fix; the message ends up in a notification."""


def notify(title, message, sound=""):
    script = (
        "on run {t, m, s}\n"
        'if s is "" then\n'
        "display notification m with title t\n"
        "else\n"
        "display notification m with title t sound name s\n"
        "end if\n"
        "end run"
    )
    subprocess.run(["osascript", "-e", script, title, message, sound], check=False)


def inbox_path():
    try:
        lines = CONFIG.read_text(encoding="utf-8").strip().splitlines()
    except FileNotFoundError:
        lines = []
    if not lines:
        raise CaptureError("Put the path to your inbox note in ~/.config/obsidian-inbox")
    path = Path(lines[0].strip()).expanduser()
    # Don't create it: a typo in the path would silently start a second inbox
    if not path.is_file():
        raise CaptureError(f"Inbox note not found: {path}")
    return path


def front_page():
    """(title, url) of the current Chrome tab, or None if there's no web page in front."""
    result = subprocess.run(
        ["osascript", "-l", "JavaScript", "-e", FRONT_APP_JXA],
        capture_output=True,
        encoding="utf-8",
    )
    try:
        front = json.loads(result.stdout)
    except ValueError:
        front = {"error": result.stderr.strip()}
    if front.get("error"):
        print(front["error"], file=sys.stderr)
        raise CaptureError(
            "Couldn't read the Chrome tab. Check Privacy & Security → Automation "
            "in System Settings."
        )
    url = front.get("url") or ""
    if not is_url(url):  # another app, or chrome://newtab and the like
        return None
    return front.get("title") or "", url


def clipboard():
    # Alfred and Karabiner don't set a locale, and without one pbpaste mangles æøå
    env = {**os.environ, "LC_ALL": "en_US.UTF-8"}
    result = subprocess.run(["pbpaste"], capture_output=True, env=env)
    return result.stdout.decode("utf-8", errors="replace")


def is_url(text):
    return re.fullmatch(r"https?://\S+", text) is not None


def clean_url(url):
    """Drop tracking parameters, leaving the rest of the URL exactly as it was."""
    parts = urlsplit(url)
    query = "&".join(
        param
        for param in parts.query.split("&")
        if not TRACKING.fullmatch(unquote_plus(param.split("=", 1)[0]))
    )
    return urlunsplit(parts._replace(query=query))


def link(title, url):
    title = re.sub(r"([\\\[\]])", r"\\\1", " ".join(title.split()))
    url = clean_url(url)
    if not title:
        return url
    # An unbalanced parenthesis would end the Markdown link early
    return f"[{title}]({url.replace('(', '%28').replace(')', '%29')})"


def quote(text):
    return "".join(f"\n  > {line}".rstrip() for line in text.splitlines())


def tidy(text):
    """Remove surrounding blank lines and shared indentation."""
    return textwrap.dedent(re.sub(r"\A(?:[^\S\n]*\n)+", "", text)).rstrip()


def text_entry(text):
    if is_url(text.strip()):
        return clean_url(text.strip())
    return quote(text) if "\n" in text else text


def capture(selection, clipboard_only):
    """The Markdown to save, without bullet and timestamp."""
    selection = tidy(selection)
    if not clipboard_only:
        page = front_page()
        if page:
            return link(*page) + (quote(selection) if selection else "")
        if selection:
            return text_entry(selection)
    text = tidy(clipboard())
    if not text:
        raise CaptureError("Nothing to save: no selection, and no text on the clipboard")
    return text_entry(text)


def append(path, entry):
    with path.open("rb+") as note:
        prefix = b""
        if note.seek(0, os.SEEK_END):
            note.seek(-1, os.SEEK_END)
            if note.read(1) != b"\n":
                prefix = b"\n"
        note.write(prefix + entry.encode("utf-8") + b"\n")


def main(args):
    clipboard_only = args == ["--clipboard"]
    selection = "" if clipboard_only else " ".join(args)
    try:
        path = inbox_path()
        content = capture(selection, clipboard_only)
        separator = "" if content.startswith("\n") else " "
        append(path, f"- {datetime.now():%Y-%m-%d %H:%M}{separator}{content}")
    except (CaptureError, OSError) as error:
        notify("Not saved", str(error), "Basso")
        return 1
    notify(f"Saved to {path.stem}", textwrap.shorten(content, 120, placeholder="…"))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
