# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

INSET = 12
ROW_LOOK = {
    'calm': '',
    'hover': 'background:var(--surface2);',
    'pressed': 'background:var(--surface3);',
    'focus': 'outline:2px solid var(--focus);outline-offset:-2px;',
    'disabled': 'opacity:0.4;',
    'found': 'background:var(--accent-bg-blue);',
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


# Settings text wraps at a word's edge and is never cut: a title, a value, a description, a value row's label.
WRAP = 'overflow-wrap:break-word;min-width:0;'


def row(label, icon=None, description=None, tone='var(--muted-fg)', value=None, control='', trail=None, state='calm', danger=False, body=None, popup=False):
    """value: the chosen value, the second line under the label in body-s muted-fg, so the label keeps the
    row's width; a description is the same line's role. The row is at least 48 (56 with a second line;
    40 and 48 in the popup) and grows by its lines, padding 8 (4 in the popup) above and below."""
    color = 'var(--danger)' if danger else 'var(--fg)'
    lead = glyph(icon, 16, color) if icon else ''
    val = f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);{WRAP}">{value}</span>' if value else ''
    desc = f'<span style="font:400 12px/16px {FIRA};color:{tone};{WRAP}">{description}</span>' if description else ''
    tail = glyph(TRAIL[trail], 12, 'var(--muted-fg)') if trail else ''
    line = (f'<div style="display:flex;align-items:center;gap:12px;min-width:0;{"min-height:24px;" if body else ""}">{lead}'
            f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:4px;">'
            f'<span style="font:500 14px/20px {FIRA};color:{color};{WRAP}">{label}</span>{val}{desc}</div>'
            f'{control}{tail}</div>')
    heights = (48, 40) if popup else (56, 48)
    pad = 4 if popup else 8
    size = f'padding:{INSET}px;' if body else f'min-height:{heights[0] if description or value else heights[1]}px;padding:{pad}px {INSET}px;'
    return (f'<div style="{size}box-sizing:border-box;display:flex;flex-direction:column;justify-content:center;gap:12px;min-width:0;{ROW_LOOK[state]}">'
            f'{line}{body or ""}</div>')


def value_row(label, value=None, control=None, actions=(), button_size=32):
    """A fact under its label, or a control across the row: the subscription details (Cross-platform AS12, AM12).
    actions: ghost icon-btns at the right end of the label line, which takes their height, so the value below
    takes the row's whole width; button_size the phone's default, DESK_ICON_BTN on the desktop. With actions
    the top padding is 8: the phone's 48 hit areas end at the row's edge."""
    lead = f'<span style="flex:1;font:500 12px/16px {TEK};color:var(--muted-fg);{WRAP}">{label}</span>'
    body = control or f'<span style="font:400 12px/16px {MONO};color:var(--fg);overflow-wrap:anywhere;">{value}</span>'
    tail = f'<div style="display:flex;gap:8px;flex-shrink:0;">{"".join(icon_btn(action, button_size) for action in actions)}</div>' if actions else ''
    line_height = f'min-height:{button_size}px;' if actions else ''
    padding = f'8px {INSET}px {INSET}px' if actions else f'{INSET}px'
    return (f'<div style="padding:{padding};box-sizing:border-box;display:flex;flex-direction:column;gap:{8 if control else 4}px;min-width:0;">'
            f'<div style="{line_height}display:flex;align-items:center;gap:12px;min-width:0;">{lead}{tail}</div>{body}</div>')


