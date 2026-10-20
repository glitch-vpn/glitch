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
    help_line = (f'<span style="height:16px;font:400 12px/16px {FIRA};color:var(--danger);white-space:nowrap;">'
                 f'{"Неверный код" if state == "error" else ""}</span>')
    return (f'<div style="display:flex;flex-direction:column;gap:4px;align-items:center;{opacity}">'
            f'<div style="display:flex;gap:{GROUP_GAP}px;width:{width}px;">{groups}</div>{help_line}</div>')


STATES = [
    ('empty', 'плейсхолдер «0» border, подчёркивание border'),
    ('focus', 'подчёркивание текущей ячейки accent-blue, каретка 2px accent-blue'),
    ('partial', 'введённые — fg, подчёркивание strong-muted; затем ячейка в фокусе; затем пустые'),
    ('filled', 'все цифры fg'),
    ('error', 'все подчёркивания danger; под полем body-s danger «Неверный код»'),
    ('disabled', '0.4'),
]


def states_table():
    cells = [head(t) for t in ('состояние', '16 цифр · 4 × 4 · 292', '6 цифр · 2 × 3 · 108', 'вид')]
    cells = [f'<div style="padding:0 12px 8px 0;">{c}</div>' for c in cells]
    for state, look in STATES:
        row = 'padding:12px 12px 12px 0;border-top:1px solid var(--border);display:flex;align-items:center;min-height:56px;'
        cells.append(f'<div style="{row}"><span style="font:400 12px/16px {MONO};color:var(--fg);">{state}</span></div>')
        cells.append(f'<div style="{row}">{field(16, state)}</div>')
        cells.append(f'<div style="{row}">{field(6, state)}</div>')
        cells.append(f'<div style="{row}"><span style="font:400 12px/16px {FIRA};color:var(--strong-muted);">{look}</span></div>')
    table = (f'<div style="display:grid;grid-template-columns:96px 332px 148px minmax(0,1fr);border-bottom:1px solid var(--border);">'
             + ''.join(cells) + '</div>')
    return section('Состояния · оба кода, одна ячейка', table)


def anatomy():
    zoom = 4
    group = ''.join(cell(ch, 'var(--fg)', 'var(--strong-muted)') for ch in '4829')
    outlines = ''.join(f'<div style="position:absolute;left:{i * CELL_W}px;top:0;width:{CELL_W}px;height:{CELL_H}px;'
                       f'box-shadow:inset 0 0 0 0.25px var(--muted-fg);"></div>' for i in range(4))
    zoomed = (f'<div style="position:relative;width:{4 * CELL_W * zoom}px;height:{CELL_H * zoom}px;flex-shrink:0;">'
              f'<div style="position:absolute;left:0;top:0;width:{4 * CELL_W}px;height:{CELL_H}px;transform:scale({zoom});transform-origin:0 0;">'
              f'<div style="display:flex;">{group}</div>{outlines}</div></div>')
    marks = ''.join(f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{t}</span>' for t in (
        f'ячейка {CELL_W} × {CELL_H} · только бокс, без заливки и обводки',
        f'цифра code-l · JetBrains Mono 500 20/28 · по центру ячейки',
        f'подчёркивание {LINE_W} × 2 · по центру, радиус full · снизу ячейки',
        'внутри группы 0 — подчёркивания разделяет разница 12 и 16',
        f'между группами {GROUP_GAP}',
        f'16 цифр: 4 группы по 4 → 16 × 16 + 3 × 12 = 292 из 304 карточки попапа',
        '6 цифр: 2 группы по 3 → 6 × 16 + 12 = 108',
        'каретка 2 × 20 accent-blue · мигает 1s',
    ))
    stage = (f'<div style="display:flex;gap:32px;align-items:center;padding:24px;border-radius:8px;background:var(--bg);">'
             f'{zoomed}<div style="width:360px;display:flex;flex-direction:column;gap:8px;">{marks}</div></div>')
    return section('Анатомия · группа из 4 ячеек, масштаб 4', stage)


HINT = f'font:400 14px/20px {FIRA};color:var(--muted-fg);'
RECOVERY = (f'<span style="align-self:center;height:24px;display:flex;align-items:center;font:400 12px/16px {FIRA};color:var(--accent-blue);text-decoration:underline;'
            f'text-underline-offset:3px;">Использовать код восстановления</span>')


