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
    out = (handle() + f'<div style="display:flex;align-items:center;gap:4px;flex-shrink:0;">{glyph("timer_off", 12, "var(--warning-mark)")}'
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
                 f'<span style="position:absolute;right:8px;top:52px;font:400 12px/16px {MONO};color:var(--accent-blue-fg);">30%</span>')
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
    return (f'<div style="position:absolute;inset:0;background:var(--surface);"></div>{rail}'
            f'<div style="position:absolute;left:20px;right:0;top:12px;bottom:12px;border-radius:4px 0 0 4px;background:var(--bg);"></div>'
            f'<div style="position:absolute;left:0;right:0;bottom:0;height:12px;'
            f'display:flex;align-items:center;gap:8px;padding:0 4px;">{bar("16px", 3, "var(--accent-green)")}{bar("28px", 3)}</div>')


def window_home():
    return (f'<div style="position:absolute;left:44px;top:28px;width:44px;height:44px;border-radius:999px;background:var(--accent-bg-blue);"></div>'
            f'<div style="position:absolute;left:34px;top:84px;display:flex;flex-direction:column;gap:4px;align-items:center;width:64px;">{bar("44px", 4)}{bar("60px", 5)}</div>'
            f'<div style="position:absolute;left:128px;top:40px;width:92px;display:flex;flex-direction:column;gap:8px;">{bar("80%", 5)}{bar("60%", 5)}{bar("70%", 5)}</div>')


def drawer_panel_mini(animation=''):
    anim = f'animation:{animation};' if animation else ''
    return (f'<div style="flex:1;min-width:0;background:var(--surface);box-shadow:inset 1px 1px 0 0 var(--border),inset 0 -1px 0 0 var(--border);padding:4px 8px;display:flex;flex-direction:column;gap:4px;{anim}">'
            f'<div style="display:flex;align-items:center;gap:4px;">{bar("56px", 6, "var(--divider)")}<div style="flex:1;"></div>{icon_btn("close", 12, 12, 4)}</div>'
            f'<div style="height:40px;border-radius:4px;background:var(--bg);box-shadow:inset 0 0 0 1px var(--border);"></div>{bar("70%", 4)}'
            f'<div style="flex:1;"></div>{secondary(bar("32px", 3, "var(--divider)"), height=16, radius=4)}</div>')


# The scrim covers the body the drawer overlays, between the top-bar and the status bar and right of the
# rail; the panel runs its full height.
def drawer_layer(scrim_animation='', panel_animation=''):
    return (f'<div style="position:absolute;left:20px;top:12px;right:0;bottom:12px;border-radius:4px 0 0 4px;{SCRIM}{scrim_animation}"></div>'
            f'<div style="position:absolute;top:12px;right:0;bottom:12px;width:144px;display:flex;">{drawer_panel_mini(panel_animation)}</div>')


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
             f'{glyph("public", 32, "var(--accent-blue-fg)")}{glyph("bolt", 32, "var(--warning-mark)")}{glyph("favorite", 32, "var(--accent-pink)")}{glyph("check_circle", 32, "var(--accent-green-fg)")}</div>'
             f'<div style="position:absolute;left:16px;right:16px;top:80px;display:flex;flex-direction:column;gap:8px;">'
             f'<span style="font:400 16px/24px {TEK};color:var(--fg);">Amsterdam, Netherlands</span>{bar("70%", 5, "var(--strong-muted)")}{bar("50%", 5, "var(--strong-muted)")}</div>')
    return scene + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-scrim 3s linear infinite;"></div>'


def t_reduced():
    return (popup_bg() + f'<div style="position:absolute;inset:0;{SCRIM}animation:ct-d-reduced 4s linear infinite;"></div>'
            + sheet_box(96, 'ct-d-reduced 4s linear infinite') + sheet_inner() + '</div>')


