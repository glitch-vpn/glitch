"""Render K49's Windows tray icons with the Python standard library."""

import math
import re
import struct
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "assets/icons_src/glitch_icon.svg"
RESOURCES = ROOT / "windows/runner/resources"
SIZES = (16, 20, 24, 32)
STATES = ("disconnected", "connecting", "connected", "error")
SAMPLES = 8
# K49-tray.jsx uses fg, accent-{blue,green,pink}-fg, warning-mark and danger-fg
# from the dark and light-neutral token blocks of Cross-platform app.dc.html.
PALETTES = {
    "dark": ("fefef1", "27c8f7", "54fb43", "fa5bb0", "ffc43d", "ff5699"),
    "light": ("1c1c1c", "0e6093", "20693c", "b60354", "97700d", "b81e5a"),
}


def silhouette():
    """The first path is the whole head, including the visor and nose holes."""
    svg = ET.parse(SOURCE).getroot()
    _, _, width, height = map(float, svg.attrib["viewBox"].split())
    path = svg.find("{http://www.w3.org/2000/svg}path").attrib["d"]
    tokens = iter(re.findall(r"[A-Za-z]|[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?", path))
    edges = []

    def point():
        return complex(float(next(tokens)), float(next(tokens)))

    for command in tokens:
        if command == "M":
            start = previous = point()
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
            raise ValueError(f"Unexpected tray path command: {command}")
    return width, height, edges


def raster(size, state, palette, head):
    width, height, edges = head
    ink, blue, green, pink, warning, danger = map(bytes.fromhex, palette)
    sample_count = size * SAMPLES
    rows = bytearray()
    pixels = [[0, 0, 0, 0] for _ in range(size)]
    for row in range(sample_count):
        y = (row + 0.5) * 16 / sample_count
        source_y = y * height / 16
        crossings = sorted(
            start.real + (end.real - start.real)
            * (source_y - start.imag) / (end.imag - start.imag)
            for start, end in edges
            if min(start.imag, end.imag) <= source_y < max(start.imag, end.imag)
        )
        crossing = 0
        for column in range(sample_count):
            x = (column + 0.5) * 16 / sample_count
            source_x = (x - (16 - width * 16 / height) / 2) * height / 16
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
            for red, green_sum, blue_sum, count in pixels:
                rows.extend(
                    (round(red / count), round(green_sum / count),
                     round(blue_sum / count), round(count * 255 / SAMPLES**2))
                    if count else (0, 0, 0, 0))
            pixels = [[0, 0, 0, 0] for _ in range(size)]
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(rows))
            + chunk(b"IEND", b""))


def chunk(kind, data):
    return (struct.pack(">I", len(data)) + kind + data
            + struct.pack(">I", zlib.crc32(kind + data)))


def icon(state, palette, head):
    directory = bytearray(struct.pack("<HHH", 0, 1, len(SIZES)))
    images = bytearray()
    for size in SIZES:
        image = raster(size, state, palette, head)
        directory.extend(struct.pack("<BBBBHHII", size, size, 0, 0, 1, 32,
                                     len(image), 6 + 16 * len(SIZES) + len(images)))
        images.extend(image)
    return directory + images


if __name__ == "__main__":
    head = silhouette()
    for theme, palette in PALETTES.items():
        for state in STATES:
            (RESOURCES / f"tray_{state}_{theme}.ico").write_bytes(
                icon(state, palette, head))