def popup_card(text, code):
    return (f'<div style="width:328px;border-radius:12px;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border);padding:12px;'
            f'display:flex;flex-direction:column;gap:12px;align-items:center;flex-shrink:0;">'
            f'<span style="align-self:stretch;{HINT}">{text}</span>{code}</div>')


def screen_column(*blocks):
    return f'<div style="width:328px;display:flex;flex-direction:column;gap:12px;flex-shrink:0;">{"".join(blocks)}</div>'


def sheet_body(*blocks):
    return (f'<div style="width:360px;border-radius:24px 24px 0 0;background:var(--surface);box-shadow:inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider);'
            f'padding:12px 16px 16px;display:flex;flex-direction:column;gap:12px;flex-shrink:0;">{"".join(blocks)}</div>')


def in_context():
    items = [
        ('Extension New A3 · вход по коду · partial',
         screen_column(popup_card('Код авторизации из 16 цифр, можно вставить из буфера', field(16, 'partial', '48291057', 8)))),
        ('Extension New A4 · вход, 2FA · focus',
         screen_column(popup_card('Введите 6-значный код из вашего приложения-аутентификатора', field(6, 'focus')), RECOVERY)),
        ('Extension New D5 · шторка «Отключить 2FA» · partial',
         sheet_body(f'<span style="{HINT}">Введите 6-значный код:</span>',
                    f'<div style="align-self:center;">{field(6, "partial", "31", 2)}</div>', RECOVERY)),
    ]
    cols = ''.join(f'<div style="display:flex;flex-direction:column;gap:8px;">{c}'
                   f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{n}</span></div>' for n, c in items)
    stage = f'<div style="display:flex;gap:24px;align-items:flex-start;padding:24px;border-radius:8px;background:var(--bg);">{cols}</div>'
    return section('В контексте · попап 360: на экране — карточка, внутри 304; в шторке — без карточки', stage)


def rules():
    return section('Правила', ctable([
        ('type', ['Свой тип поля, не F2: по ячейке на цифру. Код авторизации — 16 цифр (Extension New A3), код 2FA — 6 цифр (A4 — вход, D5 — отключение 2FA).',
                  'Одна ячейка для обоих кодов: 6-значное поле — то же поле, только короче.',
                  'Код восстановления — не этот тип: одно поле F2 code («Использовать код восстановления» под 2FA).']),
        ('input', ['Только цифры.', 'Ввод переводит фокус в следующую ячейку; Backspace в пустой ячейке — шаг назад.']),
        ('paste', ['Вставка из буфера заполняет все ячейки; пробелы и дефисы отбрасываются.']),
        ('error', ['После отправки, не на каждый символ: все подчёркивания danger, под полем body-s danger «Неверный код». Пропадает при следующем вводе.',
                   'Строка под полем зарезервирована во всех состояниях — зазор 4 и одна строка body-s 16, как у F2, пустая вне ошибки: «Неверный код» ничего ниже не сдвигает. Одна строка, без переноса.']),
        ('submit', ['6 цифр отправляются сами, как только введена последняя.', '16 цифр — кнопкой экрана.']),
        ('type role', ['Цифры — code-l, JetBrains Mono 500 20/28. Единственное исключение из шкалы S2: уникальный тип поля, цифре нужна своя крупная ячейка.']),
        ('container', ['На экране (A3, A4) — карточка surface, радиус 12, ring 1 border, padding 12, gap 12 (S2: карточка в попапе); над полем подсказка body muted-fg. В попапе карточке остаётся 304 — 16 цифр занимают 292, поле по центру.',
                       'В шторке (D5) карточки нет: подсказка body muted-fg, под ней поле по центру, через gap 12 шторки.',
                       '«Использовать код восстановления» — под карточкой или под полем, по центру: ссылка F1 (body-s accent-blue с подчёркиванием), без стрелки — действие в приложении.']),
        ('2FA', ['Включение 2FA открывает вкладку настройки, выключение — шторку D5 с этим полем и предупреждением «Без 2FA аккаунт будет менее защищён.»']),
    ], key_width=88))


def build():
    mid = f'<div style="display:flex;gap:32px;align-items:flex-start;"><div style="flex-shrink:0;">{anatomy()}</div>{rules()}</div>'
    body = (states_table() + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{mid}</div>'
            + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{in_context()}</div>')
    return card('F15', 15, 'Поле кода — авторизация и 2FA', 1240, body)