ROWS = [
    ('sheet · in', 'translateY 100% → 0, scrim opacity 0 → 1', '300ms', 'ease-out', 'the sheet opened', 'F6'),
    ('sheet · out', 'translateY → 100%, scrim → 0', '200ms', 'ease-in', '×, scrim, Esc', 'new'),
    ('sheet · swipe', 'follows the finger 1:1; release past 30% or a fast flick → out, else back', 'back 200ms', 'ease-out', 'drag on the handle', 'F6 + new'),
    ('sheet · step', 'content crossfades by opacity, height eases to the new content', '200ms', 'ease-out', 'the stepper’s next step', 'new'),
    ('drawer · in', 'translateX 100% → 0, scrim 0 → 1', '200ms', 'cubic-bezier(.32,.72,0,1)', 'the drawer opened', 'extension: PANEL_MOTION_MS = 200'),
    ('drawer · out', 'translateX → 100%, scrim → 0', '200ms', 'cubic-bezier(.32,.72,0,1)', '×, Esc, a click on the scrim', 'extension: PANEL_MOTION_MS = 200'),
    ('dialog · in', 'scrim opacity 0 → 1, card scale .96 → 1 + opacity', '200ms', 'ease-out', 'a destructive action; the same over a sheet or a drawer', 'F11 banner · BANNER_MOTION_MS = 200'),
    ('dialog · out', 'scrim → 0, card opacity → 0', '150ms', 'ease-in', 'Cancel, the verb, Esc', 'new'),
    ('scrim', 'opacity only, no blur', 'as the container', 'as the container', 'any sheet, drawer, dialog', 'blur is costly on the CPU'),
    ('reduced motion', 'any shift and any scale becomes opacity', '150ms', '—', 'prefers-reduced-motion', 'F11'),
]


# A proposal: takes the place of the drawer's rows above once approved.
DRAWER_PROPOSED = [
    ('drawer · in', 'translateX 100% → 0', '90% at 245ms', 'spring, ω 16, no bounce', 'the drawer opened; at rest within 1 px', 'stiffness 256, damping 32'),
    ('drawer · out', 'translateX → 100%, aimed 10% past the edge', '180ms', 'spring, ω 22, no bounce', '×, Esc, a click on the scrim; over once it crosses the edge', 'new'),
    ('scrim', 'opacity on a spring of its own, not the panel’s', '90% at 280, out 215ms', 'springs, ω 14 in, ω 18 out', 'with the panel, and a little after it', 'new'),
    ('page beside', 'the panel’s share of its own shift', 'as the panel', 'as the panel', 'Standard’s Home (K3)', 'K3'),
    ('turned midway', 'the panel and the scrim go on from their place and speed', '—', 'as above', '× before it rests; a drawer opened while one leaves takes over from it', 'new'),
    ('from another', 'the new one comes over the first, which stays until covered; the scrim and the page stand still', 'as drawer · in', 'as drawer · in', 'the bell or + over an open drawer', 'new'),
    ('reduced motion', 'opacity only; the page changes place at the press', '150ms', 'ease', 'prefers-reduced-motion', 'F11'),
]


def timing_table(rows=ROWS):
    hcell = (f'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);font:500 12px/16px {TEK};letter-spacing:0.08em;'
             f'color:var(--muted-fg);text-transform:uppercase;padding-top:16px;')
    cell = 'padding:8px 8px 8px 0;border-bottom:1px solid var(--surface3);'
    out = ''.join(f'<span style="{hcell}">{h}</span>' for h in ('element', 'what changes', 'time', 'curve', 'when', 'source'))
    for element, what, time, curve, when, source in rows:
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
        tile('sheet · open / close', t_sheet()),
        tile('sheet · swipe down', t_swipe()),
        tile('sheet · step change', t_step()),
        tile('drawer · 200 / 200ms', t_drawer()),
        tile('dialog over a drawer', t_dialog_over_drawer()),
        tile('dialog · open / close', t_dialog()),
        tile('scrim · opacity only', t_scrim()),
        tile('reduced motion · opacity only', t_reduced()),
    ])
    grid = f'<div style="display:grid;grid-template-columns:repeat(4,240px);gap:16px 24px;">{tiles}</div>'
    body = grid + '\n' + timing_table() + '\n' + head('drawer · proposal #1254') + timing_table(DRAWER_PROPOSED) + '\n' + notes([
        ('Demo', 'The loops run in a circle so the motion stays visible. In the product each motion is one pass on an event. '
                 'The “Glitch: pause” pill does not stop these CSS loops — the same as the F11 loops.'),
        ('New', 'A source of “new” is motion that is in neither F6 nor F11: the sheet leaving, the swipe, the step change, the dialog leaving.'),
        ('Proposal #1254', 'For every F12 drawer, the tablet’s and the notification centre too; the sheet, the dialog, the menu and the shared curve of F16 and F17 stay. '
                           'Rejected: today’s 200ms, 78% of the way in 50ms and still for 100ms on closing; the panel fading in 48 beside its place, its words over the page’s. '
                           'Live: design/explorations/1254-drawer-motion.html.'),
        ('Scrim', 'A flat overlay; only opacity changes. There is no blur anywhere — not on the scrim, not on the containers.'),
    ])
    return card(1120, body)
