# Qtile's palette, generated from the Stylix scheme (modules/theme.nix) by
# home/desktops/qtile/theme.nix into ~/.config/qtile-theme/colors.json, so it
# follows `scheme` and the accent. The Flexoki dark values below are only a
# fallback, used if that file is missing.
import json
import os

colors = {
    # Base tones
    "bg": "#100F0F",
    "bg2": "#1C1B1A",
    "ui": "#282726",
    "ui2": "#343331",
    "ui3": "#403E3C",
    "tx3": "#575653",
    "tx2": "#878580",
    "tx": "#CECDC3",

    # The desktop accent
    "accent": "#3AA99F",
    "accent_dark": "#24837B",

    # Accents (400, for dark backgrounds)
    "red": "#D14D41",
    "orange": "#DA702C",
    "yellow": "#D0A215",
    "green": "#879A39",
    "cyan": "#3AA99F",
    "blue": "#4385BE",
    "purple": "#8B7EC8",
    "magenta": "#CE5D97",

    # Accents (600, darker)
    "red_dark": "#AF3029",
    "orange_dark": "#BC5215",
    "yellow_dark": "#AD8301",
    "green_dark": "#66800B",
    "cyan_dark": "#24837B",
    "blue_dark": "#205EA6",
    "purple_dark": "#5E409D",
    "magenta_dark": "#A02F6F",
}

_path = os.path.join(
    os.environ.get("XDG_CONFIG_HOME", os.path.expanduser("~/.config")),
    "qtile-theme",
    "colors.json",
)
try:
    with open(_path) as f:
        colors.update(json.load(f))
except (OSError, ValueError):
    pass
