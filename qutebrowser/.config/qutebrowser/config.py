import os
from pathlib import Path

config.load_autoconfig(False)

config.source("palette.py")

config.set("colors.webpage.preferred_color_scheme", "dark")

portals = Path(os.environ.get("PORTALS", "~/Nuage/Portals")).expanduser()
portal = (portals / "personal.index.html").as_uri()

config.set("url.start_pages", [portal])
config.set("url.default_page", portal)
