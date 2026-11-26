# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Writes docs/map/design-index.md from the design files: where each UI-kit card is drawn, where each
# Cross-platform card, frame, component and flow step is, each card's and frame's status, and which cards and
# frames use each component.
# Deterministic: a second run changes nothing. Reads the flows' frames through headless Chrome, since
# the flow files build them.
#   python -I tool/design/design_index.py

import html
import io
import json
import os
import re
import sys
import tempfile
import uuid

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cards'))

import chrome  # noqa: E402
import jsx  # noqa: E402

SOURCE = os.path.join(chrome.DESIGN, 'cross-platform')
PAGE = os.path.join(chrome.DESIGN, 'Cross-platform app.dc.html')
UIKIT_SOURCE = os.path.join(chrome.DESIGN, 'ui-kit')
UIKIT_PAGE = os.path.join(chrome.DESIGN, 'UI-kit - Design System.dc.html')
INDEX = os.path.join(chrome.REPO, 'docs', 'map', 'design-index.md')
USERS_SHOWN = 12
DOC_LENGTH = 160

TOP_LEVEL = re.compile(r'^(?:function\s+([A-Za-z_$][\w$]*)|(?:const|let|var|class)\s+([A-Za-z_$][\w$]*)|XP\.specs\.(\w+)\s*=|XP\.screens\.(\w+)\s*=|Object\.assign\()')
SCREEN_ENTRY = re.compile(r'^  ([A-Z]{2}\d+):')
ARROW = re.compile(r'^const [A-Za-z_$][\w$]* = (?:async )?(?:\((?:[^()]|\([^()]*\))*\)|[A-Za-z_$][\w$]*) =>', re.S)
IDENTIFIER = re.compile(r'(?<![\w$.])[A-Za-z_$][\w$]*')
OBJECT_KEY = re.compile(r'([{,]\s*)[A-Za-z_$][\w$]*(\s*:)')
ATTRIBUTE = re.compile(r'(\s)[A-Za-z_$][\w$-]*(=["{])')
STRING = re.compile(r"'(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\"")
CARD_ID = re.compile(r'K\d+')
UIKIT_CARD = re.compile(r'^UIKIT\.cards\.(F\d+) =')
GENERATED = re.compile(re.escape(jsx.GENERATED_BY) + r'(\w+\.py)')
RULES_FROM = re.compile(r"rulesFrom\('([^']+)'\)")
# A card's or a frame's status (design/cross-platform/README.md, *Status*); views/model.js reads the same grammar.
STATUS_GRAMMAR = {
    'proposal': re.compile(r'^proposal(?: (B-\d{4}))?$'),
    'approved': re.compile(r'^approved (\d{4}-\d{2}-\d{2}) (B-\d{4})$'),
    'built': re.compile(r'^built (\S.*)$'),
}
RULES_STATUS = re.compile(r'^Status: (.*)$')


def relative(path):
    return os.path.relpath(path, chrome.REPO).replace(os.sep, '/')


def read(path):
    return io.open(path, encoding='utf-8').read().replace('\r\n', '\n')


def design_files():
    """Every JSX file under design/cross-platform/, and the sample data under its data/, by path."""
    found = []
    for folder, _, names in os.walk(SOURCE):
        in_data = os.path.basename(folder) == 'data'
        found += [os.path.join(folder, name) for name in names if name.endswith('.jsx') or (in_data and name.endswith('.js'))]
    return sorted(found, key=relative)


def rules_files(card):
    """The Markdown files a card reads its rules from (`rulesFrom('cards/…rules.md')`)."""
    return ['design/cross-platform/' + name for name in RULES_FROM.findall(card['body'])]


def status_text(value, owner):
    """A status as the index writes it, or 'unmarked'; a status that does not read stops the run, since the views
    would show it as unmarked and the writer meant something."""
    if value is None:
        return 'unmarked'
    value = value.strip()
    if not any(grammar.match(value) for grammar in STATUS_GRAMMAR.values()):
        raise SystemExit('%s: status «%s» does not read as proposal [B-NNNN], approved YYYY-MM-DD B-NNNN or built '
                         '<golden>' % (owner, value))
    return value


def card_status(card):
    """The `Status:` line under the title of the .rules.md beside the file that registers the card."""
    rules = os.path.splitext(card['file'])[0] + '.rules.md'
    if os.path.exists(rules):
        for line in read(rules).split('\n'):
            if line.startswith('## '):
                break
            match = RULES_STATUS.match(line)
            if match:
                return status_text(match.group(1), card['name'])
    return status_text(None, card['name'])


