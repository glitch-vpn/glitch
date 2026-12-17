"""What the icon scripts share, for Windows and Android: the mask's outline from the icon vector, and the PNG and .ico encoders."""

import re
import struct
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/icons_src/glitch_icon.svg"
# Samples along each side of a pixel; their average is its colour.
SAMPLES = 8


class Mask:
    """The head with the visor and the nose as holes, from the icon vector's first path or from path data given."""

    def __init__(self, path=None):
        own_vector = path is None
        if own_vector:
            svg = ET.parse(SOURCE).getroot()
            _, _, _, self.height = map(float, svg.attrib["viewBox"].split())
            path = svg.find("{http://www.w3.org/2000/svg}path").attrib["d"]
        # The outline of the head, of the nose and of the visor, in the vector's order.
        self.head, self.nose, self.visor = straight_edges(path)
        if not own_vector:
            self.stand_at_origin()
        columns = [end.real for _, end in self.head]
        # The outline's own middle; the view box is a little wider than the outline.
        self.middle = (min(columns) + max(columns)) / 2

    def stand_at_origin(self):
        """Move the outline so that its top left corner is the origin, as the icon vector's own is."""
        points = [point for edge in self.head for point in edge]
        corner = complex(min(point.real for point in points), min(point.imag for point in points))
        self.height = max(point.imag for point in points) - corner.imag
        for outline in (self.head, self.nose, self.visor):
            outline[:] = [(start - corner, end - corner) for start, end in outline]

    def crossings(self, y):
        """Where a horizontal line at y enters and leaves the mask, left to right."""
        return crossings(self.head + self.nose + self.visor, y)


def crossings(edges, y):
    """Where a horizontal line at y crosses an outline, left to right."""
    return sorted(
        start.real + (end.real - start.real)
        * (y - start.imag) / (end.imag - start.imag)
        for start, end in edges
        if min(start.imag, end.imag) <= y < max(start.imag, end.imag)
    )


def straight_edges(path):
    """Each outline of the path as pairs of points, every curve cut into 16 straight edges."""
    tokens = iter(re.findall(r"[A-Za-z]|[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?", path))
    outlines = []

    def point():
        return complex(float(next(tokens)), float(next(tokens)))

    for command in tokens:
        if command == "M":
            start = previous = point()
            edges = []
            outlines.append(edges)
        elif command == "L":
            current = point()
            edges.append((previous, current))
            previous = current
        elif command == "C":
            first, second, end = point(), point(), point()
            origin = previous
            for step in range(1, 17):
                time = step / 16
                left = 1 - time
                current = (left**3 * origin + 3 * left**2 * time * first
                           + 3 * left * time**2 * second + time**3 * end)
                edges.append((previous, current))
                previous = current
        elif command == "Z":
            edges.append((previous, start))
        else:
            raise ValueError(f"Unexpected path command in {SOURCE.name}: {command}")
    return outlines


def averaged_pixel(red, green, blue, count):
    """RGBA of a pixel from its painted samples' colour sums and their count."""
    if not count:
        return 0, 0, 0, 0
    return (round(red / count), round(green / count), round(blue / count),
            round(count * 255 / SAMPLES**2))


def png(size, scanlines):
    """A square RGBA image; each scanline starts with its PNG filter byte."""
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(scanlines))
            + chunk(b"IEND", b""))


def chunk(kind, data):
    return (struct.pack(">I", len(data)) + kind + data
            + struct.pack(">I", zlib.crc32(kind + data)))


def ico(images):
    """An .ico file of PNG frames, from a dict of pixel size to PNG."""
    directory = bytearray(struct.pack("<HHH", 0, 1, len(images)))
    frames = bytearray()
    for size, image in images.items():
        # The directory's one-byte size says 256 as 0.
        directory.extend(struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32,
                                     len(image), 6 + 16 * len(images) + len(frames)))
        frames.extend(image)
    return directory + frames
