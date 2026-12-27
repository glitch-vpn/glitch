# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from desk import *

# The drawer header's title: its body less × and the gap beside it, and less ← as well in replaced content.
TITLE_WIDTH = DRAWER_BODY - (DESK_ICON_BTN + HEADER_GAP)
TITLE_WIDTH_WITH_BACK = TITLE_WIDTH - (DESK_ICON_BTN + HEADER_GAP)


def anatomy_simple():
    window = scaled(simple_window(), SIMPLE_WINDOW, 730, 0.5, 24, 24)
    zones = zone(136, 50, 252, 24) + zone(136, 74, 252, 289)
    marks = callouts([
        (344, 34, 28, 'window chrome', 'top-bar 40 and rail 56 — outside the scrim · drawer full height: top-bar to status bar'),
        (390, 100, 80, 'panel', '536, fixed · surface · 1 border by the shell · no radius, no shadow · padding 12 16'),
        (380, 62, 146, 'close', 'F1 ghost icon-btn 28 · close'),
        (388, 74, 186, 'header', 'from 48 · title 16/24 on the left, up to 2 lines · ← arrow_back in replaced content'),
        (388, 220, 236, 'body', 'fills the rest, scrolls inside · thin scrollbar: on hover and while scrolling'),
        (90, 290, 284, 'scrim', 'overlay, flat, no blur · 152 = 744 − 56 − 536 · Home under it, shifted left'),
        (388, 349, 344, 'footer', 'only for actions other than close; in a stepper, full-width secondary at the foot'),
        (391, 379, 410, 'status bar', 'bottom-status-bar — not in scrim'),
    ], 428, 256, 552)
    stage = (f'<div style="position:relative;width:698px;height:552px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{zones}{marks}</div>')
    return section('Anatomy · Cross-platform AS2, simple window 744 × 730, scale 0.5', stage)


def anatomy_advanced():
    window = scaled(advanced_window(add_config_body(scrollbar=False)), 1180, 730, 0.4, 24, 24)
    zones = zone(288, 64, 201.6, 244)
    marks = callouts([
        (483, 55, 44, 'header', 'the same: title 16 on the left, close 28 on the right'),
        (494, 140, 100, 'drawer', 'the same drawer 536 · box is the content’s panel: left 56, top 0, right 0, bottom 0'),
        (200, 200, 164, 'scrim over table', 'overlay over the server table · a click on it closes'),
        (494, 290, 228, 'after Done', 'the drawer closes — back to the advanced Home'),
    ], 528, 236, 340)
    stage = (f'<div style="position:relative;width:776px;height:340px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{zones}{marks}</div>')
    return section('The same drawer in advanced · Cross-platform AP2, window 1180 × 730, scale 0.4', stage)


def constraints():
    return section('Limits', ctable([
        ('when', ['Everything the phone does with a sheet (F6): reading, a form, a choice, steps. Destructive → dialog (F13).']),
        ('width', ['536, the maximum width of the available area — it does not grow with the window. In the simple window 744 the scrim keeps 152; Home does not narrow — it shifts left with the drawer, and what does not fit lies under the panel. Notification centre K30 uses this drawer on the phone too: width min(536, the area’s width), and in the 390 frame it is full width.']),
        ('title', ['Wraps, up to 2 lines, never cut; the header is from 48 — two lines of 24.',
                   f'Title {TITLE_WIDTH} = {DRAWER} − 2 × 16 − (× {DESK_ICON_BTN} + gap {HEADER_GAP}): {budget_text(TITLE_WIDTH)}.',
                   f'With ← in replaced content {TITLE_WIDTH_WITH_BACK} = {TITLE_WIDTH} − (← {DESK_ICON_BTN} + gap {HEADER_GAP}): {budget_text(TITLE_WIDTH_WITH_BACK)}.',
                   'Localized titles are written to the budget.']),
        ('close', ['×, Esc, a click on the scrim: they close the whole from any step. × and ← are ghost icon-btn 28: no fill until hover, no ring.',
                   'After useful unfinished work — the link is in and checked, the servers are in, “Add” was not pressed — any close opens F13 “Stop adding?”. With no such work the drawer closes at once.']),
        ('back', ['In replaced content ← returns to the previous step, where it was left, and so does the system’s Back where there is one; from the first step Back closes the drawer (the person, 2026-12-27, #1287). Do not add a Cancel button.']),
        ('stacking', ['One drawer stands at a time: one opened from another comes over it and takes its place (F14).',
                      'A dialog (F13) can open over it; the drawer stays under its scrim.',
                      'The window chrome — top-bar, rail, status bar — sits outside the drawer’s scrim, which the rounded corners of the content’s panel cut (Cross-platform K2). The chrome is the drawer’s own surface, so the drawer’s border goes on from its left edge along the top-bar and the status bar.']),
        ('body', ['Scrolls inside; the scrollbar is thin, visible on hover and while scrolling. The header and the footer stay put.']),
        ('touch', ['A tablet in landscape (width from 840 and height from 480, Cross-platform K36): the drawer replaces every F6 sheet — on the mobile token reach: controls 40, ← and × are icon-btn 32 with a 48 hit area, rows 48. Width 536, from the system status bar to the bottom of the screen; close with ×, a tap on the scrim, or the system’s Back from the first step.']),
        ('advanced', ['The same drawer, no separate kind: it slides over the body to the right of the rail, and the scrim covers the server table. The box is the body to the right of the rail, full height: left 56, top 0, right 0, bottom 0.',
                      'After Done the drawer closes and the advanced Home returns.']),
        ('motion', ['See F14.']),
    ], key_width=80))


