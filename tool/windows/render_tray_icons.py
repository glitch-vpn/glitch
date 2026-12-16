"""Render K49's Windows tray icons with the Python standard library."""

import math
import sys
from pathlib import Path

# `python -I` leaves the script's own folder off the import path.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from mask_icon import RESOURCES, SAMPLES, Mask, averaged_pixel, ico, png  # noqa: E402


SIZES = (16, 20, 24, 32)
STATES = ("disconnected", "connecting", "connected", "error")
# K49-tray.jsx uses fg, accent-{blue,green,pink}-fg, warning-mark and danger-fg
# from the dark and light-neutral token blocks of design/tokens.css.
PALETTES = {
    "dark": ("fefef1", "27c8f7", "54fb43", "fa5bb0", "ffc43d", "ff5699"),
    "light": ("1c1c1c", "0e6093", "20693c", "b60354", "97700d", "b81e5a"),
}


def raster(size, state, palette, mask):
    ink, blue, green, pink, warning, danger = map(bytes.fromhex, palette)
    sample_count = size * SAMPLES
    rows = bytearray()
    pixels = [[0, 0, 0, 0] for _ in range(size)]
    for row in range(sample_count):
        y = (row + 0.5) * 16 / sample_count
        crossings = mask.crossings(y * mask.height / 16)
        crossing = 0
        for column in range(sample_count):
            x = (column + 0.5) * 16 / sample_count
            source_x = (x - (16 - mask.width * 16 / mask.height) / 2) * mask.height / 16
            while crossing < len(crossings) and crossings[crossing] <= source_x:
                crossing += 1
            color = ink if crossing % 2 else None
            if color and state == "connected":
                # The conic gradient in K49-tray.jsx pivots at 50% / 46%.
                color = (ink if x < 8 else blue) if y < 16 * .46 else (
                    green if x < 8 else pink)
            if state in ("connecting", "error"):
                # The specimen's badge can overhang the head; an ICO cannot
                # overhang its frame. Keep the 8px badge whole at the corner.
                distance = math.hypot(x - 12, y - 12)
                if distance < 5:
                    color = None
                    if distance < 4 and state == "error":
                        color = danger
                    elif 2 <= distance < 4 and state == "connecting":
                        color = warning
            if color:
                pixel = pixels[column // SAMPLES]
                for channel in range(3):
                    pixel[channel] += color[channel]
                pixel[3] += 1
        if (row + 1) % SAMPLES == 0:
            rows.append(0)  # PNG scanline filter: None.
            for pixel in pixels:
                rows.extend(averaged_pixel(*pixel))
            pixels = [[0, 0, 0, 0] for _ in range(size)]
    return png(size, rows)


if __name__ == "__main__":
    mask = Mask()
    for theme, palette in PALETTES.items():
        for state in STATES:
            (RESOURCES / f"tray_{state}_{theme}.ico").write_bytes(
                ico({size: raster(size, state, palette, mask) for size in SIZES}))
