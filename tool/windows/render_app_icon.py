"""Render the Windows app's icon with the Python standard library.

It is the Android launcher's icon (design/assets/images/mimic/glitch-vpn.svg): the mask with its pink and blue
edges on the dark plate. Why this one: design/explorations/779-windows-icon.html.
"""

import sys
from pathlib import Path

# `python -I` leaves the script's own folder off the import path.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "icons"))
from app_icon import Frame, raster  # noqa: E402
from mask_icon import Mask, ico  # noqa: E402


RESOURCES = Path(__file__).resolve().parents[2] / "windows/runner/resources"

# 64 and 256 are the launcher's proportions. Below them the mask takes more of the plate, since on a dark
# taskbar the plate melts into the bar, and its top puts the visor's upper edge on a whole pixel. At 16 the
# coloured edges would take the ears.
FRAMES = {
    16: Frame(14, 1, 0),
    20: Frame(16, 2.3, .6),
    24: Frame(19, 2.3, .75),
    32: Frame(26, 2.8, 1),
    40: Frame(31, 4, 1),
    48: Frame(36, 6, 1.25),
    64: Frame(42, 11, 1.75),
    256: Frame(168, 44, 7.7),
}


if __name__ == "__main__":
    mask = Mask()
    (RESOURCES / "app_icon.ico").write_bytes(
        ico({size: raster(size, frame, mask) for size, frame in FRAMES.items()}))