def flow_files():
    """The flow files the page imports, in the page's order: each flow's own file, then the parts that add its
    steps or its rows (`flow-N-steps-1-12.js`, `flow-T-home.js`)."""
    imports = re.search(r'component-from-global-scope="XpScreen" from="([^"]+)"', read(PAGE)).group(1).split()
    return [os.path.join(chrome.DESIGN, path) for path in imports if re.search(r'/flow-[\w-]+\.js$', path)]


def flow_id_of(path):
    return re.search(r'flow-([^-./\\]+)[\w-]*\.js$', path).group(1)


def flow_ids():
    """Each flow's id once, in the page's order."""
    return list(dict.fromkeys(map(flow_id_of, flow_files())))


def code_only(text):
    """The text without comments, strings, object keys and JSX attribute names: what is left names code."""
    text = STRING.sub("''", re.sub(r'//.*', '', text))
    text = OBJECT_KEY.sub(r'\1\2', text)
    return ATTRIBUTE.sub(r'\1\2', text)


def doc_line(lines, start):
    """The comment block right above line [start] (0-based), cut to its first sentence."""
    block = []
    above = start - 1
    while above >= 0 and lines[above].startswith('//'):
        block.insert(0, lines[above][2:].strip())
        above -= 1
    text = ' '.join(block).strip()
    if not text:
        return ''
    sentence = re.split(r'(?<=\.)\s', text, maxsplit=1)[0]
    return sentence if len(sentence) <= DOC_LENGTH else sentence[:DOC_LENGTH - 3].rstrip() + '…'


def definitions_of(path):
    """A design file's top-level definitions, as dicts of kind, name, line, body, doc and file. A
    `block` is the code between definitions that defines no name: an Object.assign, its closing line."""
    lines = read(path).split('\n')
    starts = []
    in_screens = False
    for number, line in enumerate(lines):
        if line.startswith('Object.assign(XP.screens'):
            in_screens = True
            starts.append(('block', None, number))
            continue
        if in_screens:
            entry = SCREEN_ENTRY.match(line)
            if entry:
                starts.append(('screen', entry.group(1), number))
                continue
            if line.startswith('});'):
                in_screens = False
                starts.append(('block', None, number))
            continue
        match = TOP_LEVEL.match(line)
        if not match:
            continue
        function_name, value_name, spec, screen = match.groups()
        if function_name:
            starts.append(('function', function_name, number))
        elif value_name:
            starts.append(('value', value_name, number))
        elif spec:
            starts.append(('card', spec, number))
        elif screen:
            starts.append(('screen', screen, number))
        else:
            starts.append(('block', None, number))
    definitions = []
    for index, (kind, name, line) in enumerate(starts):
        end = starts[index + 1][2] if index + 1 < len(starts) else len(lines)
        body = '\n'.join(lines[line:end])
        if kind == 'value' and ARROW.match(body):
            kind = 'function'
        definitions.append({'kind': kind, 'name': name, 'line': line + 1, 'body': body,
                            'doc': doc_line(lines, line), 'file': path})
    return definitions


def window_exports(path):
    names = set()
    for block in re.findall(r'Object\.assign\(window,\s*\{(.*?)\}\);', read(path), re.S):
        for item in block.split(','):
            item = re.sub(r'//.*', '', item).strip()
            if item:
                names.add(item.split(':', 1)[0].strip())
    return names


def card_labels(page, letter):
    """The labels of a page's kit list, by card id; a card's entry may carry more fields after its label."""
    pattern = r"\{ id: '(%s\d+)', label: '((?:[^'\\]|\\.)*)'" % letter
    return {match.group(1): match.group(2).replace("\\'", "'") for match in re.finditer(pattern, read(page))}


def uikit_cards():
    """The UI-kit's cards in the page's order, as (id, file, line, label, generator or None)."""
    labels = card_labels(UIKIT_PAGE, 'F')
    drawn = {}
    for name in sorted(os.listdir(UIKIT_SOURCE)):
        if not name.endswith('.jsx'):
            continue
        path = os.path.join(UIKIT_SOURCE, name)
        lines = read(path).split('\n')
        generator = GENERATED.search(lines[0])
        for number, line in enumerate(lines):
            match = UIKIT_CARD.match(line)
            if match:
                drawn[match.group(1)] = (path, number + 1, generator.group(1) if generator else None)
    cards = []
    for card_id in list(labels) + sorted(set(drawn) - set(labels), key=card_number):
        path, line, generator = drawn.get(card_id, (None, None, None))
        cards.append((card_id, path, line, labels.get(card_id), generator))
    return cards


