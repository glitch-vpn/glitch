# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

MONO = "'JetBrains Mono',monospace"
FIRA = "'Fira Sans',sans-serif"
TEK = "'Tektur',sans-serif"

PHONE = 358  # the phone's column: 390 − 2 × 16
DRAWER = 536  # the F12 drawer's panel
DRAWER_BODY = DRAWER - 2 * 16  # the drawer's body inside its 16 padding
ABERRATION = 3  # the primary button's calm aberration, F1
# The desktop's metrics on its 32 grid, the page token block's [data-platform="desktop"] values:
# --control, --icon-btn, --segment, --round-card, --win-header, --rail, --rail-item. A helper's default
# is the phone's value.
DESK_CONTROL = 32
DESK_ICON_BTN = 28
DESK_SEGMENT = 28
DESK_ROUND_CARD = 8
WIN_HEADER = 40
RAIL = 56
# The simple window, and what its home slides by under the F12 drawer: the select button's 361 centres in the
# strip the drawer leaves, as far as the body's 16 padding allows (SIMPLE_SLIDE in
# design/cross-platform/system/shell-layout.jsx).
SIMPLE_WINDOW = 744
SELECT_BUTTON = 361
SIMPLE_SLIDE = min(DRAWER / 2, (SIMPLE_WINDOW - RAIL - SELECT_BUTTON) / 2 - 16)
RAIL_ITEM = 40
# A specimen's stage: the app's bg, where a surface fill with no ring shows.
STAGE = 'padding:16px;border-radius:8px;background:var(--bg);'
# A selected row: a neutral fill with no ring and no hue, as SELECTED_ROW in
# design/cross-platform/system/servers-shared.jsx. Its placeholders step up to border to stay visible on it.
SELECTED_ROW = 'var(--surface3)'
SELECTED_ROW_PLACEHOLDER = 'var(--border)'


def ab(n, accent=True):
    p = 'accent' if accent else 'brand'
    return f"{n}px {n}px 0 0 var(--{p}-green),0 -{n}px 0 0 var(--{p}-blue),-{n}px 0 0 0 var(--{p}-pink)"


def head(text):
    return f'<span style="font:500 12px/16px {TEK};letter-spacing:0.08em;color:var(--muted-fg);text-transform:uppercase;">{text}</span>'


def glyph(name, size, color='var(--fg)', extra=''):
    return f'<glitch-icon name="{name}" size="{size}" style="color:{color};{extra}"></glitch-icon>'


def icon_btn(name='close', size=32, glyph_size=16, radius=8, tonal=False):
    """F1 icon-btn: ghost — no fill and no ring at rest — or tonal, a surface2 plate with no ring, for a
    control floating over content or imagery."""
    plate = 'background:var(--surface2);' if tonal else ''
    return (f'<div style="width:{size}px;height:{size}px;border-radius:{radius}px;{plate}'
            f'display:flex;align-items:center;justify-content:center;flex-shrink:0;">'
            f'{glyph(name, glyph_size)}</div>')


def primary(label, width='100%', height=40, n=ABERRATION, radius=8):
    return (f'<div style="height:{height}px;width:{width};border-radius:{radius}px;background:var(--bg);box-shadow:{ab(n)};'
            f'display:flex;align-items:center;justify-content:center;flex-shrink:0;color:var(--fg);'
            f'font:500 14px/20px {TEK};white-space:nowrap;">{label}</div>')


def secondary(label, width='100%', height=40, icon=None, radius=8, padding=0):
    ic = glyph(icon, 16) if icon else ''
    pad = f'padding:0 {padding}px;' if padding else ''
    return (f'<div style="height:{height}px;width:{width};{pad}border-radius:{radius}px;background:transparent;'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;gap:8px;align-items:center;justify-content:center;'
            f'flex-shrink:0;color:var(--fg);font:500 14px/20px {TEK};white-space:nowrap;">{ic}{label}</div>')


def danger(label, width='100%', height=40, icon=None, radius=8):
    ic = glyph(icon, 16, 'var(--accent-pink)') if icon else ''
    return (f'<div style="height:{height}px;width:{width};border-radius:{radius}px;background:var(--surface);'
            f'box-shadow:0 0 0 1px var(--accent-pink);display:flex;gap:8px;align-items:center;justify-content:center;'
            f'flex-shrink:0;color:var(--accent-pink-fg);font:500 14px/20px {TEK};white-space:nowrap;">{ic}{label}</div>')


def flag(color='var(--surface3)'):
    return f'<div style="width:24px;height:16px;border-radius:4px;background:{color};flex-shrink:0;"></div>'


