# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

CODE_L = f"font:500 20px/28px {MONO};"
CELL_W, CELL_H, LINE_W, GROUP_GAP = 16, 28, 12, 12
AUTH = '4829105733649210'
TWO_FA = '731904'


def cell(ch, digit_color, line_color, caret=False):
    if caret:
        digit = ('<span style="position:absolute;left:7px;top:4px;width:2px;height:20px;background:var(--accent-blue);'
                 'animation:gl-blink 1s step-end infinite;"></span>')
    else:
        digit = f'<span style="{CODE_L}color:{digit_color};">{ch}</span>'
    return (f'<div style="position:relative;width:{CELL_W}px;height:{CELL_H}px;display:flex;justify-content:center;flex-shrink:0;">{digit}'
            f'<span style="position:absolute;left:2px;bottom:0;width:{LINE_W}px;height:2px;border-radius:999px;background:{line_color};"></span></div>')


def field(length, state, value=None, typed=None):
    group = 4 if length == 16 else 3
    value = value or (AUTH if length == 16 else TWO_FA)
    if typed is None:
        typed = {'empty': 0, 'focus': 0, 'partial': 7 if length == 16 else 2, 'filled': length, 'error': length, 'disabled': length}[state]
    focus_at = typed if state in ('focus', 'partial') else -1
    cells = []
    for i in range(length):
        if i == focus_at:
            cells.append(cell('', '', 'var(--accent-blue)', caret=True))
        elif i < typed:
            cells.append(cell(value[i], 'var(--fg)', 'var(--danger)' if state == 'error' else 'var(--strong-muted)'))
        else:
            cells.append(cell('0', 'var(--border)', 'var(--border)'))
    groups = ''.join(f'<div style="display:flex;">{"".join(cells[g:g + group])}</div>' for g in range(0, length, group))
    width = length * CELL_W + (length // group - 1) * GROUP_GAP
    opacity = 'opacity:0.4;' if state == 'disabled' else ''
    help_line = (f'<span style="height:16px;font:400 12px/16px {FIRA};color:var(--danger-fg);white-space:nowrap;">'
                 f'{"Wrong code" if state == "error" else ""}</span>')
    return (f'<div style="display:flex;flex-direction:column;gap:4px;align-items:center;{opacity}">'
            f'<div style="display:flex;gap:{GROUP_GAP}px;width:{width}px;">{groups}</div>{help_line}</div>')


STATES = [
    ('empty', 'placeholder “0” in border, underline in border'),
    ('focus', 'the current cell’s underline is accent-blue, caret 2px accent-blue'),
    ('partial', 'typed digits are fg, underline strong-muted; then the focused cell; then the empty ones'),
    ('filled', 'every digit is fg'),
    ('error', 'every underline is danger; under the field, body-s danger “Wrong code”'),
    ('disabled', '0.4'),
]


def states_table():
    cells = [head(t) for t in ('state', '16 digits · 4 × 4 · 292', '6 digits · 2 × 3 · 108', 'look')]
    cells = [f'<div style="padding:0 12px 8px 0;">{c}</div>' for c in cells]
    for state, look in STATES:
        row = 'padding:12px 12px 12px 0;border-top:1px solid var(--border);display:flex;align-items:center;min-height:56px;'
        cells.append(f'<div style="{row}"><span style="font:400 12px/16px {MONO};color:var(--fg);">{state}</span></div>')
        cells.append(f'<div style="{row}">{field(16, state)}</div>')
        cells.append(f'<div style="{row}">{field(6, state)}</div>')
        cells.append(f'<div style="{row}"><span style="font:400 12px/16px {FIRA};color:var(--strong-muted);">{look}</span></div>')
    table = (f'<div style="display:grid;grid-template-columns:96px 332px 148px minmax(0,1fr);border-bottom:1px solid var(--border);">'
             + ''.join(cells) + '</div>')
    return section('States · both codes, one cell', table)


def anatomy():
    zoom = 4
    group = ''.join(cell(ch, 'var(--fg)', 'var(--strong-muted)') for ch in '4829')
    outlines = ''.join(f'<div style="position:absolute;left:{i * CELL_W}px;top:0;width:{CELL_W}px;height:{CELL_H}px;'
                       f'box-shadow:inset 0 0 0 0.25px var(--muted-fg);"></div>' for i in range(4))
    zoomed = (f'<div style="position:relative;width:{4 * CELL_W * zoom}px;height:{CELL_H * zoom}px;flex-shrink:0;">'
              f'<div style="position:absolute;left:0;top:0;width:{4 * CELL_W}px;height:{CELL_H}px;transform:scale({zoom});transform-origin:0 0;">'
              f'<div style="display:flex;">{group}</div>{outlines}</div></div>')
    marks = ''.join(f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{t}</span>' for t in (
        f'cell {CELL_W} × {CELL_H} · a box only, no fill and no stroke',
        f'digit code-l · JetBrains Mono 500 20/28 · centred in the cell',
        f'underline {LINE_W} × 2 · centred, radius full · at the bottom of the cell',
        'inside a group, 0 — the underlines are split by the difference of 12 and 16',
        f'between groups, {GROUP_GAP}',
        f'16 digits: 4 groups of 4 → 16 × 16 + 3 × 12 = 292 of the popup card’s 304',
        '6 digits: 2 groups of 3 → 6 × 16 + 12 = 108',
        'caret 2 × 20 accent-blue · blinks 1s',
    ))
    stage = (f'<div style="display:flex;gap:32px;align-items:center;padding:24px;border-radius:8px;background:var(--bg);">'
             f'{zoomed}<div style="width:360px;display:flex;flex-direction:column;gap:8px;">{marks}</div></div>')
    return section('Anatomy · a group of 4 cells, scale 4', stage)