def flows_from_chrome():
    scripts = []
    for path in flow_files():
        source = read(path)
        if '</script' in source:
            raise SystemExit(relative(path) + ' holds </script, which the probe page cannot embed')
        scripts.append('(function () {\n' + source + '\n})();')
    probe_page = ('<!doctype html><meta charset="utf-8"><body><script>\n'
                  'window.XP = { specs: {}, screens: {}, flows: {} };\n' + '\n'.join(scripts) + '\n'
                  'document.body.textContent = JSON.stringify(Object.keys(XP.flows).map((id) => ({ id, name: XP.flows[id].name, '
                  'rows: XP.flows[id].rows.map((row) => ({ name: row.name, frames: row.frames })) })));\n'
                  '</script></body>')
    probe = os.path.join(tempfile.gettempdir(), 'glitch-design-index-' + uuid.uuid4().hex + '.html')
    io.open(probe, 'w', encoding='utf-8').write(probe_page)
    try:
        result = chrome.run_headless(['--dump-dom', chrome.file_url(probe)], timeout=120)
    finally:
        os.remove(probe)
    dom = result.stdout.decode('utf-8')
    body = re.search(r'<body>(.*)</body>', dom, re.S)
    if not body:
        raise SystemExit('Chrome returned no flows: ' + result.stderr.decode('utf-8', 'replace')[-400:])
    return {flow['id']: flow for flow in json.loads(html.unescape(body.group(1)))}


def flow_steps(path):
    steps = []
    for number, line in enumerate(read(path).split('\n')):
        match = re.match(r"\s*\{ n: '((?:[^'\\]|\\.)*)', name: '((?:[^'\\]|\\.)*)'", line)
        if match:
            steps.append((number + 1, match.group(1), match.group(2)))
    return steps


def card_number(card_id):
    return int(card_id[1:])


