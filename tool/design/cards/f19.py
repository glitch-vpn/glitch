# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

INSET = 12
ROW_LOOK = {
    'calm': '',
    'hover': 'background:var(--surface2);',
    'pressed': 'background:var(--surface3);',
    'focus': 'outline:2px solid var(--accent-blue);outline-offset:-2px;',
    'disabled': 'opacity:0.4;',
}
THUMB_H = 148
TRAIL = {'link': 'arrow_forward_ios', 'collapsed': 'keyboard_arrow_down', 'expanded': 'keyboard_arrow_up', 'external': 'arrow_outward'}


def toggle(on=False):
    """The F3 toggler 36 × 20, knob 16 inset 2: on an fg track with a bg knob, off a muted-fg ring and knob."""
    track = 'background:var(--fg);' if on else 'box-shadow:inset 0 0 0 1px var(--muted-fg);'
    knob = 'var(--bg)' if on else 'var(--muted-fg)'
    return (f'<div style="width:36px;height:20px;padding:2px;box-sizing:border-box;border-radius:999px;{track}'
            f'display:flex;justify-content:{"flex-end" if on else "flex-start"};flex-shrink:0;">'
            f'<div style="width:16px;height:16px;border-radius:999px;background:{knob};"></div></div>')


def segmented(options, selected, fill=False, height=32):
    """fill: the row takes its container's width and shares it equally; otherwise each segment is at least 88.
    height: the phone's default; DESK_SEGMENT on the desktop."""
    sizing = 'flex:1 1 0;' if fill else 'min-width:88px;'
    cells = ''.join(
        f'<div style="{sizing}height:{height}px;padding:0 12px;box-sizing:border-box;display:flex;align-items:center;justify-content:center;'
        f'background:{"var(--accent-bg-green)" if option == selected else "transparent"};color:{"var(--accent-green)" if option == selected else "var(--strong-muted)"};'
        f'font:500 12px/16px {TEK};white-space:nowrap;">{option}</div>' for option in options)
    display = 'display:flex;' if fill else 'display:inline-flex;flex-shrink:0;'
    return f'<div style="{display}border-radius:8px;box-shadow:inset 0 0 0 1px var(--surface3);overflow:hidden;">{cells}</div>'


def swatches():
    themes = [('var(--main-dark-theme)', 'dark_mode', 'var(--main-light-theme)', True), ('var(--main-light-theme)', 'light_mode', 'var(--main-dark-theme)', False),
              ('var(--main-rose-theme)', 'light_mode', 'var(--main-dark-theme)', False), ('var(--main-cyan-theme)', 'light_mode', 'var(--main-dark-theme)', False)]
    cells = ''.join(
        f'<div style="width:48px;height:48px;border-radius:8px;background:{bg};box-shadow:inset 0 0 0 1px {"var(--accent-green)" if on else "var(--border)"};'
        f'display:flex;align-items:center;justify-content:center;flex-shrink:0;">{glyph(icon, 24, fg)}</div>' for bg, icon, fg, on in themes)
    return f'<div style="display:flex;justify-content:space-between;">{cells}</div>'


def compact(label):
    return (f'<div style="height:32px;padding:0 12px;border-radius:8px;box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;'
            f'flex-shrink:0;color:var(--fg);font:500 12px/16px {TEK};white-space:nowrap;">{label}</div>')


def row(label, icon=None, description=None, tone='var(--muted-fg)', value=None, control='', trail=None, state='calm', danger=False, body=None, popup=False):
    color = 'var(--danger)' if danger else 'var(--fg)'
    lead = glyph(icon, 16, color) if icon else ''
    desc = (f'<span style="font:400 12px/16px {FIRA};color:{tone};white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{description}</span>'
            if description else '')
    val = f'<span style="font:400 14px/20px {FIRA};color:var(--muted-fg);white-space:nowrap;flex-shrink:0;">{value}</span>' if value else ''
    tail = glyph(TRAIL[trail], 12, 'var(--muted-fg)') if trail else ''
    line = (f'<div style="display:flex;align-items:center;gap:12px;min-width:0;{"min-height:24px;" if body else ""}">{lead}'
            f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:4px;">'
            f'<span style="font:500 14px/20px {FIRA};color:{color};white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{label}</span>{desc}</div>'
            f'{val}{control}{tail}</div>')
    heights = (48, 40) if popup else (56, 48)
    size = f'padding:{INSET}px;' if body else f'height:{heights[0] if description else heights[1]}px;padding:0 {INSET}px;'
    return (f'<div style="{size}box-sizing:border-box;display:flex;flex-direction:column;justify-content:center;gap:12px;min-width:0;{ROW_LOOK[state]}">'
            f'{line}{body or ""}</div>')


