# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from f14 import TILE, tile
from keyframes import (KNOB_OFF_RIGHT, KNOB_ON_LEFT, PRESSED_OFF_RIGHT, PRESSED_ON_LEFT, SPRING, SPRING_PEAK, SPRING_SPAN, SWITCH,
                       TOGGLE_END, TOGGLE_H, TOGGLE_INSET, TOGGLE_KNOB, TOGGLE_PRESSED, TOGGLE_START, TOGGLE_TRAVEL, TOGGLE_W,
                       TRACK, knob_clip, loop, num, spring_progress)

RING = 'box-shadow:inset 0 0 0 1px var(--muted-fg);'
SCALE = 4
TILE_W, TILE_H = 240, 152
FRAME_W = 200
ORIGIN_X = (TILE_W - TOGGLE_W * SCALE) // 2
ORIGIN_Y = (TILE_H - TOGGLE_H * SCALE) // 2
CURVE = 'cubic-bezier(.32,.72,0,1)'
SPRING_NAME = 'spring ζ 0.6 · ω 16'
SPRING_TIME = '≈370ms'

OFF_CENTER = TOGGLE_START + TOGGLE_KNOB // 2
ON_CENTER = KNOB_ON_LEFT + TOGGLE_KNOB // 2
PINNED_PROGRESS = (TOGGLE_END - PRESSED_OFF_RIGHT) / TOGGLE_TRAVEL
PINNED_LEFT = TOGGLE_START + TOGGLE_TRAVEL * PINNED_PROGRESS
PEAK_LEFT = TOGGLE_START + TOGGLE_TRAVEL * spring_progress(SPRING_PEAK)

CIRCLE = f'{TOGGLE_KNOB}×{TOGGLE_KNOB}'
PILL = f'{TOGGLE_PRESSED}×{TOGGLE_KNOB}'
SQUEEZED = f'≈{num(TOGGLE_END - PEAK_LEFT, 1)}×{TOGGLE_KNOB}'
SWITCH_LEFT = f'{TOGGLE_START} + {TOGGLE_TRAVEL}·p'
SWITCH_RIGHT = f'min(R₀ + {TOGGLE_TRAVEL}·p, {TOGGLE_END})'


def anim(name):
    return f'animation:{loop(name)};'


def knob(left=TOGGLE_START, right=KNOB_OFF_RIGHT, extra='', on=''):
    """The off knob, muted-fg, under the on knob's bg; `on` is the style tail of the bg layer."""
    return (f'<div style="position:absolute;left:{TOGGLE_START}px;top:{TOGGLE_INSET}px;width:{TOGGLE_END - TOGGLE_START}px;'
            f'height:{TOGGLE_KNOB}px;{knob_clip(left, right)};background:var(--muted-fg);{extra}">'
            f'<div style="position:absolute;inset:0;border-radius:999px;background:var(--bg);{on}"></div></div>')


def toggler(inner, on='', box_w=TILE_W):
    """The F3 toggler drawn at ×SCALE in the middle of a tile: the off ring under the on fg track; `on` is the track's style tail."""
    return (f'<div style="position:absolute;left:{(box_w - TOGGLE_W) // 2}px;top:{(TILE_H - TOGGLE_H) // 2}px;'
            f'width:{TOGGLE_W}px;height:{TOGGLE_H}px;transform:scale({SCALE});">'
            f'<div style="position:absolute;inset:0;border-radius:999px;{RING}"></div>'
            f'<div style="position:absolute;inset:0;border-radius:999px;background:var(--fg);{on}"></div>'
            f'{inner}</div>')


def finger(edge_center, animation):
    x = ORIGIN_X + edge_center * SCALE
    return (f'<div style="position:absolute;left:{x}px;top:{TILE_H // 2}px;width:16px;height:16px;margin:-8px 0 0 -8px;'
            f'border-radius:999px;background:var(--fg);opacity:0;{anim(animation)}"></div>')


def t_click():
    on = 'opacity:0;' + anim('ct-t-track')
    return (toggler(knob(extra=anim('ct-t-a-knob'), on=on), on)
            + finger(OFF_CENTER, 'ct-t-a-finger-off') + finger(ON_CENTER, 'ct-t-a-finger-on'))


