# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Compares two folders of renders, PNG by PNG under the same relative path, in RGB. With a second render of the
# base, a pixel the two base renders disagree on (art that moves between renders, rasterisation) is masked and
# counted apart. Prints per changed render the changed pixel count, their box and the largest channel difference,
# and writes a crop of each: the base, the change, and the difference amplified, with masked pixels in blue.
#   python -I tool/design/compare.py <base> <change> [--base2 <base render again>] [--grow N] [--out <crops>] [--ignore N]
# --grow widens the mask by N pixels, since two base renders of moving art do not disagree on every pixel it covers.
# Comparing in RGB matters: on an RGBA image Pillow's getbbox() reads the alpha channel alone, so two opaque
# renders of different colours compare equal.

import argparse
import os
import sys

import numpy as np
from PIL import Image

sys.dont_write_bytecode = True
Image.MAX_IMAGE_PIXELS = None

STRIP = 512
PAD = 24
CROP_SIDE = 2400
AMPLIFY = 8
MASKED = np.array([40, 90, 230], dtype=np.uint8)


def renders(folder):
    found = set()
    for root, _, names in os.walk(folder):
        for name in names:
            if name.lower().endswith('.png'):
                found.add(os.path.relpath(os.path.join(root, name), folder).replace(os.sep, '/'))
    return found


def rgb_strip(image, top, bottom):
    return np.asarray(image.crop((0, top, image.width, bottom)).convert('RGB'), dtype=np.int16)


def grown(mask, pixels):
    out = mask.copy()
    for _ in range(pixels):
        step = out.copy()
        step[1:] |= out[:-1]
        step[:-1] |= out[1:]
        step[:, 1:] |= out[:, :-1]
        step[:, :-1] |= out[:, 1:]
        out = step
    return out


def unstable_between(base, base2, top, bottom, ignore, grow):
    """The pixels of rows top..bottom the two base renders disagree on, widened by grow pixels."""
    above, below = max(0, top - grow), min(base.height, bottom + grow)
    mask = np.abs(rgb_strip(base, above, below) - rgb_strip(base2, above, below)).max(axis=2) > ignore
    return grown(mask, grow)[top - above:top - above + bottom - top]


def difference(base, change, base2, ignore, grow):
    """Returns (changed count, masked count, box or None, largest channel difference)."""
    width, height = base.size
    changed = masked = largest = 0
    box = [width, height, -1, -1]
    for top in range(0, height, STRIP):
        bottom = min(height, top + STRIP)
        a = rgb_strip(base, top, bottom)
        c = rgb_strip(change, top, bottom)
        delta = np.abs(a - c).max(axis=2)
        moved = delta > ignore
        if base2 is not None:
            unstable = unstable_between(base, base2, top, bottom, ignore, grow)
            masked += int((unstable & moved).sum())
            moved &= ~unstable
        if moved.any():
            ys, xs = np.nonzero(moved)
            changed += int(moved.sum())
            largest = max(largest, int(delta[moved].max()))
            box = [min(box[0], int(xs.min())), min(box[1], top + int(ys.min())),
                   max(box[2], int(xs.max())), max(box[3], top + int(ys.max()))]
    return changed, masked, (box if changed else None), largest


def block_max(pixels, factor):
    height, width = pixels.shape[:2]
    padded = np.zeros((-(-height // factor) * factor, -(-width // factor) * factor, 3), dtype=pixels.dtype)
    padded[:height, :width] = pixels
    return padded.reshape(padded.shape[0] // factor, factor, padded.shape[1] // factor, factor, 3).max(axis=(1, 3))


def write_crop(path, base, change, base2, box, ignore, grow):
    left, top = max(0, box[0] - PAD), max(0, box[1] - PAD)
    right, bottom = min(base.width, box[2] + 1 + PAD), min(base.height, box[3] + 1 + PAD)
    region = (left, top, right, bottom)
    a = np.asarray(base.crop(region).convert('RGB'), dtype=np.int16)
    c = np.asarray(change.crop(region).convert('RGB'), dtype=np.int16)
    delta = np.abs(a - c)
    moved = delta.max(axis=2) > ignore
    amplified = np.zeros_like(a, dtype=np.uint8)
    if base2 is not None:
        unstable = unstable_between(base, base2, top, bottom, ignore, grow)[:, left:right]
        amplified[moved & unstable] = MASKED
        moved &= ~unstable
    amplified[moved] = np.clip(np.maximum(delta[moved] * AMPLIFY, 64), 0, 255).astype(np.uint8)
    factor = max(1, -(-max(right - left, bottom - top) // CROP_SIDE))
    panels = [a.astype(np.uint8), c.astype(np.uint8)]
    if factor > 1:
        panels = [np.asarray(Image.fromarray(p).reduce(factor)) for p in panels]
        amplified = block_max(amplified, factor)
    gap = np.full((panels[0].shape[0], 8, 3), 128, dtype=np.uint8)
    Image.fromarray(np.hstack([panels[0], gap, panels[1], gap, amplified])).save(path)
    return factor


def main():
    parser = argparse.ArgumentParser(description='Compare two folders of renders in RGB.')
    parser.add_argument('base')
    parser.add_argument('change')
    parser.add_argument('--base2', help='a second render of the base; pixels the two base renders disagree on are masked')
    parser.add_argument('--grow', type=int, default=0, help='widen the mask by this many pixels')
    parser.add_argument('--out', help='folder for the crops of what changed')
    parser.add_argument('--ignore', type=int, default=0, help='a channel difference up to this counts as equal')
    args = parser.parse_args()

    base_set, change_set = renders(args.base), renders(args.change)
    lines = ['only in base: %s' % p for p in sorted(base_set - change_set)]
    lines += ['only in change: %s' % p for p in sorted(change_set - base_set)]
    same = changed = 0
    for name in sorted(base_set & change_set):
        base = Image.open(os.path.join(args.base, name))
        change = Image.open(os.path.join(args.change, name))
        base2 = None
        if args.base2:
            second = os.path.join(args.base2, name)
            if not os.path.isfile(second):
                lines.append('%s: missing in base2' % name)
            else:
                base2 = Image.open(second)
                if base2.size != base.size:
                    lines.append('%s: base renders differ in size %s %s' % (name, base.size, base2.size))
                    base2 = None
        if base.size != change.size:
            lines.append('%s: size %dx%d -> %dx%d' % (name, *base.size, *change.size))
            changed += 1
            continue
        count, masked, box, largest = difference(base, change, base2, args.ignore, args.grow)
        if not count:
            same += 1
            continue
        changed += 1
        line = '%s: %d px in (%d,%d)-(%d,%d), max %d, masked %d' % (name, count, *box, largest, masked)
        if args.out:
            crop = os.path.normpath(os.path.join(args.out, name))
            os.makedirs(os.path.dirname(crop), exist_ok=True)
            factor = write_crop(crop, base, change, base2, box, args.ignore, args.grow)
            line += ', crop %s%s' % (crop, ' (1/%d)' % factor if factor > 1 else '')
        lines.append(line)
    print('same %d, changed %d, only in base %d, only in change %d'
          % (same, changed, len(base_set - change_set), len(change_set - base_set)))
    print('\n'.join(lines))


if __name__ == '__main__':
    main()
