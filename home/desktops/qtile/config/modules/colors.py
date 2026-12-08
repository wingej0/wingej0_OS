# Qtile's palette, generated from the Stylix scheme (modules/theme.nix) by
# home/desktops/qtile/theme.nix into ~/.config/qtile-theme/colors.json, so it
# follows `scheme` and the accent. The Flexoki dark values below are only a
# fallback, used if that file is missing.
import json
import os

colors = {
    # Base tones, darkest to lightest
    "bg": "#100F0F",
    "bg2": "#1C1B1A",
    "ui": "#282726",
    "tx3": "#575653",
    "tx2": "#878580",
    "tx": "#CECDC3",

    # The theme's signature colors
    "accent": "#3AA99F",
    "accent2": "#DA702C",

    # Hues
    "red": "#D14D41",
    "orange": "#DA702C",
    "yellow": "#D0A215",
    "green": "#879A39",
    "cyan": "#3AA99F",
    "blue": "#4385BE",
    "purple": "#8B7EC8",
    "magenta": "#CE5D97",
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
