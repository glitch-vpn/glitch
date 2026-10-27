# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

from common import *

FRAMING = 240
PASTE = 40
ROW_GAP = 12


def camera(state='scanning', width=PHONE):
    if state == 'unavailable':
        inner = (f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;">{glyph("qr_scan", 32, "var(--muted-fg)")}'
                 f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">Camera is unavailable</span></div>')
    elif state == 'denied':
        inner = (f'<div style="display:flex;flex-direction:column;align-items:center;gap:24px;">'
                 f'<div style="display:flex;flex-direction:column;align-items:center;gap:12px;">{glyph("qr_scan", 32, "var(--muted-fg)")}'
                 f'<span style="font:400 14px/20px {FIRA};color:var(--strong-muted);">Camera access is off</span></div>'
                 f'{secondary("Allow access", "auto", padding=16)}</div>')
    else:
        inner = f'<div style="width:{FRAMING}px;height:{FRAMING}px;border-radius:12px;box-shadow:inset 0 0 0 1px var(--accent-blue);"></div>'
    return (f'<div style="width:{width}px;height:{width}px;box-sizing:border-box;border-radius:12px;background:var(--bg);'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;align-items:center;justify-content:center;flex-shrink:0;">{inner}</div>')


def actions(width=PHONE):
    enter_width = width - ABERRATION - ROW_GAP - PASTE
    return (f'<div style="width:{width}px;box-sizing:border-box;padding-left:{ABERRATION}px;display:flex;align-items:center;gap:{ROW_GAP}px;">'
            f'{primary("Enter manually", f"{enter_width}px")}{secondary("", f"{PASTE}px", icon="content_paste")}</div>')


def step(state):
    return (f'<div style="width:{PHONE + 32}px;box-sizing:border-box;padding:16px;border-radius:8px;background:var(--surface);'
            f'box-shadow:inset 0 0 0 1px var(--border);display:flex;flex-direction:column;gap:16px;">{camera(state)}{actions()}</div>')


def anatomy():
    column = f'<div style="position:absolute;left:24px;top:24px;">{step("scanning")}</div>'
    # The camera spans x 40–398, y 40–398; the framing square x 99–339, y 99–339; the row y 414–454:
    # Enter manually x 43–346, Paste x 358–398.
    marks = callouts([
        (397, 64, 48, 'камера', 'квадрат во всю колонку · радиус 12 · кольцо border · фон bg'),
        (338, 140, 136, 'рамка наведения', f'{FRAMING} · кольцо 1px accent-blue · радиус 12 · по центру'),
        (300, 434, 360, 'Enter manually', 'F1 primary на всю оставшуюся ширину · строка отступает на 3 слева под аберрацию'),
        (397, 434, 456, 'Paste', 'F1 secondary-icon 40 · content_paste · через 12'),
    ], 440, 296, 520)
    stage = (f'<div style="position:relative;width:760px;height:520px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{column}{marks}</div>')
    return section('Анатомия · шаг 1 добавления со сканером, Cross-platform AM8', stage)


def constraints():
    return section('Ограничения', ctable([
        ('when', ['Сканер QR — только на телефоне: QR рядом с Paste меняет поле шага 1 (K7) на камеру в той же шторке (Cross-platform AM8, AM9, AM19). На desktop и в расширении сканера нет.']),
        ('view', ['Квадрат во всю колонку шторки (358), радиус 12, кольцо 1px border, фон bg; изображение камеры заполняет квадрат.']),
        ('framing', [f'Рамка наведения {FRAMING} по центру: кольцо 1px accent-blue, радиус 12. Поверх изображения больше ничего не рисуется.']),
        ('actions', ['Через 16 под камерой одна строка: F1 primary «Enter manually» на всю оставшуюся ширину — возвращает поле шага 1; через 12 Paste — F1 secondary-icon 40 с content_paste, берёт буфер.',
                     'Строка отступает на 3 слева: аберрация primary остаётся в колонке. Add нет — добавлять нечего, пока код не прочитан.']),
        ('read', ['Прочитанный код уходит в те же парсеры, что вставка, и шторка возвращается на шаг 2.2 с полем (AM3).']),
        ('denied', ['Без доступа к камере изображения нет: как пустое состояние K3 — qr_scan 32 muted-fg, через 12 «Camera access is off» body strong-muted, через 24 F1 secondary «Allow access».',
                    '«Allow access» запрашивает доступ снова; доступ, запрещённый навсегда, — открывает системные настройки приложения той же кнопкой. Строка под камерой остаётся.']),
        ('unavailable', ['Камеры нет или её держит другое приложение: то же, что denied, без «Allow access» — qr_scan 32 muted-fg и через 12 «Camera is unavailable» body strong-muted. Строка под камерой остаётся, «Enter manually» — единственный выход (AM19).']),
    ], key_width=88))


def states():
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;">{step(state)}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for state, name in [('scanning', 'scanning · рамка наведения'), ('denied', 'denied · нет доступа к камере, AM9'), ('unavailable', 'unavailable · камеры нет или она занята, AM19')])
    return section('Состояния · 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;">{cells}</div>')


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    rules = notes([
        ('Камера', 'Квадрат во всю колонку на месте поля, рамка наведения по центру. Главное действие под ней — «Enter manually», рядом Paste иконкой.'),
        ('Без доступа', 'Вместо изображения — пустое состояние с «Allow access»: оно спрашивает доступ снова, а после отказа навсегда ведёт в системные настройки.'),
        ('Камера недоступна', 'Нет камеры или её держит другое приложение: пустое состояние без кнопки, «Enter manually» под камерой остаётся.'),
        ('Где', 'Только телефон, внутри шторки добавления (K7). Компонент — CameraView в design/cross-platform/system.jsx.'),
    ])
    body = top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>' + rules
    return card('F20', 20, 'Камера — сканер QR: изображение, рамка наведения, нет доступа', 1240, body)
