"""Render the Windows app's icon with the Python standard library.

It is the Android launcher's icon (design/assets/images/mimic/glitch-vpn.svg): the mask with its pink and blue
edges on the dark plate. Why this one: design/explorations/779-windows-icon.html.
"""

import math
import sys
from pathlib import Path
from typing import NamedTuple

# `python -I` leaves the script's own folder off the import path.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from mask_icon import RESOURCES, SAMPLES, Mask, averaged_pixel, ico, png  # noqa: E402


# The launcher's own colours.
PLATE, MASK, PINK, BLUE = map(bytes.fromhex, ("212121", "fefef1", "f941a4", "27c8f7"))
# The plate's corner radius, as a share of its side.
CORNER = .24


class Frame(NamedTuple):
    """How the mask stands on the plate at one size, in that size's pixels."""

    mask_height: float
    mask_top: float
    # How far the pink copy shows to the left of the mask and the blue one to its right.
    edge: float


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


def plate_span(size, y):
    """The plate's left and right at y."""
    radius = size * CORNER
    from_corner_centre = max(radius - y, y - (size - radius), 0)
    inset = radius - math.sqrt(radius**2 - from_corner_centre**2)
    return inset, size - inset


def mask_spans(size, frame, mask, y, shift):
    """The stretches of the mask at y, moved sideways by shift."""
    scale = frame.mask_height / mask.height
    left = size / 2 - mask.middle * scale + shift
    crossings = [left + x * scale for x in mask.crossings((y - frame.mask_top) / scale)]
    return zip(crossings[::2], crossings[1::2])


def sample_row(size, frame, mask, y):
    """The colour of every sample at y, None where nothing is painted."""
    samples = [None] * (size * SAMPLES)

    def paint(span, color):
        # A sample is painted when its centre is inside the span.
        start, end = (round(edge * SAMPLES) for edge in span)
        samples[start:end] = [color] * (end - start)

    paint(plate_span(size, y), PLATE)
    layers = ((frame.edge, BLUE), (-frame.edge, PINK), (0, MASK)) if frame.edge else ((0, MASK),)
    for shift, color in layers:
        for span in mask_spans(size, frame, mask, y, shift):
            paint(span, color)
    return samples


def raster(size, frame, mask):
    scanlines = bytearray()
    for row in range(size):
        sample_rows = [sample_row(size, frame, mask, row + (index + .5) / SAMPLES)
                       for index in range(SAMPLES)]
        scanlines.append(0)  # PNG scanline filter: None.
        for column in range(size):
            painted = [color for samples in sample_rows
                       for color in samples[column * SAMPLES:(column + 1) * SAMPLES] if color]
            red, green, blue = map(sum, zip(*painted)) if painted else (0, 0, 0)
            scanlines.extend(averaged_pixel(red, green, blue, len(painted)))
    return png(size, scanlines)


if __name__ == "__main__":
    mask = Mask()
    (RESOURCES / "app_icon.ico").write_bytes(
        ico({size: raster(size, frame, mask) for size, frame in FRAMES.items()}))