def value_row(label, value=None, control=None, actions=(), button_size=32):
    """A fact under its label, or a control across the row: the subscription details (Cross-platform AS12, AM12).
    actions: ghost icon-btns at the right end of the label line, which takes their height, so the value below
    takes the row's whole width; button_size the phone's default, DESK_ICON_BTN on the desktop. With actions
    the top padding is 8: the phone's 48 hit areas end at the row's edge."""
    lead = (f'<span style="flex:1;min-width:0;font:500 12px/16px {TEK};color:var(--muted-fg);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">{label}</span>')
    body = control or f'<span style="font:400 12px/16px {MONO};color:var(--fg);overflow-wrap:anywhere;">{value}</span>'
    tail = f'<div style="display:flex;gap:8px;flex-shrink:0;">{"".join(icon_btn(action, button_size) for action in actions)}</div>' if actions else ''
    line_height = f'min-height:{button_size}px;' if actions else ''
    padding = f'8px {INSET}px {INSET}px' if actions else f'{INSET}px'
    return (f'<div style="padding:{padding};box-sizing:border-box;display:flex;flex-direction:column;gap:{8 if control else 4}px;min-width:0;">'
            f'<div style="{line_height}display:flex;align-items:center;gap:12px;min-width:0;">{lead}{tail}</div>{body}</div>')


def group(rows, width=PHONE, extra='', radius=12):
    """The block: a surface fill and no ring — one cue per container. radius: the phone's and the popup's
    default; DESK_ROUND_CARD on the desktop."""
    items = ''
    for i, r in enumerate(rows):
        line = (f'<span style="position:absolute;z-index:1;left:{INSET}px;right:0;top:0;height:1px;background:var(--border);"></span>' if i else '')
        items += f'<div style="position:relative;">{line}{r}</div>'
    return (f'<div style="position:relative;width:{width}px;box-sizing:border-box;border-radius:{radius}px;background:var(--surface);overflow:hidden;'
            f'display:flex;flex-direction:column;flex-shrink:0;{extra}">{items}</div>')


def overline(text):
    return f'<span style="display:block;height:16px;font:500 12px/16px {TEK};letter-spacing:0.08em;color:var(--muted-fg);text-transform:uppercase;">{text}</span>'


def anatomy():
    interface = group([
        row('Mode', 'tune', control=segmented(['Standard', 'Advanced'], 'Standard')),
        row('Language', 'language', value='English', trail='collapsed', state='hover'),
        row('App theme', 'dark_mode', body=swatches()),
    ])
    connection = group([
        row('Share HWID with providers', 'person_alert', 'Lets providers enforce device limits', control=toggle(True)),
        row('Disable UDP', 'phone_cancel', 'Breaks QUIC, DoH and WebRTC', tone='var(--danger)', control=toggle()),
    ])
    column = (f'<div style="position:absolute;left:24px;top:24px;width:{PHONE + 32}px;box-sizing:border-box;padding:16px;border-radius:8px;'
              f'background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;">'
              f'{overline("Interface")}<div style="height:12px;"></div>{interface}<div style="height:24px;"></div>'
              f'{overline("Connection")}<div style="height:12px;"></div>{connection}</div>')
    # Content starts at 40, 40: overline 40–56, block 68–272 (Mode 48, Language 48, App theme 12+24+12+48+12),
    # overline 296–312, block 324–436 (two 56 rows). The block spans x 40–398.
    marks = callouts([
        (112, 48, 40, 'overline секции', 'до блока 12 · блоки через 24'),
        (397, 72, 96, 'блок', 'заливка surface · без кольца · радиус 12, на десктопе 8'),
        (392, 92, 152, 'строка 48', 'padding 0 12 · иконка 16 · gap 12 · row-title Fira Sans 500 14 · контрол, значение или шеврон'),
        (392, 140, 232, 'hover', 'surface2 · pressed surface3 · disabled 0.4'),
        (392, 164, 296, 'линия', '1px border, от левого края на 12'),
        (392, 200, 360, 'высокая строка', 'padding 12 · строка подписи 24 · контрол через 12'),
        (392, 352, 456, 'строка 56', 'описание в одну строку body-s muted-fg или danger'),
    ], 440, 296, 576)
    stage = (f'<div style="position:relative;width:760px;height:576px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{column}{marks}</div>')
    return section('Анатомия · секции INTERFACE и CONNECTION телефона, Cross-platform NM1', stage)


