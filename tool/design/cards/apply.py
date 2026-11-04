# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Writes the generated UI-kit cards: each card's jsx file in design/ui-kit/ beside the page, and
# the generated ct- keyframes into the page's <style>. Idempotent: a second run changes nothing.
#   python tool/design/cards/apply.py <page> F6 F12 F13 F14 F15 F16 F17 F18 F19 F20

import importlib
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import jsx  # noqa: E402
import keyframes  # noqa: E402

FILES = {
    'F6': 'sheet.jsx',
    'F12': 'drawer.jsx',
    'F13': 'dialog.jsx',
    'F14': 'container-motion.jsx',
    'F15': 'code-field.jsx',
    'F16': 'toggler-motion.jsx',
    'F17': 'bottom-nav-motion.jsx',
    'F18': 'menu.jsx',
    'F19': 'settings-group.jsx',
    'F20': 'camera.jsx',
}

if len(sys.argv) < 3:
    raise SystemExit('usage: apply.py <page> <card id>...')
PAGE = sys.argv[1]
CARDS = sys.argv[2:]
unknown = [card_id for card_id in CARDS if card_id not in FILES]
if unknown:
    raise SystemExit(f'no generator for {unknown}; the generated cards are {list(FILES)}')


def write(path, text):
    old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
    changed = old != text
    if changed:
        open(path, 'w', encoding='utf-8', newline='\n').write(text)
    return changed


# The page's generated keyframes: every ct- rule, after the hand-written nt-d-banner.
KEYS_MARK = '@keyframes nt-d-banner{'
page = open(PAGE, encoding='utf-8').read()
page = re.sub(r'(?m)^@keyframes ct-[dtn]-[^\n]*\n', '', page)
mark = page.index(KEYS_MARK)
after_mark = page.index('\n', mark) + 1
page = page[:after_mark] + keyframes.CSS.strip('\n') + '\n' + page[after_mark:]
print('page', 'written' if write(PAGE, page) else 'unchanged')

folder = os.path.join(os.path.dirname(os.path.abspath(PAGE)), 'ui-kit')
os.makedirs(folder, exist_ok=True)
for card_id in CARDS:
    module = importlib.import_module(card_id.lower())
    text = jsx.card_file(card_id, jsx.to_jsx(module.build(), 2), f'{card_id.lower()}.py')
    path = os.path.join(folder, FILES[card_id])
    print(card_id, FILES[card_id], 'written' if write(path, text) else 'unchanged')
