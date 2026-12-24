"""Renews the two geo files the app carries, assets/geo, with their licence
texts, what lib/data/geo/geo_defaults.dart says of them and the categories they
have, lib/data/geo/built_in_geo_codes.dart.

    python -I tool/renew_geo.py            # the latest release of each
    python -I tool/renew_geo.py --pinned   # the releases already named there

Each file is checked against the digest published beside it, and packed so that
the same release gives the same bytes.
"""

import argparse
import gzip
import hashlib
import io
import json
import re
import textwrap
import urllib.request
from pathlib import Path

root = Path(__file__).resolve().parent.parent
defaults = root / "lib" / "data" / "geo" / "geo_defaults.dart"
codes = defaults.with_name("built_in_geo_codes.dart")
assets = root / "assets" / "geo"
licences = root / "assets" / "licenses"

GEOIP_NOTICE = """\
geoip.dat of https://github.com/v2fly/geoip, release {tag}, by the V2Fly
community, under the Creative Commons Attribution-ShareAlike 4.0 International
licence below. It is carried unchanged, compressed.

It contains IP Geolocation data by DB-IP, https://db-ip.com, under the Creative
Commons Attribution 4.0 International licence,
https://creativecommons.org/licenses/by/4.0/.

"""

SOURCES = [
    {
        "name": "builtInGeoip",
        "repository": "v2fly/geoip",
        "file": "geoip.dat",
        "asset": "geoip.dat.packed",
        "licence": "v2fly-geoip.txt",
        "notice": GEOIP_NOTICE,
        # The notice repeats what the project says of its data.
        "readme_names": "[IP Geolocation data by DB-IP](https://db-ip.com) is licensed under [CC-BY-4.0]",
        "licence_starts": "Attribution-ShareAlike 4.0 International",
    },
    {
        "name": "builtInGeosite",
        "repository": "v2fly/domain-list-community",
        "file": "dlc.dat",
        "asset": "geosite.dat.packed",
        "licence": "v2fly-domain-list-community.txt",
        "notice": "",
        "readme_names": "",
        "licence_starts": "MIT License",
    },
]


def read(url):
    request = urllib.request.Request(url, headers={"User-Agent": "renew_geo"})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def latest_tag(repository):
    release = json.loads(
        read(f"https://api.github.com/repos/{repository}/releases/latest")
    )
    return release["tag_name"]


def pinned_tag(text, source):
    declared = rf"final {source['name']} = BuiltInGeoFile\(.*?// Release (\d+)\."
    return re.search(declared, text, flags=re.DOTALL)[1]


def pack(content):
    packed = io.BytesIO()
    # No name and no time, which would differ from one run to the next.
    with gzip.GzipFile(
        filename="", mode="wb", compresslevel=9, fileobj=packed, mtime=0
    ) as file:
        file.write(content)
    return packed.getvalue()


def fields(message):
    """The number and the content of each field of a protobuf message that has
    length-delimited fields alone at this level."""
    at = 0

    def varint():
        nonlocal at
        value = shift = 0
        while True:
            byte = message[at]
            at += 1
            value |= (byte & 0x7F) << shift
            shift += 7
            if byte < 0x80:
                return value

    while at < len(message):
        key = varint()
        length = varint()
        yield key >> 3, message[at : at + length]
        at += length


def categories(content):
    """The lower-cased codes of the records that have an entry."""
    found = set()
    for _, record in fields(memoryview(content)):
        body = list(fields(record))
        if any(number == 2 for number, _ in body):
            found.update(bytes(code).decode().lower() for number, code in body if number == 1)
    return sorted(found)


def codes_source(names):
    lists = "".join(
        f"\nfinal {name}Codes = _codes(\'\'\'\n"
        + "\n".join(textwrap.wrap(" ".join(found), 80, break_on_hyphens=False))
        + "\'\'\');\n"
        for name, found in names.items()
    )
    return (
        "// This Source Code Form is subject to the terms of the Mozilla Public\n"
        "// License, v. 2.0. If a copy of the MPL was not distributed with this\n"
        "// file, You can obtain one at https://mozilla.org/MPL/2.0/.\n\n"
        "/// The lower-cased categories with entries of each file the app carries, written\n"
        "/// by tool/renew_geo.py and never by hand.\n"
        "library;\n"
        f"{lists}\n"
        "Set<String> _codes(String listed) => {...listed.split(RegExp(r\'\\s+\'))};\n"
    )


def renew(source, tag, text):
    address = (
        f"https://github.com/{source['repository']}/releases/download/"
        f"{tag}/{source['file']}"
    )
    content = read(address)
    digest = hashlib.sha256(content).hexdigest()
    published = read(f"{address}.sha256sum").decode("ascii").split()[0]
    if digest != published:
        raise SystemExit(f"{address} does not match its published digest")

    raw = f"https://raw.githubusercontent.com/{source['repository']}/{tag}"
    licence = read(f"{raw}/LICENSE").decode("utf-8").replace("\r\n", "\n")
    readme = read(f"{raw}/README.md").decode("utf-8")
    if (
        not licence.startswith(source["licence_starts"])
        or source["readme_names"] not in readme
    ):
        raise SystemExit(
            f"{source['repository']} at {tag}: the licence's title or the README's "
            "sentence on the data is not the one the notice was written for"
        )

    assets.mkdir(parents=True, exist_ok=True)
    (assets / source["asset"]).write_bytes(pack(content))
    (licences / source["licence"]).write_text(
        source["notice"].format(tag=tag) + licence.rstrip() + "\n",
        encoding="utf-8",
        newline="\n",
    )

    # The tag is the time of the release, to the minute or to the second.
    time = re.findall(r"\d\d", tag[4:])
    released = ", ".join(str(int(part)) for part in [tag[:4], *time])
    print(f"{source['file']} {tag}: {len(content)} bytes, {digest}")
    declared = re.sub(
        rf"(final {source['name']} = BuiltInGeoFile\(.*?)  // Release .*?\n\);",
        lambda declared: (
            f"{declared[1]}"
            f"  // Release {tag}.\n"
            f"  sha256: '{digest}',\n"
            f"  bytes: {len(content)},\n"
            f"  released: DateTime.utc({released}),\n"
            ");"
        ),
        text,
        count=1,
        flags=re.DOTALL,
    )
    return declared, categories(content)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pinned", action="store_true")
    pinned = parser.parse_args().pinned

    text = defaults.read_text(encoding="utf-8")
    names = {}
    for source in SOURCES:
        tag = pinned_tag(text, source) if pinned else latest_tag(source["repository"])
        text, names[source["name"]] = renew(source, tag, text)
    defaults.write_text(text, encoding="utf-8", newline="\n")
    codes.write_text(codes_source(names), encoding="utf-8", newline="\n")
    print(
        "Checked: the digests, the titles of the licences and the README's sentence "
        "on DB-IP's data.\n"
        "Not checked: what geoip.dat was built from. Read config.json and "
        ".github/workflows/build.yml of v2fly/geoip at its tag before committing: "
        "another source than DB-IP Lite has other terms."
    )


if __name__ == "__main__":
    main()
