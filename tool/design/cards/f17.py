# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from keyframes import (NAV_ICON_ITEM, NAV_ICONS, NAV_LOOPS, NAV_TABS, NAV_TEXT, SPRING_PEAK, bar_width, lefts,
                       nav_active, nav_loop, num)

SCALE = 2
TILE_W, TILE_H = 680, 208
CENTER_X, CENTER_Y = TILE_W // 2, 96
NAV_TILE = f'position:relative;width:{TILE_W}px;height:{TILE_H}px;border-radius:8px;background:var(--bg);overflow:hidden;'
GRID = f'display:grid;grid-template-columns:repeat(2,{TILE_W}px);gap:16px 24px;'
CURVE = 'cubic-bezier(.32,.72,0,1)'
SPRING_NAME = 'spring ζ 0.6 · ω 16'
LABEL = "font:500 12px/16px 'Tektur',sans-serif;white-space:nowrap;flex-shrink:0;"
ROW = 'height:56px;display:flex;gap:12px;padding:8px;align-items:center;width:max-content;'
BAR = ('position:absolute;left:0;top:-28px;transform:translateX(-50%);width:max-content;height:56px;border-radius:999px;'
       'background:var(--bg);box-shadow:inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv);'
       'display:flex;gap:12px;padding:8px;align-items:center;')
PASS = NAV_LOOPS['b']
PASS_START = PASS.passes[0][0]


def anim(name):
    return f'animation:{nav_loop(name)};'


def item(tab, color, width, label):
    return (f'<div style="height:40px;min-width:40px;border-radius:999px;display:flex;gap:8px;padding:0 12px;align-items:center;'
            f'overflow:hidden;flex-shrink:0;{width}">'
            f'<glitch-icon name="{NAV_ICONS[tab]}" size="24" style="color:{color};flex-shrink:0;"></glitch-icon>'
            f'<span style="{LABEL}color:{color};{label}">{NAV_TEXT[tab]}</span></div>')


def row(color, widths, labels):
    return ''.join(item(tab, color, widths[tab], labels[tab]) for tab in NAV_TABS)


def anchor(inner):
    """The tile's centre, scaled ×2: the bar hangs centred on it, so both bar ends move as the items do."""
    return (f'<div style="position:absolute;left:{CENTER_X}px;top:{CENTER_Y}px;width:0;height:0;'
            f'transform:scale({SCALE});transform-origin:0 0;">{inner}</div>')


def indicator(box, copy, inverted):
    """The one blue shape; inside it the row again in --bg, held still against the bar by the opposite offset.

    The offset animates left/top, not transform, so it runs on the main thread with the shape's own size.
    """
    return (f'<div style="position:absolute;border-radius:999px;background:var(--accent-blue-fg);overflow:hidden;{box}">'
            f'<div style="position:absolute;{ROW}{copy}">{inverted}</div></div>')


def geometry(left, right, height):
    top = (56 - height) / 2
    return (f'left:{num(left)}px;top:{num(top)}px;width:{num(right - left)}px;height:{num(height)}px;',
            f'left:{num(-left)}px;top:{num(-top)}px;')


def bar(widths, labels, box, copy):
    """Labels are drawn only in the inverted row, so a label shows only where the indicator is."""
    hidden = {tab: 'opacity:0;' for tab in NAV_TABS}
    return (f'<div style="{BAR}">{row("var(--fg)", widths, hidden)}'
            f'{indicator(box, copy, row("var(--bg)", widths, labels))}</div>')


def t_flow(tile):
    loop, prefix = NAV_LOOPS[tile], f'ct-n-{tile}'
    moving = {tab: bool(loop.width[tab].moves) for tab in NAV_TABS}
    widths = {tab: f'width:{num(loop.width[tab].start)}px;' + (anim(f'{prefix}-w-{tab}') if moving[tab] else '') for tab in NAV_TABS}
    labels = {tab: f'opacity:{num(loop.label[tab].start)};' + (anim(f'{prefix}-l-{tab}') if moving[tab] else '') for tab in NAV_TABS}
    box, copy = geometry(*loop.indicator(0))
    return anchor(bar(widths, labels, box + anim(f'{prefix}-ind'), copy + anim(f'{prefix}-copy')))


