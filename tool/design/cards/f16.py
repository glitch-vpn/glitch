# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from f14 import TILE, tile
from keyframes import SPRING, SPRING_PEAK, SPRING_SPAN, SWITCH, TRACK, loop, num, spring_progress

STRIPES = 'linear-gradient(to bottom,var(--brand-blue) 0 33.4%,var(--brand-green) 33.4% 66.7%,var(--brand-pink) 66.7% 100%)'
RING = 'box-shadow:inset 0 0 0 1px var(--muted-fg);'
SCALE = 3
TOGGLE_W, TOGGLE_H = 48, 24
TILE_W, TILE_H = 240, 152
FRAME_W = 200
ORIGIN_X = (TILE_W - TOGGLE_W * SCALE) // 2
ORIGIN_Y = (TILE_H - TOGGLE_H * SCALE) // 2
CURVE = 'cubic-bezier(.32,.72,0,1)'
SPRING_NAME = 'пружина ζ 0.6 · ω 16'
SPRING_TIME = '≈370ms'


def anim(name):
    return f'animation:{loop(name)};'


def knob(left=0, width=24, extra=''):
    return (f'<div style="position:absolute;left:{left}px;top:0;width:{width}px;height:24px;border-radius:999px;'
            f'background:var(--bg);{RING}{extra}"></div>')


def toggler(inner, stripes='', box_w=TILE_W):
    """The F3 toggler drawn at ×3 in the middle of a tile; stripes is the style tail of the on-fill layer."""
    return (f'<div style="position:absolute;left:{(box_w - TOGGLE_W) // 2}px;top:{(TILE_H - TOGGLE_H) // 2}px;'
            f'width:{TOGGLE_W}px;height:{TOGGLE_H}px;transform:scale({SCALE});">'
            f'<div style="position:absolute;inset:0;border-radius:999px;background:var(--border);{RING}"></div>'
            f'<div style="position:absolute;inset:0;border-radius:999px;background:{STRIPES};{RING}{stripes}"></div>'
            f'{inner}</div>')


def finger(edge_center, animation):
    x = ORIGIN_X + edge_center * SCALE
    return (f'<div style="position:absolute;left:{x}px;top:{TILE_H // 2}px;width:16px;height:16px;margin:-8px 0 0 -8px;'
            f'border-radius:999px;background:var(--fg);opacity:0;{anim(animation)}"></div>')


def t_click():
    return (toggler(knob(extra=anim('ct-t-a-knob')), 'opacity:0;' + anim('ct-t-track'))
            + finger(12, 'ct-t-a-finger-off') + finger(36, 'ct-t-a-finger-on'))


def t_cancel():
    return toggler(knob(extra=anim('ct-t-b-knob')), 'opacity:0;') + finger(12, 'ct-t-b-finger')


def t_code():
    return toggler(knob(extra=anim('ct-t-c-knob')), 'opacity:0;' + anim('ct-t-track'))


def t_reduced():
    return toggler(knob(0, extra=anim('ct-t-d-off')) + knob(24, extra='opacity:0;' + anim('ct-t-d-on')),
                   'opacity:0;' + anim('ct-t-d-track'))


def guide(edge, right):
    x = (FRAME_W - TOGGLE_W * SCALE) // 2 + edge * SCALE - (1 if right else 0)
    return (f'<div style="position:absolute;left:{num(x)}px;top:{ORIGIN_Y - 16}px;height:{TOGGLE_H * SCALE + 32}px;'
            f'border-left:1px dashed var(--accent-blue);"></div>')


def frame(left, right, stripes, caption):
    scene = (toggler(knob(num(left), num(right - left)), f'opacity:{num(stripes)};', FRAME_W)
             + guide(left, False) + guide(right, True))
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">'
            f'<div style="{TILE.replace(f"width:{TILE_W}px", f"width:{FRAME_W}px")}">{scene}</div>'
            f'<span style="font:400 12px/16px {MONO};color:var(--fg);">{caption}</span></div>')


