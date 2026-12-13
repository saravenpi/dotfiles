import os
from pathlib import Path

config.load_autoconfig(False)

config.source("palette.py")

config.set("colors.webpage.preferred_color_scheme", "dark")

portals = Path(os.environ.get("PORTALS", "~/Nuage/Portals")).expanduser()
portal = (portals / "personal.index.html").as_uri()

config.set("url.start_pages", [portal])
config.set("url.default_page", portal)

config.set("window.hide_decoration", True)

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
