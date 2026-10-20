# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from desk import SCRIM
from f6 import PANEL

TILE = 'position:relative;width:240px;height:152px;border-radius:8px;background:var(--bg);overflow:hidden;'
EASE = 'cubic-bezier(0.32,0.72,0,1)'


def tile(caption, scene):
    return (f'<div style="display:flex;flex-direction:column;gap:8px;min-width:0;">{head(caption)}'
            f'<div style="{TILE}">{scene}</div></div>')


def popup_bg():
    return (f'<div style="height:16px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 8px;">'
            f'{bar("40px", 5)}<div style="width:8px;height:8px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
            f'<div style="position:absolute;left:96px;top:28px;width:48px;height:48px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
            f'<div style="position:absolute;left:0;right:0;top:84px;display:flex;flex-direction:column;align-items:center;gap:4px;">{bar("52px", 4)}{bar("88px", 5)}</div>'
            f'<div style="position:absolute;left:8px;right:8px;top:108px;height:24px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--surface3);"></div>')


def handle():
    return '<div style="width:32px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;flex-shrink:0;"></div>'


def sheet_inner(button=True):
    out = (handle() + f'<div style="display:flex;align-items:center;gap:4px;flex-shrink:0;">{glyph("timer_off", 12, "var(--accent-yellow)")}'
           f'{bar("72px", 6, "var(--divider)")}<div style="flex:1;"></div>{icon_btn("close", 16, 12, 4)}</div>'
           f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 4)}{bar("72%", 4)}</div>')
    if button:
        out += f'<div style="flex:1;"></div>{primary(bar("60px", 3, "var(--divider)"), height=16, n=2, radius=4)}'
    return out


def sheet_box(height, animation, extra=''):
    return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:{height}px;border-radius:16px 16px 0 0;{PANEL}'
            f'padding:4px 12px 8px;display:flex;flex-direction:column;gap:8px;animation:{animation};{extra}">')


def t_sheet():
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-sheet-scrim 4s linear infinite;"></div>'
            + sheet_box(96, 'ct-d-sheet 4s linear infinite') + sheet_inner() + '</div>')


def t_swipe():
    finger = ('<div style="position:absolute;left:50%;top:-4px;width:16px;height:16px;margin-left:-8px;border-radius:999px;'
              'background:var(--fg);opacity:0;animation:ct-d-finger 6s linear infinite;"></div>')
    threshold = (f'<div style="position:absolute;left:0;right:0;top:80px;border-top:1px dashed var(--accent-blue);"></div>'
                 f'<div style="position:absolute;right:4px;top:50px;height:30px;border-left:1px dashed var(--accent-blue);"></div>'
                 f'<span style="position:absolute;right:8px;top:52px;font:400 12px/16px {MONO};color:var(--accent-blue);">30%</span>')
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-swipe-scrim 6s linear infinite;"></div>'
            + sheet_box(100, 'ct-d-swipe 6s linear infinite') + sheet_inner() + finger + '</div>' + threshold)


def t_step():
    seg_on = '<div style="flex:1;height:4px;border-radius:999px;background:var(--accent-blue);"></div>'
    seg_two = ('<div style="flex:1;height:4px;border-radius:999px;background:var(--surface3);position:relative;">'
               '<div style="position:absolute;inset:0;border-radius:999px;background:var(--accent-blue);animation:ct-d-step-b 4s linear infinite;"></div></div>')
    content_a = (f'<div style="position:absolute;left:0;right:0;top:0;bottom:0;display:flex;flex-direction:column;gap:4px;animation:ct-d-step-a 4s linear infinite;">'
                 f'{bar("80%", 4)}<div style="flex:1;"></div>{secondary(bar("40px", 3, "var(--divider)"), height=16, radius=4)}</div>')
    content_b = (f'<div style="position:absolute;left:0;right:0;top:0;bottom:0;display:flex;flex-direction:column;gap:4px;opacity:0;animation:ct-d-step-b 4s linear infinite;">'
                 f'<div style="height:32px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
                 f'{bar("60%", 3, "var(--strong-muted)")}{bar("80%", 3, "var(--strong-muted)")}</div>{bar("50%", 4)}'
                 f'<div style="flex:1;"></div>{secondary(bar("40px", 3, "var(--divider)"), height=16, radius=4)}</div>')
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}"></div>'
            + f'<div style="position:absolute;left:0;right:0;bottom:0;height:80px;border-radius:16px 16px 0 0;{PANEL}'
              f'padding:4px 12px 8px;display:flex;flex-direction:column;gap:4px;animation:ct-d-step-h 4s linear infinite;">'
            + handle()
            + f'<div style="display:flex;align-items:center;gap:4px;flex-shrink:0;">{glyph("vpn_lock", 12)}{bar("64px", 6, "var(--divider)")}'
              f'<div style="flex:1;"></div>{icon_btn("close", 16, 12, 4)}</div>'
              f'<div style="display:flex;gap:4px;flex-shrink:0;">{seg_on}{seg_two}</div>'
              f'<div style="position:relative;flex:1;min-height:0;">{content_a}{content_b}</div></div>')


