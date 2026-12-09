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
        (68, 68, 40, 'anchor', 'more_vert 16 in a 32 box · muted-fg while open'),
        (60, 86, 100, 'gap 4', 'under the anchor, left edge on the anchor'),
        (212, 100, 168, 'panel', 'surface2 · ring 1 border · radius 12 · padding 4 · no shadow · 160–280, by content'),
        (206, 116, 248, 'item 48', 'phone 48 · desktop 32 · padding 0 12 · radius 8 · icon 16, gap 12 · label 14/20'),
        (206, 164, 312, 'hover', 'surface3 · pressed — border · focus — F1 ring'),
        (206, 308, 376, 'destructive', 'always last · icon and label in danger · opens F13'),
    ], 488, 216, 456)
    stage = (f'<div style="position:relative;width:720px;height:456px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{frame}{marks}</div>')
    return section('Anatomy · provider options, K10 “Choose a provider”, phone', stage)


def constraints():
    return section('Limits', ctable([
        ('when', ['Actions for the row the ⋮ belongs to: a provider, your own configs, a server, an extension device.',
                  'A server opens the same menu on a long press of the row (phone, tablet) and on a right click (desktop): the panel then sits under the row, its right edge on the row’s buttons.']),
        ('anchor', ['The more_vert glyph, 16, in a box of 32. While the menu is open the glyph is muted-fg.']),
        ('place', ['Under the anchor, 4 away from it, left edge on the anchor.',
                   'No room below — it goes up, 4 above the anchor. If it would cross the container’s right edge, its right edge sits on the anchor.']),
        ('panel', ['surface2, a 1px border ring, radius 12, padding 4. No shadow: a shadow belongs only to the nav pill and to toasts.',
                   'Width follows the content, from 160 to 280.']),
        ('item', ['48 on the phone, 32 on desktop. padding 0 12, radius 8. Icon 16, gap 12, label 14/20.',
                  'hover — surface3, pressed — border, focus — the F1 ring (2px focus = strong-muted, offset 2).']),
        ('destructive', ['Always last. Icon and label in danger.',
                         'It opens dialog F13: the menu itself deletes nothing.']),
        ('choice', ['The panel of an open K14 select (language, TLS fingerprint): the current item has a check 16 accent-green on the right.',
                    ]),
        ('close', ['Choosing an item, a click outside, Esc.']),
        ('keys', ['The arrows move focus, Enter chooses.']),
        ('motion', ['In: opacity and scale .96 → 1 from the anchor’s corner, 150ms ease-out.',
                    'Out: opacity, 100ms ease-in. The source is new.']),
    ], key_width=88))


def state_row(platform, height):
    """One menu item in each state at one platform's height, under the platform's name."""
    at = functools.partial(item, height=height)
    specimens = [
        ('calm', at('account_circle', 'Account')),
        ('hover · surface3', at('account_circle', 'Account', 'hover')),
        ('pressed · border', at('account_circle', 'Account', 'pressed')),
        ('focus · F1 ring', at('account_circle', 'Account', 'focus')),
        ('destructive · danger', at('delete_forever', 'Delete', destructive=True)),
        ('choice · current', at(None, 'Least ping', checked=True)),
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
    rows = state_row('phone', 48) + state_row('desktop', DESK_MENU_ITEM)
    return section('Item · states, 1 : 1', f'<div style="display:flex;flex-direction:column;gap:24px;">{rows}</div>')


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
    thumbs = (place_thumb('default · down, by the left edge')
              + place_thumb('no room below · up', up=True)
              + place_thumb('at the right edge · by the right edge', end=True)
              + place_thumb('a corner · up, by the right edge', up=True, end=True))
    return section('Placement · the container, scale 0.5', f'<div style="display:flex;gap:24px;flex-wrap:wrap;">{thumbs}</div>')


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
    device = kind_thumb([item('delete_forever', 'Delete', destructive=True)], KIND_HEIGHT)
    grid = ('<div style="display:flex;justify-content:space-between;align-items:flex-start;">'
            + kind(provider, 'Provider options · the app', 'Cross-platform K10, K12 · Account and Support only when the subscription gave a link; Details and Send to TV always', 260)
            + kind(my_config, 'Options for your own configs · the app', 'Cross-platform K10 · the My own servers row', 260)
            + kind(server, 'Server options · the app', 'Cross-platform K11, K12, K36 · Add to favourites, Remove from favourites and Check ping on every server; Rename, Share, Send to TV and Delete (last) only on your own', 260)
            + kind(device, 'Device options · the extension', 'Extension New “My devices” · Delete → E3b', 260)
            + '</div>')
    return section('Kinds', grid)


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    body = (top
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{placement()}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{kinds()}</div>')
    return card(1240, body)
