import os
import sys
from pathlib import Path

config.load_autoconfig(False)

config.source("palette.py")

if sys.platform == "darwin":
    extra_paths = [
        str(Path.home() / ".local/state/kit/nix-profile/bin"),
        f"/etc/profiles/per-user/{os.environ.get('USER', '')}/bin",
        "/opt/homebrew/bin",
        "/Applications/Ghostty.app/Contents/MacOS",
    ]
    current_path = os.environ.get("PATH", "").split(os.pathsep)
    merged = [p for p in extra_paths if p and p not in current_path] + current_path
    os.environ["PATH"] = os.pathsep.join(merged)

config.set("colors.webpage.preferred_color_scheme", "dark")

portals = Path(os.environ.get("PORTALS", "~/Nuage/Portals")).expanduser()
portal = (portals / "personal.index.html").as_uri()

config.set("url.start_pages", [portal])
config.set("url.default_page", portal)
config.set("url.open_base_url", True)
config.set(
    "url.searchengines",
    {
        "DEFAULT": "https://duckduckgo.com/?q={}",
        "g": "https://www.google.com/search?q={}",
        "gh": "https://github.com/search?q={}",
        "yt": "https://www.youtube.com/results?search_query={}",
        "w": "https://en.wikipedia.org/wiki/Special:Search?search={}",
        "nix": "https://search.nixos.org/packages?query={}",
    },
)
config.set(
    "url.yank_ignored_parameters",
    [
        "ref",
        "utm_source",
        "utm_medium",
        "utm_campaign",
        "utm_term",
        "utm_content",
        "fbclid",
        "gclid",
        "si",
        "igsh",
    ],
)

# --- UI sizing ---
config.set("fonts.default_size", "13pt")
config.set("fonts.tabs.selected", "bold 13pt default_family")
config.set("fonts.tabs.unselected", "13pt default_family")
config.set("fonts.statusbar", "13pt default_family")
config.set("fonts.completion.entry", "13pt default_family")
config.set("fonts.completion.category", "bold 13pt default_family")
config.set("fonts.hints", "bold 13pt default_family")

config.set("tabs.padding", {"top": 8, "bottom": 8, "left": 12, "right": 12})
config.set("statusbar.padding", {"top": 8, "bottom": 8, "left": 12, "right": 12})
config.set("tabs.favicons.scale", 1.2)
config.set("completion.height", "40%")

# --- Vertical Zen tabs & persistent bottom statusbar (no auto-hide) ---
config.set("tabs.position", "left")
config.set("tabs.width", 220)
config.set("tabs.show", "always")
config.set("tabs.title.alignment", "left")
config.set("tabs.title.format", "{audio}{index}: {current_title}")
config.set("tabs.title.format_pinned", "{audio} {index}")
config.set("tabs.indicator.width", 3)
config.set("tabs.indicator.padding", {"top": 2, "bottom": 2, "left": 0, "right": 6})
config.set("tabs.last_close", "startpage")

config.set("statusbar.show", "always")
config.set("statusbar.position", "bottom")

config.set("window.hide_decoration", True)
config.set("auto_save.session", True)
config.set("confirm_quit", ["multiple-tabs"])

config.set("downloads.location.prompt", False)
config.set("downloads.remove_finished", 5000)

config.set("scrolling.smooth", True)
config.set("hints.chars", "asdfghjkl")
config.set("input.insert_mode.auto_load", True)

config.set("content.blocking.method", "both")
config.set("content.autoplay", False)
config.set("content.cookies.accept", "no-3rdparty")
config.set("content.notifications.enabled", False)
config.set("content.geolocation", "ask")
config.set("content.pdfjs", True)
config.set("content.javascript.clipboard", "access", "https://github.com/*")

modern_ua = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36"
    if sys.platform == "darwin"
    else "Mozilla/5.0 (X11; Linux x86_64) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36"
)
config.set("content.headers.user_agent", modern_ua)

config.set(
    "editor.command",
    ["ghostty", "-e", "nvim", "{file}", "-c", "normal {line}G{column0}l"],
)
config.set("fileselect.handler", "external")
config.set(
    "fileselect.single_file.command",
    ["ghostty", "-e", "yazi", "--chooser-file={}"],
)
config.set(
    "fileselect.multiple_files.command",
    ["ghostty", "-e", "yazi", "--chooser-file={}"],
)

config.bind(",m", "spawn mpv {url}")
config.bind(",M", "hint links spawn mpv {hint-url}")
config.bind(
    ",f",
    "spawn open -a Safari {url}" if sys.platform == "darwin" else "spawn -d firefox {url}",
)
config.bind("z0", "zoom 100%")
config.bind("xt", "config-cycle tabs.show always never")
config.bind("xs", "config-cycle statusbar.show always never")
config.bind(
    "ek",
    'jseval (function () { var els = document.querySelectorAll("body *"); for (var i = 0; i < els.length; i++) { var p = getComputedStyle(els[i]).position; if (p === "fixed" || p === "sticky") { els[i].remove(); } } })();',
)

for mode in ("normal", "insert", "passthrough", "caret"):
    config.bind("<Alt-;>", "set-cmd-text :", mode=mode)

insert_bindings = {
    "<Ctrl-h>": "fake-key <Backspace>",
    "<Ctrl-a>": "fake-key <Home>",
    "<Ctrl-e>": "fake-key <End>",
    "<Ctrl-b>": "fake-key <Left>",
    "<Ctrl-f>": "fake-key <Right>",
    "<Ctrl-p>": "fake-key <Up>",
    "<Ctrl-n>": "fake-key <Down>",
}
for key, cmd in insert_bindings.items():
    config.bind(key, cmd, mode="insert")

# Qt on macOS turns the process arguments into QFileOpenEvents, and the nix
# wrapper runs qutebrowser through bin/.qutebrowser-wrapped, so every launch
# opens a tab showing that script. Swallow that one event.
try:
    from qutebrowser import app as _qbapp

    _open_event = _qbapp.Application.event

    def _event(self, event):
        if event.type().name == "FileOpen" and event.url().path().endswith("/.qutebrowser-wrapped"):
            return True
        return _open_event(self, event)

    _qbapp.Application.event = _event
except Exception:
    pass