def pose(active):
    return {tab: nav_active(tab) if tab == active else NAV_ICON_ITEM for tab in NAV_TABS}


def t_reduced():
    """Widths jump at the tap; each tab's pill, with its own row inside, crossfades in its own layout."""
    start = pose('home')
    widths = {tab: f'width:{num(start[tab])}px;' + (anim(f'ct-n-c-w-{tab}') if tab in ('home', 'servers') else '') for tab in NAV_TABS}
    hidden = {tab: 'opacity:0;' for tab in NAV_TABS}
    pills = ''
    for tab in ('home', 'servers'):
        layout = pose(tab)
        left = lefts(layout)[tab]
        shown = {other: f'opacity:{1 if other == tab else 0};' for other in NAV_TABS}
        static = {other: f'width:{num(layout[other])}px;' for other in NAV_TABS}
        pills += (f'<div style="position:absolute;left:{num(-bar_width(layout) / 2 + left)}px;top:-20px;width:{num(layout[tab])}px;'
                  f'height:40px;border-radius:999px;background:var(--accent-blue-fg);overflow:hidden;'
                  f'opacity:{1 if tab == "home" else 0};{anim(f"ct-n-c-pill-{tab}")}">'
                  f'<div style="position:absolute;left:0;top:0;{ROW}transform:translate({num(-left)}px,-8px);">'
                  f'{row("var(--bg)", static, shown)}</div></div>')
    return anchor(f'<div style="{BAR}">{row("var(--fg)", widths, hidden)}</div>{pills}')


def guide(x):
    return (f'<div style="position:absolute;left:{num(x)}px;top:{CENTER_Y - SCALE * 28 - 12}px;height:{SCALE * 56 + 24}px;'
            f'border-left:1px dashed var(--accent-blue);"></div>')


def frame(widths, labels, left, right, height, caption):
    static_w = {tab: f'width:{num(widths[tab])}px;' for tab in NAV_TABS}
    static_l = {tab: f'opacity:{num(labels[tab])};' for tab in NAV_TABS}
    origin = CENTER_X - SCALE * bar_width(widths) / 2
    box, copy = geometry(left, right, height)
    scene = anchor(bar(static_w, static_l, box, copy)) + guide(origin + SCALE * left) + guide(origin + SCALE * right - 1)
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">'
            f'<div style="{NAV_TILE}">{scene}</div>'
            f'<span style="font:400 12px/16px {MONO};color:var(--fg);">{caption}</span></div>')


def sampled(t):
    return PASS.widths(t), {tab: PASS.label[tab].at(t) for tab in NAV_TABS}, *PASS.indicator(t)


def narrowest(after, before):
    """The keyframe stop of the first pass, between two offsets from its tap, where the indicator is narrowest."""
    stops = sorted({round(t, 6) for t in PASS.times() if PASS_START + after <= t <= PASS_START + before})
    return min(stops, key=lambda t: PASS.indicator(t)[1] - PASS.indicator(t)[0])


def widest(after, before):
    """The keyframe stop of the first pass, between two offsets from its tap, where the drop is longest."""
    stops = sorted({round(t, 6) for t in PASS.times() if PASS_START + after <= t <= PASS_START + before})
    return max(stops, key=lambda t: PASS.indicator(t)[1] - PASS.indicator(t)[0])


def frames():
    """One pass of tile b, Home → Settings, at five of its sampled instants."""
    fmt = lambda v: num(v, 1)
    at = lambda t: f'+{round((t - PASS_START) * 1000)}ms'
    near_a, near_b = narrowest(*PASS.CLOSE), narrowest(PASS.LEAD[1], PASS.OPEN[0] + SPRING_PEAK)
    flow_t, peak_t = widest(PASS.LEAD[0], PASS.TRAIL[1]), PASS_START + PASS.OPEN[0] + SPRING_PEAK
    rest, circle_a, flow, circle_b, peak = (sampled(t) for t in (PASS_START, near_a, flow_t, near_b, peak_t))
    edges = lambda s: f'L {fmt(s[2])} R {fmt(s[3])} · H {fmt(s[4])}'
    return ''.join([
        frame(*rest, f'rest · pill A · {edges(rest)}'),
        frame(*circle_a, f'circle on icon A · narrowest, {at(near_a)} · {edges(circle_a)}'),
        frame(*flow, f'flow · the drop is longest · {at(flow_t)} · {edges(flow)}'),
        frame(*circle_b, f'circle on icon B · narrowest, {at(near_b)} · {edges(circle_b)}'),
        frame(*peak, f'pill B · spring overshoot · {at(peak_t)} · {edges(peak)}'),
    ])


