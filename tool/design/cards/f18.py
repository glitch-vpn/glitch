# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

import functools

from common import *

ANCHOR = 32
GAP = 4
# The item on the desktop: twice the control less 32, as MENU_ITEM_HEIGHT in design/cross-platform/system/F18-menu.jsx.
DESK_MENU_ITEM = 2 * DESK_CONTROL - 32
ITEM_LOOK = {
    'calm': '',
    'hover': 'background:var(--surface3);',
    'pressed': 'background:var(--border);',
    'focus': 'outline:2px solid var(--focus);outline-offset:2px;',
}


def item(icon, label, state='calm', destructive=False, checked=False, height=48):
    """height: the phone's default; DESK_MENU_ITEM on the desktop."""
    color = 'var(--danger-fg)' if destructive else 'var(--fg)'
    lead = glyph(icon, 16, color) if icon else ''
    tail = glyph('check', 16, 'var(--accent-green-fg)') if checked else ''
    return (f'<div style="height:{height}px;box-sizing:border-box;padding:0 12px;border-radius:8px;{ITEM_LOOK[state]}'
            f'display:flex;align-items:center;gap:12px;color:{color};">{lead}'
            f'<span style="flex:1;min-width:0;font:500 14px/20px {TEK};color:{color};white-space:nowrap;">{label}</span>{tail}</div>')


def panel(items, extra=''):
    return (f'<div style="width:max-content;min-width:160px;max-width:280px;box-sizing:border-box;padding:4px;border-radius:12px;'
            f'background:var(--surface2);box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;{extra}">'
            + ''.join(items) + '</div>')


def anchor(open_=True):
    return (f'<div style="width:{ANCHOR}px;height:{ANCHOR}px;display:flex;align-items:center;justify-content:center;flex-shrink:0;">'
            f'{glyph("more_vert", 16, "var(--muted-fg)" if open_ else "var(--fg)")}</div>')


PROVIDER_ITEMS = [('account_circle', 'Account'), ('help_center', 'Support'), ('info', 'Details'), ('send', 'Send to TV')]


def provider_row(name, meta, ping, open_=False, tone='var(--muted-fg)'):
    return (f'<div style="height:56px;box-sizing:border-box;padding:8px 12px;border-radius:12px;box-shadow:inset 0 0 0 1px var(--border);'
            f'display:flex;align-items:center;gap:12px;">{anchor(open_)}'
            f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:4px;">'
            f'<span style="font:500 14px/20px {TEK};color:var(--fg);white-space:nowrap;">{name}</span>'
            f'<span style="font:400 12px/16px {FIRA};color:{tone};white-space:nowrap;">{meta}</span></div>'
            f'<span style="font:400 12px/16px {MONO};color:var(--accent-green-fg);">{ping}<span style="color:var(--muted-fg);">ms</span></span>'
            f'<div style="width:24px;height:24px;display:flex;align-items:center;justify-content:center;">{glyph("arrow_forward_ios", 12)}</div></div>')


