# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Writes docs/map/design-index.md from the design files: where each UI-kit card is drawn, where each
# Cross-platform card, frame, component and flow step is, each card's and frame's status, and which cards and
# frames use each component. Also writes the script and golden lists for the design views.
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
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cards'))

import chrome  # noqa: E402
import jsx  # noqa: E402

SOURCE = os.path.join(chrome.DESIGN, 'cross-platform')
UIKIT_SOURCE = os.path.join(chrome.DESIGN, 'ui-kit')
# The registries: each card's id and label, and the scripts in their load order, as paths under design/.
APP_REGISTRY = os.path.join(SOURCE, 'registry.json')
UIKIT_REGISTRY = os.path.join(UIKIT_SOURCE, 'registry.json')
INDEX = os.path.join(chrome.REPO, 'docs', 'map', 'design-index.md')
VIEWS = os.path.join(chrome.DESIGN, 'views')
VIEW_INDEX = os.path.join(VIEWS, 'index.json')
AREA_HEADER = re.compile(r'^// Area: ([a-z][a-z0-9-]*) \| ')
GOLDEN_TESTS = Path(chrome.REPO) / 'test' / 'golden'
GOLDEN_TAG = re.compile(r'// Design golden: ([A-Z]{2}\d+) (goldens/[A-Za-z0-9_]+)')
USERS_SHOWN = 12
DOC_LENGTH = 160

TOP_LEVEL = re.compile(r'^(?:function\s+([A-Za-z_$][\w$]*)|(?:const|let|var|class)\s+([A-Za-z_$][\w$]*)|XP\.specs\.(\w+)\s*=|XP\.screens\.(\w+)\s*=|Object\.assign\()')
SCREEN_ENTRY = re.compile(r'^  ([A-Z]{2}\d+):')
# A name a file builds inside a closure and publishes as one object (`window.RepoBannerMotion = { … }`).
PUBLISHED = re.compile(r'^\s+window\.([A-Za-z_$][\w$]*)\s*=')
ARROW = re.compile(r'^const [A-Za-z_$][\w$]* = (?:async )?(?:\((?:[^()]|\([^()]*\))*\)|[A-Za-z_$][\w$]*) =>', re.S)
IDENTIFIER = re.compile(r'(?<![\w$.])[A-Za-z_$][\w$]*')
OBJECT_KEY = re.compile(r'([{,]\s*)[A-Za-z_$][\w$]*(\s*:)')
ATTRIBUTE = re.compile(r'(\s)[A-Za-z_$][\w$-]*(=["{])')
STRING = re.compile(r"'(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\"")
CARD_ID = re.compile(r'K\d+')
UIKIT_CARD = re.compile(r'^UIKIT\.cards\.([SF]\d+) =')
GENERATED = re.compile(re.escape(jsx.GENERATED_BY) + r'(\w+\.py)')
RULES_FROM = re.compile(r"rulesFrom\('([^']+)'\)")
# A card's or a frame's status (design/cross-platform/README.md, *Status*); views/model.js reads the same grammar.
STATUS_GRAMMAR = {
    'proposal': re.compile(r'^proposal(?: (B-\d{4}|#\d+))?$'),
    'approved': re.compile(r'^approved (\d{4}-\d{2}-\d{2}) (B-\d{4}|#\d+)$'),
    'built': re.compile(r'^built (\S.*)$'),
}
RULES_STATUS = re.compile(r'^Status: (.*)$')


def relative(path):
    return os.path.relpath(path, chrome.REPO).replace(os.sep, '/')


def read(path):
    return io.open(path, encoding='utf-8').read().replace('\r\n', '\n')


def registry(path):
    return json.loads(read(path))


