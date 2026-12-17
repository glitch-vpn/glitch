"""Render K49's Windows tray icons with the Python standard library.

Why they look so: design/cross-platform/cards/K49-tray.rules.md, «The tray icon».
"""

import math
import sys
from pathlib import Path
from typing import NamedTuple

# `python -I` leaves the script's own folder off the import path.
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "icons"))
from mask_icon import SAMPLES, Mask, averaged_pixel, crossings, ico, png  # noqa: E402


RESOURCES = Path(__file__).resolve().parents[2] / "windows/runner/resources"

# The brand's bright colours on both taskbars: the dark block of design/tokens.css, fg, accent-{blue,green,pink}-fg,
# warning-mark, danger-fg and, for the dark edge and the goggles, surface2. K49-tray.jsx names the same tokens.
CREAM, BLUE, GREEN, PINK, AMBER, RED, INK = map(
    bytes.fromhex, ("fefef1", "27c8f7", "54fb43", "fa5bb0", "ffc43d", "ff5699", "212121"))
# The head from its top left quarter, row by row; one colour fills all four.
FILLS = {
    "disconnected": None,
    "connecting": (AMBER,) * 4,
    "connected": (CREAM, BLUE, GREEN, PINK),
    "error": (RED,) * 4,
}
THEMES = ("dark", "light")


class Box(NamedTuple):
    left: float
    top: float
    right: float
    bottom: float


class Frame(NamedTuple):
    """Where each part stands at one size, in that size's pixels; K49-tray.jsx draws the one of 16."""

    # The head, and the head inside its one-colour edge.
    head: Box
    inner: Box
    visor: Box
    nose: Box
    # Connecting's three dots: the middle of the first, the step to the next and the side of one.
    dots: tuple
    # Connection failed's crosses: the middle of the left one, its side and how far from its diagonal a pixel still
    # belongs to it.
    cross: tuple


# Sides, the visor and the marks stand on whole pixels, so nothing thin is blurred.
FRAMES = {
    16: Frame(Box(1, 0, 15, 16), Box(2, 1.15, 14, 15), Box(3, 5.8, 13, 9.2), Box(6.2, 10.8, 9.8, 13.2),
              (4, 7, 4, 2), (4.5, 7.5, 3, 0)),
    20: Frame(Box(1, 0, 19, 20), Box(2, 1.5, 18, 19), Box(3, 6.8, 17, 11.2), Box(7.7, 12.9, 12.3, 16.1),
              (6, 9, 4, 2), (6, 9, 4, 0)),
    24: Frame(Box(1, 0, 23, 24), Box(2, 1.3, 22, 23), Box(3, 8.8, 21, 13.2), Box(9.2, 15.3, 14.8, 19),
              (6, 11, 6, 4), (7.5, 11.5, 5, 1)),
    32: Frame(Box(2, 0, 30, 32), Box(4, 2, 28, 30), Box(5, 11.8, 27, 18.2), Box(12.5, 20.6, 19.5, 25.4),
              (8, 15, 8, 4), (9, 15, 6, 1)),
}


class Outline:
    """One outline of the vector, stretched into a box."""

    def __init__(self, edges, left=None, right=None):
        points = [end for _, end in edges]
        columns, rows = [point.real for point in points], [point.imag for point in points]
        self.edges = edges
        self.source = Box(min(columns) if left is None else left, min(rows),
                          max(columns) if right is None else right, max(rows))

    def spans(self, box, y):
        """The stretches of the outline at y once it stands in the box."""
        source = self.source
        source_y = source.top + (y - box.top) * (source.bottom - source.top) / (box.bottom - box.top)
        scale = (box.right - box.left) / (source.right - source.left)
        columns = [min(max(box.left + (x - source.left) * scale, box.left), box.right)
                   for x in crossings(self.edges, source_y)]
        return list(zip(columns[::2], columns[1::2]))


class Face:
    def __init__(self, mask):
        # The cheeks bulge past the ears by half a pixel at these sizes: cut at the ears, both sides of the head
        # are straight and fall on whole pixels.
        self.head = Outline(mask.head, .92, 20.62)
        self.nose = Outline(mask.nose)
        self.visor = Outline(mask.visor)


def mark_spans(frame, state, y):
    """Connecting's dots or Connection failed's crosses at y."""
    if state == "connecting":
        x, middle, step, side = frame.dots
        return [(x + step * index - side / 2, x + step * index + side / 2) for index in range(3)
                if abs(y - middle) < side / 2]
    x, middle, side, thickness = frame.cross
    row = math.floor(y - middle + side / 2)
    if not 0 <= row < side:
        return []
    size = frame.head.left + frame.head.right
    return [(left + column, left + column + 1) for left in (x - side / 2, size - x - side / 2)
            for column in range(side)
            if min(abs(column - row), abs(column + row - side + 1)) <= thickness]


def sample_row(size, frame, state, theme, face, y):
    """The colour of every sample at y, None where nothing is painted."""
    samples = [None] * (size * SAMPLES)

    def paint(spans, color):
        for span in spans:
            # A sample is painted when its centre is inside the span.
            start, end = (round(edge * SAMPLES) for edge in span)
            samples[start:end] = [color] * (end - start)

    def fill(spans, quarters):
        middle = size / 2
        # The quarters meet behind the visor, on a whole pixel.
        lower = y > round((frame.visor.top + frame.visor.bottom) / 2)
        left, right = quarters[2:] if lower else quarters[:2]
        paint([(start, min(end, middle)) for start, end in spans if start < middle], left)
        paint([(max(start, middle), end) for start, end in spans if end > middle], right)

    quarters = FILLS[state]
    head, inner = face.head.spans(frame.head, y), face.head.spans(frame.inner, y)
    dark = theme == "dark"
    if not quarters:
        # An outline in the colour that shows on the bar, its inside left to the bar.
        paint(head, CREAM if dark else INK)
        paint(inner, None)
    elif dark:
        fill(head, quarters)
    else:
        paint(head, INK)
        fill(inner, quarters)
    features = INK if quarters else CREAM if dark else INK
    marked = state in ("connecting", "error")
    paint(mark_spans(frame, state, y) if marked else face.visor.spans(frame.visor, y), features)
    paint(face.nose.spans(frame.nose, y), features)
    return samples


def raster(size, frame, state, theme, face):
    scanlines = bytearray()
    for row in range(size):
        sample_rows = [sample_row(size, frame, state, theme, face, row + (index + .5) / SAMPLES)
                       for index in range(SAMPLES)]
        scanlines.append(0)  # PNG scanline filter: None.
        for column in range(size):
            painted = [color for samples in sample_rows
                       for color in samples[column * SAMPLES:(column + 1) * SAMPLES] if color]
            red, green, blue = map(sum, zip(*painted)) if painted else (0, 0, 0)
            scanlines.extend(averaged_pixel(red, green, blue, len(painted)))
    return png(size, scanlines)


if __name__ == "__main__":
    face = Face(Mask())
    for theme in THEMES:
        for state in FILLS:
            (RESOURCES / f"tray_{state}_{theme}.ico").write_bytes(
                ico({size: raster(size, frame, state, theme, face) for size, frame in FRAMES.items()}))