def anatomy():
    rows = [
        ('Glitch VPN', '17 of 20 GB', 87, 'var(--warning-fg)'),
        ('SecureNet VPN', '2.3 of 30 GB', 87, 'var(--muted-fg)'),
        ('SpeedyVPN', '100 servers', 87, 'var(--muted-fg)'),
        ('My own servers', '30 servers', 87, 'var(--muted-fg)'),
    ]
    body = ''.join(provider_row(n, m, p, open_=(i == 0), tone=t) for i, (n, m, p, t) in enumerate(rows))
    menu = panel([item(PROVIDER_ITEMS[0][0], PROVIDER_ITEMS[0][1]), item(PROVIDER_ITEMS[1][0], PROVIDER_ITEMS[1][1], 'hover'), item(PROVIDER_ITEMS[2][0], PROVIDER_ITEMS[2][1]),
                  item(PROVIDER_ITEMS[3][0], PROVIDER_ITEMS[3][1]), item('delete_forever', 'Delete', destructive=True)],
                 f'position:absolute;left:{40 + 12}px;top:{40 + 12 + ANCHOR + GAP}px;')
    frame = (f'<div style="position:absolute;left:24px;top:24px;width:432px;height:280px;box-sizing:border-box;padding:16px;border-radius:8px;'
             f'background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;gap:8px;">{body}</div>{menu}')
    marks = callouts([
        (68, 68, 40, 'anchor', 'more_vert 16 в боксе 32 · пока меню открыто — muted-fg'),
        (60, 86, 100, 'отступ 4', 'под якорем, левым краем по якорю'),
        (212, 100, 168, 'panel', 'surface2 · ring 1 border · радиус 12 · padding 4 · без тени · 160–280, по содержимому'),
        (206, 116, 248, 'item 48', 'телефон 48 · десктоп 32 · padding 0 12 · радиус 8 · иконка 16, gap 12 · label 14/20'),
        (206, 164, 312, 'hover', 'surface3 · pressed — border · focus — кольцо F1'),
        (206, 308, 376, 'destructive', 'всегда последний · иконка и подпись danger · открывает F13'),
    ], 488, 216, 456)
    stage = (f'<div style="position:relative;width:720px;height:456px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{marks}</div>')
    return section('Анатомия · опции провайдера, K10 «Выбор провайдера», телефон', stage)


def constraints():
    return section('Ограничения', ctable([
        ('when', ['Действия над строкой, к которой привязан ⋮: провайдер, свои конфиги, сервер, устройство расширения.',
                  'У сервера то же меню открывают долгое нажатие на строку (телефон, планшет) и правый клик (десктоп): тогда панель встаёт под строкой, правым краем по её кнопкам.']),
        ('anchor', ['Глиф more_vert 16 в боксе 32. Пока меню открыто, глиф muted-fg.']),
        ('place', ['Под якорем, в 4 от него, левым краем по якорю.',
                   'Нет места снизу — вверх, в 4 над якорем. Пересекло бы правый край контейнера — правым краем по якорю.']),
        ('panel', ['surface2, кольцо 1px border, радиус 12, padding 4. Без тени: тень только у нав-пилюли и тостов.',
                   'Ширина по содержимому, от 160 до 280.']),
        ('item', ['48 на телефоне, 32 на десктопе. padding 0 12, радиус 8. Иконка 16, gap 12, подпись label 14/20.',
                  'hover — surface3, pressed — border, focus — кольцо F1 (2px focus = strong-muted, offset 2).']),
        ('destructive', ['Всегда последний. Иконка и подпись danger.',
                         'Открывает диалог F13: из самого меню ничего не удаляется.']),
        ('choice', ['Панель открытого селекта K14 (язык, отпечаток TLS): у текущего пункта справа check 16 accent-green.',
                    ]),
        ('close', ['Выбор пункта, клик снаружи, Esc.']),
        ('keys', ['Стрелки двигают фокус, Enter выбирает.']),
        ('motion', ['Появление: opacity и scale .96 → 1 от угла якоря, 150ms ease-out.',
                    'Скрытие: opacity, 100ms ease-in. Источник — новое.']),
    ], key_width=88))


