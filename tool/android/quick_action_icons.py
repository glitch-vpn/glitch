# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# The quick settings tile's four icons and the launcher shortcut's, as vector drawables, from the vectors in
# assets/icons_src: the mask's three outlines (glitch_icon.svg's first path: the head, the nose, the visor) and the
# power sign. The numbers are K53's (design/cross-platform/cards/K53-quick-actions.jsx): a canvas of 24 with a margin
# of 2, the filled form scaled .8333, the outline's line 1.75 on the head scaled .7604, the visor and the nose
# stretched into boxes, three dots of 2.4 in place of the visor while connecting; the power sign at 32 on the adaptive
# canvas of 108.
# Run from the repository's root: python -I tool/android/quick_action_icons.py

import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'design'))
import chrome  # noqa: E402
from drawable_resources import header, number, write_drawable  # noqa: E402

ICONS = os.path.join(chrome.REPO, 'assets', 'icons_src')

LINE = 1.75
FILLED = (3.03, 2.0, 0.8333)
HEAD_LINE = (3.82, 2.875, 0.7604)
# Each outline's bounds in the source vector, and the box it is stretched into: left, top, right, bottom.
VISOR_SOURCE = (1.49, 8.4, 20.04, 13.16)
VISOR_BOX = (6, 9.2, 18, 12.9)
NOSE_SOURCE = (8.1, 16.05, 13.54, 19.94)
NOSE_BOX = (9.9, 15.4, 14.1, 18.4)
# The tile of a disguised launcher: a ring, which says nothing of the app.
RING = 'M12 5.5a6.5 6.5 0 1 1 0 13a6.5 6.5 0 1 1 0-13z'
DOTS = 'M6.4 9.9h2.4v2.4h-2.4zM10.8 9.9h2.4v2.4h-2.4zM15.2 9.9h2.4v2.4h-2.4z'
TILE_COLOUR = '#FFFFFFFF'

CREAM = '#FFFEFEF1'
SHORTCUT_CANVAS = 108
POWER_SIZE = 32

HEADER = header('tool/android/quick_action_icons.py')


def mask_outlines():
    with open(os.path.join(ICONS, 'glitch_icon.svg'), encoding='utf-8') as file:
        source = file.read()
    first = re.search(r'<path d="([^"]+)"', source).group(1)
    outlines = re.findall(r'M[^Z]*Z', first)
    if len(outlines) != 3:
        raise SystemExit('glitch_icon.svg: the first path is not the head, the nose and the visor')
    head, nose, visor = outlines
    return head, nose, visor


def power_path():
    with open(os.path.join(ICONS, 'power_settings_new.svg'), encoding='utf-8') as file:
        return re.search(r'<path d="([^"]+)"', file.read()).group(1)


def path(data, fill=TILE_COLOUR, even_odd=False):
    lines = ['<path', f'    android:fillColor="{fill}"']
    if even_odd:
        lines.append('    android:fillType="evenOdd"')
    lines.append(f'    android:pathData="{data}" />')
    return lines


def group(inner, translate_x, translate_y, scale_x, scale_y):
    return [
        '<group',
        f'    android:translateX="{number(translate_x)}"',
        f'    android:translateY="{number(translate_y)}"',
        f'    android:scaleX="{number(scale_x)}"',
        f'    android:scaleY="{number(scale_y)}">',
        *['    ' + line for line in inner],
        '</group>',
    ]


def stretched(data, source, box):
    """The outline inside [box], the way K53 stretches the visor and the nose."""
    across = (box[2] - box[0]) / (source[2] - source[0])
    down = (box[3] - box[1]) / (source[3] - source[1])
    return group(path(data), box[0] - source[0] * across, box[1] - source[1] * down, across, down)


def vector(size, viewport, body):
    return (
        HEADER
        + '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
        + f'    android:width="{size}dp"\n'
        + f'    android:height="{size}dp"\n'
        + f'    android:viewportWidth="{viewport}"\n'
        + f'    android:viewportHeight="{viewport}">\n'
        + ''.join('    ' + line + '\n' for line in body)
        + '</vector>\n')


def tile_icons():
    head, nose, visor = mask_outlines()
    left, top, scale = FILLED
    filled = group(path(head + visor + nose, even_odd=True), left, top, scale, scale)
    left, top, scale = HEAD_LINE
    line = group(
        [
            '<path',
            '    android:strokeColor="' + TILE_COLOUR + '"',
            f'    android:strokeWidth="{number(LINE / scale)}"',
            '    android:strokeLineJoin="round"',
            f'    android:pathData="{head}" />',
        ],
        left, top, scale, scale)
    nose_box = stretched(nose, NOSE_SOURCE, NOSE_BOX)
    return {
        'ic_quick_tile_filled': filled,
        'ic_quick_tile_outline': line + stretched(visor, VISOR_SOURCE, VISOR_BOX) + nose_box,
        'ic_quick_tile_dots': line + path(DOTS) + nose_box,
        'ic_quick_tile_neutral': [
            '<path',
            '    android:strokeColor="' + TILE_COLOUR + '"',
            f'    android:strokeWidth="{number(LINE)}"',
            f'    android:pathData="{RING}" />',
        ],
    }


def shortcut_foreground():
    offset = (SHORTCUT_CANVAS - POWER_SIZE) / 2
    scale = POWER_SIZE / 24
    return group(path(power_path(), fill=CREAM), offset, offset, scale, scale)


def main():
    for name, body in tile_icons().items():
        write_drawable(name, vector(24, 24, body))
    write_drawable('ic_quick_shortcut_foreground', vector(SHORTCUT_CANVAS, SHORTCUT_CANVAS, shortcut_foreground()))


if __name__ == '__main__':
    main()