def main():
    definitions = [definition for path in design_files() for definition in definitions_of(path)]
    exported = {path: window_exports(path) for path in design_files()}
    labels = card_labels(PAGE, 'K')
    flows = flows_from_chrome()

    frame_order = []
    frame_place = {}
    frame_status = {}
    for flow_id in flow_ids():
        flow = flows.get(flow_id)
        if not flow:
            continue
        for row in flow['rows']:
            for frame in row['frames']:
                frame_order.append(frame['id'])
                frame_place[frame['id']] = '%s %s · %s · %s' % (flow_id, flow['name'], row['name'], frame['label'])
                frame_status[frame['id']] = status_text(frame.get('status'), frame['id'])
    frame_rank = {frame_id: rank for rank, frame_id in enumerate(frame_order)}

    def frame_sort(frame_id):
        return (frame_rank.get(frame_id, len(frame_rank)), frame_id)

    # Who refers to whom: a name resolves to its own file's definition first, else to the one another
    # file publishes on window.
    by_name = {}
    for definition in definitions:
        if definition['name'] and definition['kind'] in ('function', 'value'):
            by_name.setdefault(definition['name'], []).append(definition)

    def resolve(name, path):
        found = by_name.get(name, [])
        own = [definition for definition in found if definition['file'] == path]
        if own:
            return own
        published = [definition for definition in found if name in exported[definition['file']]]
        return published or found

    def identity(definition):
        return (definition['file'], definition['kind'], definition['name'], definition['line'])

    references = {}
    for definition in definitions:
        if not definition['name']:
            continue
        names = set(IDENTIFIER.findall(code_only(definition['body']))) - {definition['name']}
        references[identity(definition)] = [target for name in sorted(names) for target in resolve(name, definition['file'])]

    users = {}
    for definition in definitions:
        if definition['kind'] not in ('card', 'screen'):
            continue
        seen = set()
        stack = list(references[identity(definition)])
        while stack:
            target = stack.pop()
            target_identity = identity(target)
            if target_identity in seen:
                continue
            seen.add(target_identity)
            users.setdefault(target_identity, set()).add(definition['name'])
            stack.extend(references.get(target_identity, []))

    def users_text(definition):
        ids = users.get(identity(definition), set())
        cards = sorted((user for user in ids if CARD_ID.fullmatch(user)), key=card_number)
        frames = sorted((user for user in ids if not CARD_ID.fullmatch(user)), key=frame_sort)
        listed = cards + frames
        if not listed:
            return 'used by no card or frame'
        text = ', '.join(listed[:USERS_SHOWN])
        if len(listed) > USERS_SHOWN:
            text += ' and %d more (%d cards, %d frames)' % (len(listed) - USERS_SHOWN, len(cards), len(frames))
        return 'used by ' + text

    def place(definition):
        return '`%s:%d`' % (relative(definition['file']), definition['line'])

    out = [
        '<!-- ABOUT: Where each UI-kit card is drawn, and each card, frame, component and flow step of the',
        'Cross-platform design, with the cards and frames that use each component. Written by',
        'tool/design/design_index.py; never edited by hand. -->',
        '',
        '# Design index',
        '',
        'Generated from `design/ui-kit/`, `design/cross-platform/` and their pages, «UI-kit - Design System.dc.html»',
        'and «Cross-platform app.dc.html», by `python -I tool/design/design_index.py`; run it again after any change',
        'to a design file. Line numbers are 1-based. A component\'s users are the cards and frames that reach it,',
        'directly or through other components. Each card and frame ends in its status: `proposal`, `approved` with the',
        'person\'s date and the card that records it, `built` with its golden, or `unmarked`; only approved and built bind',
        'the code (`docs/map/design.md`, *Status*).',
        '',
        '## UI-kit cards',
        '',
        'In the page\'s order. A card a generator writes names it: change that generator in `tool/design/cards/`',
        'and run `apply.py`, never the card\'s file.',
        '',
    ]
    for card_id, path, line, label, generator in uikit_cards():
        where = '`%s:%d`' % (relative(path), line) if path else '(no `UIKIT.cards` entry draws it)'
        written = '; written by `tool/design/cards/%s`' % generator if generator else ''
        out.append('- **%s** %s — %s%s' % (card_id, where, label or 'not in the page\'s kit list', written))
    out += ['', '## Cards', '']
    cards = sorted((definition for definition in definitions if definition['kind'] == 'card'),
                   key=lambda card: card_number(card['name']))
    for card in cards:
        rules = ''.join('; rules `%s`' % name for name in rules_files(card))
        out.append('- **%s** %s — %s%s; %s' % (card['name'], place(card), labels.get(card['name'], 'not in the page\'s kit list'),
                                               rules, card_status(card)))
    out += ['', '## Frames', '']
    screens = sorted((definition for definition in definitions if definition['kind'] == 'screen'),
                     key=lambda screen: frame_sort(screen['name']))
    drawn = set()
    for screen in screens:
        drawn.add(screen['name'])
        status = ('; ' + frame_status[screen['name']]) if screen['name'] in frame_status else ''
        out.append('- **%s** %s — %s%s' % (screen['name'], place(screen), frame_place.get(screen['name'], 'not on the page'), status))
    for frame_id in frame_order:
        if frame_id not in drawn:
            out.append('- **%s** — %s; no `XP.screens` entry draws it; %s' % (frame_id, frame_place[frame_id], frame_status[frame_id]))
    out += ['', '## Components', '']
    for path in design_files():
        functions = [definition for definition in definitions if definition['file'] == path and definition['kind'] == 'function']
        if not functions:
            continue
        out += ['### `%s`' % relative(path), '']
        for function in functions:
            doc = (' — ' + function['doc']) if function['doc'] else ''
            out.append('- `%s` :%d%s — %s' % (function['name'], function['line'], doc, users_text(function)))
        out.append('')
    out += ['## Flow texts', '']
    for path in flow_files():
        steps = flow_steps(path)
        if not steps:
            continue
        flow_id = flow_id_of(path)
        out += ['### `%s` — %s %s' % (relative(path), flow_id, flows.get(flow_id, {}).get('name', '')), '']
        for line, step_number, step_name in steps:
            out.append('- :%d — %s · %s' % (line, step_number, step_name))
        out.append('')
    text = '\n'.join(out).rstrip('\n') + '\n'
    io.open(INDEX, 'w', encoding='utf-8', newline='\n').write(text)
    print('wrote %s: %d lines, %d bytes' % (relative(INDEX), text.count('\n'), len(text.encode('utf-8'))))


if __name__ == '__main__':
    main()