def bar(width, height=6, color='var(--surface3)', extra=''):
    return f'<div style="width:{width};height:{height}px;border-radius:999px;background:{color};flex-shrink:0;{extra}"></div>'


def ctable(rows, key_width=88):
    """rows: list of (key, [lines])."""
    cells = []
    for key, lines in rows:
        cells.append(f'<span style="padding:8px 12px 8px 0;border-top:1px solid var(--border);font:400 12px/16px {MONO};color:var(--accent-blue-fg);">{key}</span>')
        body = ''.join(f'<span style="font:400 12px/16px {FIRA};color:var(--strong-muted);text-wrap:pretty;">{line}</span>' for line in lines)
        cells.append(f'<div style="padding:8px 0;border-top:1px solid var(--border);display:flex;flex-direction:column;gap:4px;min-width:0;">{body}</div>')
    return (f'<div style="display:grid;grid-template-columns:{key_width}px minmax(0,1fr);border-bottom:1px solid var(--border);">'
            + ''.join(cells) + '</div>')


def ptable(columns, rows, template):
    """A plain table: mono uppercase header row, Fira rows, 1px border rules."""
    hcell = f'padding:0 12px 8px 0;font:500 12px/16px {TEK};letter-spacing:0.08em;color:var(--muted-fg);text-transform:uppercase;'
    out = [f'<span style="{hcell}">{c}</span>' for c in columns]
    for row in rows:
        for i, value in enumerate(row):
            if i == 0:
                out.append(f'<span style="padding:8px 12px 8px 0;border-top:1px solid var(--border);font:400 12px/16px {MONO};color:var(--fg);">{value}</span>')
            else:
                out.append(f'<span style="padding:8px 12px 8px 0;border-top:1px solid var(--border);font:400 12px/16px {FIRA};color:var(--strong-muted);text-wrap:pretty;">{value}</span>')
    return (f'<div style="display:grid;grid-template-columns:{template};border-bottom:1px solid var(--border);">'
            + ''.join(out) + '</div>')


MONO_ADVANCE = 7.2  # JetBrains Mono at 12px: every glyph is 0.6em wide
LABEL_GAP = 8


