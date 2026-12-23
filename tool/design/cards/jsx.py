# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Turns a card's markup into JSX: a style string becomes an object of its declarations, a text node
# of whitespace with no space in it is dropped, every other text node is kept exactly. One element
# per line, so a card reads and diffs line by line.

import html.parser
import re

VOID = {'area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link', 'meta', 'source', 'track', 'wbr'}

# Properties React writes a number into as N + 'px'; any other property keeps its string.
PIXEL_PROPERTIES = {
    'width', 'height', 'minWidth', 'minHeight', 'maxWidth', 'maxHeight',
    'top', 'right', 'bottom', 'left', 'inset',
    'margin', 'marginTop', 'marginRight', 'marginBottom', 'marginLeft',
    'padding', 'paddingTop', 'paddingRight', 'paddingBottom', 'paddingLeft',
    'gap', 'rowGap', 'columnGap', 'borderRadius', 'fontSize',
    'borderWidth', 'borderTopWidth', 'borderRightWidth', 'borderBottomWidth', 'borderLeftWidth',
    'outlineOffset',
}
PIXELS = re.compile(r'-?\d+(\.\d+)?px')
# The parser lower-cases a name, and SVG's keep their capitals.
ATTRIBUTE_NAMES = {'class': 'className', 'for': 'htmlFor', 'viewbox': 'viewBox'}
# Characters a reader cannot see, written as escapes rather than as themselves.
INVISIBLE = '\u00a0\u2007\u202f\u200b\u200c\u200d\u2060\u2028\u2029\ufeff'
# The first line of a generated card's file names its generator; design_index.py reads it back.
GENERATED_BY = 'Written by tool/design/cards/apply.py from '


class Node:
    def __init__(self, tag, attributes):
        self.tag = tag
        self.attributes = attributes
        self.children = []


class TreeBuilder(html.parser.HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.root = Node(None, [])
        self.stack = [self.root]

    def handle_starttag(self, tag, attributes):
        node = Node(tag, attributes)
        self.stack[-1].children.append(node)
        if tag not in VOID:
            self.stack.append(node)

    def handle_startendtag(self, tag, attributes):
        self.stack[-1].children.append(Node(tag, attributes))

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        if self.stack[-1].tag != tag:
            raise SystemExit(f'unbalanced markup: </{tag}> closes <{self.stack[-1].tag}>')
        self.stack.pop()

    def handle_data(self, data):
        self.stack[-1].children.append(data)


def parse(markup):
    builder = TreeBuilder()
    builder.feed(markup)
    builder.close()
    if len(builder.stack) != 1:
        raise SystemExit(f'unclosed <{builder.stack[-1].tag}>')
    return builder.root.children


def js_string(text):
    quote = '"' if "'" in text and '"' not in text else "'"
    out = []
    for character in text:
        if character == '\\':
            out.append('\\\\')
        elif character == quote:
            out.append('\\' + character)
        elif character == '\n':
            out.append('\\n')
        elif character == '\t':
            out.append('\\t')
        elif ord(character) < 0x20 or character in INVISIBLE:
            out.append('\\u%04x' % ord(character))
        else:
            out.append(character)
    return quote + ''.join(out) + quote


def camel(name):
    return re.sub(r'-([a-z])', lambda match: match.group(1).upper(), name)


def style_object(css):
    """A style string as the object of its declarations, as a JS literal: custom properties keep their name, the
    others are camel-cased."""
    entries = {}
    for declaration in css.split(';'):
        colon = declaration.find(':')
        if colon < 0:
            continue
        name = declaration[:colon].strip()
        key = name if name.startswith('--') else camel(name)
        entries[key] = declaration[colon + 1:].strip()
    parts = []
    for key, value in entries.items():
        shown = key if re.fullmatch(r'[A-Za-z_$][A-Za-z0-9_$]*', key) else js_string(key)
        if key in PIXEL_PROPERTIES and (PIXELS.fullmatch(value) or value == '0'):
            literal = value.removesuffix('px')
        else:
            literal = js_string(value)
        parts.append(f'{shown}: {literal}')
    return '{{ ' + ', '.join(parts) + ' }}' if parts else '{{}}'


def attribute(name, value):
    if name == 'style':
        return f'style={style_object(value or "")}'
    name = ATTRIBUTE_NAMES.get(name, name)
    if value is None:
        return name
    if '"' in value or '&' in value or '\\' in value or '\n' in value or '{' in value:
        return f'{name}={{{js_string(value)}}}'
    return f'{name}="{value}"'


def plain(text):
    """Text JSX keeps as written: no edge or line whitespace, nothing JSX reads as syntax."""
    return (text and text == text.strip() and not re.search(r'[{}<>&\n\t]', text)
            and not any(character in INVISIBLE for character in text)
            and '  ' not in text)


def kept(child):
    """A whitespace-only text node with no space in it is dropped."""
    return not isinstance(child, str) or child.strip() or ' ' in child


def render(node, indent):
    pad = ' ' * indent
    if isinstance(node, str):
        return pad + (node if plain(node) else '{' + js_string(node) + '}')
    attributes = ''.join(' ' + attribute(name, value) for name, value in node.attributes)
    children = [child for child in node.children if kept(child)]
    if not children:
        return f'{pad}<{node.tag}{attributes} />'
    if len(children) == 1 and isinstance(children[0], str):
        text = children[0]
        inner = text if plain(text) else '{' + js_string(text) + '}'
        return f'{pad}<{node.tag}{attributes}>{inner}</{node.tag}>'
    lines = [f'{pad}<{node.tag}{attributes}>']
    lines += [render(child, indent + 2) for child in children]
    lines.append(f'{pad}</{node.tag}>')
    return '\n'.join(lines)


def to_jsx(markup, indent=0):
    """JSX for [markup], which must hold exactly one element."""
    nodes = [node for node in parse(markup) if kept(node)]
    if len(nodes) != 1 or isinstance(nodes[0], str):
        raise SystemExit(f'expected one element, got {len(nodes)} nodes')
    return render(nodes[0], indent)


def card_file(card_id, jsx, source):
    """A card's file: what writes it, and the card registered for the page."""
    return (f'// {card_id}. {GENERATED_BY}{source}: change the generator and run it,\n'
            f'// never this file, which the next run overwrites.\n\n'
            f'UIKIT.cards.{card_id} = () => (\n{jsx}\n);\n')
