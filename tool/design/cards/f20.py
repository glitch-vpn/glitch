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
        (200, 56, 48, 'шапка', 'шторка F6 без × · qr_scan и «Scan QR code»; из формы — ← на месте иконки'),
        (397, 110, 128, 'камера', 'квадрат во всю колонку · радиус 12 · кольцо border · фон bg'),
        (338, 200, 216, 'рамка наведения', f'{FRAMING} · кольцо 1px accent-blue · радиус 12 · по центру'),
        (290, 458, 440, 'строка', f'через {MESSAGE_GAP} · body-s по центру · зарезервирована · «{NOT_GLITCH}» в danger-fg'),
    ], 440, 296, 520)
    stage = (f'<div style="position:relative;width:760px;height:520px;border-radius:8px;background:var(--bg);overflow:hidden;flex-shrink:0;">'
             f'{column}{marks}</div>')
    return section('Анатомия · шторка «Scan QR code», Cross-platform AM8, AM32', stage)


def constraints():
    return section('Ограничения', ctable([
        ('when', ['Только телефон. Один сканер на всё, что телефон читает: шторка F6 без × «Scan QR code» (иконка qr_scan). Её открывают QR верхней панели (K1, AM8), а QR рядом с Paste в K7 и ссылка «Scan QR code» в Send to TV и Receive from TV — шагом глубже, с ← обратно (AM34). На desktop и в расширении сканера нет.']),
        ('view', ['Квадрат во всю колонку шторки (358), радиус 12, кольцо 1px border, фон bg; изображение камеры заполняет квадрат.']),
        ('framing', [f'Рамка наведения {FRAMING} по центру: кольцо 1px accent-blue, радиус 12. Поверх изображения больше ничего не рисуется.']),
        ('message', [f'Через {MESSAGE_GAP} под камерой одна строка body-s по центру, всегда зарезервирована: пустая, пока камера читает. Код, который не принадлежит приложению, — «{NOT_GLITCH}» в danger-fg, камера читает дальше (AM32); строка уходит с кодом приложения и с закрытием шторки. Зарезервирована, чтобы шторка не прыгала, когда камера видит чужие QR подряд.']),
        ('read', ['Прочитанное идёт через тот же разбор, что ссылка извне, и шторку сменяет контейнер назначения: конфиг или подписка — подтверждение K7 (AM10, AM16; сырой конфиг — шаг 2.1 или 2.2), код ТВ — Send to TV или Receive from TV со связью (AM25, DM7), профиль маршрутизации — импорт (AM11).',
                  'Футера и кнопок нет: сканер ничего не хранит и не отправляет, у каждого места назначения своя кнопка.']),
        ('in place', ['Что прочитанное вызвало, встаёт на место камеры, разложенное как denied: открытие связи с ТВ и её сбой с F1 secondary «Scan again», который возвращает камеру (K38: AM33, AM27, AM28). Квадрат держит размер — шторка не двигается.']),
        ('denied', ['Без доступа к камере изображения нет: как пустое состояние K3 — qr_scan 32 muted-fg, через 12 «Camera access is off» body strong-muted, через 24 F1 secondary «Allow access».',
                    '«Allow access» запрашивает доступ снова; доступ, запрещённый навсегда, — открывает системные настройки приложения той же кнопкой (AM9).']),
        ('unavailable', ['Камеры нет или её держит другое приложение: то же, что denied, без «Allow access» — qr_scan 32 muted-fg и через 12 «Camera is unavailable» body strong-muted (AM19). Выход — свайп, «назад», скрим, а из формы — ←.']),
    ], key_width=88))


def states():
    cells = ''.join(
        f'<div style="display:flex;flex-direction:column;gap:8px;">{sheet(state, text)}'
        f'<span style="font:400 12px/16px {MONO};color:var(--muted-fg);">{name}</span></div>'
        for state, text, name in [
            ('scanning', '', 'scanning · рамка наведения, AM8'),
            ('scanning', NOT_GLITCH, 'не код приложения · камера читает, AM32'),
            ('read', '', 'на месте камеры · сбой после скана, AM27'),
            ('denied', '', 'denied · нет доступа к камере, AM9'),
            ('unavailable', '', 'unavailable · камеры нет или она занята, AM19'),
        ])
    return section('Состояния · 1 : 1', f'<div style="display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start;">{cells}</div>')


def build():
    top = f'<div style="display:flex;gap:32px;align-items:flex-start;">{anatomy()}<div style="flex:1;min-width:0;">{constraints()}</div></div>'
    rules = notes([
        ('Одна камера', 'QR сам говорит, что он такое: одна шторка читает всё и ведёт туда, куда ведёт код, — как системная камера по ссылке. Отвергнуто: камера в каждом потоке — три камеры для одного кода и отказ коду «не того» потока.'),
        ('Без кнопок', 'Под камерой только строка сообщения. Ввод руками — в самих местах назначения: поле K7, поля Address и Code. Отвергнуто: «Enter manually» и Paste под камерой — сканер с верхней панели не знает, что вводить.'),
        ('Без доступа', 'Вместо изображения — пустое состояние с «Allow access»: оно спрашивает доступ снова, а после отказа навсегда ведёт в системные настройки. Камера недоступна — то же без кнопки.'),
        ('Где', 'Только телефон. Компоненты — CameraView (children — то, что на месте камеры), QrScanner и QrScanSheet в design/cross-platform/system/F20-camera.jsx.'),
    ])
    body = top + f'<div style="border-top:1px solid var(--surface3);padding-top:16px;">{states()}</div>' + rules
    return card(1240, body)
