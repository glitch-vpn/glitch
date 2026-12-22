# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

SCRIM = 'background:var(--overlay);'
PANEL = 'background:var(--surface);box-shadow:inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider);'


def nav_pill():
    tabs = [('home', True, 'Home'), ('hard_drive', False, ''), ('settings', False, ''), ('account_circle', False, '')]
    items = ''
    for name, active, label in tabs:
        if active:
            items += (f'<div style="height:40px;border-radius:999px;background:var(--accent-blue-fg);display:flex;gap:8px;padding:0 12px;align-items:center;">'
                      f'{glyph(name, 24, "var(--bg)")}<span style="font:500 12px/16px {TEK};color:var(--bg);">{label}</span></div>')
        else:
            items += f'<div style="height:40px;padding:0 12px;display:flex;align-items:center;justify-content:center;">{glyph(name, 24)}</div>'
    return (f'<div style="position:absolute;left:0;right:0;bottom:16px;display:flex;justify-content:center;">'
            f'<div style="height:56px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv);'
            f'display:flex;gap:12px;padding:8px;align-items:center;">{items}</div></div>')


def popup_home():
    """The extension home under the scrim, sketched: top bar, mascot, server card, bottom nav."""
    return (
        f'<div style="height:48px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 16px;">'
        f'{bar("96px", 12)}<div style="width:24px;height:24px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
        f'<div style="position:absolute;left:110px;top:96px;width:140px;height:140px;border-radius:999px;background:var(--accent-bg-blue);box-shadow:0 0 0 1px var(--border);"></div>'
        f'<div style="position:absolute;left:0;right:0;top:260px;display:flex;flex-direction:column;align-items:center;gap:8px;">{bar("80px", 8)}{bar("160px", 10)}</div>'
        f'<div style="position:absolute;left:16px;right:16px;top:328px;height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--surface3);'
        f'display:flex;align-items:center;gap:12px;padding:0 12px;">{flag()}'
        f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar("88px", 8)}{bar("60px", 6)}</div></div>'
        + nav_pill())