def frames():
    """Instants of tile a's switch: the leading edge reaching the track end, then the spring's peak."""
    pinned = SPRING.first_share(2 / 3) * SPRING_SPAN
    peak_left = 24 * spring_progress(SPRING_PEAK)
    return ''.join([
        frame(0, 24, 0, 'покой · 24×24 · L 0 R 24'),
        frame(0, 32, 0, 'press · пилюля 32×24 · L 0 R 32'),
        frame(16, 48, TRACK.at(SWITCH + pinned), 'переключение · передний край упёрся · L 16 R 48'),
        frame(peak_left, 48, TRACK.at(SWITCH + SPRING_PEAK), 'отскок · ≈21.7×24 · L 26.3 R 48'),
        frame(24, 48, 1, 'покой · 24×24 · L 24 R 48'),
    ])


ROWS = [
    ('нажатие', 'кружок 24×24 → пилюля 32×24, прижат к своему краю: off — R 24 → 32, on — L 24 → 16', '150ms', CURVE,
     'pointerdown на тоглере или на его строке настройки; keydown Space', 'новое'),
    ('удержание', 'пилюля держится, пока длится нажатие', '—', '—', 'палец или кнопка ещё нажаты', 'новое'),
    ('переключение', 'задний край проходит все 24, передний — до конца трека и там встаёт: трек сжимает кружок обратно в круг. '
     'off → on: L = 24·p, R = min(R₀ + 24·p, 48), R₀ — передний край при отпускании (32 после полного нажатия); '
     'on → off — зеркально. p — прогресс по кривой; перелёт пружины упирается в край трека — кружок на миг сжимается '
     'до ≈21.7×24 и возвращается', SPRING_TIME, SPRING_NAME, 'отпустили над тоглером; keyup Space', 'новое'),
    ('трек', 'заливка off ↔ полосы, crossfade по opacity', '200ms', CURVE, 'вместе с переключением', 'новое'),
    ('отмена', 'пилюля → кружок на месте, значение не меняется', SPRING_TIME, SPRING_NAME, 'указатель ушёл с тоглера до отпускания', 'новое'),
    ('из кода', 'кружок едет без растяжения нажатия; в конце — тот же отскок о край трека', SPRING_TIME, SPRING_NAME, 'синхронизация, сброс настроек: нажатия не было', 'новое'),
    ('прерывание', 'новое нажатие начинается с текущей формы и положения', '—', '—', 'нажали снова посреди переключения', 'новое'),
    ('hover', 'обводка muted-fg → fg; трек off border → surface3', '200ms', 'ease', 'как F1', 'новое'),
    ('reduced motion', 'ни растяжения, ни движения: кружок crossfade со старого края на новый, трек — crossfade', '150ms', 'ease-out',
     'prefers-reduced-motion, как F14', 'новое'),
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


GRID = 'display:grid;grid-template-columns:repeat(4,240px);gap:16px 24px;'


def build():
    tiles = ''.join([
        tile('клик · off → on → off', t_click()),
        tile('press и отмена', t_cancel()),
        tile('смена из кода · без нажатия', t_code()),
        tile('reduced motion · только opacity', t_reduced()),
    ])
    strip = f'display:grid;grid-template-columns:repeat(5,{FRAME_W}px);gap:16px;'
    body = (f'<div style="{GRID}">{tiles}</div>\n'
            + section('Анатомия · ×3', f'<div style="{strip}">{frames()}</div>') + '\n'
            + timing_table() + '\n' + notes([
                ('Демо', 'Петли идут по кругу, чтобы движение было видно. В продукте каждое движение — один проход по событию. '
                         'Пилюля «Glitch: пауза» эти CSS-петли не останавливает — так же, как петли F11 и F14.'),
                ('Форма', 'border-radius: 999px — та же форма, что у трека, как в iOS: в покое кружок, в растяжении пилюля. '
                          'Одно свойство — ширина, без скачка между формами. Сжатие на перелёте пружины, ≈21.7×24, — '
                          'единственный миг, когда кружок уже своей высоты.'),
                ('Реализация', 'Кружок — это два края. При переключении L = 24·p и R = min(R₀ + 24·p, 48); on → off — зеркально. '
                               'p — затухающая пружина, ζ 0.6, ω 16: p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), '
                               'ω_d = ω·√(1−ζ²) = 12.8. Во Flutter — SpringDescription(mass: 1, stiffness: 256, damping: 19.2). '
                               'Короткий тап отпускают раньше, чем кончается нажатие: R₀ &lt; 32, пилюля короче, движение всё равно непрерывно.'),
            ]))
    return card('F16', 3, 'Тоглер — анимация', 1120, body)
