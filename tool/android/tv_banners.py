# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Each launcher alias's Android TV banner, as vector drawables Android draws at the size of the
# launcher's tile: a layer list of the flat background colour from res/values/launcher_disguise.xml
# and the mimic SVG's pictogram. The SVG's first path is its rounded tile, so that path is left out;
# the 32 canvas is drawn at the banner's height (180 of a 320x180 viewport), centred. A drop shadow
# in the SVG's filter becomes a copy of the pictogram offset sideways and painted beneath it.
# Run from the repository's root: python -I tool/android/tv_banners.py

import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'design'))
import chrome  # noqa: E402
from drawable_resources import RESOURCES, header, number, write_drawable  # noqa: E402

WIDTH, HEIGHT = 320, 180
CANVAS = 32
SCALE = HEIGHT / CANVAS
LEFT = (WIDTH - HEIGHT) / 2
MIMIC_DIR = os.path.join(chrome.DESIGN, 'assets', 'images', 'mimic')

# Banner resource, mimic SVG, colour name in values/launcher_disguise.xml.
BANNERS = [
    ('tv_banner_glitch', 'glitch-vpn', 'ic_launcher_disguise_background'),
    ('tv_banner_weather', 'fast-weather', 'ic_launcher_weather_disguise_background'),
    ('tv_banner_camera', 'easy-cam', 'ic_launcher_camera_disguise_background'),
]

HEADER = header('tool/android/tv_banners.py')


def pictogram(svg_name):
    with open(os.path.join(MIMIC_DIR, svg_name + '.svg'), encoding='utf-8') as file:
        source = file.read()
    without_tile, removed = re.subn(r'<path d="M0 7\.68[^>]*/>\s*', '', source, count=1)
    if removed != 1:
        raise SystemExit(f'{svg_name}.svg: the rounded tile path is missing')
    paths = re.findall(r'<path d="([^"]+)" fill="(#[0-9A-Fa-f]{6})"/>', without_tile)
    if not paths or without_tile.count('<path') != len(paths):
        raise SystemExit(f'{svg_name}.svg: a path VectorDrawable cannot take as is')
    unsupported = re.findall(r'<(?:circle|rect|ellipse|line|polygon|polyline|image|use|mask|clipPath)\b', without_tile)
    if unsupported:
        raise SystemExit(f'{svg_name}.svg: {unsupported[0]} has no VectorDrawable form here')
    return paths, shadows(without_tile)


def shadows(source):
    """The filter's outer drop shadows as (dx, colour), in painting order."""
    found = []
    for dx, red, green, blue in re.findall(
            r'<feOffset in="SourceAlpha" dx="(-?[\d.]+)"/>\s*'
            r'<feColorMatrix type="matrix" values="0 0 0 0 ([\d.]+) 0 0 0 0 ([\d.]+) 0 0 0 0 ([\d.]+) 0 0 0 1 0"/>',
            source):
        colour = '#' + ''.join(f'{round(float(c) * 255):02X}' for c in (red, green, blue))
        found.append((float(dx), colour))
    if source.count('<feOffset') != len(found):
        raise SystemExit('a filter step other than an outer drop shadow')
    return found


def background_colours():
    with open(os.path.join(RESOURCES, 'values', 'launcher_disguise.xml'), encoding='utf-8') as file:
        return dict(re.findall(r'<color name="(\w+)">(#[0-9A-Fa-f]{6})</color>', file.read()))


def vector(paths, layers):
    lines = [
        HEADER.rstrip('\n'),
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"',
        f'    android:width="{WIDTH}dp"',
        f'    android:height="{HEIGHT}dp"',
        f'    android:viewportWidth="{WIDTH}"',
        f'    android:viewportHeight="{HEIGHT}">',
    ]
    for dx, override in layers:
        lines += [
            '    <group',
            f'        android:translateX="{number(LEFT + dx * SCALE)}"',
            f'        android:scaleX="{number(SCALE)}"',
            f'        android:scaleY="{number(SCALE)}">',
        ]
        for data, fill in paths:
            lines += [
                '        <path',
                f'            android:fillColor="{override or fill}"',
                f'            android:pathData="{data}" />',
            ]
        lines.append('    </group>')
    lines.append('</vector>')
    return '\n'.join(lines) + '\n'


def layer_list(banner, colour_name):
    return (
        HEADER
        + '<layer-list xmlns:android="http://schemas.android.com/apk/res/android">\n'
        + f'    <item android:drawable="@color/{colour_name}" />\n'
        + f'    <item android:drawable="@drawable/{banner}_pictogram" />\n'
        + '</layer-list>\n')


def main():
    colours = background_colours()
    for banner, svg_name, colour_name in BANNERS:
        if colour_name not in colours:
            raise SystemExit(f'{colour_name} is not a colour in launcher_disguise.xml')
        paths, drop_shadows = pictogram(svg_name)
        layers = list(drop_shadows) + [(0.0, None)]
        write_drawable(banner + '_pictogram', vector(paths, layers))
        write_drawable(banner, layer_list(banner, colour_name))


if __name__ == '__main__':
    main()