def t_cancel():
    return toggler(knob(extra=anim('ct-t-b-knob'), on='opacity:0;'), 'opacity:0;') + finger(OFF_CENTER, 'ct-t-b-finger')


def t_code():
    on = 'opacity:0;' + anim('ct-t-track')
    return toggler(knob(extra=anim('ct-t-c-knob'), on=on), on)


def t_reduced():
    return toggler(knob(extra=anim('ct-t-d-off'), on='opacity:0;') + knob(KNOB_ON_LEFT, TOGGLE_END, extra='opacity:0;' + anim('ct-t-d-on')),
                   'opacity:0;' + anim('ct-t-d-track'))


def guide(edge, right):
    x = (FRAME_W - TOGGLE_W * SCALE) // 2 + edge * SCALE - (1 if right else 0)
    return (f'<div style="position:absolute;left:{num(x)}px;top:{ORIGIN_Y - 16}px;height:{TOGGLE_H * SCALE + 32}px;'
            f'border-left:1px dashed var(--accent-blue);"></div>')


def frame(left, right, on_share, caption):
    on = f'opacity:{num(on_share)};'
    scene = toggler(knob(left, right, on=on), on, FRAME_W) + guide(left, False) + guide(right, True)
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">'
            f'<div style="{TILE.replace(f"width:{TILE_W}px", f"width:{FRAME_W}px")}">{scene}</div>'
            f'<span style="font:400 12px/16px {MONO};color:var(--fg);">{caption}</span></div>')


def frames():
    """Instants of tile a's switch: the leading edge reaching the track end, then the spring's peak."""
    pinned = SPRING.first_share(PINNED_PROGRESS) * SPRING_SPAN
    return ''.join([
        frame(TOGGLE_START, KNOB_OFF_RIGHT, 0, f'rest · {CIRCLE} · L {TOGGLE_START} R {KNOB_OFF_RIGHT}'),
        frame(TOGGLE_START, PRESSED_OFF_RIGHT, 0, f'press · pill {PILL} · L {TOGGLE_START} R {PRESSED_OFF_RIGHT}'),
        frame(PINNED_LEFT, TOGGLE_END, TRACK.at(SWITCH + pinned),
              f'switch · leading edge has hit · L {num(PINNED_LEFT)} R {TOGGLE_END}'),
        frame(PEAK_LEFT, TOGGLE_END, TRACK.at(SWITCH + SPRING_PEAK), f'bounce · {SQUEEZED} · L {num(PEAK_LEFT, 1)} R {TOGGLE_END}'),
        frame(KNOB_ON_LEFT, TOGGLE_END, 1, f'rest · {CIRCLE} · L {KNOB_ON_LEFT} R {TOGGLE_END}'),
    ])


ROWS = [
    ('press', f'circle {CIRCLE} → pill {PILL}, held to its own edge: off — R {KNOB_OFF_RIGHT} → {PRESSED_OFF_RIGHT}, '
              f'on — L {KNOB_ON_LEFT} → {PRESSED_ON_LEFT}', '150ms', CURVE,
     'pointerdown on the toggler or on its settings row; keydown Space', 'new'),
    ('hold', 'the pill stays while the press lasts', '—', '—', 'the finger or the key is still down', 'new'),
    ('switch', f'the trailing edge travels all {TOGGLE_TRAVEL}, the leading edge goes to the end of the track and stays: the track squeezes the circle '
               f'back into a circle. off → on: L = {SWITCH_LEFT}, R = {SWITCH_RIGHT}, R₀ is the leading edge on release '
               f'({PRESSED_OFF_RIGHT} after a full press); on → off is the mirror. p is progress along the curve; the spring overshoot '
               f'hits the end of the track — the circle squeezes to {SQUEEZED} for a moment and returns',
     SPRING_TIME, SPRING_NAME, 'released over the toggler; keyup Space', 'new'),
    ('color', 'off — track with no fill, 1px muted-fg stroke, muted-fg circle; on — fg track, bg circle; crossfade by opacity',
     '200ms', CURVE, 'together with the switch', 'new'),
    ('cancel', 'pill → circle in place, the value does not change', SPRING_TIME, SPRING_NAME, 'the pointer left the toggler before release', 'new'),
    ('from code', 'the circle travels with no press stretch; at the end, the same bounce off the track’s edge', SPRING_TIME, SPRING_NAME, 'sync, a settings reset: there was no press', 'new'),
    ('interrupt', 'a new press starts from the current shape and position', '—', '—', 'pressed again mid-switch', 'new'),
    ('hover', 'one step, up to strong-muted: off — the stroke and the circle, on — the track', '200ms', 'ease', 'as F1', 'new'),
    ('reduced motion', 'no stretch and no travel: the circle crossfades from the old edge to the new, and the color crossfades', '150ms', 'ease-out',
     'prefers-reduced-motion, as F14', 'new'),
]


