# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *
from desk import *
from f6 import PANEL, nav_pill


def devices_screen():
    """Extension New E3b under the scrim: back bar, three device cards, bottom nav."""
    cards = ''
    for icon_name in ['extension', 'smartphone', 'send']:
        cards += (f'<div style="height:56px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);'
                  f'display:flex;align-items:center;gap:12px;padding:0 12px;">{glyph(icon_name, 16, "var(--strong-muted)")}'
                  f'<div style="flex:1;display:flex;flex-direction:column;gap:8px;">{bar("88px", 8)}{bar("152px", 6)}</div>{glyph("more_vert", 16, "var(--muted-fg)")}</div>')
    return (f'<div style="height:48px;background:var(--surface);display:flex;align-items:center;gap:8px;padding:0 16px;">'
            f'{glyph("arrow_back", 24)}{bar("112px", 10)}<div style="flex:1;"></div>{bar("28px", 8)}</div>'
            f'<div style="position:absolute;left:16px;right:16px;top:64px;display:flex;flex-direction:column;gap:8px;">{cards}</div>{nav_pill()}')


E3B = ('delete_forever', 'Delete device?', 'The device leaves the account and its slot is freed.', 'Cancel', 'Delete')
EXIT = ('playlist_remove', 'Stop adding?',
        'Nothing will be saved.', 'Cancel', 'Stop')
DISGUISE = ('visibility_off', 'Switch to Fast Weather?', 'The app closes. The VPN stays on.', 'Cancel', 'Switch')


def anatomy():
    dialog = dialog_card(*E3B, scope=('smartphone', 'Mom’s phone', 'Samsung Galaxy S24 Ultra Enterprise Edition, Android 14'))
    frame = (f'<div style="position:absolute;left:32px;top:24px;width:360px;height:600px;border-radius:16px;overflow:hidden;'
             f'background:var(--bg);box-shadow:0 0 0 1px var(--border);">{devices_screen()}'
             f'<div style="position:absolute;inset:0;{SCRIM}display:flex;align-items:center;justify-content:center;padding:16px;">{dialog}</div></div>')
    marks = callouts([
        (332, 84, 60, 'scrim', 'overlay, flat, no blur · a tap does nothing'),
        (376, 168, 132, 'card', 'centred · radius 16 · surface · ring 1 border · no shadow · padding 24 · gap 16 · column width − 16 each side'),
        (112, 196, 204, 'icon', 'box 40 r8 · glyph 24 · destructive: accent-bg-pink + accent-pink · neutral: surface2 + fg'),
        (240, 248, 256, 'title', 'title 16/24 · a question with a verb · up to 2 lines, never cut'),
        (362, 286, 304, 'body', 'body 14/20 · muted-fg · the consequence, never “Are you sure?”'),
        (364, 360, 360, 'scope', 'optional · name in fg, one line; model below in muted-fg, up to 2 lines · icon 16 · bg, ring border, radius 12, padding 12'),
        (364, 440, 428, 'actions', 'two equal F1 buttons, gap 12 · Cancel on the left, the verb on the right (danger; neutral uses primary)'),
        (137, 462, 492, 'focus', 'on Cancel: Enter presses Cancel · Tab and arrows stay in dialog'),
    ], 440, 264, 648)
    stage = (f'<div style="position:relative;width:720px;height:648px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{marks}</div>')
    return section('Anatomy · Extension New E3b, popup 360 × 600', stage)


def desktop():
    dialog = dialog_card(*EXIT, width='400px', button_height=DESK_CONTROL)
    window = scaled(simple_window(dialog=dialog, subscription=True), SIMPLE_WINDOW, 730, 0.5, 24, 24)
    marks = callouts([
        (340, 34, 36, 'top-bar outside scrim', 'add and notices blocked — 0.4 · window buttons stay live'),
        (370, 120, 104, 'drawer under scrim', 'F12 after useful work · stays open'),
        (310, 214, 176, 'dialog 400', 'centred in the area under the top-bar · at any window width'),
        (48, 300, 260, 'scrim', 'overlay, flat · rail, body, status bar and drawer — under it'),
    ], 428, 200, 416)
    stage = (f'<div style="position:relative;width:642px;height:416px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{window}{marks}</div>')
    return section('Desktop · Cross-platform AS7, simple window 744 × 730, scale 0.5', stage)