def window_bg():
    rail = ('<div style="position:absolute;left:0;top:12px;bottom:12px;width:20px;background:var(--surface);display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px;">'
            '<div style="width:12px;height:12px;border-radius:4px;background:var(--accent-blue);"></div>'
            + bar('8px', 8) + bar('8px', 8) + '</div>')
    return (f'<div style="height:12px;background:var(--surface);box-shadow:inset 0 -1px 0 0 var(--border);"></div>{rail}'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:12px;background:var(--surface);box-shadow:inset 0 1px 0 0 var(--border);'
            f'display:flex;align-items:center;gap:8px;padding:0 4px;">{bar("16px", 3, "var(--accent-green)")}{bar("28px", 3)}</div>')


def window_home():
    return (f'<div style="position:absolute;left:44px;top:28px;width:44px;height:44px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
            f'<div style="position:absolute;left:34px;top:84px;display:flex;flex-direction:column;gap:4px;align-items:center;width:64px;">{bar("44px", 4)}{bar("60px", 5)}</div>'
            f'<div style="position:absolute;left:128px;top:40px;width:92px;display:flex;flex-direction:column;gap:8px;">{bar("80%", 5)}{bar("60%", 5)}{bar("70%", 5)}</div>')


def drawer_panel_mini(animation=''):
    anim = f'animation:{animation};' if animation else ''
    return (f'<div style="flex:1;min-width:0;background:var(--surface);box-shadow:inset 1px 0 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:4px;{anim}">'
            f'<div style="display:flex;align-items:center;gap:4px;">{bar("56px", 6, "var(--divider)")}<div style="flex:1;"></div>{icon_btn("close", 12, 12, 4)}</div>'
            f'<div style="height:40px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div>{bar("70%", 4)}'
            f'<div style="flex:1;"></div>{secondary(bar("32px", 3, "var(--divider)"), height=16, radius=4)}</div>')


# The scrim covers the whole body the drawer overlays, between the top-bar and the status bar and right of
# the rail; the panel stands 4 inside it, the scale of the window's 8.
def drawer_layer(scrim_animation='', panel_animation=''):
    return (f'<div style="position:absolute;left:20px;top:12px;right:0;bottom:12px;{SCRIM}{scrim_animation}"></div>'
            f'<div style="position:absolute;top:16px;right:0;bottom:16px;width:144px;display:flex;">{drawer_panel_mini(panel_animation)}</div>')


def t_drawer():
    return window_bg() + window_home() + drawer_layer(f'animation:ct-d-drawer-scrim 4s {EASE} infinite;', f'ct-d-drawer 4s {EASE} infinite')


def mini_dialog_card(icon_name, width, animation=''):
    anim = f'animation:{animation};' if animation else ''
    return (f'<div style="width:{width}px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);padding:12px;display:flex;flex-direction:column;gap:8px;{anim}">'
            f'<div style="width:16px;height:16px;border-radius:4px;background:var(--accent-bg-pink);display:flex;align-items:center;justify-content:center;">{glyph(icon_name, 12, "var(--accent-pink)")}</div>'
            f'{bar("60%", 6, "var(--divider)")}{bar("100%", 4)}'
            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">{secondary(bar("20px", 3, "var(--divider)"), height=16, radius=4)}'
            f'{danger(bar("20px", 3, "var(--accent-pink)"), height=16, radius=4)}</div></div>')


def t_dialog_over_drawer():
    drawer = drawer_layer()
    layer = (f'<div style="position:absolute;left:0;right:0;top:12px;bottom:0;{SCRIM}animation:ct-d-dialog-scrim 4s linear infinite;"></div>'
             f'<div style="position:absolute;left:0;right:0;top:12px;bottom:0;display:flex;align-items:center;justify-content:center;">'
             f'{mini_dialog_card("playlist_remove", 136, "ct-d-dialog 4s linear infinite")}</div>')
    return window_bg() + window_home() + drawer + layer


