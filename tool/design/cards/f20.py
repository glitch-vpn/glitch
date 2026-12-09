# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

FRAMING = 240
MESSAGE_GAP = 8
NOT_GLITCH = 'Not a Glitch code'


def in_camera(icon, title, line, action=None):
    """What a read led to, in the camera's place: laid out as the denied state — the glyph 32, what happened, what
    to do, and 24 under them an F1 secondary."""
    button = secondary(action, 'auto', icon='qr_scan', padding=16) if action else ''
    title_line = f'<span style="font:400 16px/24px {TEK};color:var(--fg);">{title}</span>' if title else ''
    return (f'<div style="display:flex;flex-direction:column;align-items:center;gap:24px;text-align:center;">'
            f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;">{glyph(icon, 32, "var(--muted-fg)")}'
            f'<div style="display:flex;flex-direction:column;align-items:center;gap:4px;">{title_line}'
            f'<span style="font:400 14px/20px {FIRA};color:var(--muted-fg);">{line}</span></div></div>{button}</div>')


def camera(state='scanning', width=PHONE):
    if state == 'unavailable':
        inner = (f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;">{glyph("qr_scan", 32, "var(--muted-fg)")}'
                 f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">Camera is unavailable</span></div>')
    elif state == 'denied':
        inner = (f'<div style="display:flex;flex-direction:column;align-items:center;gap:24px;">'
                 f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;">{glyph("qr_scan", 32, "var(--muted-fg)")}'
                 f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">Camera access is off</span></div>'
                 f'{secondary("Allow access", "auto", padding=16)}</div>')
    elif state == 'read':
        inner = in_camera('timer_off', 'Code expired', 'Press New code on the TV', 'Scan again')
    else:
        inner = f'<div style="width:{FRAMING}px;height:{FRAMING}px;border-radius:12px;box-shadow:inset 0 0 0 1px var(--accent-blue);"></div>'
    return (f'<div style="width:{width}px;height:{width}px;box-sizing:border-box;border-radius:12px;background:var(--bg);'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;justify-content:center;flex-shrink:0;">{inner}</div>')


def message(text=''):
    return (f'<span style="height:16px;font:400 12px/16px {FIRA};color:var(--danger-fg);text-align:center;'
            f'white-space:nowrap;">{text}</span>')


def header():
    return (f'<div style="height:32px;display:flex;align-items:center;gap:8px;">'
            f'<div style="width:32px;height:32px;display:flex;align-items:center;justify-content:center;">{glyph("qr_scan", 16)}</div>'
            f'<span style="font:400 16px/24px {TEK};color:var(--fg);">Scan QR code</span></div>')


def sheet(state, text=''):
    """The «Scan QR code» sheet's panel: the header, 12, the camera, 8, the reserved message line."""
    return (f'<div style="width:{PHONE + 32}px;box-sizing:border-box;padding:16px;border-radius:8px;background:var(--surface);'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;gap:12px;">{header()}'
            f'<div style="display:flex;flex-direction:column;gap:{MESSAGE_GAP}px;">{camera(state)}{message(text)}</div></div>')


def anatomy():
    column = f'<div style="position:absolute;left:24px;top:24px;">{sheet("scanning", NOT_GLITCH)}</div>'
    # The header spans y 40–72; the camera x 40–398, y 84–442; the framing square x 99–339, y 143–383; the
    # message line y 450–466.
    marks = callouts([
        (200, 56, 48, 'header', 'F6 sheet, no × · qr_scan and “Scan QR code”; from a form, ← in the icon’s place'),
        (397, 110, 128, 'camera', 'a square across the column · radius 12 · border ring · bg fill'),
        (338, 200, 216, 'framing', f'{FRAMING} · 1px accent-blue ring · radius 12 · centred'),
        (290, 458, 440, 'line', f'gap {MESSAGE_GAP} · body-s centred · reserved · “{NOT_GLITCH}” in danger-fg'),
    ], 440, 296, 520)
    stage = (f'<div style="position:relative;width:760px;height:520px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{column}{marks}</div>')
    return section('Anatomy · the “Scan QR code” sheet, Cross-platform AM8, AM32', stage)


def constraints():
    return section('Limits', ctable([
        ('when', ['Phone only. One scanner for everything the phone reads: an F6 sheet with no ×, “Scan QR code” (icon qr_scan). The top-bar QR opens it (K1, AM8), and the QR beside Paste in K7 and the “Scan QR code” link in Send to TV and Receive from TV open it one step deeper, with ← back (AM34). Desktop and the extension have no scanner.']),
        ('view', ['A square across the sheet’s column (358), radius 12, a 1px border ring, bg fill; the camera image fills the square.']),
        ('framing', [f'A framing square of {FRAMING}, centred: a 1px accent-blue ring, radius 12. Nothing else is drawn over the image.']),
        ('message', [f'Gap {MESSAGE_GAP} under the camera, one body-s line, centred, always reserved: empty while the camera is reading. A code that is not the app’s is “{NOT_GLITCH}” in danger-fg, and the camera keeps reading (AM32); the line leaves with an app code and when the sheet closes. It stays reserved so the sheet does not jump when the camera sees other QR codes in a row.']),
        ('read', ['What was read goes through the same parse as a link from outside, and the destination’s container replaces the sheet: a config or a subscription is confirmation K7 (AM10, AM16; a raw config is step 2.1 or 2.2), a TV code is Send to TV or Receive from TV with the link up (AM25, DM7), a routing profile is import (AM11).',
                  'There is no footer and there are no buttons: the scanner stores nothing and sends nothing, and each destination has its own button.']),
        ('in place', ['What the read caused takes the camera’s place, laid out like denied: opening the link with the TV, and its failure, with an F1 secondary “Scan again” that brings the camera back (K38: AM33, AM27, AM28). The square keeps its size — the sheet does not move.']),
        ('denied', ['With no camera access there is no image: like the empty state K3 — qr_scan 32 muted-fg, then 12 to “Camera access is off” in body strong-muted, then 24 to an F1 secondary “Allow access”.',
                    '“Allow access” asks for access again; access denied for good opens system settings for the app with the same button (AM9).']),
        ('unavailable', ['There is no camera, or another app holds it: the same as denied, without “Allow access” — qr_scan 32 muted-fg and, 12 below, “Camera is unavailable” in body strong-muted (AM19). The way out is a swipe, back, the scrim, and ← from a form.']),
    ], key_width=88))


def states():
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;">{sheet(state, text)}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for state, text, name in [
            ('scanning', '', 'scanning · framing, AM8'),
            ('scanning', NOT_GLITCH, 'not an app code · the camera keeps reading, AM32'),
            ('read', '', 'in the camera’s place · a failure after the scan, AM27'),
            ('denied', '', 'denied · no camera access, AM9'),
            ('unavailable', '', 'unavailable · no camera, or it is busy, AM19'),
        ])
    return section('States · 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;">{cells}</div>')


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    rules = notes([
        ('One camera', 'The QR itself says what it is: one sheet reads everything and goes where the code leads, as the system camera does with a link. Rejected: a camera in each flow — three cameras for one code, and a refusal of a code from the wrong flow.'),
        ('No buttons', 'Under the camera, only the message line. Typing by hand lives in the destinations: the K7 field, and the Address and Code fields. Rejected: “Enter manually” and Paste under the camera — the scanner opened from the top bar does not know what to type.'),
        ('No access', 'Instead of an image, an empty state with “Allow access”: it asks for access again, and after a permanent refusal it opens system settings. A camera that is unavailable is the same state, with no button.'),
        ('Where', 'Phone only. The components are CameraView (children are what stands in the camera’s place), QrScanner and QrScanSheet in design/cross-platform/system/F20-camera.jsx.'),
    ])
    body = top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>' + rules
    return card(1240, body)