def tile(caption, scene):
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">{head(caption)}'
            f'<div style="{NAV_TILE}">{scene}</div></div>')


ROWS = [
    ('label A', 'opacity 1 → 0', '0–100ms', 'ease-out', 'a tap on tab B', 'new'),
    ('layout', 'the widths of A and B change together: A from active down to 48, B from 48 up to active; while the drop flows, the layout '
     'holds — only label A’s slot is freed; the bar changes only by the difference of the labels', '300–600ms', CURVE,
     'the drop has reached B', 'new'),
    ('pill → circle', 'the indicator closes into a 40×40 circle on icon A, and label A’s slot empties', '0–150ms', CURVE,
     'a tap on tab B', 'new'),
    ('leading edge', 'from the edge of circle A to the same edge of circle B', '60–300ms', CURVE, '60ms after the tap', 'new'),
    ('trailing edge', 'from the edge of circle A to the edge of circle B; it lags by 60ms — that lag is the flow', '120–360ms', CURVE,
     '120ms after the tap', 'new'),
    ('neck', 'the drop thins while it is stretched: H = 40 − 8·min(1, s/40), where s is the stretch past the circle (R − L − 40 during the flow); '
     '40 at rest, 32 once the stretch reaches 40, centred', '—', '—', 'while the leading edge is ahead', 'new'),
    ('circle → pill', 'the indicator opens from circle B out to the edges of tab B and follows the tab as it grows and shifts: '
     'the edges are lerp(circle, pill, p) on the live layout; on the spring overshoot the indicator is briefly wider than the tab, and the label stays inside',
     '300–≈670ms', SPRING_NAME,
     'after the flow', 'new'),
    ('label B', 'opacity 0 → 1', '320–470ms', 'ease-out', 'while the pill opens', 'new'),
    ('icon color', 'under the indicator the icon is bg, outside it the icon is fg, and the boundary sits exactly on the indicator; a drop under the middle tab '
     'inverts that icon as it passes', '—', '—', 'always', 'new'),
    ('bar', 'the width is the sum of the tabs, and the bar is centred: both of its edges move', '—', '—', 'always', 'new'),
    ('interrupt', 'a new tap retargets from the current L, R, H and layout', '—', '—', 'a tap mid-animation', 'new'),
    ('reduced motion', 'no flow and no neck: the old pill fades out, the new one fades in, the labels crossfade, and the widths jump',
     '150ms', 'ease-out', 'prefers-reduced-motion', 'new'),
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


def build():
    tiles = ''.join([
        tile('the next tab', t_flow('a')),
        tile('across a tab', t_flow('b')),
        tile('reduced motion · opacity only', t_reduced()),
    ])
    body = (f'<div style="{GRID}">{tiles}</div>\n'
            + section('Anatomy · ×2 · Home → Settings', f'<div style="{GRID}">{frames()}</div>') + '\n'
            + timing_table() + '\n' + notes([
                ('Demo', 'The loops run in a circle so the motion stays visible. The “Glitch: pause” pill does not stop these CSS loops.'),
                ('Model', 'One indicator: two edges and a height. In the product the screen switches at the tap — '
                           'the animation only shows where you went. The widths of A and B change together, so the bar '
                           'does not breathe: it changes only by the difference of the labels. The drop flows toward a still target, '
                           'and the layout settles as the pill opens.'),
                ('Implementation', 'Flutter: one AnimationController for the flow, SpringSimulation(SpringDescription(mass: 1, '
                               'stiffness: 256, damping: 19.2)) for the opening, ClipRRect for the inverted icons. '
                               'The extension does the same in CSS and JS.'),
            ]))
    return card(1440, body)