def constraints():
    return section('Ограничения', ctable([
        ('when', ['Сведения группируются в секции с заголовком — overline над одним блоком, до блока 12, блоки через 24 — в попапе и на телефоне. Вкладки настроек desktop (simple и advanced) рисуют секции overline и строками в колонке вкладки, без блока (NS, NP); блоки стоят в дровере desktop, см. «desktop».']),
        ('block', ['Заливка surface без кольца и тени: один признак на контейнер — заливка или кольцо, никогда оба. Радиус 12 на телефоне и в попапе, 8 на десктопе (--round-card).']),
        ('row', ['48, с описанием в одну строку 56; padding 0 12, gap 12. Иконка 16, подпись row-title — Fira Sans 500 14/20 (Tektur — у кнопок, вкладок и заголовков), описание body-s muted-fg под ней, через 4.',
                 'Справа одно из: контрол (тоглер F3, чекбокс, сегменты 32 — на десктопе 28, F1 compact), значение body muted-fg, шеврон 12 muted-fg у правого отступа.']),
        ('density', ['В попапе строки 40, на телефоне 48; с описанием — 48 и 56. Остальное одинаково.']),
        ('trail', ['› — переход на свой экран, ⌄ — раскрывается на месте, ⌃ — раскрыто, ↗ — открывает браузер. Шеврона влево нет.']),
        ('line', ['1px border между строками, от левого края на 12 — padding строки, до правого края.']),
        ('tall', ['Крупный контрол — темы, масштаб, Mimic, раскрытый список языков — высокая строка того же блока: padding 12, строка подписи 24, контрол через 12 под ней во всю ширину строки.']),
        ('states', ['hover — surface2, pressed — surface3, только у строки, что ведёт или действует (переход, тоглер — по всей строке).',
                    'focus — кольцо F1 2px accent-blue внутрь строки (offset −2). disabled — 0.4, без hover.']),
        ('destructive', ['Иконка и подпись danger («Выйти»). Последняя строка блока; открывает диалог F13.']),
        ('card', ['Отдельная карточка — только у вещи со своим содержимым и состоянием, никогда у одной настройки.']),
        ('desktop', ['В дровере desktop — детали подписки, подтверждение ссылки, Share — те же блоки, что на телефоне: одно содержимое, меняется только контейнер (Cross-platform AS10, AS12, AP10, AM12, AM14, AS14, SS5).']),
        ('value', ['Строка-значение — факт, прочитанный у вещи (адрес, резолвер), или настройка с контролом во всю строку. padding 12; подпись label-s muted-fg в строке 16;',
                   'через 4 значение в своей роли — адрес code-s fg, с переносом, без обрезки; или через 8 контрол 32 во всю строку.',
                   'Действия (ghost icon-btn через 8: показать, копировать, поделиться; 32 на телефоне, 28 на десктопе) — в правом конце строки подписи, над значением: строка подписи берёт их высоту, подпись по её центру, padding сверху 8 — зона касания 48 доходит до края строки. Значение под ней занимает всю ширину строки.']),
    ], key_width=88))


def states():
    specimens = [
        ('calm', row('Language', 'language', value='English', trail='collapsed')),
        ('hover · surface2', row('Language', 'language', value='English', trail='collapsed', state='hover')),
        ('pressed · surface3', row('Language', 'language', value='English', trail='collapsed', state='pressed')),
        ('focus · кольцо F1 внутрь', row('Language', 'language', value='English', trail='collapsed', state='focus')),
        ('disabled · 0.4', row('Language', 'language', value='English', trail='collapsed', state='disabled')),
        ('destructive · danger', row('Выйти', 'logout', danger=True)),
        ('попап · 40', row('Мои устройства', 'devices', trail='link', popup=True)),
        ('попап · с описанием 48', row('Тема', 'dark_mode', 'Dark', trail='link', popup=True)),
    ]
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:264px;">{group([html], 264)}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in specimens)
    return section('Строка · состояния, 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;{STAGE}">{cells}</div>')


