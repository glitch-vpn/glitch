"""Draws assets/images/sq-flags and its licence text from a pinned release of
country-flag-icons (MIT).

    pip install resvg-py==0.5.0 pillow==12.3.0
    python -I tool/make_flags.py

Every two-letter flag of the release becomes `<code>.png`, 513x342, and the
folder holds nothing else. The codes ISO 3166-1 leaves to its users name no
country and are left out, save XK, which Kosovo goes by. The download is checked
against the hash below, so a new release is a change of both constants.
"""

import base64
import hashlib
import io
import re
import tarfile
import urllib.request
from pathlib import Path

import resvg_py
from PIL import Image

VERSION = "1.6.20"
INTEGRITY = (
    "py8JiEKzjhYw6HPJ0L7SxLgCYim36UPRTZX43/kqGueUCZLSvnrqAiwW8HtQibur7mdkFQUkjOgd"
    "K+o/9FBtaw=="
)
URL = (
    "https://registry.npmjs.org/country-flag-icons/-/"
    f"country-flag-icons-{VERSION}.tgz"
)
SIZE = (513, 342)
USER_ASSIGNED = re.compile(r"aa|q[m-z]|x[a-z]|zz")

root = Path(__file__).resolve().parent.parent
flags = root / "assets" / "images" / "sq-flags"
licence = root / "assets" / "licenses" / "country-flag-icons.txt"


def draw(svg):
    png = resvg_py.svg_to_bytes(svg_string=svg, width=SIZE[0] * 2)
    image = Image.open(io.BytesIO(bytes(png))).convert("RGBA")
    # A few sources stop short of their own canvas, which would leave a clear
    # strip inside the flag's rounded rectangle.
    painted = image.getchannel("A").point(lambda alpha: 255 if alpha > 127 else 0)
    image = image.crop(painted.getbbox()).resize(SIZE, Image.Resampling.BOX)
    opaque = Image.new("RGBA", SIZE, "white")
    opaque.alpha_composite(image)
    # A flag is a few flat colours and their edges: a palette holds them at half
    # the size.
    return opaque.convert("RGB").quantize(
        method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE
    )


def main():
    archive = urllib.request.urlopen(URL).read()
    if base64.b64encode(hashlib.sha512(archive).digest()).decode() != INTEGRITY:
        raise SystemExit(f"{URL} does not match the pinned hash")

    with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as package:
        read = lambda name: package.extractfile(name).read().decode("utf-8")
        sources = {
            match[1].lower(): read(name)
            for name in package.getnames()
            if (match := re.fullmatch(r"package/3x2/([A-Z]{2})\.svg", name))
            and (match[1] == "XK" or not USER_ASSIGNED.fullmatch(match[1].lower()))
        }
        notice = read("package/LICENSE")

    for stale in flags.glob("*.png"):
        stale.unlink()
    for code, svg in sorted(sources.items()):
        draw(svg).save(flags / f"{code}.png", optimize=True)
    licence.write_text(notice.rstrip() + "\n", encoding="utf-8", newline="\n")
    print(f"{len(sources)} flags")


if __name__ == "__main__":
    main()