def facts_row(facts, trail='link', state='calm'):
    """One entry over several facts of one thing: a label–value line per fact — the label in label-s muted-fg
    in a column as wide as the longest label, 16 to the value in body 14/20 fg (a code in code 14/20), lines
    4 apart, each value wrapping in its column — and one trailing glyph 12 on the row's centre line. Padding
    12, as the value row's. The whole row is the one target: it opens the panel that changes those facts."""
    lines = ''.join(
        f'<span style="font:500 12px/16px {TEK};color:var(--muted-fg);white-space:nowrap;">{label}</span>'
        f'<span style="font:400 14px/20px {MONO if code else FIRA};{"letter-spacing:0.03em;" if code else ""}color:var(--fg);{WRAP}">{value}</span>'
        for label, value, code in facts)
    grid = f'<div style="flex:1;min-width:0;display:grid;grid-template-columns:max-content minmax(0,1fr);column-gap:16px;row-gap:4px;align-items:baseline;">{lines}</div>'
    tail = glyph(TRAIL[trail], 12, 'var(--muted-fg)')
    return (f'<div style="padding:{INSET}px;box-sizing:border-box;display:flex;align-items:center;gap:12px;min-width:0;{ROW_LOOK[state]}">'
            f'{grid}{tail}</div>')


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
    # Content starts at 40, 40: overline 40–56, block 68–280 (Mode 48, Language 56, App theme 12+24+12+48+12),
    # overline 304–320, block 332–444 (two 56 rows). The block spans x 40–398.
    marks = callouts([
        (112, 48, 40, 'section overline', '12 above the block · blocks 24 apart'),
        (397, 72, 96, 'block', 'surface fill · no ring · radius 12, 8 on desktop'),
        (392, 92, 152, 'row 48', 'from 48 · padding 8 12 · icon 16 · gap 12 · row-title Fira Sans 500 14 · control or chevron on the right'),
        (392, 144, 232, 'hover · value', 'the chosen value is a second line under the label · surface2 · pressed surface3'),
        (392, 172, 304, 'line', '1px border, inset 12 from the left edge'),
        (392, 208, 368, 'tall row', 'padding 12 · label line 24 · control 12 below'),
        (392, 360, 464, 'row 56', 'second line body-s muted-fg or danger · text wraps, never cut'),
    ], 440, 296, 576)
    stage = (f'<div style="position:relative;width:760px;height:576px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{column}{marks}</div>')
    return section('Anatomy · the phone’s INTERFACE and CONNECTION sections, Cross-platform NM1', stage)


def constraints():
    return section('Limits', ctable([
        ('when', ['Facts are grouped into sections with a heading — an overline over one block, 12 above the block, blocks 24 apart — in the popup, on the phone and on desktop. Desktop settings tabs (simple and advanced) draw each section as one block in the tab’s column (NS, NP), rows of 40 (desktop density); the blocks also sit in the desktop drawer, see “desktop”.']),
        ('block', ['A surface fill, no ring and no shadow: one cue per container — a fill or a ring, never both. Radius 12 on the phone and in the popup, 8 on desktop (--round-card).']),
        ('row', ['From 48, and from 56 with a second line (40 and 48 on desktop, padding 4 12); padding 8 12, gap 12. Icon 16, and the label is row-title — Fira Sans 500 14/20 (Tektur is for buttons, tabs and headings); 4 under it, a second line in body-s: the chosen value in muted-fg, or a description in muted-fg (danger when the row is a danger).',
                 'On the right, one of: a control (toggler F3, a checkbox, segments of 32 — 28 on desktop, F1 compact) or a chevron 12 in muted-fg at the right inset, on the row’s centre. The value does not sit on the right: it is the second line, and the label keeps the full width.']),
        ('wrap', ['The label, the value and the description wrap on words and are never cut with an ellipsis: each further line of the label grows the row by 20, of the second line by 16, and the padding above and below stays 8.',
                  'An ellipsis is only for the name of a server, a provider, a device or an app in a list row (F7), never for settings text.']),
        ('density', ['In the popup, rows are from 40; on the phone, from 48. With a second line, from 48 and 56. Padding is 4 12 in the popup and 8 12 on the phone. The rest is the same.']),
        ('trail', ['› goes to its own screen, ⌄ expands in place, ⌃ is expanded, ↗ leaves the app: to the browser or to system settings (Kill switch, NM2, NM33). There is no chevron pointing left.']),
        ('line', ['A 1px border between rows, 12 in from the left edge — the row padding — out to the right edge.']),
        ('tall', ['A large control — themes, scale, Mimic, an open language list — is a tall row of the same block: padding 12, a label line of 24, and the control 12 below it across the full width of the row.']),
        ('states', ['hover is surface2, pressed is surface3, and only on a row that navigates or acts (a link, a toggler — the whole row).',
                    'focus is an F1 ring, 2px focus (strong-muted), inside the row (offset −2). disabled is 0.4, with no hover.',
                    'found is the row an action elsewhere led to (Settings in the toast, K50): an accent-bg-blue fill, held 2s after arrival, then fading over 400 ms into calm; a touch or a hover clears it at once. Not surface3 — that is pressed, and the selected row, and it reads as a stuck press. Not a ring — that is keyboard focus. Not yellow — the row is not an error. TV has no kind of its own: the remote’s focus arrives there (proposal B-0460).']),
        ('destructive', ['The icon and the label are danger (“Exit”). It is the last row of the block, and it opens dialog F13.']),
        ('card', ['A separate card is only for a thing with its own content and state, never for one setting.']),
        ('desktop', ['In the desktop drawer — subscription details, confirming a link, Share — the same blocks as on the phone: one content, and only the container changes (Cross-platform AS10, AS12, AP10, AM12, AM14, AS14, SS5).']),
        ('value', ['A value row is a fact read off a thing (an address, a resolver), or a setting whose control runs across the row. padding 12; the label is label-s muted-fg on a line of 16, and it wraps;',
                   '4 below, the value in its own role — an address in code-s fg, wrapping, never cut; or 8 below, a control of 32 across the row.',
                   'Actions (ghost icon-btn, 8 apart: show, Copy, share; 32 on the phone, 28 on desktop) sit at the right end of the label line, above the value. The label line takes their height, the label sits on its centre, and the padding on top is 8, so the 48 hit area reaches the edge of the row. The value under it takes the full width of the row.']),
        ('facts', ['A summary row is several facts of one thing under one entry, when they change together in one panel (the hotspot network, K37: name, password, band). padding 12; one line per fact: the label in label-s muted-fg, in a column as wide as the longest label, then 16 to the value in body 14/20 fg (a code in code 14/20), lines 4 apart. The value wraps in its own column and is not cut.',
                   'On the right, one chevron 12 in muted-fg, on the centre of the row. The whole row is one target: hover surface2, pressed surface3, focus a ring inside. The row has no label of its own: the fact labels name it, and the panel name is for the screen reader. A fact that is absent has no line.']),
    ], key_width=88))


