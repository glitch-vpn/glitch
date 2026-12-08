# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Writes the generated UI-kit cards: each card's jsx file in design/ui-kit/, and the generated ct-
# keyframes into design/tokens.css. Idempotent: a second run changes nothing.
#   python tool/design/cards/apply.py F6 F12 F13 F14 F15 F16 F17 F18 F19 F20

import importlib
import os
import re
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import chrome  # noqa: E402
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

TOKENS = os.path.join(chrome.DESIGN, 'tokens.css')

if len(sys.argv) < 2:
    raise SystemExit('usage: apply.py <card id>...')
CARDS = sys.argv[1:]
unknown = [card_id for card_id in CARDS if card_id not in FILES]
if unknown:
    raise SystemExit(f'no generator for {unknown}; the generated cards are {list(FILES)}')


def write(path, text):
    old = open(path, encoding='utf-8').read() if os.path.exists(path) else None
    changed = old != text
    if changed:
        open(path, 'w', encoding='utf-8', newline='\n').write(text)
    return changed


# The generated keyframes: every ct- rule, after the hand-written nt-d-banner.
KEYS_MARK = '@keyframes nt-d-banner{'
tokens = open(TOKENS, encoding='utf-8').read()
tokens = re.sub(r'(?m)^@keyframes ct-[dtn]-[^\n]*\n', '', tokens)
mark = tokens.index(KEYS_MARK)
after_mark = tokens.index('\n', mark) + 1
tokens = tokens[:after_mark] + keyframes.CSS.strip('\n') + '\n' + tokens[after_mark:]
print('tokens.css', 'written' if write(TOKENS, tokens) else 'unchanged')

folder = os.path.join(chrome.DESIGN, 'ui-kit')
for card_id in CARDS:
    module = importlib.import_module(card_id.lower())
    text = jsx.card_file(card_id, jsx.to_jsx(module.build(), 2), f'{card_id.lower()}.py')
    path = os.path.join(folder, FILES[card_id])
    print(card_id, FILES[card_id], 'written' if write(path, text) else 'unchanged')
