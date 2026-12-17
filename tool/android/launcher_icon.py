# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# The Android launcher icon of Glitch, drawn from the mimic SVG's pictogram (design/assets/images/mimic/glitch-vpn.svg).
# Android 8 and later take the adaptive icon's foreground as a vector drawable: the pink and the blue copy of the
# mask, each whole, and the cream mask laid over them, so the coloured edges are the shapes' own and nothing shows
# between them and the mask. The 32 canvas occupies 72 of the adaptive icon's 108 dp. Android 7 takes a
# PNG of the whole icon at each density, drawn here from the same outline as the Windows icon, and so does the
# choice of an icon in Settings.
# Run from the repository's root: python -I tool/android/launcher_icon.py

import os
import re
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', 'icons'))
import tv_banners  # noqa: E402
from app_icon import Frame, raster  # noqa: E402
from mask_icon import Mask, straight_edges  # noqa: E402

VIEWPORT = 108
CANVAS = 32
VISIBLE = 72
SCALE = VISIBLE / CANVAS
OFFSET = (VIEWPORT - VISIBLE) / 2
RES = tv_banners.RESOURCES
# Mipmap folder and the icon's side in pixels at that density.
DENSITIES = [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]
FOREGROUND = os.path.join(RES, 'drawable', 'ic_launcher_disguise_foreground.xml')
# The picture of the icon among the ones Settings offers, and its side in pixels.
SETTINGS_PICTURE = os.path.join('assets', 'images', 'mimic', 'glitch-vpn.png')
SETTINGS_SIDE = 192


def foreground(paths, drop_shadows):
    lines = [
        tv_banners.HEADER.replace('tv_banners.py', 'launcher_icon.py').rstrip('\n'),
        '<vector xmlns:android="http://schemas.android.com/apk/res/android"',
        f'    android:width="{VIEWPORT}dp"',
        f'    android:height="{VIEWPORT}dp"',
        f'    android:viewportWidth="{VIEWPORT}"',
        f'    android:viewportHeight="{VIEWPORT}">',
    ]
    for dx, override in list(drop_shadows) + [(0.0, None)]:
        lines += [
            '    <group',
            f'        android:translateX="{tv_banners.number(OFFSET + dx * SCALE)}"',
            f'        android:translateY="{tv_banners.number(OFFSET)}"',
            f'        android:scaleX="{tv_banners.number(SCALE)}"',
            f'        android:scaleY="{tv_banners.number(SCALE)}">',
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


def mask_of(paths):
    """The pictogram's head, as the rasteriser's mask, and its box in the 32 canvas."""
    data = next(data for data, fill in paths if fill.upper() == '#FEFEF1')
    mask = Mask(data)
    points = [point for edge in straight_edges(data)[0] for point in edge]
    top = min(point.imag for point in points)
    return mask, top


def picture(mask, top, side, edge):
    unit = side / CANVAS
    return raster(side, Frame(mask.height * unit, top * unit, edge * unit), mask)


def main():
    paths, drop_shadows = tv_banners.pictogram('glitch-vpn')
    with open(FOREGROUND, 'w', encoding='utf-8', newline='\n') as file:
        file.write(foreground(paths, drop_shadows))
    print(FOREGROUND)
    mask, top = mask_of(paths)
    edge = abs(drop_shadows[0][0])
    pictures = [(os.path.join(RES, f'mipmap-{density}', 'ic_launcher.png'), side) for density, side in DENSITIES]
    for path, side in [*pictures, (SETTINGS_PICTURE, SETTINGS_SIDE)]:
        with open(path, 'wb') as file:
            file.write(picture(mask, top, side, edge))
        print(path)


if __name__ == '__main__':
    main()