def t_dialog():
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-dialog-scrim 4s linear infinite;"></div>'
            + f'<div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;">{mini_dialog_card("logout", 152, "ct-d-dialog 4s linear infinite")}</div>')


def t_scrim():
    scene = (f'<div style="position:absolute;left:16px;top:24px;display:flex;gap:24px;align-items:center;">'
             f'{glyph("public", 32, "var(--accent-blue)")}{glyph("bolt", 32, "var(--accent-yellow)")}{glyph("favorite", 32, "var(--accent-pink)")}{glyph("check_circle", 32, "var(--accent-green)")}</div>'
             f'<div style="position:absolute;left:16px;right:16px;top:80px;display:flex;flex-direction:column;gap:8px;">'
             f'<span style="font:400 16px/24px {TEK};color:var(--fg);">Amsterdam, Netherlands</span>{bar("70%", 5, "var(--strong-muted)")}{bar("50%", 5, "var(--strong-muted)")}</div>')
    return scene + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-scrim 3s linear infinite;"></div>'


def t_reduced():
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-reduced 4s linear infinite;"></div>'
            + sheet_box(96, 'ct-d-reduced 4s linear infinite') + sheet_inner() + '</div>')


ROWS = [
    ('sheet · вход', 'translateY 100% → 0, скрим opacity 0 → 1', '300ms', 'ease-out', 'открыли шторку', 'F6'),
    ('sheet · выход', 'translateY → 100%, скрим → 0', '200ms', 'ease-in', '×, скрим, Esc', 'новое'),
    ('sheet · свайп', 'идёт за пальцем 1:1; отпустили дальше 30% или быстрый флик → выход, иначе назад', 'назад 200ms', 'ease-out', 'драг за ручку', 'F6 + новое'),
    ('sheet · шаг', 'контент — crossfade по opacity, высота плавно к новому контенту', '200ms', 'ease-out', 'следующий шаг степпера', 'новое'),
    ('drawer · вход', 'translateX 100% → 0, скрим 0 → 1', '200ms', 'cubic-bezier(.32,.72,0,1)', 'открыли drawer', 'расширение: PANEL_MOTION_MS = 200'),
    ('drawer · выход', 'translateX → 100%, скрим → 0', '200ms', 'cubic-bezier(.32,.72,0,1)', '×, Esc, клик по скриму', 'расширение: PANEL_MOTION_MS = 200'),
    ('диалог · вход', 'скрим opacity 0 → 1, карточка scale .96 → 1 + opacity', '200ms', 'ease-out', 'деструктивное действие; поверх sheet или drawer — так же', 'F11 баннер · BANNER_MOTION_MS = 200'),
    ('диалог · выход', 'скрим → 0, карточка opacity → 0', '150ms', 'ease-in', '«Отмена», глагол, Esc', 'новое'),
    ('скрим', 'только opacity, без blur', 'как контейнер', 'как контейнер', 'любой sheet, drawer, диалог', 'blur дорогой по CPU'),
    ('reduced motion', 'любой сдвиг и scale становится opacity', '150ms', '—', 'prefers-reduced-motion', 'F11'),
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
        tile('sheet · открытие / закрытие', t_sheet()),
        tile('sheet · свайп вниз', t_swipe()),
        tile('sheet · смена шага', t_step()),
        tile('drawer · 200 / 200ms', t_drawer()),
        tile('диалог поверх drawer', t_dialog_over_drawer()),
        tile('диалог · открытие / закрытие', t_dialog()),
        tile('скрим · только opacity', t_scrim()),
        tile('reduced motion · только opacity', t_reduced()),
    ])
    grid = f'<div style="display:grid;grid-template-columns:repeat(4,240px);gap:16px 24px;">{tiles}</div>'
    body = grid + '\n' + timing_table() + '\n' + notes([
        ('Демо', 'Петли идут по кругу, чтобы движение было видно. В продукте каждое движение — один проход по событию. '
                 'Пилюля «Glitch: пауза» эти CSS-петли не останавливает — так же, как петли F11.'),
        ('Новое', 'Источник «новое» — движения, которых нет ни в F6, ни в F11: выход шторки, свайп, смена шага, выход диалога.'),
        ('Скрим', 'Плоский overlay, меняется только opacity. Blur нет нигде — ни в скриме, ни в контейнерах.'),
    ])
    return card('F14', 14, 'Контейнеры — анимации', 1120, body)