def design_files():
    """Every design script, in the registry's order, with additions found on disk."""
    found = {os.path.join(folder, name) for folder, _, names in os.walk(SOURCE)
             for name in names if name.endswith(('.jsx', '.js'))}
    paths = [os.path.normpath(os.path.join(chrome.DESIGN, path)) for path in registry(APP_REGISTRY)['scripts']]
    return list(dict.fromkeys(path for path in paths if path in found)) + sorted(found.difference(paths), key=relative)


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
        raise SystemExit('%s: status «%s» does not read as proposal [B-NNNN | #N], approved YYYY-MM-DD B-NNNN | #N or built '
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


def flow_id_of(path):
    return re.search(r'flow-([^-./\\]+)[\w-]*\.js$', path).group(1)


def code_only(text):
    """The text without comments, strings, object keys and JSX attribute names: what is left names code."""
    text = re.sub(r'//.*', '', STRING.sub("''", text)).replace('...', ' ')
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
        published = PUBLISHED.match(line)
        if published:
            starts.append(('published', published.group(1), number))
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
        # What a closure publishes is reached as a whole: its file loads with it, and its names inside stay its own.
        if kind == 'published':
            kind, body = 'function', ''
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


def card_labels(path):
    """The labels of a registry's cards, by card id, in the registry's order."""
    return {card['id']: card['label'] for card in registry(path)['cards']}


def uikit_cards():
    """The UI-kit's sections and cards in the registry's order, as (id, file, line, label, generator or None)."""
    missing = [path for path in registry(UIKIT_REGISTRY)['scripts'] if not os.path.isfile(os.path.join(chrome.DESIGN, path))]
    if missing:
        raise SystemExit(relative(UIKIT_REGISTRY) + ' names scripts that are not there: ' + ', '.join(missing))
    labels = card_labels(UIKIT_REGISTRY)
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


def read_navigation(flow_files, labels, area_cards):
    scripts = []
    for path in flow_files + [os.path.join(VIEWS, name) for name in ('areas.js', 'model.js')]:
        source = read(path)
        if '</script' in source:
            raise SystemExit(relative(path) + ' holds </script, which the probe page cannot embed')
        scripts.append('(function () {\n' + source + '\n})();')
    probe_page = ('<!doctype html><meta charset="utf-8"><body><script>\n'
                  'window.XP = { specs: {}, screens: {}, flows: {} };\n' + '\n'.join(scripts) + '\n'
                  'const model = DesignViews.buildModel(' + json.dumps(labels) + ', ' + json.dumps(area_cards) + ');\n'
                  'document.body.textContent = JSON.stringify({ flows: XP.flows, '
                  'areas: model.areas.map(({ id, cards, frames }) => ({ id, '
                  'cards: cards.map((card) => card.id), frames: frames.map((frame) => frame.id) })) });\n'
                  '</script></body>')
    probe = os.path.join(tempfile.gettempdir(), 'glitch-design-index-' + uuid.uuid4().hex + '.html')
    io.open(probe, 'w', encoding='utf-8').write(probe_page)
    try:
        result = chrome.run_headless(['--dump-dom', chrome.file_url(probe)], timeout=120)
    finally:
        os.remove(probe)
    dom = result.stdout.decode('utf-8')
    body = re.search(r'<body>(.*)</body>', dom, re.S)
    if not body or not body.group(1).startswith('{'):
        raise SystemExit('Chrome returned no flows: ' + result.stderr.decode('utf-8', 'replace')[-400:])
    return json.loads(html.unescape(body.group(1)))


def flow_steps(path):
    steps = []
    for number, line in enumerate(read(path).split('\n')):
        match = re.match(r"\s*\{ n: '((?:[^'\\]|\\.)*)', name: '((?:[^'\\]|\\.)*)'", line)
        if match:
            steps.append((number + 1, match.group(1), match.group(2)))
    return steps


def card_number(card_id):
    return int(card_id[1:])


def load_order(scripts, eager):
    ordered = {}
    visiting = set()

    def add(path):
        if path in ordered:
            return
        if path in visiting:
            raise SystemExit('Load-time dependency cycle at ' + relative(path))
        visiting.add(path)
        for definition in eager[path]:
            add(definition['file'])
        visiting.remove(path)
        ordered[path] = None

    for path in scripts:
        add(path)
    return list(ordered)


def frame_goldens(frame_statuses):
    goldens = {}
    themes = {'dark': ('dark',), 'light': ('light', 'neutral', 'rose', 'cyan')}
    for test in sorted(GOLDEN_TESTS.glob('*_golden_test.dart')):
        for line_number, line in enumerate(read(test).splitlines(), 1):
            line = line.strip()
            if not line.startswith('// Design golden:'):
                continue
            source = f'{relative(test)}:{line_number}'
            match = GOLDEN_TAG.fullmatch(line)
            if not match:
                raise SystemExit(f'{source}: expected // Design golden: FRAME goldens/stem')
            frame_id, stem = match.groups()
            if frame_id not in frame_statuses:
                raise SystemExit(f'{source}: no frame {frame_id} in the design flows')
            if frame_statuses[frame_id].startswith('proposal'):
                raise SystemExit(f'{source}: {frame_id} is a proposal')
            if frame_id in goldens:
                raise SystemExit(f'{source}: {frame_id} already names a golden')
            images = {}
            for theme, suffixes in themes.items():
                for suffix in suffixes:
                    png = test.parent / f'{stem}_{suffix}.png'
                    if png.is_file():
                        images[theme] = relative(png)
                        break
            if not images:
                raise SystemExit(f'{source}: no golden PNGs for {stem}')
            goldens[frame_id] = {
                'status': 'built ' + (images.get('dark') or images['light']),
                'images': images,
            }
    return dict(sorted(goldens.items()))


def write_view_index(scripts, foundation, file_areas, navigation, definitions, references, eager, identity, menu, goldens):
    def source_path(path):
        return os.path.relpath(path, SOURCE).replace(os.sep, '/')

    renderers = {}
    for definition in definitions:
        if definition['kind'] in ('card', 'screen'):
            name = definition['name']
            if name in renderers:
                raise SystemExit(f'{name} has two definitions: {relative(renderers[name]["file"])} and '
                                 f'{relative(definition["file"])}')
            renderers[name] = definition

    def dependencies(roots, initial=()):
        paths = set(initial)
        seen = set()
        while roots:
            definition = roots.pop()
            key = identity(definition)
            if key in seen:
                continue
            seen.add(key)
            path = definition['file']
            if path not in paths:
                paths.add(path)
                roots.extend(eager[path])
            roots.extend(references.get(key, []))
        return paths

    base = dependencies(list(menu), foundation)
    area_index = {}
    for area in navigation['areas']:
        ids = area['cards'] + area['frames']
        roots = [renderers[name] for name in ids if name in renderers]
        # Some rows deliberately have no drawing. Every K-card in the navigation must be defined.
        if missing_cards := set(area['cards']).difference(renderers):
            raise SystemExit(f'{area["id"]} lists missing cards: {", ".join(sorted(missing_cards))}')
        paths = dependencies(roots, base)
        area_index[area['id']] = {
            'cards': area['cards'],
            'files': [source_path(path) for path in scripts if path in paths],
        }
    unknown_areas = set(file_areas.values()).difference(area_index, {'shared'})
    if unknown_areas:
        raise SystemExit('Unknown design areas: ' + ', '.join(sorted(unknown_areas)))
    manifest = {
        'foundation': [source_path(path) for path in foundation],
        'menu': [source_path(path) for path in scripts if path in base],
        'areas': area_index,
        'goldens': goldens,
    }
    text = json.dumps(manifest, ensure_ascii=False, indent=2) + '\n'
    io.open(VIEW_INDEX, 'w', encoding='utf-8', newline='\n').write(text)


def main():
    files = design_files()
    flow_folder = os.path.join(SOURCE, 'flows')
    scripts = [path for path in files if os.path.dirname(path) != flow_folder]
    file_areas = {}
    for path in files:
        match = AREA_HEADER.match(read(path).partition('\n')[0])
        if not match:
            raise SystemExit(relative(path) + ' needs a first-line area')
        file_areas[path] = match.group(1)
    definitions = [definition for path in scripts for definition in definitions_of(path)]
    exported = {path: window_exports(path) for path in scripts}
    labels = card_labels(APP_REGISTRY)
    area_cards = {}
    for definition in sorted((item for item in definitions if item['kind'] == 'card'),
                             key=lambda item: card_number(item['name'])):
        area = file_areas[definition['file']]
        area_cards.setdefault(area, []).append(definition['name'])
    area_cards['cards'] = sorted((card for cards in area_cards.values() for card in cards), key=card_number)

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

    def references_of(body, path, exclude=()):
        names = set(IDENTIFIER.findall(code_only(body))).difference(exclude)
        return [target for name in sorted(names) for target in resolve(name, path)]

    references = {}
    eager = {path: [] for path in files}
    for definition in definitions:
        if not definition['name']:
            continue
        path = definition['file']
        targets = references_of(definition['body'], path, [definition['name']])
        references[identity(definition)] = targets
        if definition['kind'] == 'value':
            eager[path].extend(target for target in targets if target['file'] != path)

    flow_files = [path for path in files if os.path.dirname(path) == flow_folder]
    # Every flow's head registers it before any part adds rows or steps to it.
    ordered_flows = list(dict.fromkeys(head for path in flow_files for head in (
        os.path.join(SOURCE, 'flows', f'flow-{flow_id_of(path)}.js'), path)))
    navigation = read_navigation(ordered_flows, labels, area_cards)
    flows = navigation['flows']
    frame_place = {}
    frame_status = {}
    for flow_id, flow in flows.items():
        for row in flow['rows']:
            for frame in row['frames']:
                frame_place[frame['id']] = '%s %s · %s · %s' % (flow_id, flow['name'], row['name'], frame['label'])
                frame_status[frame['id']] = status_text(frame.get('status'), frame['id'])
    goldens = frame_goldens(frame_status)
    for frame_id, status in frame_status.items():
        if status.startswith('built ') and status != goldens.get(frame_id, {}).get('status'):
            raise SystemExit(f'{frame_id}: built status must match its tagged golden')
    for frame_id, golden in goldens.items():
        frame_status[frame_id] = golden['status']
    frame_rank = {frame_id: rank for rank, frame_id in enumerate(frame_place)}

    def frame_sort(frame_id):
        return (frame_rank.get(frame_id, len(frame_rank)), frame_id)

    menu = [target for name in ('menu.jsx', 'viewer.jsx')
            for target in references_of(read(os.path.join(VIEWS, name)), os.path.join(VIEWS, name))]
    foundation = [os.path.join(SOURCE, 'base.jsx'), *ordered_flows]
    scripts_in_order = load_order([path for path in scripts if path not in foundation], eager)
    scripts_in_order = [path for path in scripts_in_order if path not in foundation]
    write_view_index(scripts_in_order, foundation, file_areas, navigation, definitions, references, eager, identity, menu,
                     goldens)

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
        'Generated from `design/ui-kit/` and `design/cross-platform/` with the registry in each, `registry.json`,',
        'by `python -I tool/design/design_index.py`. Rerun after changes to design files or golden tags. Line numbers',
        'are 1-based. A component\'s users are the cards and frames that reach it, directly or through other components.',
        'Each card and frame ends in its status: `proposal`, `approved` with the person\'s date and the card that records',
        'it, `built` with its golden, or `unmarked`; only approved and built bind the code (`docs/map/design.md`, *Status*).',
        '',
        '## UI-kit cards',
        '',
        'In the registry\'s order: the system\'s sections S, then the cards F. A card a generator writes names it: change',
        'that generator in `tool/design/cards/` and run `apply.py`, never the card\'s file.',
        '',
    ]
    for card_id, path, line, label, generator in uikit_cards():
        where = '`%s:%d`' % (relative(path), line) if path else '(no `UIKIT.cards` entry draws it)'
        written = '; written by `tool/design/cards/%s`' % generator if generator else ''
        out.append('- **%s** %s — %s%s' % (card_id, where, label or 'not in the registry', written))
    out += ['', '## Cards', '']
    cards = sorted((definition for definition in definitions if definition['kind'] == 'card'),
                   key=lambda card: card_number(card['name']))
    for card in cards:
        rules = ''.join('; rules `%s`' % name for name in rules_files(card))
        out.append('- **%s** %s — %s%s; %s' % (card['name'], place(card), labels.get(card['name'], 'not in the registry'),
                                               rules, card_status(card)))
    out += ['', '## Frames', '']
    screens = sorted((definition for definition in definitions if definition['kind'] == 'screen'),
                     key=lambda screen: frame_sort(screen['name']))
    drawn = set()
    for screen in screens:
        drawn.add(screen['name'])
        status = ('; ' + frame_status[screen['name']]) if screen['name'] in frame_status else ''
        out.append('- **%s** %s — %s%s' % (screen['name'], place(screen), frame_place.get(screen['name'], 'not on the page'), status))
    for frame_id in frame_place:
        if frame_id not in drawn:
            out.append('- **%s** — %s; no `XP.screens` entry draws it; %s' % (frame_id, frame_place[frame_id], frame_status[frame_id]))
    out += ['', '## Components', '']
    for path in sorted(scripts, key=relative):
        functions = [definition for definition in definitions if definition['file'] == path and definition['kind'] == 'function']
        if not functions:
            continue
        out += ['### `%s`' % relative(path), '']
        for function in functions:
            doc = (' — ' + function['doc']) if function['doc'] else ''
            out.append('- `%s` :%d%s — %s' % (function['name'], function['line'], doc, users_text(function)))
        out.append('')
    out += ['## Flow texts', '']
    for path in ordered_flows:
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