def platforms():
    return section('Platforms', ptable(
        ['', 'extension popup 360×600', 'phone 390×844', 'desktop simple 744×730', 'desktop advanced 1180×730', 'tablet, landscape 1280×800'],
        [
            ['reading, form, steps', 'sheet (F6)', 'sheet (F6)', 'drawer (F12)', 'drawer (F12)', 'drawer (F12) · touch'],
            ['choice and menu', 'sheet (F6)', 'sheet (F6)', 'by content: dropdown or drawer', 'by content: dropdown or drawer', 'drawer (F12) · touch; ⋮ and long-press menus — F18'],
            ['a destructive action or leaving the app', 'dialog (F13)', 'dialog (F13)', 'dialog (F13) · top-bar outside the scrim', 'dialog (F13) · top-bar outside the scrim', 'dialog (F13), 358'],
            ['promo on open', 'banner (the F13 kind, G9)', '—', '—', '—', '—'],
        ],
        '208px repeat(5,minmax(0,1fr))'))


def mini_window(body, panel=''):
    rail_items = ('<div style="width:12px;height:12px;border-radius:4px;background:var(--accent-blue);"></div>'
                  + ''.join('<div style="width:8px;height:8px;border-radius:4px;background:var(--surface3);"></div>' for _ in range(2)))
    drawer = ''
    if panel:
        drawer = (f'<div style="position:absolute;left:20px;top:12px;right:0;bottom:12px;border-radius:4px 0 0 4px;{SCRIM}"></div>'
                  f'<div style="position:absolute;top:12px;right:0;bottom:12px;width:144px;box-sizing:border-box;background:var(--surface);box-shadow:inset 1px 1px 0 0 var(--border),inset 0 -1px 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:8px;">'
                  f'{panel}</div>')
    return (f'<div style="position:relative;width:240px;height:196px;border-radius:8px;overflow:hidden;background:var(--surface);box-shadow:0 0 0 1px var(--border);">'
            f'<div style="height:12px;background:var(--surface);display:flex;justify-content:flex-end;align-items:center;gap:4px;padding:0 4px;">'
            f'{bar("3px", 3, "var(--fg)")}{bar("3px", 3, "var(--fg)")}</div>'
            f'<div style="position:absolute;left:0;top:12px;bottom:12px;width:20px;display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px;background:var(--surface);">{rail_items}</div>'
            f'<div style="position:absolute;left:20px;right:0;top:12px;bottom:12px;border-radius:4px 0 0 4px;background:var(--bg);"></div>'
            f'<div style="position:absolute;left:24px;right:0;top:12px;bottom:12px;">{body}</div>'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:12px;background:var(--surface);display:flex;align-items:center;gap:8px;padding:0 4px;">'
            f'{bar("16px", 3, "var(--accent-green)")}{bar("24px", 3)}</div>{drawer}</div>')


def mini_header(back=False):
    lead = icon_btn('arrow_back', 12, 12, 4) if back else ''
    return (f'<div style="display:flex;align-items:center;gap:4px;flex-shrink:0;min-height:12px;">{lead}{bar("52px", 6, "var(--divider)")}'
            f'<div style="flex:1;"></div>{icon_btn("close", 12, 12, 4)}</div>')


def mini_home():
    return ('<div style="position:absolute;left:12px;top:24px;width:48px;height:48px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
            f'<div style="position:absolute;left:8px;top:84px;display:flex;flex-direction:column;gap:4px;align-items:center;width:56px;">{bar("40px", 4)}{bar("52px", 4)}</div>')


def mini_steps(gap=4):
    return (f'<div style="display:flex;gap:{gap}px;">'
            + ''.join(f'<div style="flex:1;height:2px;border-radius:999px;background:{"var(--accent-blue)" if i < 2 else "var(--surface3)"};"></div>' for i in range(4))
            + '</div>')