def state_row(platform, height):
    """One menu item in each state at one platform's height, under the platform's name."""
    at = functools.partial(item, height=height)
    specimens = [
        ('calm', at('account_circle', 'Account')),
        ('hover · surface3', at('account_circle', 'Account', 'hover')),
        ('pressed · border', at('account_circle', 'Account', 'pressed')),
        ('focus · кольцо F1', at('account_circle', 'Account', 'focus')),
        ('destructive · danger', at('delete_forever', 'Delete', destructive=True)),
        ('choice · текущая', at(None, 'Least ping', checked=True)),
    ]
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:176px;">'
        f'<div style="box-sizing:border-box;padding:4px;border-radius:12px;background:var(--surface2);box-shadow:inset 0 0 0 1px var(--border);">{html}</div>'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in specimens)
    return (f'<div style="display:flex;flex-direction:column;gap:8px;">'
            f'<span style="font:400 12px/16px {MONO};color:var(--strong-muted);">{platform} · {height}</span>'
            f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-end;">{cells}</div></div>')


def states():
    rows = state_row('телефон', 48) + state_row('десктоп', DESK_MENU_ITEM)
    return section('Пункт · состояния, 1 : 1', f'<div style="display:flex;flex-direction:column;gap:24px;">{rows}</div>')


def place_thumb(caption, up=False, end=False):
    """A 256 × 168 container, scale 0.5: the anchor where the rule sends the menu."""
    ax = 216 if end else 24
    ay = 128 if up else 16
    pw, ph = 80, 52
    px = ax + 16 - pw if end else ax
    py = ay - 2 - ph if up else ay + 16 + 2
    lines = ''.join(f'<div style="height:12px;border-radius:4px;display:flex;align-items:center;padding:0 6px;">{bar("60%", 4, "var(--divider)")}</div>' for _ in range(3))
    return (f'<div style="display:flex;flex-direction:column;gap:8px;width:256px;">'
            f'<div style="position:relative;width:256px;height:168px;border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);overflow:hidden;">'
            f'<div style="position:absolute;left:{ax}px;top:{ay}px;width:16px;height:16px;display:flex;align-items:center;justify-content:center;">{glyph("more_vert", 12, "var(--muted-fg)")}</div>'
            f'<div style="position:absolute;left:{px}px;top:{py}px;width:{pw}px;height:{ph}px;box-sizing:border-box;padding:2px;border-radius:6px;'
            f'background:var(--surface2);box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;gap:2px;">{lines}</div></div>'
            f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{caption}</span></div>')


def placement():
    thumbs = (place_thumb('по умолчанию · вниз, левым краем')
              + place_thumb('нет места снизу · вверх', up=True)
              + place_thumb('у правого края · правым краем', end=True)
              + place_thumb('угол · вверх и правым краем', up=True, end=True))
    return section('Положение · контейнер, масштаб 0.5', f'<div style="display:flex;gap:24px;flex-wrap:wrap;">{thumbs}</div>')


def kind_thumb(items, height):
    return (f'<div style="position:relative;width:240px;height:{height}px;border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);overflow:hidden;">'
            f'<div style="position:absolute;left:16px;top:16px;">{anchor()}</div>'
            + panel(items, f'position:absolute;left:16px;top:{16 + ANCHOR + GAP}px;') + '</div>')


# Tall enough for the longest kind, a server of the user's own: six items under the anchor.
KIND_HEIGHT = 364


def kinds():
    provider = kind_thumb([item(i, l) for i, l in PROVIDER_ITEMS] + [item('delete_forever', 'Delete', destructive=True)], KIND_HEIGHT)
    my_config = kind_thumb([item('pencil', 'Rename'), item('share', 'Share')], KIND_HEIGHT)
    server = kind_thumb([item('star_outline', 'Add to favourites'), item('pulse', 'Check ping'), item('pencil', 'Rename'), item('share', 'Share'), item('send', 'Send to TV'), item('delete_forever', 'Delete', destructive=True)], KIND_HEIGHT)
    device = kind_thumb([item('delete_forever', 'Удалить', destructive=True)], KIND_HEIGHT)
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(provider, 'Опции провайдера · приложение', 'Cross-platform K10, K12 · Account и Support — только когда подписка дала ссылку, Details и Send to TV — всегда', 260)
            + kind(my_config, 'Опции своих конфигов · приложение', 'Cross-platform K10 · строка My own servers', 260)
            + kind(server, 'Опции сервера · приложение', 'Cross-platform K11, K12, K36 · Add to / Remove from favourites и Check ping у каждого сервера; Rename, Share, Send to TV и Delete (последним) — только у своего', 260)
            + kind(device, 'Опции устройства · расширение', 'Extension New «Мои устройства» · Удалить → E3b', 260)
            + '</div>')
    return section('Виды', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    body = (top
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{placement()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