def anatomy():
    rows = ''
    for icon_name, width in [('public', '62%'), ('dns', '48%'), ('devices', '55%'), ('playlist_add_check', '40%'), ('support_agent', '58%'), ('speed', '44%')]:
        rows += (f'<div style="min-height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);'
                 f'display:flex;align-items:center;gap:12px;padding:0 12px;flex-shrink:0;">{glyph(icon_name, 16, "var(--strong-muted)")}'
                 f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar(width, 8)}{bar("30%", 6)}</div></div>')
    sheet = (
        f'<div style="position:absolute;left:0;right:0;bottom:0;height:480px;border-radius:24px 24px 0 0;{PANEL}'
        f'padding:8px 16px 16px;display:flex;flex-direction:column;gap:12px;">'
        f'<div style="width:48px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;flex-shrink:0;"></div>'
        f'<div style="min-height:32px;display:flex;align-items:center;gap:8px;flex-shrink:0;">'
        f'<div style="width:32px;height:32px;display:flex;align-items:center;justify-content:center;flex-shrink:0;">{glyph("timer_off", 16, "var(--warning-mark)")}</div>'
        f'<span style="flex:1;min-width:0;font:400 16px/24px {TEK};color:var(--fg);">Free trial has ended</span>{icon_btn()}</div>'
        f'<div style="flex:1;min-height:0;position:relative;overflow:hidden;">'
        f'<div style="display:flex;flex-direction:column;gap:8px;">'
        f'<span style="font:400 14px/20px {FIRA};color:var(--muted-fg);">Subscribe to keep the premium features: every server, a whitelist, up to 5 devices.</span>'
        f'{rows}</div>'
        f'<div style="position:absolute;left:0;right:0;bottom:0;height:36px;background:linear-gradient(to top,var(--surface),transparent);"></div></div>'
        f'{primary("View plans")}'
        f'</div>')
    frame = (f'<div style="position:absolute;left:32px;top:24px;width:360px;height:600px;border-radius:16px;overflow:hidden;'
             f'background:var(--bg);box-shadow:0 0 0 1px var(--border);">{popup_home()}'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div>{sheet}</div>')
    zones = zone(45, 166, 334, 38) + zone(45, 210, 334, 349) + zone(45, 565, 334, 46)
    marks = callouts([
        (328, 54, 44, 'scrim', 'overlay, flat, no blur · bottom nav goes under it'),
        (236, 154, 92, 'handle', '48×4 · radius full · divider 80% · 8 from the top, centred'),
        (212, 176, 140, 'title', 'title 16/24 · fg · wraps, up to 2 lines, never cut'),
        (376, 185, 186, 'close', 'F1 ghost icon-btn 32 · close · no fill or ring · browser and desktop always, phone never'),
        (379, 204, 236, 'header', 'min-height 32 · icon 16 in a 32 box, color by role'),
        (392, 290, 296, 'panel', 'surface · radius 24 on top · ring 1 border + inset 1 divider on top · no shadow · padding 8 16 16 · gap 12 · max 80%: 480 of 600'),
        (379, 384, 396, 'body', 'by content; past max, scroll inside, header stays, fade 36 to surface below'),
        (379, 588, 588, 'footer', 'actions last in content; pinned below while scrolling · width = panel inner width'),
    ], 440, 264, 648)
    stage = (f'<div style="position:relative;width:720px;height:648px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{zones}{marks}</div>')
    return section('Anatomy · Extension New C3, popup 360 × 600', stage)


def constraints():
    table = ctable([
        ('when', ['Everything but confirmations: reading, a form, a choice, steps. A destructive action, or confirming that you are leaving the app, → dialog (F13, the neutral kind).']),
        ('height', ['By content. At most 80% of the screen: popup 480 of 600, phone 675 of 844.',
                    'A short sheet (a proposal, #909): where the pinned header would leave the body less than 144, three rows of 48 — a small phone with the keyboard up — the header scrolls away with the body and the handle alone stays; there is no fade. A field that takes the caret scrolls up to the handle (Cross-platform AM35). A pinned footer takes at most 40% of the height the keyboard leaves, then scrolls.',
                    'Rejected: one line for the title (it is never cut), a smaller title, the handle going too (it is the way to close).']),
        ('width', ['The full width of the app column: 360 in the popup, 390 on the phone. The panel is never wider than 500.']),
        ('title', ['Wraps, up to 2 lines, never cut.',
                   f'Popup 360, header with an icon and ×, title 248 = 360 − 2 × 16 − icon 40 − × 40: {budget_text(248)}.',
                   f'Phone 390, header with an icon and no ×, title 318 = 390 − 2 × 16 − icon 40: {budget_text(318)}.',
                   'Localized titles are written to the budget. At a large text size the title takes the lines it needs (a proposal, #909).']),
        ('close', ['A tap on the scrim, Esc, a swipe down on the handle past 30% of the height.',
                   '× follows the platform: in the browser and on desktop a sheet always has ×, so the extension popup keeps it. The phone has no × — swipe, back, or the scrim. Mobile UI running on desktop gets × too.']),
        ('exit', ['Closing after useful unfinished work — the link is in and checked, the servers are in, “Add” was not pressed — opens F13 “Stop adding?” whichever way it closes. With no such work the sheet closes at once.']),
        ('stacking', ['One sheet at a time; a new one replaces the current one.',
                      'A stepper changes the content inside the same sheet; the height animates.',
                      'A step inward (a provider → its servers, Cross-platform K11) also changes that sheet’s content: ← goes in front of the title — an F1 icon-btn arrow_back, as in F12, in the icon’s place when there was one; ← brings the previous content back.',
                      'A dialog (F13) can open over the sheet; the sheet stays under its scrim.']),
        ('focus', ['On the first field, otherwise on the primary button. Tab does not leave the sheet.']),
        ('motion', ['See F14.']),
    ])
    platforms = ptable(['where', 'width', 'max', '×'], [
        ['popup 360×600', '360', '480 (80%)', 'yes'],
        ['phone 390×844', '390', '675 (80%)', 'no'],
        ['desktop 744 / 1180', 'no sheet → drawer (F12)', '—', '—'],
        ['tablet, landscape', 'no sheet → drawer (F12) touch', '—', '—'],
        ['tablet, portrait', '500, centred on the screen', '80%', 'no'],
    ], '152px minmax(0,1fr) 96px 56px')
    return (f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:24px;">'
            f'{section("Limits", table)}{section("Platforms", platforms)}</div>')


def thumb(sheet_h, inner, phone=False):
    top = (f'<div style="height:32px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 8px;">'
           f'{bar("56px", 8)}<div style="width:12px;height:12px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
           f'<div style="position:absolute;left:76px;top:48px;width:68px;height:68px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
           f'<div style="position:absolute;left:8px;right:8px;top:128px;display:flex;flex-direction:column;align-items:center;gap:8px;">{bar("60px", 6)}{bar("112px", 6)}</div>')
    nav = ('<div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
           '<div style="height:32px;width:152px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')
    if phone:
        top = (f'<div style="height:24px;display:flex;align-items:center;justify-content:space-between;padding:0 12px;">{bar("20px", 5)}{bar("28px", 5)}</div>'
               f'<div style="height:32px;display:flex;align-items:center;justify-content:center;">{bar("72px", 8)}</div>'
               f'<div style="position:absolute;left:72px;top:76px;width:76px;height:76px;border-radius:999px;background:var(--accent-bg-blue);"></div>')
        nav = ('<div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
               '<div style="height:32px;width:168px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')
    return (f'<div style="position:relative;width:220px;height:300px;border-radius:8px;background:var(--bg);overflow:hidden;box-shadow:0 0 0 1px var(--border);">'
            f'{top}{nav}<div style="position:absolute;inset:0;{SCRIM}"></div>'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:{sheet_h}px;border-radius:16px 16px 0 0;{PANEL}'
            f'padding:4px 8px 8px;display:flex;flex-direction:column;gap:8px;">'
            f'<div style="width:32px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;flex-shrink:0;"></div>'
            f'{inner}</div></div>')


def thumb_header(icon_name, color, title_w, close=True):
    tail = icon_btn("close", 20, 12, 4) if close else ''
    return (f'<div style="display:flex;align-items:center;gap:8px;flex-shrink:0;min-height:20px;">{glyph(icon_name, 12, color)}'
            f'{bar(title_w, 8, "var(--divider)")}<div style="flex:1;"></div>{tail}</div>')


def kinds():
    row = lambda: (f'<div style="height:24px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                   f'{bar("12px", 8, "var(--surface3)")}{bar("50%", 5)}</div>')
    info = thumb(176, thumb_header('timer_off', 'var(--accent-yellow)', '96px')
                 + f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("92%", 5)}{bar("60%", 5)}</div>'
                 + row() + row()
                 + f'<div style="flex:1;"></div>{primary(bar("72px", 5, "var(--divider)"), height=24, n=2, radius=4)}')
    swatch = lambda token: f'<div style="width:12px;height:12px;border-radius:999px;background:var({token});box-shadow:0 0 0 1px var(--border);"></div>'
    options = ''
    for i, token in enumerate(['--main-dark-theme', '--main-light-theme', '--main-light-theme', '--main-light-theme']):
        selected = i == 0
        options += (f'<div style="height:24px;border-radius:8px;background:{SELECTED_ROW if selected else "var(--surface)"};'
                    f'box-shadow:{"none" if selected else "inset 0 0 0 1px var(--border)"};display:flex;align-items:center;gap:8px;padding:0 8px;">'
                    f'{swatch(token)}{bar("44%", 5, SELECTED_ROW_PLACEHOLDER if selected else "var(--surface3)")}<div style="flex:1;"></div>'
                    f'{glyph("check_circle", 12, "var(--accent-green-fg)") if selected else ""}</div>')
    choice = thumb(176, thumb_header('palette', 'var(--fg)', '40px') + f'<div style="display:flex;flex-direction:column;gap:4px;">{options}</div>')
    code = ''.join(f'<div style="width:24px;height:28px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px {"var(--fg)" if i == 2 else "var(--border)"};'
                   f'{"outline:2px solid var(--focus);outline-offset:2px;" if i == 2 else ""}"></div>' for i in range(6))
    form = thumb(176, thumb_header('shield_lock', 'var(--fg)', '72px')
                 + f'<div style="height:24px;border-radius:8px;background:var(--accent-bg-yellow);box-shadow:inset 0 0 0 1px var(--warning-mark);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                   f'{glyph("warning", 12, "var(--warning-mark)")}{bar("70%", 5, "var(--accent-yellow)", "opacity:0.5;")}</div>'
                 + bar('46%', 5)
                 + f'<div style="display:flex;gap:4px;">{code}</div>'
                 + bar('62%', 5, 'var(--accent-blue)', 'opacity:0.6;'))
    steps = ''.join(f'<div style="flex:1;height:4px;border-radius:999px;background:{"var(--accent-blue)" if i < 2 else "var(--surface3)"};"></div>' for i in range(4))
    stepper = thumb(236, thumb_header('vpn_lock', 'var(--fg)', '80px', close=False)
                    + f'<div style="display:flex;gap:4px;">{steps}</div>'
                    + f'<div style="height:64px;border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:8px;display:flex;flex-direction:column;gap:4px;">'
                      f'{bar("60%", 5)}{bar("80%", 5)}{bar("44%", 5)}</div>'
                    + f'<div style="display:flex;gap:8px;">{bar("30%", 5)}{bar("24%", 5)}</div>'
                    + f'<div style="flex:1;"></div>{secondary(bar("52px", 5, "var(--divider)"), height=24, radius=4)}', phone=True)
    stars = ''.join(glyph('star', 16, 'var(--warning-mark)') for _ in range(5))
    store = ''.join(f'<div style="height:24px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:8px;padding:0 8px;">'
                    f'<div style="width:12px;height:12px;border-radius:4px;background:var(--surface3);"></div>{bar("46%", 5)}</div>' for _ in range(2))
    review = thumb(208, thumb_header('reviews', 'var(--accent-yellow)', '88px')
                   + f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("70%", 5)}</div>'
                   + f'<div style="display:flex;gap:4px;justify-content:center;">{stars}</div>{store}'
                   + f'<div style="display:flex;justify-content:center;">{bar("40%", 5, "var(--muted-fg)")}</div>')
    grid = (f'<div style="display:flex;justify-content:space-between;">'
            + kind(info, 'Info / promo', 'Extension New C1, C2, C3, C4')
            + kind(choice, 'Choice', 'Extension New D6 · theme')
            + kind(form, 'Form', 'Extension New D5 · turn off 2FA')
            + kind(stepper, 'Stepper · phone, no ×', 'Cross-platform AM1–AM6')
            + kind(review, 'Review', 'Extension New C5 · stars and stores')
            + '</div>')
    return section('Kinds', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}{constraints()}</div>'
    titles = title_band([
        ('popup 360 · sheet with an icon and ×', 360, 16, '24px 24px 0 0', ('icon', 'timer_off'), True, 'Free trial ended — subscribe to keep Glitch'),
        ('phone 390 · sheet with an icon, no ×', 390, 16, '24px 24px 0 0', ('icon', 'vpn_lock'), False, 'Subscription added: servers show in the list after Update'),
    ])
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