HINT = f'font:400 14px/20px {FIRA};color:var(--muted-fg);'
RECOVERY = (f'<span style="align-self:center;height:24px;display:flex;align-items:center;font:400 12px/16px {FIRA};color:var(--accent-blue-fg);text-decoration:underline;'
            f'text-underline-offset:3px;">Use a recovery code</span>')


def popup_card(text, code):
    return (f'<div style="width:328px;border-radius:12px;background:var(--surface);padding:12px;'
            f'display:flex;flex-direction:column;gap:12px;align-items:center;flex-shrink:0;">'
            f'<span style="align-self:stretch;{HINT}">{text}</span>{code}</div>')


def screen_column(*blocks):
    return f'<div style="width:328px;display:flex;flex-direction:column;gap:12px;flex-shrink:0;">{"".join(blocks)}</div>'


def sheet_body(*blocks):
    return (f'<div style="width:360px;border-radius:24px 24px 0 0;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider);'
            f'padding:12px 16px 16px;display:flex;flex-direction:column;gap:12px;flex-shrink:0;">{"".join(blocks)}</div>')


def in_context():
    items = [
        ('Extension New A3 · sign-in by code · partial',
         screen_column(popup_card('A 16-digit authorization code. You can paste it from the clipboard', field(16, 'partial', '48291057', 8)))),
        ('Extension New A4 · sign-in, 2FA · focus',
         screen_column(popup_card('Enter the 6-digit code from your authenticator app', field(6, 'focus')), RECOVERY)),
        ('Extension New D5 · “Turn off 2FA” sheet · partial',
         sheet_body(f'<span style="{HINT}">Enter the 6-digit code:</span>',
                    f'<div style="align-self:center;">{field(6, "partial", "31", 2)}</div>', RECOVERY)),
    ]
    cols = ''.join(f'<div style="display:flex;flex-direction:column;gap:8px;">{c}'
                   f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{n}</span></div>' for n, c in items)
    stage = f'<div style="display:flex;gap:24px;align-items:flex-start;padding:24px;border-radius:8px;background:var(--bg);">{cols}</div>'
    return section('In context · popup 360: on the screen, a card, 304 inside; in the sheet, no card', stage)


def rules():
    return section('Rules', ctable([
        ('type', ['Its own field type, not F2: one cell per digit. The authorization code is 16 digits (Extension New A3), the 2FA code is 6 digits (A4 is sign-in, D5 is turning 2FA off).',
                  'One cell for both codes: the 6-digit field is the same field, only shorter.',
                  'A recovery code is not this type: one F2 code field (“Use a recovery code” under 2FA).']),
        ('input', ['Digits only.', 'Typing moves focus to the next cell; Backspace in an empty cell steps back.']),
        ('paste', ['A paste from the clipboard fills every cell; spaces and hyphens are dropped.']),
        ('error', ['After submit, not on every character: every underline is danger, and under the field body-s danger “Wrong code”. It goes away on the next keystroke.',
                   'The line under the field is reserved in every state — gap 4 and one body-s line of 16, as in F2, empty outside an error: “Wrong code” shifts nothing below it. One line, no wrap.']),
        ('submit', ['6 digits send themselves as soon as the last one is typed.', '16 digits send from the screen’s button.']),
        ('type role', ['The digits are code-l, JetBrains Mono 500 20/28. The only exception to the S2 scale: a unique field type, and a digit needs its own large cell.']),
        ('container', ['On the screen (A3, A4) it is a card: a surface fill with no ring (one cue per container), radius 12, padding 12, gap 12 (S2: a card in the popup); above the field, a body muted-fg hint. In the popup the card has 304 left — 16 digits take 292, and the field is centred.',
                       'In the sheet (D5) there is no card: a body muted-fg hint, the field centred under it, then the sheet’s gap of 12.',
                       '“Use a recovery code” sits under the card or under the field, centred: an F1 link (body-s accent-blue with an underline), no arrow — an action inside the app.']),
        ('2FA', ['Turning 2FA on opens a settings tab; turning it off opens the D5 sheet with this field and the warning “Without 2FA the account is less protected.”']),
    ], key_width=88))


def build():
    mid = f'<div style="display:flex;gap:32px;align-items:flex-start;"><div style="flex-shrink:0;">{anatomy()}</div>{rules()}</div>'
    body = (states_table() + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{mid}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{in_context()}</div>')
    return card(1240, body)