def values():
    address = group([value_row('Address', 'https://spellbox.io/sub/8f3ac91e-2b7d-4c55-9e10-6a4f0d2c7b13', actions=('visibility', 'copy'))])
    profile = group([value_row('Address', 'https://spellbox.io/routing/default.json'), value_row('Geoip.dat', 'https://cdn.spellbox.io/geo/geoip.dat')])
    setting = group([value_row('Interval', control=segmented(['Auto', '1 h', '4 h', '12 h', '24 h'], 'Auto', fill=True))])
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:{PHONE}px;">{html}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in [('адрес показан · действия в строке подписи, значение во всю ширину', address), ('факты · значение под подписью', profile), ('контрол во всю строку · через 8', setting)])
    return section('Строка-значение · детали подписки, Cross-platform AS12, AM12, 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;{STAGE}">{cells}</div>')


def thumb(inner, width=PHONE, height=None):
    scale = 0.5
    h = f'height:{height}px;' if height else ''
    return (f'<div style="width:{int(width * scale) + 16}px;{h}box-sizing:border-box;padding:8px;border-radius:8px;background:var(--bg);'
            f'box-shadow:inset 0 0 0 1px var(--border);overflow:hidden;">'
            f'<div style="width:{width}px;transform:scale({scale});transform-origin:0 0;">{inner}</div></div>')


def kinds():
    phone = thumb(overline('Connection') + '<div style="height:12px;"></div>' + group([
        row('Share HWID with providers', 'person_alert', 'Lets providers enforce device limits', control=toggle(True)),
        row('Disable IPv6', 'globe_2_question', 'Prevents IPv6 leaks', control=toggle()),
    ]) + '<div style="height:24px;"></div>' + group([row('Routing', 'route', trail='link')]), height=THUMB_H)
    popup = thumb(group([
        row('Мои устройства', 'devices', trail='link', popup=True),
        row('Управление подпиской', 'cart', trail='external', popup=True),
        row('Поддержка', 'help_center', trail='link', popup=True),
        row('Выйти', 'logout', danger=True, popup=True),
    ], 328), 328, THUMB_H)
    code_card = (f'<div style="width:328px;box-sizing:border-box;border-radius:12px;background:var(--surface);'
                 f'padding:12px;display:flex;flex-direction:column;gap:12px;"><div style="display:flex;justify-content:space-between;align-items:center;">'
                 f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);">Код авторизации</span>{icon_btn("copy")}</div>'
                 f'<span style="font:400 14px/20px {MONO};letter-spacing:0.03em;color:var(--fg);">**** **** **** ****</span></div>')
    own = thumb(code_card, 328, THUMB_H)
    desk = thumb(overline('Subscription') + '<div style="height:12px;"></div>' + group([
        value_row('Address', 'https://spellbox.io/********', actions=('visibility_off', 'copy'), button_size=DESK_ICON_BTN),
    ], DRAWER_BODY, radius=DESK_ROUND_CARD) + '<div style="height:24px;"></div>' + overline('Updates') + '<div style="height:12px;"></div>' + group([
        value_row('Interval', control=segmented(['Auto', '1 h', '4 h', '12 h', '24 h'], 'Auto', fill=True, height=DESK_SEGMENT)),
    ], DRAWER_BODY, radius=DESK_ROUND_CARD), DRAWER_BODY, THUMB_H)
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(phone, 'Настройки телефона · приложение', 'Cross-platform NM1, NM2, экран Routing (NM3, NM6–NM8), Info (IM1)', 260)
            + kind(popup, 'Профиль и настройки · расширение', 'Extension New E1, E4, D2, D3, D4', 260)
            + kind(own, 'Не блок · своя карточка', 'код авторизации E1, сводка подписки K11, Geo files K17, группа правил K16, карточка подключения K22', 260)
            + kind(desk, 'Дровер desktop · приложение', 'Cross-platform AS12, AP10 детали подписки, AS14 подтверждение ссылки, SS5 Share', 260)
            + '</div>')
    return section('Виды', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    rules = notes([
        ('Группа', 'Пункты одной секции делят один блок — заливку surface без кольца; overline секции стоит над ним, блоки — через 24. В попапе строки 40, на телефоне 48. Строки внутри разделены линией border от отступа строки, а не промежутком. Подпись строки — Fira Sans 500 14.'),
        ('Своя карточка', 'Отдельная карточка — только для вещи со своим содержимым и состоянием, никогда для одной настройки. Например: код авторизации в E1, сводка подписки, Geo files с загрузкой, группа правил.'),
    ])
    body = (top
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{values()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>'
            + rules)
    return card(1240, body)