def timing_table():
    hcell = (f'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);font:500 12px/16px {TEK};letter-spacing:0.08em;'
             f'color:var(--muted-fg);text-transform:uppercase;padding-top:16px;')
    cell = 'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);'
    out = ''.join(f'<span style="{hcell}">{h}</span>' for h in ('element', 'what changes', 'time', 'curve', 'when', 'source'))
    for element, what, time, curve, when, source in ROWS:
        out += (f'<span style="{cell}font:400 12px/16px {MONO};color:var(--fg);">{element}</span>'
                f'<span style="{cell}font:400 12px/16px {FIRA};color:var(--strong-muted);">{what}</span>'
                f'<span style="{cell}font:400 12px/16px {MONO};color:var(--strong-muted);">{time}</span>'
                f'<span style="{cell}font:400 12px/16px {MONO};color:var(--strong-muted);">{curve}</span>'
                f'<span style="{cell}font:400 12px/16px {FIRA};color:var(--strong-muted);">{when}</span>'
                f'<span style="{cell}font:400 12px/16px {FIRA};color:var(--strong-muted);">{source}</span>')
    return (f'<div style="display:grid;grid-template-columns:120px 1.6fr 96px 1.2fr 1.2fr 160px;border-top:1px solid var(--surface3);">'
            f'{out}</div>')


GRID = 'display:grid;grid-template-columns:repeat(4,240px);gap:16px 24px;'


def build():
    tiles = ''.join([
        tile('click · off → on → off', t_click()),
        tile('press and cancel', t_cancel()),
        tile('change from code · no press', t_code()),
        tile('reduced motion · opacity only', t_reduced()),
    ])
    strip = f'display:grid;grid-template-columns:repeat(5,{FRAME_W}px);gap:16px;'
    body = (f'<div style="{GRID}">{tiles}</div>\n'
            + section(f'Anatomy · ×{SCALE}', f'<div style="{strip}">{frames()}</div>') + '\n'
            + timing_table() + '\n' + notes([
                ('Demo', 'The loops run in a circle so the motion stays visible. In the product each motion is one pass on an event. '
                         'The “Glitch: pause” pill does not stop these CSS loops — the same as the F11 and F14 loops.'),
                ('Shape', 'border-radius: 999px — the same shape as the track, as on iOS: a circle at rest, a pill while stretched. '
                          'One property, the width, with no jump between shapes. A press stretches the circle by a third. '
                          f'The squeeze on the spring overshoot, {SQUEEZED}, is the only moment the circle is narrower than its height.'),
                ('Implementation', f'The circle is two edges, L and R, from the left edge of the track: inset {TOGGLE_INSET}, travel {TOGGLE_TRAVEL}. '
                               f'On a switch L = {SWITCH_LEFT} and R = {SWITCH_RIGHT}; on → off is the mirror. '
                               'p is a decaying spring, ζ 0.6, ω 16: p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), '
                               'ω_d = ω·√(1−ζ²) = 12.8. In Flutter, SpringDescription(mass: 1, stiffness: 256, damping: 19.2). '
                               'A short tap is released before the press ends: '
                               f'R₀ &lt; {PRESSED_OFF_RIGHT}, the pill is shorter, and the motion stays continuous.'),
            ]))
    return card(1120, body)
