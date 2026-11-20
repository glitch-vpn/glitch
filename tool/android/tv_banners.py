# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Each launcher alias's Android TV banner, 320x180. The mimic SVG's first path is its
# rounded tile, so that path is left out and the pictogram is centred on the flat
# background colour from res/values/launcher_disguise.xml. The SVG's 32 canvas is
# drawn at the banner's height.
# Run from the repository's root: python -I tool/android/tv_banners.py

import os
import re
import struct
import sys
import tempfile

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'design'))
import chrome  # noqa: E402

WIDTH, HEIGHT = 320, 180
RESOURCES = os.path.join(chrome.REPO, 'android', 'app', 'src', 'main', 'res')
MIMIC_DIR = os.path.join(chrome.DESIGN, 'assets', 'images', 'mimic')

# Banner resource, mimic SVG, colour name in values/launcher_disguise.xml.
BANNERS = [
    ('tv_banner_glitch', 'glitch-vpn', 'ic_launcher_disguise_background'),
    ('tv_banner_weather', 'fast-weather', 'ic_launcher_weather_disguise_background'),
    ('tv_banner_camera', 'easy-cam', 'ic_launcher_camera_disguise_background'),
]


def background_colours():
    with open(os.path.join(RESOURCES, 'values', 'launcher_disguise.xml'), encoding='utf-8') as file:
        return dict(re.findall(r'<color name="(\w+)">(#[0-9A-Fa-f]{6})</color>', file.read()))


def pictogram(svg_name):
    with open(os.path.join(MIMIC_DIR, svg_name + '.svg'), encoding='utf-8') as file:
        source = file.read()
    without_tile, removed = re.subn(r'<path d="M0 7\.68[^>]*/>\s*', '', source, count=1)
    if removed != 1:
        raise SystemExit(f'{svg_name}.svg: the rounded tile path is missing')
    return without_tile


def png_size(path):
    with open(path, 'rb') as file:
        header = file.read(24)
    if header[:8] != b'\x89PNG\r\n\x1a\n':
        raise SystemExit(f'{path}: not a PNG')
    return struct.unpack('>II', header[16:24])


def render(banner, svg_name, background, scratch):
    page = os.path.join(scratch, banner + '.html')
    left = (WIDTH - HEIGHT) // 2
    with open(page, 'w', encoding='utf-8', newline='\n') as file:
        file.write(
            '<!doctype html><meta charset="utf-8"><style>'
            f'html,body{{margin:0;width:{WIDTH}px;height:{HEIGHT}px;overflow:hidden;'
            f'background:{background}}}'
            f'svg{{position:absolute;left:{left}px;top:0;width:{HEIGHT}px;height:{HEIGHT}px;'
            'display:block}}</style>'
            + pictogram(svg_name))
    png_path = os.path.join(RESOURCES, 'drawable-nodpi', banner + '.png')
    if os.path.isfile(png_path):
        os.remove(png_path)
    # Chrome takes this colour as AARRGGBB.
    result = chrome.run_headless(
        ['--hide-scrollbars', '--force-device-scale-factor=1',
         '--default-background-color=FF' + background[1:],
         f'--window-size={WIDTH},{HEIGHT}',
         '--screenshot=' + png_path, chrome.file_url(page)],
        timeout=60)
    if not os.path.isfile(png_path):
        raise SystemExit(f'{banner}: Chrome wrote no image\n{result.stderr.decode(errors="replace")}')
    size = png_size(png_path)
    if size != (WIDTH, HEIGHT):
        raise SystemExit(f'{banner}: rendered {size[0]}x{size[1]}, not {WIDTH}x{HEIGHT}')
    print(png_path)


def main():
    colours = background_colours()
    with tempfile.TemporaryDirectory() as scratch:
        for banner, svg_name, colour_name in BANNERS:
            background = colours.get(colour_name)
            if background is None:
                raise SystemExit(f'{colour_name} is not a colour in launcher_disguise.xml')
            render(banner, svg_name, background, scratch)


if __name__ == '__main__':
    main()