def states():
    specimens = [
        ('calm', row('Language', 'language', value='English', trail='collapsed')),
        ('hover · surface2', row('Language', 'language', value='English', trail='collapsed', state='hover')),
        ('pressed · surface3', row('Language', 'language', value='English', trail='collapsed', state='pressed')),
        ('focus · F1 ring inward', row('Language', 'language', value='English', trail='collapsed', state='focus')),
        ('disabled · 0.4', row('Language', 'language', value='English', trail='collapsed', state='disabled')),
        ('found · accent-bg-blue, Settings in the toast, fades', row('Language', 'language', value='English', trail='collapsed', state='found')),
        ('destructive · danger', row('Exit', 'logout', danger=True)),
        ('popup · 40', row('My devices', 'devices', trail='link', popup=True)),
        ('popup · with a description, 48', row('Theme', 'dark_mode', 'Dark', trail='link', popup=True)),
    ]
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:264px;">{group([html], 264)}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in specimens)
    return section('Row · states, 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;{STAGE}">{cells}</div>')


def wraps():
    """The person's rows from the phone in Russian (2026-11-06), beside the same rows in English, at the
    phone's column: every text wraps, a chosen value stands under its title."""
    def connection(rows):
        return group(rows)
    english = connection([
        row('Share HWID with providers', 'person_alert', 'Lets providers enforce device limits', control=toggle(True)),
        row('Disable UDP', 'phone_cancel', 'Breaks QUIC, DoH and WebRTC', tone='var(--danger)', control=toggle()),
        row('Xray balancer', 'vpn_lock', value='Least ping', trail='link'),
        row('Mihomo balancer', 'vpn_lock', value='URL test', trail='link'),
        row('Background downloads on Wi-Fi only', 'mobiledata_arrows', control=toggle()),
    ])
    russian = connection([
        row('Передавать HWID провайдерам', 'person_alert', 'Позволяет провайдерам ограничивать число устройств', control=toggle(True)),
        row('Отключить UDP', 'phone_cancel', 'Нарушает работу QUIC, DoH и WebRTC', tone='var(--danger)', control=toggle()),
        row('Балансировщик Xray', 'vpn_lock', value='Мин. задержка', trail='link'),
        row('Балансировщик Mihomo', 'vpn_lock', value='URL-тест', trail='link'),
        row('Фоновые загрузки только по Wi-Fi', 'mobiledata_arrows', control=toggle()),
    ])
    long = connection([
        row('Фоновые загрузки геофайлов и подписок только по Wi-Fi', 'mobiledata_arrows', 'Загрузки, которые вы запускаете сами, идут по любой сети', control=toggle()),
    ])
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:{PHONE}px;">{html}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in [('en · the phone’s CONNECTION', english), ('ru · the same rows: the description wraps, the value sits under the label', russian),
                           ('a two-line label and a two-line description: row 96', long)])
    return section('Wrap · rows 358, text is never cut', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;{STAGE}">{cells}</div>')


def values():
    address = group([value_row('Address', 'https://spellbox.io/sub/8f3ac91e-2b7d-4c55-9e10-6a4f0d2c7b13', actions=('visibility', 'copy'))])
    profile = group([value_row('Address', 'https://spellbox.io/routing/default.json'), value_row('Geoip.dat', 'https://cdn.spellbox.io/geo/geoip.dat')])
    setting = group([value_row('Interval', control=segmented(['Auto', '1 h', '4 h', '12 h', '24 h'], 'Auto', fill=True))])
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:{PHONE}px;">{html}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in [('address shown · actions on the label line, value full width', address), ('facts · the value under the label', profile), ('control across the row · 8 below', setting)])
    return section('Value row · subscription details, Cross-platform AS12, AM12, 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;{STAGE}">{cells}</div>')


def facts():
    network = [('Network name', 'Glitch 7F3A', False), ('Password', '********', True), ('Band', 'Auto', False)]
    long_name = [('Network name', 'Glitch hotspot, living room TV 2', False), ('Password', '********', True)]
    russian = [('Имя сети', 'Glitch 7F3A', False), ('Пароль', '********', True), ('Диапазон', '5 ГГц', False)]
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;width:{PHONE}px;">{group([html])}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for name, html in [('three facts · calm', facts_row(network)), ('hover · surface2 across the row', facts_row(network, state='hover')),
                           ('one band — no Band row · the name at the 32-byte limit', facts_row(long_name)), ('ru · the label column follows the longest', facts_row(russian))])
    return section('Summary row · hotspot network, Cross-platform K37, HS1, 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;{STAGE}">{cells}</div>')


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
        row('My devices', 'devices', trail='link', popup=True),
        row('Manage subscription', 'cart', trail='external', popup=True),
        row('Support', 'help_center', trail='link', popup=True),
        row('Exit', 'logout', danger=True, popup=True),
    ], 328), 328, THUMB_H)
    code_card = (f'<div style="width:328px;box-sizing:border-box;border-radius:12px;background:var(--surface);'
                 f'padding:12px;display:flex;flex-direction:column;gap:12px;"><div style="display:flex;justify-content:space-between;align-items:center;">'
                 f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);">Authorization code</span>{icon_btn("copy")}</div>'
                 f'<span style="font:400 14px/20px {MONO};letter-spacing:0.03em;color:var(--fg);">**** **** **** ****</span></div>')
    own = thumb(code_card, 328, THUMB_H)
    desk = thumb(overline('Subscription') + '<div style="height:12px;"></div>' + group([
        value_row('Address', 'https://spellbox.io/********', actions=('visibility_off', 'copy'), button_size=DESK_ICON_BTN),
    ], DRAWER_BODY, radius=DESK_ROUND_CARD) + '<div style="height:24px;"></div>' + overline('Updates') + '<div style="height:12px;"></div>' + group([
        value_row('Interval', control=segmented(['Auto', '1 h', '4 h', '12 h', '24 h'], 'Auto', fill=True, height=DESK_SEGMENT)),
    ], DRAWER_BODY, radius=DESK_ROUND_CARD), DRAWER_BODY, THUMB_H)
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(phone, 'Phone Settings · the app', 'Cross-platform NM1, NM2, the Routing screen (NM3, NM6–NM8), Info (IM1)', 260)
            + kind(popup, 'Profile and settings · the extension', 'Extension New E1, E4, D2, D3, D4', 260)
            + kind(own, 'Not a block · its own card', 'authorization code E1, subscription summary K11, Geo files K17, rule group K16, connection card K22', 260)
            + kind(desk, 'Desktop drawer · the app', 'Cross-platform AS12, AP10 subscription details, AS14 link confirmation, SS5 Share', 260)
            + '</div>')
    return section('Kinds', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    rules = notes([
        ('Group', 'The items of one section share one block — a surface fill with no ring; the section overline stands above it, and the blocks are 24 apart. In the popup the rows are 40, on the phone 48. Rows inside are separated by a border line from the row inset, not by a gap. The row label is Fira Sans 500 14.'),
        ('Its own card', 'A separate card is only for a thing with its own content and state, never for one setting. For example: the authorization code in E1, a subscription summary, Geo files with a download, a rule group.'),
    ])
    body = (top
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{wraps()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{values()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{facts()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>'
            + rules)
    return card(1240, body)
