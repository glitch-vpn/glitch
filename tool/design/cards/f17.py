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
SPRING_NAME = 'пружина ζ 0.6 · ω 16'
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
    return (f'<div style="position:absolute;border-radius:999px;background:var(--accent-blue);overflow:hidden;{box}">'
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
                  f'height:40px;border-radius:999px;background:var(--accent-blue);overflow:hidden;'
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
    """One pass of tile b, Главная → Настройки, at five of its sampled instants."""
    fmt = lambda v: num(v, 1)
    at = lambda t: f'+{round((t - PASS_START) * 1000)}ms'
    near_a, near_b = narrowest(*PASS.CLOSE), narrowest(PASS.LEAD[1], PASS.OPEN[0] + SPRING_PEAK)
    flow_t, peak_t = widest(PASS.LEAD[0], PASS.TRAIL[1]), PASS_START + PASS.OPEN[0] + SPRING_PEAK
    rest, circle_a, flow, circle_b, peak = (sampled(t) for t in (PASS_START, near_a, flow_t, near_b, peak_t))
    edges = lambda s: f'L {fmt(s[2])} R {fmt(s[3])} · H {fmt(s[4])}'
    return ''.join([
        frame(*rest, f'покой · пилюля A · {edges(rest)}'),
        frame(*circle_a, f'круг на иконке A · самый узкий, {at(near_a)} · {edges(circle_a)}'),
        frame(*flow, f'перетекание · капля длиннее всего · {at(flow_t)} · {edges(flow)}'),
        frame(*circle_b, f'круг на иконке B · самый узкий, {at(near_b)} · {edges(circle_b)}'),
        frame(*peak, f'пилюля B · перелёт пружины · {at(peak_t)} · {edges(peak)}'),
    ])


def tile(caption, scene):
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">{head(caption)}'
            f'<div style="{NAV_TILE}">{scene}</div></div>')


ROWS = [
    ('подпись A', 'opacity 1 → 0', '0–100ms', 'ease-out', 'тап по вкладке B', 'новое'),
    ('раскладка', 'ширины A и B меняются одновременно: A от активной до 48, B от 48 до активной; пока капля течёт, раскладка '
     'стоит — освобождается только слот подписи A; панель меняется только на разницу подписей', '300–600ms', CURVE,
     'капля дошла до B', 'новое'),
    ('пилюля → круг', 'индикатор смыкается в круг 40×40 на иконке A, слот подписи A пустеет', '0–150ms', CURVE,
     'тап по вкладке B', 'новое'),
    ('передний край', 'от края круга A до того же края круга B', '60–300ms', CURVE, 'через 60ms после тапа', 'новое'),
    ('задний край', 'от края круга A до края круга B; отстаёт на 60ms — это и даёт перетекание', '120–360ms', CURVE,
     'через 120ms после тапа', 'новое'),
    ('перешеек', 'капля тонеет, пока растянута: H = 40 − 8·min(1, s/40), s — растяжение сверх круга (R − L − 40 на перетекании); '
     '40 в покое, 32 при растяжении от 40, по центру', '—', '—', 'пока передний край впереди', 'новое'),
    ('круг → пилюля', 'индикатор раскрывается из круга B к краям вкладки B и следит за ней, пока она растёт и сдвигается: '
     'края = lerp(круг, пилюля, p) на живой раскладке; на перелёте пружины индикатор на миг шире вкладки, подпись остаётся внутри',
     '300–≈670ms', SPRING_NAME,
     'после перетекания', 'новое'),
    ('подпись B', 'opacity 0 → 1', '320–470ms', 'ease-out', 'пока раскрывается пилюля', 'новое'),
    ('цвет иконки', 'под индикатором иконка bg, вне его fg, граница точно по индикатору; капля под средней вкладкой '
     'инвертирует её иконку на ходу', '—', '—', 'всегда', 'новое'),
    ('панель', 'ширина — сумма вкладок, панель по центру: двигаются оба её края', '—', '—', 'всегда', 'новое'),
    ('прерывание', 'новый тап перенацеливает от текущих L / R / H и раскладки', '—', '—', 'тап посреди анимации', 'новое'),
    ('reduced motion', 'без перетекания и перешейка: старая пилюля гаснет, новая проявляется, подписи crossfade, ширины прыгают',
     '150ms', 'ease-out', 'prefers-reduced-motion', 'новое'),
]


def timing_table():
    hcell = (f'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);font:500 12px/16px {TEK};letter-spacing:0.08em;'
             f'color:var(--muted-fg);text-transform:uppercase;padding-top:16px;')
    cell = 'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);'
    out = ''.join(f'<span style="{hcell}">{h}</span>' for h in ('элемент', 'что меняется', 'время', 'кривая', 'когда', 'источник'))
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
        tile('соседняя вкладка', t_flow('a')),
        tile('через вкладку', t_flow('b')),
        tile('reduced motion · только opacity', t_reduced()),
    ])
    body = (f'<div style="{GRID}">{tiles}</div>\n'
            + section('Анатомия · ×2 · Главная → Настройки', f'<div style="{GRID}">{frames()}</div>') + '\n'
            + timing_table() + '\n' + notes([
                ('Демо', 'Петли идут по кругу, чтобы движение было видно. Пилюля «Glitch: пауза» эти CSS-петли не останавливает.'),
                ('Модель', 'Один индикатор: два края и высота. В продукте экран переключается в момент тапа — '
                           'анимация лишь показывает, куда вы перешли. Ширины A и B меняются одновременно, поэтому панель '
                           'не «дышит»: она меняется только на разницу подписей. Капля течёт к неподвижной цели, '
                           'а раскладка садится вместе с раскрытием.'),
                ('Реализация', 'Flutter: один AnimationController на перетекание, SpringSimulation(SpringDescription(mass: 1, '
                               'stiffness: 256, damping: 19.2)) на раскрытие, ClipRRect для инвертированных иконок. '
                               'Расширение — то же в CSS/JS.'),
            ]))
    return card('F17', 5, 'Нижнее меню — анимация', 1440, body)