def kinds():
    form = mini_window(mini_home(), panel=(
        mini_header() + mini_steps()
        + f'<div style="height:44px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
          f'{bar("50%", 3)}{bar("70%", 3)}{bar("40%", 3)}</div>{bar("60%", 3)}<div style="flex:1;"></div>'
        + secondary(bar('32px', 3, 'var(--divider)'), height=16, radius=4)))
    rows = ''.join(f'<div style="height:16px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:4px;padding:0 4px;">'
                   f'{bar("8px", 6, "var(--surface3)")}{bar("40%", 3)}</div>' for _ in range(3))
    info = mini_window(mini_home(), panel=(
        mini_header() + f'<div style="display:flex;align-items:center;gap:4px;">{glyph("check_circle", 12, "var(--accent-green-fg)")}{bar("60%", 4)}</div>'
        + bar('80%', 3) + rows + '<div style="flex:1;"></div>' + secondary(bar('24px', 3, 'var(--divider)'), height=16, radius=4)))
    replaced = mini_window(mini_home(), panel=(
        mini_header(back=True) + ''.join(f'<div style="height:16px;border-radius:4px;background:{SELECTED_ROW if i == 1 else "transparent"};'
                                         f'box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;gap:4px;padding:0 4px;">'
                                         f'{bar("6px", 6, SELECTED_ROW_PLACEHOLDER if i == 1 else "var(--surface3)")}'
                                         f'{bar("46%", 3, SELECTED_ROW_PLACEHOLDER if i == 1 else "var(--surface3)")}</div>' for i in range(5))))
    adv_rows = ''.join(f'<div style="height:8px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--surface3);'
                       f'background:{SELECTED_ROW if i == 2 else "transparent"};"></div>' for i in range(11))
    advanced = (f'<div style="position:relative;width:240px;height:148px;border-radius:8px;overflow:hidden;background:var(--surface);box-shadow:0 0 0 1px var(--border);">'
                f'<div style="height:8px;background:var(--surface);"></div>'
                f'<div style="position:absolute;left:16px;top:8px;right:0;bottom:0;border-radius:4px 0 0 0;background:var(--bg);"></div>'
                f'<div style="position:absolute;left:0;top:8px;bottom:0;width:16px;background:var(--surface);display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:4px;">'
                f'<div style="width:8px;height:8px;border-radius:4px;background:var(--accent-blue);"></div>{bar("6px", 6, "var(--surface3)")}{bar("6px", 6, "var(--surface3)")}</div>'
                f'<div style="position:absolute;left:20px;top:8px;bottom:0;width:136px;box-shadow:inset -1px 0 0 0 var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
                f'<div style="height:8px;border-radius:4px;background:var(--surface2);box-shadow:inset 0 0 0 1px var(--border);"></div>{adv_rows}</div>'
                f'<div style="position:absolute;left:156px;right:0;top:8px;bottom:0;display:flex;flex-direction:column;align-items:center;gap:4px;padding-top:12px;">'
                f'<div style="width:32px;height:32px;border-radius:999px;background:var(--accent-bg-blue);"></div>{bar("40px", 3)}</div>'
                f'<div style="position:absolute;left:16px;top:8px;right:0;bottom:0;border-radius:4px 0 0 0;{SCRIM}"></div>'
                f'<div style="position:absolute;top:8px;right:0;bottom:0;display:flex;">'
                f'<div style="width:108px;flex-shrink:0;background:var(--surface);box-shadow:inset 1px 1px 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:4px;">'
                f'{mini_header()}{mini_steps(4)}'
                f'<div style="height:32px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);padding:4px;display:flex;flex-direction:column;gap:4px;">'
                f'{bar("60%", 3)}{bar("80%", 3)}</div><div style="flex:1;"></div>{secondary(bar("24px", 3, "var(--divider)"), height=12, radius=4)}</div></div></div>')
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(form, 'Form / stepper', 'Cross-platform AS1–AS5', 240)
            + kind(info, 'Info / reading', 'Cross-platform AS6 · Subscription added', 240)
            + kind(replaced, 'Replaced content · ← back', 'Cross-platform SS4, SS5, AS12', 240)
            + kind(advanced, 'The same drawer in advanced', 'Cross-platform AP1–AP6 · scrim over the table', 240)
            + '</div>')
    return section('Kinds', grid)


def build():
    left = f'<div style="display:flex;flex-direction:column;gap:24px;flex-shrink:0;">{anatomy_simple()}{anatomy_advanced()}</div>'
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{left}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    titles = title_band([
        ('drawer 536 · ×', 536, 16, '0', None, True, 'Add a configuration from a subscription link, a file, or a QR code on another device'),
        ('drawer 536 · ← and ×', 536, 16, '0', 'arrow_back', True, 'Add a configuration from a subscription link, a file or a QR code on another device'),
    ], button_size=DESK_ICON_BTN)
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{platforms()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