def exit_specimen():
    dialog = dialog_card(*EXIT, width='400px', button_height=DESK_CONTROL)
    stage = (f'<div style="position:relative;width:448px;height:416px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{dialog}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 400</span></div>')
    return section('Stop adding? · dismiss after useful work', stage)


def neutral_specimen():
    dialog = dialog_card(*DISGUISE, verb_kind='primary', width='358px', tone='neutral')
    stage = (f'<div style="position:relative;width:406px;height:360px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{dialog}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 358</span></div>')
    return section('Neutral confirmation · Cross-platform NM35, change of look', stage)


# The app's news with a way out of it: a newer version (Cross-platform K47, B-0149). Its notes are the release's own,
# in the user's language; the verb opens the place the app was installed from.
RELEASE_NOTES = [
    'Auto picks the fastest server sooner after a network change.',
    'A slow subscription no longer holds up the update of the others.',
]


def release_content(security=False):
    warning = (f'<div style="display:flex;align-items:center;gap:8px;padding:12px;border-radius:12px;background:var(--accent-bg-yellow);'
               f'box-shadow:inset 0 0 0 1px var(--warning-mark);">{glyph("warning", 16, "var(--warning-mark)")}'
               f'<span style="font:400 12px/16px {FIRA};color:var(--warning-fg);">This version fixes a security issue.</span></div>'
               if security else '')
    installed = (f'<div style="display:flex;align-items:baseline;gap:8px;">'
                 f'<span style="font:500 12px/16px {TEK};color:var(--muted-fg);">Installed</span>'
                 f'<span style="font:400 12px/16px {MONO};color:var(--strong-muted);">1.0.1</span></div>')
    notes = ''.join(f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">{n}</span>' for n in RELEASE_NOTES)
    opens = f'<span style="font:400 12px/16px {FIRA};color:var(--muted-fg);">{"Opens the release on GitHub." if security else "Opens Google Play."}</span>'
    return f'{warning}{installed}<div style="display:flex;flex-direction:column;gap:8px;">{notes}</div>{opens}'


def release_specimen():
    plain = dialog_card('download', 'Glitch VPN 1.4.0', '', 'Later', 'Update', verb_kind='secondary', width='358px',
                        tone='neutral', content=release_content())
    security = dialog_card('shield_lock', 'Glitch VPN 1.4.1', '', 'Later', 'Update', verb_kind='secondary', width='358px',
                           tone='warning', content=release_content(security=True))
    stage = (f'<div style="position:relative;width:812px;height:440px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;gap:32px;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{plain}</div>'
             f'<div style="position:relative;">{security}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 358</span></div>')
    return section('News with an outbound link · Cross-platform K47, a new version and a security fix · approved 2026-12-04 B-0149', stage)


# A confirmation that takes two steps (Cross-platform K15, B-0701): the step indicator over the icon, as the first run
# draws it (K44) — 4 bars, gap 8, sharing the width, the steps reached in accent-green; the second step replaces the
# first in the same card, and a step that asks for a keep counts down in its body.
def steps_head(step, steps=2):
    bars = ''.join(bar('auto', 4, 'var(--accent-green)' if i < step else 'var(--surface3)', 'flex:1 1 0;') for i in range(steps))
    return f'<div style="display:flex;gap:8px;">{bars}</div>'


KILL_SWITCH_ON = ('block', 'Turn on kill switch?',
                  'Apps reach the internet only through the VPN, even after you disconnect or restart. Glitch also launches at sign-in. If the app does not open, search the Start menu for Kill switch.',
                  'Cancel', 'Turn on')
KILL_SWITCH_KEEP = ('block', 'Keep kill switch on?',
                    f'Turns off in <span style="color:var(--fg);font-variant-numeric:tabular-nums;">12 seconds</span> unless you keep it.',
                    'Turn off', 'Keep')


def steps_specimen():
    first = dialog_card(*KILL_SWITCH_ON, verb_kind='primary', width='400px', tone='neutral', button_height=DESK_CONTROL, head=steps_head(1))
    second = dialog_card(*KILL_SWITCH_KEEP, verb_kind='primary', width='400px', tone='neutral', button_height=DESK_CONTROL, head=steps_head(2))
    stage = (f'<div style="position:relative;width:928px;height:440px;border-radius:8px;background:var(--bg);overflow:hidden;'
             f'display:flex;align-items:center;justify-content:center;gap:32px;">'
             f'<div style="position:absolute;inset:0;{SCRIM}"></div><div style="position:relative;">{first}</div>'
             f'<div style="position:relative;">{second}</div>'
             f'<span style="position:absolute;left:16px;top:16px;font:400 12px/16px {MONO};color:var(--muted-fg);">1 : 1 · 400</span></div>')
    return section('Two steps, the second a keep with a countdown · Cross-platform K15, NS25 and NS28 · approved 2026-12-10 B-0701', stage)


def constraints():
    table = ctable([
        ('when', ['Destructive: an irreversible action, or losing work already done — icon accent-pink on accent-bg-pink, the verb is a danger button.',
                  'Neutral confirmation: the action does not destroy anything, but the person accepts the consequence first — changing the look closes the app (NM35). The icon has no color — fg on surface2, the verb is F1 primary. The rest matches the destructive kind.',
                  'App news with an outbound link (approved 2026-12-04 B-0149, Cross-platform K47): a new version has arrived. Icon download — fg on surface2; a security fix uses the warning tone: shield_lock in warning-mark on accent-bg-yellow, and an F5 warning first in the content. The title is what arrived, not a question (“Glitch VPN 1.4.0”); under it the installed version, release notes up to 400 characters, and a line saying where the verb goes (body-s muted-fg). The verb Update is F1 secondary and opens Google Play or the release page: no heavier than “Later”, primary is not used (B-0654). A GitHub build on Android (approved 2026-12-04 B-0149) downloads the release itself: the line above the buttons is the state: while loading, a K17 bar with megabytes, “Later” becomes “Cancel”, and the verb stays disabled until the end; a failure is that line in danger-fg and Try again.',
                  'Everything else is a sheet (F6) or a drawer (F12).']),
        ('title', ['A question with a verb: “Sign out?”, “Delete device?”, “Stop adding?”.',
                   'The body names the consequence — never “Are you sure?”.',
                   'Wraps, up to 2 lines, never cut.',
                   f'Dialog in the popup, title 280 = 328 − 2 × 24: {budget_text(280)}.',
                   f'Dialog on the phone, title 310 = 358 − 2 × 24: {budget_text(310)}.',
                   f'Dialog on desktop, title 352 = 400 − 2 × 24: {budget_text(352)}.',
                   'Localized titles are written to the budget. At a large text size the title takes the lines it needs (approved 2026-12-22, #909).']),
        ('exit', ['Closing a sheet or a drawer — ×, Esc, the scrim, a swipe — after useful unfinished work (the link is in and checked, the servers are in, “Add” was not pressed) opens “Stop adding?”. With no such work the close is instant.',
                  'EN: “Stop adding?” · “Nothing will be saved.” · Cancel · Stop (danger).']),
        ('address', ['An outbound link (approved 2026-12-04 B-0651, Cross-platform K48): a neutral “Open this link?” before opening a link from a provider’s text — icon arrow_outward; the scope is the host on its own line, row-title fg, wrapping on the dots and never cut, with the full address in code-s strong-muted under it.',
                     'On every shell the address wraps by token — 1 line, 2, then 2.5 lines with a scroll downward and a 4 divider thumb. The address scrolls, not the dialog.',
                     'Open is F1 secondary, like Update on the news: it leaves the app and is no heavier than “Cancel”. http — the unencrypted mark K8 after the host. TV is not a dialog: its own screen with a QR (K48).']),
        ('steps', ['A confirmation that takes two steps (approved 2026-12-10 B-0701, Cross-platform K15): the step indicator stands over the icon, the first run’s (K44) — one 4 bar per step, gap 8, sharing the width, the steps reached in accent-green, the rest surface3.',
                   'The second step replaces the first in the same card, never a dialog over a dialog: the bars fill, the title, body and buttons change, the card stays centred.',
                   'A keep (a change that undoes itself unless kept, as Windows asks after a display change): the title asks to keep it, the body counts the seconds down in words, the number in fg with tabular figures, once a second with no motion, so Reduce motion draws it as it is. Cancel’s place holds the undo («Turn off»), the verb is «Keep»; Esc and the focus’s Enter undo, and the time running out undoes too.']),
        ('actions', ['Two buttons of equal width: “Cancel” on the left, the verb on the right — on every OS; the verb is danger, and on a neutral dialog it is primary; a verb that leaves the app (news, an outbound link) is secondary. No third button and no ×.',
                     'A label that does not fit its half (approved 2026-12-22, #909): the two stand one above the other, the verb on top, “Cancel” under it, 8 apart (F1, “A label that does not fit”; Cross-platform NM66).']),
        ('dismiss', ['“Cancel”, Esc, system back. A tap on the scrim does nothing.']),
        ('focus', ['On “Cancel”: Enter presses Cancel. Tab and the arrows stay inside the dialog.']),
        ('size', ['Popup and phone: the column width minus 16 on each side.',
                  'Desktop: 400 at any window width. The window top-bar sits outside the scrim: add and notices are disabled at 0.4, the window buttons stay live. The rail, the body, the status bar and an open drawer sit under the scrim.',
                  'Height follows the content, with no inner scroll; only a short screen or a large text size scrolls what the card says, and its buttons stay (approved 2026-12-22, #909). If it does not fit at the ordinary size, it is not a dialog. The notes of a new version therefore stay inside a budget of 400 characters.']),
        ('look', ['The scrim is a flat overlay, with no blur. The card has no shadow: the ring is enough.']),
        ('stacking', ['A dialog never opens over a dialog. Over a sheet or a drawer, it can.']),
        ('after', ['Focus returns to the element that opened the dialog.']),
        ('motion', ['See F14.']),
    ], key_width=80)
    platforms = ptable(['where', 'width', 'centred in'], [
        ['popup 360×600', '328 = 360 − 2 × 16', 'the popup'],
        ['phone 390×844', '358 = 390 − 2 × 16', 'the screen'],
        ['desktop 744 / 1180', '400', 'the area under the top-bar'],
        ['tablet, both orientations', '358, as on the phone', 'the screen'],
    ], '152px minmax(0,1fr) 136px')
    return (f'<div style="flex:1;min-width:0;display:flex;flex-direction:column;gap:24px;">'
            f'{section("Limits", table)}{section("Platforms", platforms)}</div>')


def mini_dialog(icon_name, scope=False, width=196, neutral=False):
    scope_html = ''
    if scope:
        scope_html = (f'<div style="border-radius:8px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:flex-start;gap:4px;padding:8px;">'
                      f'{glyph("smartphone", 12, "var(--muted-fg)")}<div style="flex:1;display:flex;flex-direction:column;gap:4px;">{bar("44%", 4, "var(--strong-muted)")}{bar("90%", 4)}{bar("60%", 4)}</div></div>')
    verb_btn = (primary(bar('28px', 4, 'var(--divider)'), height=24, n=2, radius=4) if neutral
                else danger(bar('28px', 4, 'var(--accent-pink)'), height=24, radius=4))
    plate, ink = DIALOG_ICON['neutral' if neutral else 'destructive']
    return (f'<div style="width:{width}px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);padding:12px;'
            f'display:flex;flex-direction:column;gap:8px;">'
            f'<div style="width:24px;height:24px;border-radius:8px;background:{plate};display:flex;align-items:center;justify-content:center;">'
            f'{glyph(icon_name, 16, ink)}</div>{bar("62%", 8, "var(--divider)")}'
            f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("70%", 5)}</div>{scope_html}'
            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">{secondary(bar("28px", 4, "var(--divider)"), height=24, radius=4)}{verb_btn}</div></div>')


def thumb(under, over):
    return (f'<div style="position:relative;width:220px;height:300px;border-radius:8px;background:var(--bg);overflow:hidden;box-shadow:0 0 0 1px var(--border);">'
            f'{under}<div style="position:absolute;inset:0;{SCRIM}display:flex;align-items:center;justify-content:center;">{over}</div></div>')


def thumb_home():
    return (f'<div style="height:32px;background:var(--surface);display:flex;align-items:center;justify-content:space-between;padding:0 8px;">'
            f'{bar("56px", 8)}<div style="width:12px;height:12px;border-radius:999px;background:var(--accent-bg-green);"></div></div>'
            f'<div style="position:absolute;left:8px;right:8px;top:40px;display:flex;flex-direction:column;gap:8px;">'
            + ''.join(f'<div style="height:32px;border-radius:8px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);"></div>' for _ in range(3))
            + '</div><div style="position:absolute;left:0;right:0;bottom:8px;display:flex;justify-content:center;">'
              '<div style="height:32px;width:152px;border-radius:999px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div></div>')


def phone_sheet_under():
    """Cross-platform AM7 under the dialog: the phone add sheet with a checked subscription, no ×."""
    top = (f'<div style="height:24px;display:flex;align-items:center;justify-content:space-between;padding:0 12px;">{bar("20px", 5)}{bar("28px", 5)}</div>'
           f'<div style="height:32px;display:flex;align-items:center;justify-content:center;">{bar("72px", 8)}</div>')
    steps = ''.join(f'<div style="flex:1;height:4px;border-radius:999px;background:{"var(--accent-blue)" if i < 3 else "var(--surface3)"};"></div>' for i in range(4))
    sheet = (f'<div style="position:absolute;left:0;right:0;bottom:0;height:232px;border-radius:16px 16px 0 0;{PANEL}padding:4px 8px 8px;display:flex;flex-direction:column;gap:8px;">'
             f'<div style="width:32px;height:4px;border-radius:999px;background:var(--divider);opacity:0.8;align-self:center;"></div>'
             f'<div style="display:flex;align-items:center;gap:8px;min-height:20px;">{glyph("vpn_lock", 12)}{bar("80px", 8, "var(--divider)")}</div>'
             f'<div style="display:flex;gap:4px;">{steps}</div>'
             f'<div style="height:24px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;padding:0 8px;">{bar("70%", 4, "var(--strong-muted)")}</div>'
             + ''.join(f'<div style="height:20px;border-radius:4px;box-shadow:inset 0 0 0 1px var(--surface3);display:flex;align-items:center;gap:4px;padding:0 4px;">{bar("12px", 8, "var(--surface3)")}{bar("40%", 4)}</div>' for _ in range(3))
             + '</div>')
    return top + f'<div style="position:absolute;inset:0;{SCRIM}"></div>{sheet}'


def kinds():
    e2 = thumb(thumb_home(), mini_dialog('logout'))
    e3b = thumb(thumb_home(), mini_dialog('delete_forever', scope=True))
    exit_kind = thumb(phone_sheet_under(), mini_dialog('playlist_remove'))
    banner_card = (f'<div style="width:188px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);overflow:hidden;display:flex;flex-direction:column;position:relative;">'
                   f'<div style="aspect-ratio:16/9;background:repeating-linear-gradient(135deg,var(--surface2) 0 4px,var(--surface3) 4px 8px);"></div>'
                   f'<div style="position:absolute;top:8px;right:8px;">{icon_btn("close", 20, 12, 4, tonal=True)}</div>'
                   f'<div style="padding:12px;display:flex;flex-direction:column;gap:8px;">{bar("74%", 8, "var(--divider)")}'
                   f'<div style="display:flex;flex-direction:column;gap:4px;">{bar("100%", 5)}{bar("64%", 5)}</div>'
                   f'<div style="margin:4px 4px 0;">{primary(bar("60px", 4, "var(--divider)"), height=24, n=2, radius=4)}</div></div></div>')
    banner = thumb(thumb_home(), banner_card)
    neutral = thumb(thumb_home(), mini_dialog('visibility_off', neutral=True))
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(e2, 'Destructive', 'Extension New E2 · sign out', 224)
            + kind(e3b, 'Destructive + scope', 'Extension New E3b · delete a device', 224)
            + kind(exit_kind, 'Dismiss after useful work', 'Cross-platform AS7 (drawer), AM7 (sheet) · “Stop adding?”', 224)
            + kind(neutral, 'Neutral confirmation', 'Cross-platform NM35 · change of look · icon with no color, verb primary', 224)
            + kind(banner, 'Banner · promo, the exception', 'Extension New G9 · × tonal icon-btn 32 in the corner — a plate over the picture, Esc and a click on the scrim · picture on top · no shadow', 224)
            + '</div>')
    return section('Kinds', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}{constraints()}</div>'
    mid = f'<div style="display:flex;gap:24px;align-items:flex-start;">{desktop()}{exit_specimen()}</div>'
    titles = title_band([
        ('dialog in the popup, 328', 328, 24, '16px', None, False, 'Delete the device “Mom’s phone” from this account now?'),
        ('dialog on the phone, 358', 358, 24, '16px', None, False, 'Delete the “Spellbox Premium” subscription and all its servers?'),
        ('dialog on desktop, 400', 400, 24, '16px', None, False, 'Close without adding the subscription and the servers it checked?'),
    ])
    body = (top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{mid}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{neutral_specimen()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{release_specimen()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{steps_specimen()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{titles}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
