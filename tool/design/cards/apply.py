# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Writes the hand-written UI-kit cards into the page in place, and wires the
# page for them. Every step is idempotent: a page that already holds these
# cards comes out byte for byte as it went in.
#   python tool/design/cards/apply.py <page> F6 F12 F13 F14 F15 F16 F17 F18 F19 F20

import importlib
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import keyframes  # noqa: E402

if len(sys.argv) < 3:
    raise SystemExit('usage: apply.py <page> <card id>...')
PAGE = sys.argv[1]
CARDS = sys.argv[2:]

s = open(PAGE, encoding='utf-8').read()


def replace_once(old, new, optional=False):
    global s
    n = s.count(old)
    if n == 0 and optional:
        return False
    if n != 1:
        raise SystemExit(f'expected 1 match, got {n}: {old[:90]!r}')
    s = s.replace(old, new)
    return True


# --- wiring (idempotent) ---------------------------------------------------------------------
replace_once('<div id="{{ k.id }}" style="display:flex;flex-direction:column;gap:8px;">',
             '<div id="{{ k.id }}" style="display:flex;flex-direction:column;gap:8px;order:{{ k.ord }};">', optional=True)
for n in (8, 9, 10, 11):
    replace_once(f'<div id="F{n}" style="display:flex;flex-direction:column;gap:8px;">',
                 f'<div id="F{n}" style="display:flex;flex-direction:column;gap:8px;order:{n};">', optional=True)

lines = s.split('\n')
lines = [l for l in lines if '<sc-if value="{{ c.isSheet }}"' not in l and 'const sheetCell = ' not in l]
s = '\n'.join(lines)
replace_once('isNav: false, isSheet: false, ', 'isNav: false, ', optional=True)

m = re.search(r"\n      \{ id: 'F6', label: 'Sheet — высота по контенту.*?\n(?=      \{ id: 'F7')", s, re.S)
if m:
    s = s[:m.start()] + '\n' + s[m.end():]

replace_once('      groups, palette, types, typeNotes, kit, screenGroups,',
             '      groups, palette, types, typeNotes, kit: kit.map((k) => Object.assign({ ord: +k.id.slice(1) }, k)), screenGroups,', optional=True)

toc_new = ("    const tocKit = kit.map((k) => ({ id: k.id, label: k.label })).concat(["
           "{ id: 'F6', label: 'Sheet — анатомия, виды, ограничения' }, "
           "{ id: 'F8', label: 'Уведомления — компоненты' }, { id: 'F9', label: 'Уведомления — положение и стек' }, "
           "{ id: 'F10', label: 'Уведомления — интеракции и поведение' }, { id: 'F11', label: 'Уведомления — анимации' }, "
           "{ id: 'F12', label: 'Drawer — правая панель на десктопе приложения: анатомия, виды, ограничения' }, "
           "{ id: 'F13', label: 'Dialog — анатомия, виды, ограничения' }, "
           "{ id: 'F14', label: 'Контейнеры — анимации' }, { id: 'F15', label: 'Поле кода — авторизация и 2FA' }, "
           "{ id: 'F16', label: 'Тоглер — анимация', ord: 3.5 }, { id: 'F17', label: 'Нижнее меню — анимация', ord: 5.5 }, "
           "{ id: 'F18', label: 'Меню ⋮ — анатомия, виды, ограничения' }, "
           "{ id: 'F19', label: 'Группа настроек — блок секции, строки, состояния' }, "
           "{ id: 'F20', label: 'Камера — сканер QR' }]).sort((a, b) => (a.ord || +a.id.slice(1)) - (b.ord || +b.id.slice(1)));")
s = re.sub(r"    const tocKit = kit\.map\(.*?\n", lambda _: toc_new + '\n', s, count=1)

replace_once("short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров.'",
             "short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода.'",
             optional=True)
replace_once("short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода.'",
             "short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода, меню.'",
             optional=True)
replace_once("short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода, меню.'",
             "short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода, меню, группа настроек.'",
             optional=True)

replace_once("short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода, меню, группа настроек.'",
             "short: 'Кнопки, поля, тоглер, маскот, карточки, sheet, длинные имена, уведомления, drawer, диалог, анимации контейнеров, поле кода, меню, группа настроек, камера.'",
             optional=True)

# A container rule cites its container card (F12, F13), not a screen.
replace_once('Баннер — по центру, как диалоги (E2): скрим overlay-inv + blur 4,', 'Баннер — по центру, как диалог (F13): скрим overlay-inv + blur 12,', optional=True)
replace_once('Баннер — по центру, как диалог (F13): скрим overlay-inv + blur 4,', 'Баннер — по центру, как диалог (F13): скрим overlay-inv + blur 12,', optional=True)
replace_once("'danger — необратимое: выход, удаление устройства. Только внутри диалога подтверждения.'",
             "'danger — необратимое: выход, удаление устройства. Только внутри диалога подтверждения (F13).'", optional=True)
replace_once("'В шторках и дроверах приложения кнопка действия",
             "'В шторках (F6) и дроверах (F12) приложения кнопка действия", optional=True)
replace_once("'вуаль в цвет фона — в UI-ките не используется'",
             "'скрим drawer на десктопе приложения (F12)'", optional=True)

# keyframes
KEYS_MARK = '@keyframes nt-d-banner{'
block = keyframes.CSS.strip('\n')
s = re.sub(r'(?m)^@keyframes ct-[dtn]-[^\n]*\n', '', s)
i = s.index(KEYS_MARK)
j = s.index('\n', i) + 1
s = s[:j] + block + '\n' + s[j:]


# --- hand-written cards ----------------------------------------------------------------------
def find_block(card_id):
    start = s.find(f'\n    <div id="{card_id}" ')
    if start < 0:
        return None
    end = s.find('\n    </div>\n', start + 1)
    return start, end + len('\n    </div>')


def put(card_id, html, before=None, after=None):
    global s
    found = find_block(card_id)
    if found:
        a, b = found
        s = s[:a] + '\n' + html + s[b:]
        return
    if before:
        a, _ = find_block(before)
        s = s[:a] + '\n' + html + s[a:]
    else:
        _, b = find_block(after)
        s = s[:b] + '\n' + html + s[b:]


placement = {'F6': dict(before='F8'), 'F12': dict(after='F11'), 'F13': dict(after='F12'), 'F14': dict(after='F13'), 'F15': dict(after='F14'), 'F16': dict(before='F6'), 'F17': dict(before='F6'), 'F18': dict(after='F17'), 'F19': dict(after='F18'), 'F20': dict(after='F19')}
for name in CARDS:
    mod = importlib.import_module(name.lower())
    put(name, mod.build(), **placement[name])

open(PAGE, 'w', encoding='utf-8', newline='\n').write(s)
print('ok', len(s))