def mono_lines(text, width):
    per_line = int(width // MONO_ADVANCE)
    lines, current = 0, 0
    for word in text.split(' '):
        if current and current + 1 + len(word) <= per_line:
            current += 1 + len(word)
        else:
            lines += 1 + (len(word) - 1) // per_line if word else 1
            current = len(word) % per_line or per_line
    return lines


def callouts(items, label_x, label_w, height):
    """items: (anchor_x, anchor_y, slot_y, name, detail). Returns svg + labels for a positioned stage.

    Labels keep their slot unless the one above would overlap it, and the column is pushed back up
    when it would leave the stage; a label is 16 for the name, 4, then 16 per wrapped detail line.
    """
    tops, sizes = [], []
    for _, _, sy, _, detail in items:
        size = 16 + 4 + 16 * mono_lines(detail, label_w)
        top = sy - 8
        if tops:
            top = max(top, tops[-1] + sizes[-1] + LABEL_GAP)
        tops.append(top)
        sizes.append(size)
    limit = height - 8
    for i in range(len(tops) - 1, -1, -1):
        if tops[i] + sizes[i] > limit:
            tops[i] = limit - sizes[i]
        limit = tops[i] - LABEL_GAP
    if tops[0] < 0:
        raise SystemExit(f'callouts do not fit in {height}px: {[i[3] for i in items]}')
    lines = []
    labels = []
    for (ax, ay, _, name, detail), top in zip(items, tops):
        lines.append(f'<line x1="{ax}" y1="{ay}" x2="{label_x - 8}" y2="{top + 8}" style="stroke:var(--muted-fg);stroke-width:1;"></line>')
        lines.append(f'<circle cx="{ax}" cy="{ay}" r="2.5" style="fill:var(--muted-fg);"></circle>')
        labels.append(
            f'<div style="position:absolute;left:{label_x}px;top:{top}px;width:{label_w}px;display:flex;flex-direction:column;gap:4px;">'
            f'<span style="font:400 12px/16px {MONO};color:var(--fg);">{name}</span>'
            f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{detail}</span></div>')
    svg = ('<svg width="100%" height="100%" style="position:absolute;left:0;top:0;overflow:visible;pointer-events:none;">'
           + ''.join(lines) + '</svg>')
    return svg + ''.join(labels)


def zone(x, y, w, h):
    return (f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:{h}px;border:1px dashed var(--muted-fg);'
            f'border-radius:4px;opacity:0.7;pointer-events:none;"></div>')


def section(title, inner, gap=12, extra=''):
    return f'<div style="display:flex;flex-direction:column;gap:{gap}px;min-width:0;{extra}">{head(title)}{inner}</div>'


def kind(thumb, name, ids, width=220):
    return (f'<div style="display:flex;flex-direction:column;gap:8px;width:{width}px;">{thumb}'
            f'<span style="font:400 14px/20px {FIRA};color:var(--fg);">{name}</span>'
            f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{ids}</span></div>')


def notes(items):
    cols = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;">{head(t)}'
        f'<span style="font:400 12px/16px {FIRA};color:var(--strong-muted);text-wrap:pretty;">{body}</span></div>'
        for t, body in items)
    return f'<div style="display:grid;grid-template-columns:repeat({len(items)},1fr);gap:16px 24px;border-top:1px solid var(--surface3);padding-top:16px;">{cols}</div>'


def card(width, inner):
    """A card's whole frame: the page adds only the id and label above it."""
    return (f'<div style="width:{width}px;border-radius:12px;box-shadow:0 0 0 1px var(--border);background:var(--surface);'
            f"padding:24px;display:flex;flex-direction:column;gap:24px;color:var(--fg);font-family:{TEK};\">{inner}</div>")


TITLE_ADVANCE = 9.259  # Tektur 400 16 per character, spaces included, over five Russian titles; five English ones give 8.099


def title_budget(width):
    return int(width / TITLE_ADVANCE) // 4 * 4


def budget_text(width):
    n = title_budget(width)
    return f'до {n} символов в строке, до 2 строк — {2 * n} на заголовок'


def chars(n):
    tail = 'знак' if n % 10 == 1 and n % 100 != 11 else 'знака' if n % 10 in (2, 3, 4) and n % 100 not in (12, 13, 14) else 'знаков'
    return f'{n} {tail}'


HEADER_GAP = 8  # between a container header's title and its icon-btns


def header_icon(name):
    return f'<div style="width:32px;height:32px;display:flex;align-items:center;justify-content:center;flex-shrink:0;">{glyph(name, 16)}</div>'


def title_band(rows, button_size=32):
    """rows: (name, panel_width, padding, radius, lead, close, title). Each specimen is the container's real header.
    lead: an icon-btn name, or ('icon', name) for the sheet's header icon. button_size: the icon-btn's, DESK_ICON_BTN
    in the desktop's drawer."""
    button_slot = button_size + HEADER_GAP
    items = ''
    for name, panel_width, padding, radius, lead, close, title in rows:
        title_width = panel_width - 2 * padding - (button_slot if lead else 0) - (button_slot if close else 0)
        lead_html = (header_icon(lead[1]) if isinstance(lead, tuple) else icon_btn(lead, button_size)) if lead else ''
        close_html = icon_btn('close', button_size) if close else ''
        header = (f'<div style="width:{panel_width}px;border-radius:{radius};background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);'
                  f'padding:12px {padding}px;display:flex;align-items:flex-start;gap:{HEADER_GAP}px;flex-shrink:0;">{lead_html}'
                  f'<span style="flex:1;min-width:0;font:400 16px/24px {TEK};color:var(--fg);padding:4px 0;">{title}</span>{close_html}</div>')
        items += (f'<div style="width:{panel_width}px;display:flex;flex-direction:column;gap:8px;flex-shrink:0;">{header}'
                  f'<span style="font:400 12px/16px {MONO};color:var(--fg);">{name} · заголовок {title_width}</span>'
                  f'<span style="font:400 12px/16px {FIRA};color:var(--strong-muted);">{budget_text(title_width)}. Пример — {chars(len(title))}, 2 строки.</span></div>')
    note = (f'<span style="font:400 12px/16px {FIRA};color:var(--strong-muted);">Заголовок переносится, до 2 строк, и никогда не обрезается. '
            f'Бюджет = ширина заголовка ÷ средняя ширина знака Tektur 400 16, вниз до кратного 4. Средняя — замер пяти русских и пяти английских заголовков '
            f'с пробелами: общая ширина ÷ число знаков, 9.26 px у кириллицы против 8.10 у латиницы, поэтому счёт по кириллице. Локализованные заголовки подбираются под бюджет — перефразируем строку, кегль не уменьшаем.</span>')
    return section('Заголовок — перенос и бюджет символов',
                   note + f'<div style="display:flex;gap:24px;align-items:flex-start;flex-wrap:wrap;">{items}</div>')
