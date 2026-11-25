// Shared components, replicated from "UI-kit - Design System" — the one system for the extension
// and the app. Structure, sizes and type are the UI-kit's; every colour is the component's Figma
// binding. The app page draws no card for these: they appear only on its screens.

const ring = (color) => `inset 0 0 0 1px ${color}`;

// UI-kit F1 — loader: bars 4 wide with gap 4 in a 14-tall box, in Figma's order.
const LOADER_BARS = [
  { height: 5, color: 'var(--accent-yellow)', delay: 0 },
  { height: 14, color: 'var(--accent-pink)', delay: 0.15 },
  { height: 10, color: 'var(--accent-blue)', delay: 0.3 },
  { height: 7, color: 'var(--accent-green)', delay: 0.45 },
];

// bars: 4, or 3 in the square buttons, where four run into the edges; 3 drops the yellow bar and
// the rest keep their heights and delays.
function Loader({ bars = 4 }) {
  return (
    <div style={{ display: 'flex', gap: 4, alignItems: 'flex-end', height: 14, flexShrink: 0 }}>
      {LOADER_BARS.slice(LOADER_BARS.length - bars).map((bar) => (
        <div
          key={bar.color}
          style={{
            width: 4,
            height: bar.height,
            borderRadius: 999,
            background: bar.color,
            transformOrigin: 'bottom',
            animation: `gl-bar 0.9s ease-in-out ${bar.delay}s infinite`,
          }}
        />
      ))}
    </div>
  );
}

// UI-kit F1 — buttons. Chromatic aberration in accent colours: zero-blur shadows, N px.
const aberration = (n) =>
  `${n}px ${n}px 0 0 var(--accent-green), 0 ${-n}px 0 0 var(--accent-blue), ${-n}px 0 0 0 var(--accent-pink)`;

// The keyboard and D-pad ring, in the kit's `focus` token (strong-muted in every theme): neutral, so it stands off
// every accent fill and every visor state alike, and a tone lighter than the text it rings. Its width is --focus-width, 2px on every shell; the TV's stage widens it to 3px (K32).
const FOCUS_OUTLINE = { outline: 'var(--focus-width, 2px) solid var(--focus)', outlineOffset: 2 };
const MUTED_LABEL = { color: 'var(--muted-fg)' };
const DISABLED = { opacity: 0.4, ...MUTED_LABEL };

const PRIMARY_LOOK = {
  calm: { background: 'var(--bg)', boxShadow: aberration(3) },
  hover: { background: 'var(--surface2)', boxShadow: aberration(5) },
  pressed: { background: 'var(--bg)', boxShadow: aberration(1) },
  focus: { background: 'var(--bg)', boxShadow: aberration(3), ...FOCUS_OUTLINE },
  loading: { background: 'var(--bg)', boxShadow: aberration(1) },
  disabled: { background: 'var(--bg)', boxShadow: aberration(1), ...DISABLED },
};

const SECONDARY_HOVER =
  '1px 0 0 0 var(--accent-pink), -1px 0 0 0 var(--accent-green), 0 1px 0 0 var(--accent-blue), 0 -1px 0 0 var(--accent-yellow)';

const SECONDARY_LOOK = {
  calm: { background: 'transparent', boxShadow: ring('var(--border)') },
  hover: { background: 'var(--surface)', boxShadow: SECONDARY_HOVER },
  pressed: { background: 'var(--surface2)', boxShadow: ring('var(--border)'), ...MUTED_LABEL },
  focus: { background: 'transparent', boxShadow: ring('var(--border)'), ...FOCUS_OUTLINE },
  loading: { background: 'transparent', boxShadow: ring('var(--border)') },
  disabled: { background: 'transparent', boxShadow: ring('var(--border)'), ...DISABLED },
};

// The heights and paddings are the page's per-platform tokens: the phone and the popup 40 (padding 0 16)
// and compact 32 (0 12); the desktop, inside a [data-platform="desktop"] scope, 32 (0 12) and compact 24 (0 8).
const BUTTON_SIZE = {
  regular: { height: 'var(--control)', padding: '0 var(--control-pad)', label: { ...T.label, whiteSpace: 'nowrap' } },
  compact: { height: 'var(--control-compact)', padding: '0 var(--control-pad-compact)', label: { ...T.labelS, whiteSpace: 'nowrap' } },
};

// Radius 8, gap 8, icon 16. size: regular — label (Tektur 500 14/20); compact — label-s (Tektur 500
// 12/16), the CTAs of toasts and the inbox (F8). Heights by platform, BUTTON_SIZE.
// state: calm | hover | pressed | focus | loading | disabled. `block` stretches to the parent width.
// `copied`: for 1s after a copy the icon is check in accent-green and the label stays.
function ButtonBox({ look, label, icon, state, square, block, size = 'regular', copied = false, style }) {
  const metrics = BUTTON_SIZE[size];
  return (
    <div
      data-ctl="button"
      style={{
        height: metrics.height,
        width: square ? metrics.height : block ? '100%' : undefined,
        padding: square ? 0 : metrics.padding,
        boxSizing: 'border-box',
        borderRadius: 8,
        display: 'inline-flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: 8,
        flexShrink: 0,
        color: 'var(--fg)',
        ...look[copied ? 'calm' : state],
        ...style,
      }}
    >
      {state === 'loading' && !copied ? (
        <Loader bars={square ? 3 : 4} />
      ) : (
        <>
          {icon && <Icon name={copied ? 'check' : icon} size={16} color={copied ? COPIED.color : undefined} />}
          {label && <span style={metrics.label}>{label}</span>}
        </>
      )}
    </div>
  );
}

// UI-kit F1 — btn-primary.
function BtnPrimary({ label, icon, state = 'calm', block = false, size, style }) {
  return <ButtonBox look={PRIMARY_LOOK} label={label} icon={icon} state={state} block={block} size={size} style={style} />;
}

const COPIED = { color: 'var(--accent-green-fg)' };

// UI-kit F1 — btn-secondary. `copied` on a button with copy: the confirmation in place of a toast.
function BtnSecondary({ label, icon, state = 'calm', block = false, size, copied = false, style }) {
  return <ButtonBox look={SECONDARY_LOOK} label={label} icon={icon} state={state} block={block} size={size} copied={copied} style={style} />;
}

// UI-kit F1 — secondary-icon: the square secondary at the control height (40 on the phone, 32 on the
// desktop), icon only. `copied`: for 1s after a copy the
// icon is check in accent-green, the confirmation in place of a toast.
function BtnSecondaryIcon({ icon = 'qr_scan', state = 'calm', copied = false, style }) {
  return <ButtonBox look={SECONDARY_LOOK} icon={icon} state={state} square copied={copied} style={style} />;
}

const DANGER_CALM = { background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', color: 'var(--accent-pink-fg)' };

const DANGER_LOOK = {
  calm: DANGER_CALM,
  hover: { background: 'var(--danger)', boxShadow: '0 0 0 1px var(--danger)', color: 'var(--on-danger)' },
  pressed: { background: 'var(--danger)', boxShadow: 'inset 0 0 0 2px var(--bg)', color: 'var(--on-danger)' },
  focus: { ...DANGER_CALM, ...FOCUS_OUTLINE },
  loading: DANGER_CALM,
  disabled: { ...DANGER_CALM, ...DISABLED },
};

// UI-kit F1 — btn-danger: the irreversible verb, only inside a confirmation dialog (F13).
function BtnDanger({ label, icon, state = 'calm', block = false, size, style }) {
  return <ButtonBox look={DANGER_LOOK} label={label} icon={icon} state={state} block={block} size={size} style={style} />;
}

// Ghost: no fill until hover or press, and never a ring — the focus ring only.
const ICON_BTN_LOOK = {
  calm: { background: 'transparent' },
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  focus: { background: 'transparent', ...FOCUS_OUTLINE },
  loading: { background: 'transparent' },
  disabled: { background: 'transparent', opacity: 0.4 },
};

// Tonal: a plate with no ring, for a control floating over content or imagery (the banner ×) or a
// single standalone action.
const ICON_BTN_TONAL_LOOK = {
  calm: { background: 'var(--surface2)' },
  hover: { background: 'var(--surface3)' },
  pressed: { background: 'var(--border)' },
  focus: { background: 'var(--surface2)', ...FOCUS_OUTLINE },
  loading: { background: 'var(--surface2)' },
  disabled: { background: 'var(--surface2)', opacity: 0.4 },
};

// The box by kind and platform (the page's tokens): ghost 32 on the phone, its hit area 48 round the
// visual, and 28 on the desktop; `dense` 24, inside a table row or a field; tonal 32 everywhere.
const ICON_BTN_BOX = { ghost: 'var(--icon-btn)', dense: 'var(--icon-btn-dense)', tonal: 'var(--icon-btn-tonal)' };

// UI-kit F1 — icon-btn, radius 8, icon 16: ghost by default — every header action (window, phone and
// screen headers, the sheet's and the drawer's ← and ×), a row's actions, a toolbar's. `tonal` for the
// one that floats over content or stands alone; `dense` inside a table row or a field.
// state: calm | hover | pressed | focus | loading | disabled. `copied`: for 1s after a copy the icon is
// check in accent-green, the confirmation in place of a toast.
function IconBtn({ icon, state = 'calm', copied = false, tonal = false, dense = false, glyph = 16, style }) {
  const box = ICON_BTN_BOX[tonal ? 'tonal' : dense ? 'dense' : 'ghost'];
  const look = tonal ? ICON_BTN_TONAL_LOOK : ICON_BTN_LOOK;
  return (
    <div
      data-ctl="button"
      style={{
        width: box,
        height: box,
        boxSizing: 'border-box',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        color: 'var(--fg)',
        ...look[copied ? 'calm' : state],
        ...(copied ? COPIED : null),
        ...style,
      }}
    >
      {state === 'loading' && !copied ? <Loader bars={3} /> : <Icon name={copied ? 'check' : icon} size={glyph} />}
    </div>
  );
}

// UI-kit F1 — icon-btn · toggle: an action with two positions, a server's favourite. The glyph is the position,
// the outline off and the fill on, so colour does not carry it: on is fg; off is muted-fg, so a column of them stays
// quiet beside the names, and fg where its row is lit — under the pointer, in keyboard or D-pad focus (`lit`) — and
// under the pointer or in focus itself.
const TOGGLE_GLYPHS = { star: { off: 'star_outline', on: 'star' } };

function IconBtnToggle({ on = false, glyph = 'star', state = 'calm', lit = false, dense = false, style }) {
  const quiet = !on && !lit && (state === 'calm' || state === 'disabled');
  return <IconBtn icon={TOGGLE_GLYPHS[glyph][on ? 'on' : 'off']} state={state} dense={dense} style={{ ...(quiet ? { color: 'var(--muted-fg)' } : null), ...style }} />;
}

// ── F2 ──

// A field's ring carries a hue only for a warning or an error: a coloured ring for focus or a valid
// value is loud and does not read for a colour-blind eye. Focus is told by the fg ring and the
// focus outline 2 outside it; a filled field, valid or not, rests strong-muted.
const FIELD_RING = {
  default: ring('var(--strong-muted)'),
  hover: ring('var(--fg)'),
  focused: ring('var(--fg)'),
  filled: ring('var(--strong-muted)'),
  warning: ring('var(--warning-mark)'),
  error: ring('var(--danger)'),
  disabled: ring('var(--strong-muted)'),
};

// Search is a fill, never a resting ring: surface2, surface3 under the pointer; focused adds the fg
// ring a typing field has.
const SEARCH_LOOK = {
  default: { background: 'var(--surface2)' },
  hover: { background: 'var(--surface3)' },
  focused: { background: 'var(--surface2)', boxShadow: ring('var(--fg)') },
  filled: { background: 'var(--surface2)' },
  disabled: { background: 'var(--surface2)' },
};

// One text style per field, for its placeholder and its value alike: body for text fields and search,
// code for the config field.
const FIELD_TEXT = { text: T.body, code: T.code };

// A message with no tone of its own — the rename counter — is divider. A warning's words are
// warning-fg, the text shade of the accent-yellow ring.
const FIELD_MESSAGE_COLOR = { warning: 'var(--warning-fg)', error: 'var(--danger-fg)' };

const FIELD_PLACEHOLDER = {
  config: 'Paste config or subscription link',
  search: 'Search by name, protocol or country',
  rename: '',
  'app-input': '',
};

// The sample each state column of the UI-kit card shows; the screens pass their own value.
const FIELD_SAMPLES = {
  config: {
    default: {},
    hover: {},
    focused: { value: 'https://spellbox.io/su' },
    filled: { value: '[Interface]\nPrivateKey = qL9c\nAddress = 10.8.0.2/32\n[Peer]\n...' },
    warning: { value: 'http://spellbox.io/sub/8f3ac91e', message: 'insecure http link' },
    error: { value: 'htps://spellbox.io/sub/8f3ac91e', message: 'This link could not be read' },
    disabled: { value: 'https://spellbox.io/sub/8f3ac91e' },
  },
  search: {
    default: {},
    hover: {},
    focused: { value: 'Amst' },
    filled: { value: 'Amst' },
    disabled: {},
  },
  'app-input': { default: {}, hover: {}, focused: {}, filled: {}, warning: {}, error: {}, disabled: {} },
  rename: {
    default: { value: 'Pixel 8' },
    hover: { value: 'Pixel 8' },
    focused: { value: 'Pixel 8', message: '7/13' },
    filled: { value: 'Pixel 8' },
    warning: { value: 'Рабочий ноутб', message: '13/13 — лимит' },
    error: { value: '', message: 'Имя не может быть пустым' },
    disabled: { value: 'Pixel 8' },
  },
};

// The rename field's two actions, 24 boxes with a 12 icon, gap 4: × cancels, ✓ saves.
function RenameActions() {
  return (
    <div style={{ display: 'flex', gap: 4, flexShrink: 0 }}>
      <span style={{ width: 24, height: 24, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="close" size={12} color="var(--muted-fg)" />
      </span>
      <span style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="check" size={12} color="var(--accent-green-fg)" />
      </span>
    </div>
  );
}

// The phone's rename: ✓ and × leave the field, as F1 icon-btns 32 with a 16 glyph and the phone's 48 hit
// area — × ghost, ✓ on the accent-bg-green plate in accent-green — 16 apart and 16 from the field, so the
// hit areas meet and none covers the field. The field takes the rest of the row.
const RENAME_TOUCH_GAP = 16;

function RenameTouchActions({ disabled = false }) {
  return (
    <div style={{ display: 'flex', gap: RENAME_TOUCH_GAP, flexShrink: 0, opacity: disabled ? 0.4 : 1 }}>
      <IconBtn icon="close" />
      <IconBtn icon="check" style={{ background: 'var(--accent-bg-green)', color: 'var(--accent-green-fg)' }} />
    </div>
  );
}

function Caret() {
  return (
    <span
      style={{
        display: 'inline-block',
        width: 1,
        height: 16,
        marginLeft: 1,
        verticalAlign: 'middle',
        background: 'var(--accent-blue-fg)',
        animation: 'gl-blink 1s step-end infinite',
      }}
    />
  );
}

// A hyphenated token up to this length is kept whole: the browser would otherwise wrap after its hyphen.
// 20 is what the narrowest value column holds (the phone's rule value, 147 in code-s).
const WHOLE_TOKEN = 20;

// An IP address, v4 or v6, is one token: 10.8.0.2/32 and 2606:4700::1111/128 break only after the /
// of the prefix. A domain with digits around a dot (cdn2.3cx.com) is not an address and still breaks.
const IP_ADDRESS = /\b\d{1,3}(?:\.\d{1,3}){3}\b|[0-9A-Fa-f]{0,4}(?::[0-9A-Fa-f]{0,4}){2,7}/g;
const addressSpans = (text) => [...text.matchAll(IP_ADDRESS)].map((m) => [m.index, m.index + m[0].length - 1]);

// Wrap opportunities at a token's edge — after / . : , — so a URL, an address or a rule breaks between
// its parts and never inside one; «://» stays whole, and so does an IP address, which breaks only
// after the / of its prefix. A token longer than the line, such as a key, breaks at the character
// (overflow-wrap: break-word), so nothing is cut.
function breakAtTokens(text) {
  if (typeof text !== 'string') return text;
  const parts = [];
  const token = (s, key) => (s.includes('-') && s.length <= WHOLE_TOKEN ? <span key={`t${key}`} style={{ whiteSpace: 'pre' }}>{s}</span> : s);
  const spans = addressSpans(text);
  const insideAddress = (i) => spans.some(([first, last]) => i >= first && i < last);
  let start = 0;
  for (let i = 0; i < text.length - 1; i++) {
    if ('/.:,'.includes(text[i]) && text[i + 1] !== '/' && !insideAddress(i)) {
      parts.push(token(text.slice(start, i + 1), i), <wbr key={i} />);
      start = i + 1;
    }
  }
  parts.push(token(text.slice(start), 'end'));
  return parts;
}

const TOKEN_WRAP = { whiteSpace: 'pre-wrap', overflowWrap: 'break-word' };

// ── F2 config editor: line numbers and syntax ──

// The editor colours a value only up to this size; past it the whole value is plain, with no message.
const HIGHLIGHT_LIMIT = { lines: 2000, bytes: 64 * 1024 };

// A token kind's colour is a variable the pages declare per [data-theme] beside the tokens: dark takes
// the accents; the light themes take darker shades of the same hues, since no accent reaches 4.5:1 on bg
// there — section rgb(0,105,165), string rgb(22,121,48), number rgb(150,90,0), each above 5:1 on every
// light bg and surface — with keys in fg and punctuation and comments in muted-fg.
const SYNTAX_COLOR = {
  section: 'var(--syntax-section)',
  key: 'var(--syntax-key)',
  punctuation: 'var(--syntax-punctuation)',
  string: 'var(--syntax-string)',
  number: 'var(--syntax-number)',
  comment: 'var(--syntax-comment)',
};

const INI_SECTION = /^\s*\[[^\]]+\]\s*$/;
const YAML_KEY = /^\s*(?:-\s+)?[^\s:#'"{}[\],][^:#]*:(?:\s|$)/;
const YAML_SECTION = /^[^\s:#'"{}[\],-][^:#]*:\s*$/;
const COMMENT_LINE = /^\s*[#;]/;
// true, false and null take the number's colour: a literal, not text.
const LITERAL = /^(?:-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false|null|~)$/;
// One token of a JSON line, a YAML value or an INI value: a quoted string, a bracket or a comma, a colon
// that ends a key, a run of spaces, or a bare word — a colon inside it (https://, 203.0.113.7:443) is
// part of the word.
const FLOW_TOKEN = /"(?:[^"\\]|\\.)*"?|'[^']*'?|[[\]{},]|:(?=\s|$)|\s+|(?:[^[\]{},\s"':]|:(?!\s|$))+/g;

// The format the editor colours: a WireGuard or AmneziaWG INI opens with a [section], an xray JSON with
// a brace or a bracket, a mihomo YAML is mostly «key: value» lines. Anything else — a link, a list of
// links — is plain.
function configFormat(lines) {
  const meaningful = lines.filter((line) => line.trim() && !COMMENT_LINE.test(line));
  if (!meaningful.length) return null;
  if (INI_SECTION.test(meaningful[0])) return 'ini';
  if (/^\s*[{[]/.test(meaningful[0])) return 'json';
  const keyed = meaningful.filter((line) => YAML_KEY.test(line)).length;
  return keyed > 0 && keyed * 2 >= meaningful.length ? 'yaml' : null;
}

function withinHighlightLimit(text, lines) {
  return lines.length <= HIGHLIGHT_LIMIT.lines && new TextEncoder().encode(text).length <= HIGHLIGHT_LIMIT.bytes;
}

function flowSegments(text) {
  const tokens = text.match(FLOW_TOKEN) || [];
  return tokens.map((token, i) => {
    if (/^\s+$/.test(token)) return [null, token];
    if (/^[[\]{},:]$/.test(token)) return ['punctuation', token];
    const next = tokens.slice(i + 1).find((later) => !/^\s+$/.test(later));
    if (next === ':') return ['key', token];
    return [LITERAL.test(token) ? 'number' : 'string', token];
  });
}

// A comment starts at a # that opens the line or follows a space, as YAML and wg-quick read it.
function splitComment(line) {
  const at = line.search(/(?:^|\s)#/);
  if (at < 0) return [line, ''];
  const hash = line[at] === '#' ? at : at + 1;
  return [line.slice(0, hash), line.slice(hash)];
}

function iniSegments(body) {
  if (INI_SECTION.test(body)) return [['section', body]];
  const match = body.match(/^(\s*)([^=]*?)(\s*)=(\s*)(.*)$/);
  if (!match) return [[null, body]];
  const [, lead, key, before, after, value] = match;
  return [[null, lead], ['key', key], [null, before], ['punctuation', '='], [null, after], ...flowSegments(value)];
}

// A top-level key with nothing after it (proxies:, rules:) heads a section, as [Peer] does in an INI.
function yamlSegments(body) {
  if (YAML_SECTION.test(body)) {
    const colon = body.lastIndexOf(':');
    return [['section', body.slice(0, colon)], ['punctuation', ':'], [null, body.slice(colon + 1)]];
  }
  const [, lead, dash, rest] = body.match(/^(\s*)(-(?=\s|$))?(.*)$/);
  return [[null, lead], ...(dash ? [['punctuation', dash]] : []), ...flowSegments(rest)];
}

function lineSegments(line, format) {
  if (format === 'json') return flowSegments(line);
  if (format === 'ini' && COMMENT_LINE.test(line)) return [['comment', line]];
  const [body, comment] = splitComment(line);
  const segments = format === 'ini' ? iniSegments(body) : yamlSegments(body);
  return comment ? [...segments, ['comment', comment]] : segments;
}

// ── F2 config editor: folding ──

// A JSON line folds when its last token opens an object or an array whose closing bracket stands
// further down, with at least one line between them to hide. Returns the closing line's index.
function jsonFoldEnd(lines, start) {
  const tokens = (lines[start].match(FLOW_TOKEN) || []).filter((token) => !/^\s+$/.test(token));
  if (!/^[{[]$/.test(tokens[tokens.length - 1] || '')) return null;
  let depth = 1;
  for (let i = start + 1; i < lines.length; i++) {
    for (const token of lines[i].match(FLOW_TOKEN) || []) {
      if (token === '{' || token === '[') depth++;
      else if (token === '}' || token === ']') {
        depth--;
        if (depth === 0) return i > start + 1 ? i : null;
      }
    }
  }
  return null;
}

// A YAML line folds over the block that belongs to it: a list item over the lines indented deeper than
// its dash — «- name: spellbox-ams» over its «type:» and «server:» — and a key with no value over its
// block indented deeper than the key, or its list at the key's own indent. Returns the index of the
// block's last line; blank and comment lines after it stay out of the fold.
const YAML_OPENER = /^\s*[^\s:#'"{}[\],][^:#]*:\s*(?:#.*)?$/;
const YAML_LIST_ITEM = /^\s*-(?:\s|$)/;
function yamlFoldEnd(lines, start) {
  const item = YAML_LIST_ITEM.test(lines[start]);
  if (!item && !YAML_OPENER.test(lines[start])) return null;
  const ownIndent = lines[start].match(/^\s*/)[0].length;
  const inBlock = (line, indent) => indent > ownIndent || (!item && indent === ownIndent && YAML_LIST_ITEM.test(line));
  let end = null;
  for (let i = start + 1; i < lines.length; i++) {
    const line = lines[i];
    if (!line.trim() || /^\s*#/.test(line)) continue;
    if (inBlock(line, line.match(/^\s*/)[0].length)) end = i;
    else break;
  }
  return end;
}

const FOLD_END = { json: jsonFoldEnd, yaml: yamlFoldEnd };

// Each line that folds, by index, with the index of the last line its fold hides.
function foldRanges(lines, format) {
  const end = FOLD_END[format];
  if (!end) return {};
  return Object.fromEntries(lines.map((_, i) => [i, end(lines, i)]).filter(([, last]) => last != null));
}

function highlightedLine(line, format) {
  if (!format) return breakAtTokens(line);
  return lineSegments(line, format)
    .filter(([, part]) => part)
    .map(([kind, part], j) => (
      <span key={j} style={kind ? { color: SYNTAX_COLOR[kind] } : undefined}>{breakAtTokens(part)}</span>
    ));
}

// The value as numbered lines: the gutter is code-s muted-fg, right-aligned, as wide as the largest
// number; a line wrapped by width keeps its one number, and its continuation stands under the text.
// A highlighted JSON or YAML value folds: beside the number of each line that opens a block — a JSON
// object or array, a YAML key with a block under it, a YAML list item with its fields under it — the
// gutter holds the fold chevron, 12 muted-fg, 4 from the number — keyboard_arrow_down open,
// arrow_forward_ios folded — and every other line keeps the slot empty. A folded line ends in a muted «…»,
// in JSON followed by the closing line («"outbounds": [ … ]»); its lines are gone, and the numbers skip
// them.
// `folded`: the 1-based numbers of the lines drawn folded.
function ConfigLines({ text, caret, folded = [] }) {
  const lines = text.split('\n');
  const format = withinHighlightLimit(text, lines) ? configFormat(lines) : null;
  const digits = String(lines.length).length;
  const folds = format ? foldRanges(lines, format) : {};
  const foldable = Object.keys(folds).length > 0;
  const closed = folded.map((n) => n - 1).filter((i) => folds[i] != null);
  const hidden = (i) => closed.some((start) => i > start && i <= folds[start]);
  const visible = lines.map((_, i) => i).filter((i) => !hidden(i));
  const last = visible[visible.length - 1];
  const number = (i) => (
    <span style={{ ...T.codeS, lineHeight: '20px', width: `${digits}ch`, textAlign: 'right', color: 'var(--muted-fg)', userSelect: 'none' }}>{i + 1}</span>
  );
  return (
    <div style={{ display: 'grid', gridTemplateColumns: 'auto minmax(0, 1fr)', columnGap: 'var(--spacing-sm)', alignItems: 'baseline' }}>
      {visible.map((i) => {
        const line = lines[i];
        const isClosed = closed.includes(i);
        return (
          <React.Fragment key={i}>
            {foldable ? (
              <span style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)', userSelect: 'none' }}>
                {number(i)}
                <span style={{ width: 12, height: 20, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  {folds[i] != null && <Icon name={isClosed ? 'arrow_forward_ios' : 'keyboard_arrow_down'} size={12} color="var(--muted-fg)" />}
                </span>
              </span>
            ) : (
              number(i)
            )}
            <span style={{ ...T.code, ...TOKEN_WRAP, minWidth: 0 }}>
              {line === '' ? '​' : highlightedLine(isClosed ? line.trimEnd() : line, format)}
              {isClosed && <span style={{ color: 'var(--muted-fg)' }}> …</span>}
              {isClosed && format === 'json' && <> {highlightedLine(lines[folds[i]].trim(), format)}</>}
              {caret && i === last && <Caret />}
            </span>
          </React.Fragment>
        );
      })}
    </div>
  );
}

// The editor's thumb: 4 wide, divider, inset 4 inside the ring, drawn only while the value runs past
// the field. A drawn thumb rather than the platform's, so the pages show it in every renderer.
const THUMB_INSET = 4;
const THUMB_MIN = 24;

function useScrollThumb() {
  const scroller = React.useRef(null);
  const content = React.useRef(null);
  const [thumb, setThumb] = React.useState(null);
  const measure = React.useCallback(() => {
    const el = scroller.current;
    if (!el || el.scrollHeight - el.clientHeight <= 1) return setThumb(null);
    const track = el.clientHeight - 2 * THUMB_INSET;
    const height = Math.max(THUMB_MIN, (track * el.clientHeight) / el.scrollHeight);
    const top = THUMB_INSET + ((track - height) * el.scrollTop) / (el.scrollHeight - el.clientHeight);
    return setThumb({ top, height });
  }, []);
  React.useLayoutEffect(() => {
    measure();
    if (typeof ResizeObserver === 'undefined') return undefined;
    const observer = new ResizeObserver(measure);
    [scroller.current, content.current].forEach((el) => el && observer.observe(el));
    return () => observer.disconnect();
  }, [measure]);
  return { scroller, content, thumb, measure };
}

// Below three lines the editor stops giving way, and its container's body scrolls instead.
const EDITOR_MIN_LINES = 3;
const FIELD_LINE = 20;

// F2 config as the config editor (K7): the box grows with its value, and once its container — the
// sheet, the drawer — reaches its maximum height, it gives way and scrolls inside, vertically only,
// with the thin thumb. A highlighted JSON or YAML value folds its objects, arrays, blocks and list items
// from a chevron in the gutter; INI and plain text do not fold (ConfigLines). `folded`: the 1-based numbers of
// the opening lines drawn folded.
function ConfigEditor({ state, text, placeholder, folded }) {
  const { scroller, content, thumb, measure } = useScrollThumb();
  const hasValue = text != null && text !== '';
  const lineCount = hasValue ? String(text).split('\n').length : 1;
  return (
    <div
      data-ctl="field"
      style={{
        position: 'relative',
        boxSizing: 'border-box',
        width: '100%',
        flex: '0 1 auto',
        minHeight: 12 + FIELD_LINE * Math.min(lineCount, EDITOR_MIN_LINES),
        display: 'flex',
        flexDirection: 'column',
        borderRadius: 8,
        background: 'var(--bg)',
        boxShadow: FIELD_RING[state],
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focused' ? FOCUS_OUTLINE : null),
      }}
    >
      <div ref={scroller} onScroll={measure} style={{ flex: '0 1 auto', minHeight: 0, padding: '6px 12px', overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
        <div ref={content} style={{ ...FIELD_TEXT.code, color: hasValue ? 'var(--fg)' : 'var(--muted-fg)' }}>
          {lineCount > 1 ? (
            <ConfigLines text={text} caret={state === 'focused'} folded={folded} />
          ) : (
            <span style={{ display: 'block', ...TOKEN_WRAP }}>
              {hasValue ? breakAtTokens(text) : placeholder}
              {state === 'focused' && <Caret />}
            </span>
          )}
        </div>
      </div>
      {thumb && <span style={{ position: 'absolute', right: THUMB_INSET, top: thumb.top, width: 4, height: thumb.height, borderRadius: 999, background: 'var(--divider)' }} />}
    </div>
  );
}

// UI-kit F2 — app input, types `app-input`, `config`, `search` and `rename`.
// state: default | hover | focused | filled | warning | error | disabled. Warning is config, rename and
// app-input (a site the opposite list already holds); search has neither warning nor error — finding
// nothing is the list's empty state.
// `value` and `message` override the state's sample. The ring carries the tone — warning yellow, error
// danger; every other state is neutral (FIELD_RING), a valid `config` included. Nothing inside the
// field reports status. `config` is set
// in code 14/20, placeholder and value alike; a value wraps at its tokens' edges (breakAtTokens: an IP
// address stays whole, a key longer than the line breaks at the character) and the
// field grows a 20 line at a time from its single-line 32 (padding 6 12). A field never scrolls
// sideways and never cuts its value; a multi-line field grows. `editor` is the config editor of K7, the
// one field that may scroll, vertically, once its container is at its maximum height (ConfigEditor);
// a value of more than one line gets numbered lines, and an INI, YAML or JSON value its colours
// (ConfigLines); `folded` draws a JSON or YAML value with those lines folded. Under the field sits the message line, gap 4 and one
// body-s 16 line, always reserved so a message never moves what follows; it never wraps, and the copy
// is written to the budget of the field's own width. `search` is body 14/20 in a filled field with no
// ring and no message line, radius 8: 40 on the phone, 32 on the desktop; `size` compact is 32 on both,
// for a phone toolbar whose controls share one height. `rename` is body 14/20 in a 32 field, padding 0 4 0 12, ending in × and ✓;
// `touch` is the phone's rename, the × and ✓ outside the field at the touch target's size (RenameTouchActions).
// `messageLine` false drops the reserved line where the field replaces a row's text and the row keeps
// its height. `singleLine` is F2's single-line `config`: 32 tall, the value kept on one line — only for
// a value that fits the field in all six locales. Only `search` ellipsises; `app-input`, `rename` and
// `singleLine` never cut a value, so one that does not fit runs out of the field, a defect of the frame.
// `app-input` is the single-line text field: body 14/20 in the config field's box, with its message
// line.
function Field({ type = 'config', state = 'default', size = 'regular', value, message, placeholder, messageLine = true, singleLine = false, editor = false, folded, touch = false, style }) {
  const search = type === 'search';
  const rename = type === 'rename';
  const touchRename = rename && touch;
  const plain = search || rename || type === 'app-input';
  const oneLine = plain || singleLine;
  const sample = FIELD_SAMPLES[type][state];
  const text = value !== undefined ? value : sample.value;
  const note = message !== undefined ? message : sample.message;
  const hasValue = text != null && text !== '';
  const height = search ? (size === 'compact' ? 'var(--search-compact)' : 'var(--search)') : 32;
  const field = editor ? (
    <ConfigEditor state={state} text={text} placeholder={placeholder ?? FIELD_PLACEHOLDER.config} folded={folded} />
  ) : (
    <div
      data-ctl="field"
      style={{
        boxSizing: 'border-box',
        width: '100%',
        minHeight: height,
        padding: search ? '0 12px' : touchRename ? '0 12px' : rename ? '0 4px 0 12px' : '6px 12px',
        borderRadius: 8,
        background: 'var(--bg)',
        boxShadow: FIELD_RING[state],
        ...(search ? { boxShadow: 'none', ...SEARCH_LOOK[state] } : null),
        display: 'flex',
        alignItems: 'center',
        gap: 8,
        color: 'var(--fg)',
        opacity: state === 'disabled' ? 0.4 : 1,
        flexShrink: 0,
        ...(state === 'focused' ? FOCUS_OUTLINE : null),
        ...(search ? style : null),
      }}
    >
      {search && <Icon name="search" size={16} />}
      <span
        style={{
          flex: 1,
          minWidth: 0,
          ...(plain ? FIELD_TEXT.text : FIELD_TEXT.code),
          color: hasValue ? 'var(--fg)' : 'var(--muted-fg)',
          ...(oneLine ? { whiteSpace: 'nowrap', overflowWrap: 'normal' } : TOKEN_WRAP),
          ...(search ? { overflow: 'hidden', textOverflow: 'ellipsis' } : null),
        }}
      >
        {hasValue ? (oneLine ? text : breakAtTokens(text)) : placeholder ?? FIELD_PLACEHOLDER[type]}
        {state === 'focused' && <Caret />}
      </span>
      {search && (state === 'focused' || state === 'filled') && (
        <span style={{ width: 24, height: 24, margin: '0 -4px', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name="close" size={12} color="var(--muted-fg)" />
        </span>
      )}
      {rename && !touch && <RenameActions />}
    </div>
  );
  if (search) return field;
  const input = touchRename ? (
    <div style={{ display: 'flex', alignItems: 'center', gap: RENAME_TOUCH_GAP, minWidth: 0 }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex' }}>{field}</div>
      <RenameTouchActions disabled={state === 'disabled'} />
    </div>
  ) : (
    field
  );
  // The editor gives way inside a container at its maximum height; every other field keeps its size.
  const sizing = editor ? { flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column' } : { flexShrink: 0 };
  if (!messageLine) return <div style={{ width: '100%', ...sizing, ...style }}>{input}</div>;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, width: '100%', ...sizing, ...style }}>
      {input}
      <span style={{ ...T.bodyS, height: 16, flexShrink: 0, color: FIELD_MESSAGE_COLOR[state] || 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{note}</span>
    </div>
  );
}

// ── F1 link ──

const LINK_COLOR = { calm: 'var(--accent-blue-fg)', hover: 'var(--fg)', pressed: 'var(--muted-fg)', focus: 'var(--accent-blue-fg)', disabled: 'var(--accent-blue-fg)' };

// UI-kit F1 — link: body-s in accent-blue, 24 tall, gap 4, underlined 1px at offset 3 so the line
// clears the descenders. `external` opens the browser and ends in arrow_outward 12; an in-app action
// (Browse…) has no arrow. `icon` is the leading-icon form: a 12 icon before the label, the size of the
// text it leads, in the label's colour. `code` is the link · code form: a value as the link's text (an address),
// set in code-s, the rest as the link.
// state: calm | hover | pressed | focus | disabled.
const LINK_LABEL = { ...T.bodyS, textDecoration: 'underline', textDecorationThickness: '1px', textUnderlineOffset: '3px', whiteSpace: 'nowrap' };

function BtnLink({ label, icon, external = false, code = false, state = 'calm', style }) {
  return (
    <span
      style={{
        height: 24,
        display: 'inline-flex',
        alignItems: 'center',
        gap: 4,
        flexShrink: 0,
        color: LINK_COLOR[state],
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...(state === 'disabled' ? { opacity: 0.4 } : null),
        ...style,
      }}
    >
      {icon && <Icon name={icon} size={12} />}
      <span style={code ? { ...LINK_LABEL, ...T.codeS } : LINK_LABEL}>{label}</span>
      {external && <Icon name="arrow_outward" size={12} />}
    </span>
  );
}

// ── F3 ──

// UI-kit F3 — toggler 36 × 20, fully round, no hue: the knob 16, inset 2. Off is no fill, a 1px muted-fg
// ring and a muted-fg knob at the left; on is an fg track with a bg knob at the right. Hover lifts the
// ring, or the on track, one step to strong-muted. state: calm | hover | focus | disabled.
function Toggle({ on = false, state = 'calm', style }) {
  const ink = state === 'hover' ? 'var(--strong-muted)' : on ? 'var(--fg)' : 'var(--muted-fg)';
  return (
    <div
      role="switch"
      data-ctl="toggle"
      aria-checked={on}
      style={{
        width: 36,
        height: 20,
        padding: 2,
        boxSizing: 'border-box',
        borderRadius: 999,
        background: on ? ink : 'transparent',
        boxShadow: on ? 'none' : ring(ink),
        display: 'flex',
        justifyContent: on ? 'flex-end' : 'flex-start',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      <div style={{ width: 16, height: 16, borderRadius: 999, background: on ? 'var(--bg)' : ink }} />
    </div>
  );
}

// UI-kit F3 — checkbox 16, radius 4, no fill: off is a 1px fg ring, on the ring and the check 12 in
// accent-green. state: calm | hover | focus | disabled.
function Checkbox({ on = false, state = 'calm', style }) {
  return (
    <div
      role="checkbox"
      aria-checked={on}
      style={{
        width: 16,
        height: 16,
        boxSizing: 'border-box',
        borderRadius: 4,
        boxShadow: ring(on ? 'var(--accent-green-fg)' : 'var(--fg)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      {on && <Icon name="check" size={12} color="var(--accent-green-fg)" />}
    </div>
  );
}

// UI-kit F3 — radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off is a
// 1px fg ring, on the ring and a dot 8 in accent-green. It leads every choice row, so a choice nobody has
// picked still reads as one to tap. state: calm | hover | focus | disabled.
function Radio({ on = false, state = 'calm', style }) {
  return (
    <div
      aria-hidden="true"
      style={{
        width: 16,
        height: 16,
        boxSizing: 'border-box',
        borderRadius: '50%',
        boxShadow: ring(on ? 'var(--accent-green-fg)' : 'var(--fg)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        opacity: state === 'disabled' ? 0.4 : 1,
        ...(state === 'focus' ? FOCUS_OUTLINE : null),
        ...style,
      }}
    >
      {on && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green-fg)' }} />}
    </div>
  );
}

// ── F4 ──

const EXT_ART = './assets/images/';
const DOG_ASPECT = 535.69 / 608.94;

function maskOf(file, size = 'contain') {
  const url = `url("${EXT_ART}${file}")`;
  return {
    WebkitMaskImage: url,
    maskImage: url,
    WebkitMaskSize: size,
    maskSize: size,
    WebkitMaskPosition: 'center',
    maskPosition: 'center',
    WebkitMaskRepeat: 'no-repeat',
    maskRepeat: 'no-repeat',
  };
}

// CSS applies `filter` before `mask` on one element, so a 1px outline of masked art sits on a wrapper.
const outline = (color) =>
  `drop-shadow(1px 0 0 ${color}) drop-shadow(-1px 0 0 ${color}) drop-shadow(0 1px 0 ${color}) drop-shadow(0 -1px 0 ${color})`;

// Figma's colour bindings per state: dog fill, visor frame, the hairline outside it, lens.
// Connected draws its dog from the page's --mascot-connected-* variables, which the theme sets.
const CONNECT_LOOK = {
  disconnected: { dog: 'var(--accent-bg-blue)', frame: 'var(--brand-blue)', hairline: 'var(--accent-blue)', lens: 'var(--accent-bg-blue)', label: 'CONNECT' },
  connecting: { dog: 'var(--accent-bg-yellow)', frame: 'var(--brand-gold)', hairline: 'var(--accent-yellow)', lens: 'var(--accent-bg-yellow)', label: null },
  connected: { dog: null, frame: 'var(--brand-green)', hairline: 'var(--accent-green)', lens: 'var(--accent-bg-green)', label: 'DISCONNECT' },
  error: { dog: 'var(--accent-bg-pink)', frame: 'var(--danger)', hairline: 'var(--accent-pink)', lens: 'var(--accent-bg-pink)', label: 'RETRY' },
};

const VISOR_LOADER = ['var(--brand-gold)', 'var(--brand-pink)', 'var(--brand-blue)', 'var(--brand-green)'];

// ConnectBtn scales the visor by 1.2 · D / 168, and the label must land at 24 · D / 217 (Figma's
// 24 at D 217), so inside the unscaled visor it is one constant size for every D.
const VISOR_SCALE_PER_D = 1.2 / 168;
const VISOR_LABEL_SIZE = 24 / 217 / VISOR_SCALE_PER_D;

// The keyboard and D-pad focus of the mascot (F4): the F1 ring in the visor's own shape, not a box round
// the dog. It stands `gap` clear of the hairline, which is 1 outside the frame, and is `width` thick —
// 2 and 2 as F1's ring, 2 and --focus-width on the TV (K32). `scale` is the visor's own scale on the dog,
// so the ring keeps its size at every D. An SVG filter dilates the visor's silhouette (frame and lens)
// twice and keeps the band between: a chain of drop-shadows would add their offsets up unevenly. The silhouette
// is painted in the focus token and dilated with its colour, since a filter primitive's flood-color set inline
// is not applied and the band would be black.
// The ring stands in a `halo` of bg, two tones as Windows draws its focus: the gap inside the ring and a band of
// `halo` outside it are painted bg over whatever lies under the visor, so the ring keeps both its edges on the
// connected dog of the dark theme, whose live glitch art is fg as the ring is. The halo stops at the visor's
// silhouette, and the hairline and the frame paint over it. Only the mascot has it: F1's ring elsewhere stands on a
// container's surface, never on fg art.
function VisorFocusRing({ scale, gap = 2, width = 2, halo = 2 }) {
  const inner = (1 + gap) / scale;
  const outer = (1 + gap + width) / scale;
  const reach = (1 + gap + width + halo) / scale;
  const id = `visor-focus-${Math.round(inner * 100)}-${Math.round(outer * 100)}`;
  return (
    <>
      <svg aria-hidden="true" width="0" height="0" style={{ position: 'absolute' }}>
        <filter id={`${id}-halo`} x="-20%" y="-30%" width="140%" height="160%">
          <feMorphology in="SourceGraphic" operator="dilate" radius={reach} result="reach" />
          <feComposite in="reach" in2="SourceAlpha" operator="out" />
        </filter>
        <filter id={id} x="-20%" y="-30%" width="140%" height="160%">
          <feMorphology in="SourceGraphic" operator="dilate" radius={outer} result="outer" />
          <feMorphology in="SourceAlpha" operator="dilate" radius={inner} result="inner" />
          <feComposite in="outer" in2="inner" operator="out" />
        </filter>
      </svg>
      <span aria-hidden="true" style={{ position: 'absolute', inset: 0, filter: `url(#${id}-halo)` }}>
        <span style={{ position: 'absolute', inset: 0, background: 'var(--bg)', ...maskOf('vr_headset_outline.svg', 'cover') }} />
        <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: 'var(--bg)', ...maskOf('vr_headset_inner.svg', 'cover') }} />
      </span>
      <span aria-hidden="true" style={{ position: 'absolute', inset: 0, filter: `url(#${id})` }}>
        <span style={{ position: 'absolute', inset: 0, background: 'var(--focus)', ...maskOf('vr_headset_outline.svg', 'cover') }} />
        <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: 'var(--focus)', ...maskOf('vr_headset_inner.svg', 'cover') }} />
      </span>
    </>
  );
}

// F4's hover: the frame cycles brand-blue → gold → pink → green over 3s, and the label glitches once, 0.3s, in
// the brand's own shadow. A still starts the cycle part-way, so it shows the frame moving off the idle blue.
const VISOR_HOVER_FRAME = { animation: 'gl-visor-frame 3s linear -0.6s infinite' };
const VISOR_HOVER_LABEL = { animation: 'gl-visor-label 0.3s steps(1) 1' };

// The visor at the extension's own 168 × 84, scaled onto the dog by ConnectBtn. `focus` carries the
// ring's scale and width (VisorFocusRing); `hoverLook` plays F4's hover.
function Visor({ look, focus = null, hoverLook = false }) {
  return (
    <div style={{ position: 'relative', width: 168, height: 84, isolation: 'isolate' }}>
      {focus && <VisorFocusRing {...focus} />}
      <span style={{ position: 'absolute', inset: 0, filter: outline(look.hairline) }}>
        <span style={{ position: 'absolute', inset: 0, background: look.frame, ...maskOf('vr_headset_outline.svg', 'cover'), ...(hoverLook ? VISOR_HOVER_FRAME : null) }} />
      </span>
      <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: look.lens, ...maskOf('vr_headset_inner.svg', 'cover') }} />
      {look.label ? (
        <div
          style={{
            position: 'relative',
            width: '100%',
            paddingTop: '10%',
            textAlign: 'center',
            fontFamily: FONT.mono,
            fontSize: VISOR_LABEL_SIZE,
            fontWeight: 500,
            lineHeight: '24px',
            letterSpacing: '-0.02em',
            textTransform: 'uppercase',
            color: 'var(--strong-muted)',
            whiteSpace: 'nowrap',
            ...(hoverLook ? VISOR_HOVER_LABEL : null),
          }}
        >
          {look.label}
        </div>
      ) : (
        <div style={{ position: 'relative', width: '100%', paddingTop: '10%', display: 'flex', justifyContent: 'center', gap: 8 }}>
          {VISOR_LOADER.map((color, i) => (
            <span key={color} style={{ width: 4, height: 12, background: color, animation: `gl-bar 0.5s ease-in-out ${i * 0.15}s infinite` }} />
          ))}
        </div>
      )}
    </div>
  );
}

// UI-kit F4 — connect-btn, the extension's mascot. state: disconnected | connecting | connected | error.
// `width` is the dog's width D (217 on simple and mobile, 151.9 on advanced); the visor and its
// label scale from it, the padding takes the spacing step: 24 at 217, 16 below. `dimmed` is the
// no-servers home: 60 %. `focus` draws the keyboard and D-pad focus, the ring in the visor's shape;
// `focusWidth` is its thickness, 2 as F1's and 3 on the TV (K32). `focusHover` adds F4's hover to the focus —
// the TV's, since a remote has no hover (K32). Connecting keeps its loader and its gold: OK is blocked there, so
// there is nothing to hover.
function ConnectBtn({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth = 2, focusHover = false }) {
  const look = CONNECT_LOOK[state] || CONNECT_LOOK.disconnected;
  const visorScale = VISOR_SCALE_PER_D * width;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${width >= 217 ? 24 : 16}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div style={{ position: 'relative', width, height: width / DOG_ASPECT }}>
        {look.dog ? (
          <span style={{ position: 'absolute', inset: 0, filter: outline('var(--border)') }}>
            <span style={{ position: 'absolute', inset: 0, background: look.dog, ...maskOf('dog.svg') }} />
          </span>
        ) : (
          <>
            <span style={{ position: 'absolute', inset: 0, filter: outline('var(--mascot-connected-ring)') }}>
              <span style={{ position: 'absolute', inset: 0, background: 'var(--mascot-connected-fill)', ...maskOf('dog.svg') }} />
            </span>
            <glitch-art art="dog" width={String(width)} color="--mascot-connected-art" style={{ position: 'absolute', left: 0, top: 0 }} />
          </>
        )}
        <div
          style={{
            position: 'absolute',
            left: '50%',
            top: 0.2946 * width,
            transformOrigin: 'top center',
            transform: `translateX(-50%) scale(${visorScale})`,
          }}
        >
          <Visor look={look} focus={focus ? { scale: visorScale, width: focusWidth } : null} hoverLook={focus && focusHover && Boolean(look.label)} />
        </div>
      </div>
    </div>
  );
}

// ── F5 ──

const NAV_ITEMS = [
  { id: 'home', icon: 'home', label: 'Home' },
  { id: 'info', icon: 'mobiledata_arrows', label: 'Info' },
  { id: 'settings', icon: 'settings', label: 'Settings' },
];

// UI-kit F5 — bottom navigation pill: 56 tall, fully round, padding 8, gap 12; items 40 tall with
// a 24 icon, the active one a pill in accent-blue with its label (label-s), gap 8. `size` compact is
// the TV's (K32): 40 tall, padding 4, gap 8, items 32 with a 20 icon, so the navigation stays under
// the height of the mascot's visor it stands over. The kit's F5 card holds the same numbers in NAV_PILL.
// `focus` is the item the keyboard or the D-pad holds: the F1 ring round it, and its label shown, so a
// destination is named before it is chosen; an item that is not the active one takes a surface2 fill.
// `labelFollowsFocus` names one item at a time — the focused one while there is focus, else the active
// one, which keeps its fill and glyph — so the pill stays as wide as one label: the TV's navigation
// stands in its lead column, under the logo (K32).
const NAV_SIZE = {
  regular: { height: 56, padding: 8, gap: 12, item: 40, icon: 24 },
  compact: { height: 40, padding: 4, gap: 8, item: 32, icon: 20 },
};

function BottomNav({ active = 'home', focus = null, labelFollowsFocus = false, size = 'regular' }) {
  const geometry = NAV_SIZE[size];
  return (
    <div
      style={{
        height: geometry.height,
        boxSizing: 'border-box',
        borderRadius: 999,
        background: 'var(--bg)',
        boxShadow: `${ring('var(--border)')}, 0 10px 14px 0 var(--overlay-inv)`,
        display: 'flex',
        gap: geometry.gap,
        padding: geometry.padding,
        alignItems: 'center',
        flexShrink: 0,
      }}
    >
      {NAV_ITEMS.map((item) => {
        const on = item.id === active;
        const focused = item.id === focus;
        return (
          <div
            key={item.id}
            style={{
              height: geometry.item,
              minWidth: geometry.item,
              boxSizing: 'border-box',
              borderRadius: 999,
              background: on ? 'var(--accent-blue-fg)' : focused ? 'var(--surface2)' : 'transparent',
              display: 'flex',
              gap: 8,
              padding: '0 12px',
              alignItems: 'center',
              justifyContent: 'center',
              color: on ? 'var(--bg)' : 'var(--fg)',
              ...(focused ? FOCUS_OUTLINE : null),
            }}
          >
            <Icon name={item.icon} size={geometry.icon} />
            {(labelFollowsFocus && focus ? focused : on || focused) && <span style={{ ...T.labelS, whiteSpace: 'nowrap' }}>{item.label}</span>}
          </div>
        );
      })}
    </div>
  );
}

// The app's ping_badge.dart thresholds, drawn by K8: low up to 150, medium up to 500, high above.
const PING_LEVELS = [
  { upTo: 150, color: 'var(--accent-green-fg)' },
  { upTo: 500, color: 'var(--warning-fg)' },
  { upTo: Infinity, color: 'var(--danger-fg)' },
];

const pingColor = (ms) => (ms == null ? 'var(--danger-fg)' : PING_LEVELS.find((level) => ms <= level.upTo).color);

// K8 — ping in code-s: the number in its level's colour, then «ms» in muted-fg; `unit` false is the
// advanced table's bare number. No measurement is «n/a» in danger.
function Ping({ ms, unit = true, style }) {
  return (
    <span style={{ ...T.codeS, color: pingColor(ms), whiteSpace: 'nowrap', flexShrink: 0, ...style }}>
      {ms == null ? 'n/a' : ms}
      {ms != null && unit && <span style={{ color: 'var(--muted-fg)' }}>ms</span>}
    </span>
  );
}

const SELECT_SERVER_SUB = { ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 4, minWidth: 0 };

// UI-kit F5 — select-server-btn, 56 tall: a card, so a fill and no ring — surface, radius 12 on the
// phone and 8 on the desktop (--round-card) — padding 8 12, gap 12. Flag 24×16, the server in the title role over the provider in body-s muted-fg, then the
// ping in its own slot. variant: desktop ends in an F1 secondary «Change» (32), mobile in the chevron
// 12 in 32. `auto` marks a server Auto picked, on both: vpn_lock 12 before the provider, gap 4.
// `balancing`: a balancer before the core names a node — vpn_lock 16 in fg holds the flag's slot, as
// on the Auto rows of K10 and K11. A server without a country holds it with `public` 16 in muted-fg.
function SelectServerBtn({ variant = 'desktop', title, flag, auto = false, balancing = false, provider, ping, style }) {
  return (
    <div
      style={{
        height: 56,
        boxSizing: 'border-box',
        padding: '8px 12px',
        borderRadius: 'var(--round-card)',
        background: 'var(--surface)',
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        color: 'var(--fg)',
        ...style,
      }}
    >
      {flag && !balancing ? (
        <img src={flag} alt="" style={{ width: 24, height: 16, objectFit: 'cover', borderRadius: 4, flexShrink: 0 }} />
      ) : (
        <span style={{ width: 24, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name={balancing ? 'vpn_lock' : 'public'} size={16} color={balancing ? 'var(--fg)' : 'var(--muted-fg)'} />
        </span>
      )}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
        <span style={{ ...T.title, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
        <span style={SELECT_SERVER_SUB}>
          {auto && <Icon name="vpn_lock" size={12} color="var(--muted-fg)" />}
          <span style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>{provider}</span>
        </span>
      </div>
      <Ping ms={ping} />
      {variant === 'desktop' ? (
        <BtnSecondary label="Change" />
      ) : (
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
        </span>
      )}
    </div>
  );
}

// UI-kit F5 — a warning in the content: accent-bg-yellow, the ring and the icon in warning-mark, the
// words in warning-fg; padding 12, radius 12, gap 8, warning 16 and the words in body-s. A warning is a
// few words.
function ContentWarning({ text, style }) {
  return (
    <div
      role="note"
      style={{
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        background: 'var(--accent-bg-yellow)',
        boxShadow: ring('var(--warning-mark)'),
        color: 'var(--warning-fg)',
        display: 'flex',
        alignItems: 'center',
        gap: 8,
        minWidth: 0,
        flexShrink: 0,
        ...style,
      }}
    >
      <Icon name="warning" size={16} color="var(--warning-mark)" />
      <span style={{ ...T.bodyS, flex: 1, minWidth: 0 }}>{text}</span>
    </div>
  );
}

// ── F18 ──

const MENU_ITEM_LOOK = {
  calm: {},
  hover: { background: 'var(--surface3)' },
  pressed: { background: 'var(--border)' },
  focus: FOCUS_OUTLINE,
};

const MENU_GAP = 4;
const MENU_ANCHOR = 32;

// An item is 48 on the phone and 32 on the desktop's grid: twice the platform's control height less 32.
// The UI-kit card F18 draws both heights from its generator (tool/design/cards/f18.py).
const MENU_ITEM_HEIGHT = 'calc(2 * var(--control) - 32px)';

// UI-kit F18 — a menu item, 48 tall on the phone and 32 on the desktop, padding 0 12, radius 8: a 16 icon, gap 12, the label in label
// 14/20. state: calm | hover | pressed | focus. `danger` paints icon and label (always the last item,
// and it opens an F13 dialog); `checked` is the current choice, a trailing check in accent-green.
function MenuItem({ icon, label, danger = false, checked = false, state = 'calm' }) {
  const tone = danger ? 'var(--danger-fg)' : 'var(--fg)';
  return (
    <div
      role="menuitem"
      style={{
        height: MENU_ITEM_HEIGHT,
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        color: tone,
        ...MENU_ITEM_LOOK[state],
      }}
    >
      {icon && <Icon name={icon} size={16} />}
      <span style={{ ...T.label, flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{label}</span>
      {checked && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
    </div>
  );
}

// The F18 panel on its own: surface2, 1px border ring, radius 12, padding 4, no shadow, 160–280 wide
// and hugging its items. The ⋮ menu places it under its anchor; a field's suggestions and a chip's menu
// place it under themselves.
function MenuPanel({ children, style }) {
  return (
    <div
      role="menu"
      style={{
        width: 'max-content',
        minWidth: 160,
        maxWidth: 280,
        boxSizing: 'border-box',
        padding: 4,
        borderRadius: 12,
        background: 'var(--surface2)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        flexDirection: 'column',
        ...style,
      }}
    >
      {children}
    </div>
  );
}

// UI-kit F18 — menu ⋮. The anchor is `more_vert` 16 in a 32 box, muted while its menu is open. The
// panel opens 4 under it, left-aligned; anchor says where it went instead: { up } when there is no room
// below, { end } when it would cross the container's right edge. Panel: surface2, 1px border ring,
// radius 12, padding 4, no shadow, 160–280 wide and hugging its items.
// items: [{ icon, label, danger, checked, state }].
function Menu({ items = [], anchor = {}, open = true }) {
  const { up = false, end = false } = anchor;
  return (
    <div style={{ position: 'relative', width: MENU_ANCHOR, height: MENU_ANCHOR, flexShrink: 0 }}>
      <span style={{ width: MENU_ANCHOR, height: MENU_ANCHOR, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name="more_vert" size={16} color={open ? 'var(--muted-fg)' : 'var(--fg)'} />
      </span>
      {open && (
        <MenuPanel
          style={{
            position: 'absolute',
            zIndex: 10,
            [up ? 'bottom' : 'top']: MENU_ANCHOR + MENU_GAP,
            [end ? 'right' : 'left']: 0,
            transformOrigin: `${up ? 'bottom' : 'top'} ${end ? 'right' : 'left'}`,
          }}
        >
          {items.map((item) => (
            <MenuItem key={item.label} {...item} />
          ))}
        </MenuPanel>
      )}
    </div>
  );
}

// ── F19 ──

const GROUP_INSET = 12;

const GROUP_ROW_LOOK = {
  calm: {},
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  focus: { outline: 'var(--focus-width, 2px) solid var(--focus)', outlineOffset: -2 },
  disabled: { opacity: 0.4 },
};

// The trailing glyph, 12 in muted-fg at the row's right padding: › opens a screen, ⌄ a row that
// expands in place, ⌃ an expanded one, ↗ leaves the app: the browser or the system's settings. No chevron
// points left.
const GROUP_TRAIL = { link: 'arrow_forward_ios', collapsed: 'keyboard_arrow_down', expanded: 'keyboard_arrow_up', external: 'arrow_outward' };

// Settings text is read, not skimmed: a title, a description, a value and a value row's label wrap at
// a word's edge and are never cut with «…».
const GROUP_WRAP = { overflowWrap: 'break-word', minWidth: 0 };

// UI-kit F19 — the settings group: the items of one section in one block. A fill and no ring — one cue
// per container — surface, radius 12 on the phone and 8 on the desktop (--round-card); between rows a
// 1px border line inset 12 from the left, the rows' padding. The popup's, the phone's and the desktop's
// settings: the desktop tabs draw each section as one block in the tab's column.
function SettingsGroup({ children, style }) {
  const rows = React.Children.toArray(children).filter(Boolean);
  return (
    <div role="group" style={{ position: 'relative', borderRadius: 'var(--round-card)', background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', minWidth: 0, flexShrink: 0, ...style }}>
      {rows.map((row, i) => (
        <div key={i} style={{ position: 'relative', minWidth: 0 }}>
          {i > 0 && <span aria-hidden="true" style={{ position: 'absolute', zIndex: 1, left: GROUP_INSET, right: 0, top: 0, height: 1, background: 'var(--border)' }} />}
          {row}
        </div>
      ))}
    </div>
  );
}

// UI-kit F19 — a row of the group: at least 48, or 56 with a second line (the phone's density; the
// extension popup's and the desktop's are 40 and 48, `density` popup or desktop); padding 8 12 (4 12 in the popup), gap 12; the icon 16,
// the label in the row-title role (Fira Sans 500 14/20), 4 under it the second line in body-s — the
// chosen value in muted-fg, or the description in muted-fg or `tone` — then at the right the control or
// the trailing glyph, on the row's centre line. The label, the value and the description wrap and are
// never cut: the row grows by 20 for each further line of the label and 16 for each of the second line.
// `children` is a large control (theme swatches, the scale, Mimic's tiles): the row grows to padding 12 —
// the label line 24, the control 12 under it — and stays in the block. state: calm | hover | pressed |
// focus | disabled; hover and pressed only on a row that navigates or acts. `danger` paints the icon and
// the label (Log out).
const GROUP_ROW_HEIGHT = { phone: { plain: 48, described: 56 }, popup: { plain: 40, described: 48 }, desktop: { plain: 40, described: 48 } };
const GROUP_ROW_PAD = { phone: 8, popup: 4, desktop: 4 };

function SettingsGroupRow({ icon, label, description, tone, value, control, trail, state = 'calm', danger = false, density = 'phone', children, style }) {
  const color = danger ? 'var(--danger-fg)' : 'var(--fg)';
  const tall = Boolean(children);
  const line = (
    <div style={{ minHeight: tall ? 24 : undefined, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      {icon && <Icon name={icon} size={16} color={color} />}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={{ ...T.rowTitle, color, ...GROUP_WRAP }}>{label}</span>
        {value != null && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', ...GROUP_WRAP }}>{value}</span>}
        {description && <span style={{ ...T.bodyS, color: tone || 'var(--muted-fg)', ...GROUP_WRAP }}>{description}</span>}
      </div>
      {control}
      {trail && <Icon name={GROUP_TRAIL[trail]} size={12} color="var(--muted-fg)" />}
    </div>
  );
  return (
    <div
      style={{
        minHeight: tall ? undefined : GROUP_ROW_HEIGHT[density][description || value != null ? 'described' : 'plain'],
        boxSizing: 'border-box',
        padding: tall ? GROUP_INSET : `${GROUP_ROW_PAD[density]}px ${GROUP_INSET}px`,
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'center',
        gap: 12,
        minWidth: 0,
        ...GROUP_ROW_LOOK[state],
        ...style,
      }}
    >
      {line}
      {children}
    </div>
  );
}

// UI-kit F19 — the value row: a fact read off a thing (an address, a resolver) or a setting whose control
// takes the row's width. Padding 12; the label in label-s muted-fg on a 16 line; 4 under it the value in its
// own role (an address in code-s fg, wrapping where it must, never cut), or 8 under it the control at 32
// across the row. `actions` (F1 ghost icon-btns, 8 apart: show, copy) stand at the right end of the label
// line, which takes their height (--icon-btn: 32 on the phone, 28 on the desktop) with the label centred on
// it; the row's top padding is then 8, so the phone's 48 hit areas end at the row's edge. The value under
// the line takes the row's whole width.
function SettingsGroupValueRow({ label, actions, control = false, children, style }) {
  return (
    <div style={{ boxSizing: 'border-box', padding: actions ? `8px ${GROUP_INSET}px ${GROUP_INSET}px` : GROUP_INSET, display: 'flex', flexDirection: 'column', gap: control ? 8 : 4, minWidth: 0, ...style }}>
      <div style={{ minHeight: actions ? 'var(--icon-btn)' : undefined, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ ...T.labelS, color: 'var(--muted-fg)', flex: 1, ...GROUP_WRAP }}>{label}</span>
        {actions && <div style={{ display: 'flex', gap: 8, flexShrink: 0 }}>{actions}</div>}
      </div>
      {children}
    </div>
  );
}

// UI-kit F19 — the facts row: one entry over several facts of one thing that change together in one panel (the
// hotspot's network, K37). Padding 12; a line per fact — the label in label-s muted-fg in a column as wide as the
// longest label, 16 to the value in body 14/20 fg (`code` sets it in code 14/20), lines 4 apart, a value wrapping
// in its column, never cut — and one trailing glyph 12 on the row's centre line. The whole row is the one target:
// hover surface2, pressed surface3, focus the inset ring. It has no title of its own: the facts' labels name it,
// and `label` (the panel's name) is for a screen reader. A fact that is absent has no line.
function SettingsGroupFactsRow({ facts, label, trail = 'link', state = 'calm', style }) {
  return (
    <div role="button" aria-label={label} style={{ boxSizing: 'border-box', padding: GROUP_INSET, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, ...GROUP_ROW_LOOK[state], ...style }}>
      <div style={{ flex: 1, minWidth: 0, display: 'grid', gridTemplateColumns: 'max-content minmax(0, 1fr)', columnGap: 16, rowGap: 4, alignItems: 'baseline' }}>
        {facts.filter(Boolean).map((fact) => (
          <React.Fragment key={fact.label}>
            <span style={{ ...T.labelS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{fact.label}</span>
            <span style={{ ...(fact.code ? T.code : T.body), color: 'var(--fg)', ...GROUP_WRAP }}>{fact.value}</span>
          </React.Fragment>
        ))}
      </div>
      <Icon name={GROUP_TRAIL[trail]} size={12} color="var(--muted-fg)" />
    </div>
  );
}

// ── F20 camera view ──

// UI-kit F20 — the camera view of the QR scanner, the phone's only: a square across the column, radius 12,
// the border ring, the feed under it on bg. scanning: the framing square, 240, a 1px accent-blue ring,
// radius 12, centred. denied: no feed — qr_scan 32 muted-fg and «Camera access is off» body strong-muted
// 12 apart, then 24 under them the F1 secondary «Allow access», laid out as the K3 empty state. It asks
// again; a permission refused for good opens the system's settings from the same button. unavailable: no
// camera, or another app holds it — the same without the button, «Camera is unavailable». children: what a
// read led to, in the camera's place — a link connecting, or one that failed with «Scan again» (K38) — laid out
// as denied; the square keeps its size, so the sheet does not move.
const FRAMING_SQUARE = 240;

function CameraView({ state = 'scanning', width = '100%', style, children }) {
  return (
    <div
      data-ctl="camera"
      style={{
        width,
        aspectRatio: '1 / 1',
        boxSizing: 'border-box',
        borderRadius: 12,
        background: 'var(--bg)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        ...style,
      }}
    >
      {children ? (
        children
      ) : state === 'unavailable' ? (
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
          <Icon name="qr_scan" size={32} color="var(--muted-fg)" />
          <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Camera is unavailable</span>
        </div>
      ) : state === 'denied' ? (
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24 }}>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
            <Icon name="qr_scan" size={32} color="var(--muted-fg)" />
            <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Camera access is off</span>
          </div>
          <BtnSecondary label="Allow access" />
        </div>
      ) : (
        <div style={{ width: FRAMING_SQUARE, maxWidth: '67%', aspectRatio: '1 / 1', borderRadius: 12, boxShadow: ring('var(--accent-blue)') }} />
      )}
    </div>
  );
}

// F20 — the «Scan QR code» sheet, the phone's one scanner: the top bar's QR opens it (AM8), and so do K7's QR
// beside Paste and the «Scan QR code» link of Send to TV and Receive from TV, as a step deeper with ← back to where
// it was opened (AM34). The camera across the column and, 8 under it, one body-s line, centred and always reserved:
// empty while the camera reads, «Not a Glitch code» in danger-fg when it read a code that is none of the app's (the
// camera keeps reading, AM32). No footer and no other action: the scanner stores and sends nothing, it hands what it
// read to the container that takes it.
const SCAN_TITLE = 'Scan QR code';
const SCAN_MESSAGE = { ...T.bodyS, color: 'var(--danger-fg)', textAlign: 'center', minHeight: 16 };

function QrScanner({ camera = 'scanning', message = '', children }) {
  return (
    <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)' }}>
      <CameraView state={camera}>{children}</CameraView>
      <span style={SCAN_MESSAGE}>{message}</span>
    </div>
  );
}

function QrScanSheet({ back = false, ...scanner }) {
  return (
    <Sheet title={SCAN_TITLE} icon={back ? undefined : 'qr_scan'} back={back} close={false}>
      <QrScanner {...scanner} />
    </Sheet>
  );
}

// ── Containers: F6 sheet, F12 drawer, F13 dialog ──

// The heading of every container, in the title role: it wraps and never runs past two lines, so a
// header grows from one line to two and localized titles are chosen to fit the budget.
const CONTAINER_TITLE = { ...T.title, color: 'var(--fg)', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' };
const TITLE_IN_ROW = { ...CONTAINER_TITLE, flex: 1, minWidth: 0 };

// Tracks whether a scrolling body still hides content below its fold. The content sits in its own
// box so that growth past the max height, which no longer resizes the scroller, is still seen.
function useMoreBelow() {
  const scroller = React.useRef(null);
  const content = React.useRef(null);
  const [moreBelow, setMoreBelow] = React.useState(false);
  const measure = React.useCallback(() => {
    const el = scroller.current;
    if (el) setMoreBelow(el.scrollHeight - el.scrollTop - el.clientHeight > 1);
  }, []);
  React.useLayoutEffect(() => {
    measure();
    if (typeof ResizeObserver === 'undefined') return undefined;
    const observer = new ResizeObserver(measure);
    [scroller.current, content.current].forEach((el) => el && observer.observe(el));
    return () => observer.disconnect();
  }, [measure]);
  return { scroller, content, moreBelow, measure };
}

// ── F6 ──

// UI-kit F6 — sheet. The scrim (flat overlay) covers the box it is placed in; the panel, at most
// 500 wide, hugs its content up to `maxHeight` and then scrolls its body under a 36 px surface fade.
// The handle sits 8 from the top, so the panel pads 8 there and 16 elsewhere.
// close: the × — on a desktop or in a browser always, on a phone never (swipe, back or the scrim).
// back: a step into replaced content (a provider's servers) puts the ← icon-btn before the title, in
// the icon's place, as the F12 drawer does.
// footer: actions pinned under a scrolling body; a stepper keeps its own inside the body.
// actions: the content's own F1 ghost icon-btns in the header row, between the title and the close.
// What the panel takes around its body, so a body that must fit the cap can be held to it: padding 8,
// the handle 4, gap 12, the header 32, gap 12, padding 16.
const SHEET_CHROME = 8 + 4 + 12 + 32 + 12 + 16;
// What a footer of one row of F1 buttons adds to it: the panel's gap 12 and the button's --control.
const SHEET_FOOTER = 'calc(12px + var(--control))';

function Sheet({ title, icon, iconColor = 'var(--fg)', back = false, close = true, maxHeight = '80%', footer, actions, children }) {
  const { scroller, content, moreBelow, measure } = useMoreBelow();
  return (
    <div
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 20,
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'flex-end',
        alignItems: 'center',
        background: 'var(--overlay)',
        overflow: 'hidden',
      }}
    >
      <div
        style={{
          width: '100%',
          maxWidth: 500,
          maxHeight,
          boxSizing: 'border-box',
          padding: '8px 16px 16px',
          borderRadius: '24px 24px 0 0',
          background: 'var(--surface)',
          boxShadow: `${ring('var(--border)')}, inset 0 1px 0 0 var(--divider)`,
          display: 'flex',
          flexDirection: 'column',
          gap: 12,
          color: 'var(--fg)',
        }}
      >
        <div style={{ alignSelf: 'center', width: 48, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: 0.8, flexShrink: 0 }} />
        <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
          {back && <IconBtn icon="arrow_back" />}
          {icon && !back && (
            <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
              <Icon name={icon} size={16} color={iconColor} />
            </div>
          )}
          <span style={TITLE_IN_ROW}>{title}</span>
          {actions}
          {close && <IconBtn icon="close" />}
        </div>
        {/* The scroller clips to its box, so it is 4 larger each side (the focus ring's 2px and its offset 2) and inset by the same: a focused field's ring is not cut and nothing moves. */}
        <div style={{ position: 'relative', flex: '0 1 auto', minHeight: 0, display: 'flex', flexDirection: 'column' }}>
          <div ref={scroller} onScroll={measure} style={{ flex: '0 1 auto', minHeight: 0, margin: '-4px', padding: '4px', overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'thin' }}>
            <div ref={content} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              {children}
            </div>
          </div>
          {moreBelow && (
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to top, var(--surface), transparent)', pointerEvents: 'none' }} />
          )}
        </div>
        {footer && <div style={{ display: 'flex', gap: 12, flexShrink: 0 }}>{footer}</div>}
      </div>
    </div>
  );
}

// ── F12 ──

const DRAWER_WIDTH = 536;

// The body's scrollbar is thin and shows only under the pointer.
function DrawerBody({ children }) {
  const [hovered, setHovered] = React.useState(false);
  return (
    <div
      onMouseEnter={() => setHovered(true)}
      onMouseLeave={() => setHovered(false)}
      style={{
        flex: '1 1 0',
        minHeight: 0,
        width: '100%',
        display: 'flex',
        flexDirection: 'column',
        overflowX: 'hidden',
        overflowY: 'auto',
        scrollbarWidth: 'thin',
        scrollbarColor: hovered ? 'var(--surface3) transparent' : 'transparent transparent',
      }}
    >
      {children}
    </div>
  );
}

// UI-kit F12 — drawer for both desktop modes and K30 notifications on the phone. It fills the box it is placed in
// (the window body right of the rail, its full height): the flat overlay scrim takes what
// the 536 panel leaves — 152 in the 744 window (SIMPLE_WINDOW), the servers table's side in the 1180 one. The panel
// is 504 of body + 2 × 16 padding; its 1 px left border is an inset ring that takes no width: header 48 (← when `back`, the title in
// up to two lines, ×, both ghost icon-btns), a body that fills the rest and scrolls, and an optional footer. It is the
// desktop scope of the page's tokens; K30 constrains its width to the phone viewport. `touch` keeps the scope it
// stands in — on a tablet in landscape (K36) the drawer takes the place of every F6 sheet, at the phone's sizes:
// controls 40, icon-btns 32 with their 48 hit areas, rows 48.
function RightDrawer({ title = 'Add configuration', back = false, footer, actions, touch = false, children }) {
  return (
    <div data-platform={touch ? undefined : 'desktop'} style={{ position: 'absolute', inset: 0, zIndex: 20, display: 'flex', alignItems: 'stretch', overflow: 'hidden' }}>
      <div style={{ flex: '1 0 0', minWidth: 0, background: 'var(--overlay)' }} />
      <div
        style={{
          width: DRAWER_WIDTH,
          maxWidth: '100%',
          flexShrink: 0,
          height: '100%',
          boxSizing: 'border-box',
          padding: 'var(--spacing-sm) var(--spacing-md)',
          display: 'flex',
          flexDirection: 'column',
          background: 'var(--surface)',
          boxShadow: 'inset 1px 0 0 0 var(--border)',
          color: 'var(--fg)',
        }}
      >
        <div style={{ minHeight: 48, flexShrink: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
          {back && <IconBtn icon="arrow_back" />}
          <span style={TITLE_IN_ROW}>{title}</span>
          {actions}
          <IconBtn icon="close" />
        </div>
        <DrawerBody>{children}</DrawerBody>
        {footer && <div style={{ flexShrink: 0, paddingTop: 12, display: 'flex', gap: 12 }}>{footer}</div>}
      </div>
    </div>
  );
}

// ── F13 ──

const DIALOG_BODY = { ...T.body, color: 'var(--muted-fg)' };
const SCOPE_NAME = { ...T.body, color: 'var(--fg)' };
const SCOPE_DETAIL = { ...T.bodyS, color: 'var(--muted-fg)' };

// The affected object as a two-line card: the name in one line, the detail under it in at most two;
// the icon sits on the first line. A string is the name alone.
function DialogScope({ scope }) {
  const { icon, name, detail } = typeof scope === 'string' ? { name: scope } : scope;
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        background: 'var(--bg)',
        boxShadow: ring('var(--border)'),
        display: 'flex',
        alignItems: 'flex-start',
        gap: 8,
        minWidth: 0,
        flexShrink: 0,
      }}
    >
      {icon && <Icon name={icon} size={16} color="var(--muted-fg)" style={{ marginTop: 2 }} />}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={{ ...SCOPE_NAME, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</span>
        {detail && (
          <span style={{ ...SCOPE_DETAIL, display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' }}>{detail}</span>
        )}
      </div>
    </div>
  );
}

// UI-kit F13 — dialog. The scrim (flat overlay) covers the box it is placed in and a tap on it does
// nothing; the card has the ring and no shadow, is 400 wide on desktop and the column minus 16 a
// side elsewhere, and its height is its content's. On desktop the box is the window under its top
// bar: the bar stays outside the scrim with its app buttons disabled (WinHeader `blocked`), and the
// dialog opens the desktop scope of the page's tokens.
// tone destructive: the icon sits on accent-bg-pink in accent-pink and the verb is the danger button;
// neutral, a confirmation of a step that destroys nothing but has a consequence to accept first (the
// disguise closes the app): the icon in fg on surface2, with no hue, and the verb the primary button.
// scope: the affected object, as { icon, name, detail } or a name alone.
const DIALOG_TONE = {
  destructive: { plate: 'var(--accent-bg-pink)', ink: 'var(--accent-pink)', Verb: BtnDanger },
  neutral: { plate: 'var(--surface2)', ink: 'var(--fg)', Verb: BtnPrimary },
};

// `focus` names the button a D-pad holds: 'cancel' or 'verb' (the TV's Back from Home, K32).
function Dialog({ icon, title, body, scope, cancel = 'Cancel', verb, tone = 'destructive', desktop = false, focus = null }) {
  const look = DIALOG_TONE[tone];
  return (
    <div
      data-platform={desktop ? 'desktop' : undefined}
      style={{
        position: 'absolute',
        inset: 0,
        zIndex: 30,
        boxSizing: 'border-box',
        padding: desktop ? 0 : '0 16px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        background: 'var(--overlay)',
      }}
    >
      <div
        role="alertdialog"
        style={{
          width: desktop ? 400 : '100%',
          boxSizing: 'border-box',
          padding: 24,
          borderRadius: 16,
          background: 'var(--surface)',
          boxShadow: ring('var(--border)'),
          display: 'flex',
          flexDirection: 'column',
          gap: 16,
          color: 'var(--fg)',
        }}
      >
        {icon && (
          <div style={{ width: 40, height: 40, borderRadius: 8, background: look.plate, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <Icon name={icon} size={24} color={look.ink} />
          </div>
        )}
        <span style={CONTAINER_TITLE}>{title}</span>
        {body && <span style={DIALOG_BODY}>{body}</span>}
        {scope && <DialogScope scope={scope} />}
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
          <BtnSecondary label={cancel} block state={focus === 'cancel' ? 'focus' : 'calm'} />
          <look.Verb label={verb} block state={focus === 'verb' ? 'focus' : 'calm'} />
        </div>
      </div>
    </div>
  );
}

// ── F8 toast ──

// UI-kit F8 — the app toast: surface, a 1 px ring with an 8 left edge in the kind's colour, radius 8, a
// 2 px timer in divider along the bottom; the title in label, the × a dense ghost icon-btn 24 with a 12
// glyph in muted-fg — the action is what the toast offers, the × only dismisses it, so it stays the
// smaller. It hides after 3s, or 5s when it has an action. tone: success | warning | error, and no other
// kind. `width` is the phone's column (358) and draws the phone's toast: padding 12 8 12 12, the title
// wrapping in full up to TOAST_LINES lines, the last of them ending in «…» past that, the × on the first
// line, and the action under the text, 8 below it, an F1 secondary compact at the left; at least 48
// (--control + 8), so a one-line toast with no action stays 48. Left out, it is the desktop's toast, one
// line 40 tall that hugs its content from 328: padding 0 8 0 12, the title, then the action and the ×.
// `remote` is the toast on a TV (K35): the desktop's line, its action holding the D-pad (the F1 ring), and no ×
// and no timer — it stays until OK presses the action or Back dismisses it, and the remote's Back is its ×. Its
// padding is 0 12, so the ring (2 clear and 3 wide on the TV) keeps air inside the toast's edge.
const TOAST_TONE = { success: 'var(--accent-green-fg)', warning: 'var(--warning-mark)', error: 'var(--danger-fg)' };
const TOAST_HEIGHT = 'calc(var(--control) + 8px)';
const TOAST_MIN_WIDTH = 328;
// Six lines of label 14/20: 146 with no action, 186 with one — under a quarter of the phone's height.
const TOAST_LINES = 6;

function ToastTimer({ progress }) {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
      <div style={{ height: '100%', width: `${progress}%`, background: 'var(--divider)' }} />
    </div>
  );
}

function Toast({ title, action, tone = 'warning', progress = 60, width, remote = false, style }) {
  const box = { position: 'relative', boxSizing: 'border-box', background: 'var(--surface)', border: `1px solid ${TOAST_TONE[tone]}`, borderLeftWidth: 8, borderRadius: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' };
  if (width) {
    return (
      <div role="status" style={{ ...box, width, maxWidth: '100%', minHeight: TOAST_HEIGHT, padding: '12px 8px 12px 12px', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 8, ...style }}>
        <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, minWidth: 0 }}>
          <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: TOAST_LINES, overflow: 'hidden' }}>{title}</span>
          <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)', margin: '-2px 0' }} />
        </div>
        {action && <BtnSecondary label={action} size="compact" style={{ alignSelf: 'flex-start', flexShrink: 0 }} />}
        <ToastTimer progress={progress} />
      </div>
    );
  }
  return (
    <div role="status" style={{ ...box, width: 'max-content', minWidth: TOAST_MIN_WIDTH, maxWidth: '100%', height: TOAST_HEIGHT, padding: remote ? '0 12px' : '0 8px 0 12px', display: 'flex', alignItems: 'center', gap: 8, ...style }}>
      <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
      {action && <BtnSecondary label={action} size="compact" state={remote ? 'focus' : 'calm'} style={{ flexShrink: 0 }} />}
      {!remote && <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />}
      {!remote && <ToastTimer progress={progress} />}
    </div>
  );
}

// The phone's toast stack: the newest in front at its own height, and up to two older ones behind it,
// cut to the front one's height with their content hidden, each peeking 8 more under its bottom edge at
// scale .95 and .9 — so the stack hangs from the front toast whatever its height. `toasts` are the Toast
// props, the newest first.
const TOAST_STACK_DEPTH = 3;
const TOAST_PEEK = 8;

function ToastStack({ toasts, width }) {
  const [front, ...behind] = toasts.slice(0, TOAST_STACK_DEPTH);
  const peek = behind.length * TOAST_PEEK;
  return (
    <div style={{ position: 'relative', width, paddingBottom: peek }}>
      {behind
        .map((t, i) => (
          <div
            key={i}
            aria-hidden="true"
            style={{
              position: 'absolute',
              left: 0,
              right: 0,
              top: 0,
              bottom: peek,
              boxSizing: 'border-box',
              background: 'var(--surface)',
              border: `1px solid ${TOAST_TONE[t.tone || 'warning']}`,
              borderLeftWidth: 8,
              borderRadius: 8,
              boxShadow: '0 8px 20px var(--overlay-inv)',
              transformOrigin: 'bottom center',
              transform: `translateY(${(i + 1) * TOAST_PEEK}px) scale(${1 - (i + 1) * 0.05})`,
            }}
          />
        ))
        .reverse()}
      <Toast {...front} width={width} />
    </div>
  );
}

// UI-kit F8 — the inbox card, as the app's notification centre draws it: radius 12, padding 12, gap 8,
// across its container's column (the phone's sheet 358, the desktop's drawer 504). The head: the title in
// label 14/20 on one line with an ellipsis, then the 16 dot slot and the × — a dense ghost icon-btn 24 with
// a 12 glyph in muted-fg, as the app toast's — 8 apart on one centre line. The body in body 14/20
// strong-muted wraps in full and is never cut or scrolled inside; a surface3 line under it. The footer: the
// time in code-s muted-fg, an action at the right as an F1 secondary compact; the footer keeps the compact
// button's line with or without one. Unread: surface2 and a border ring, the accent-pink 8 dot in its 12
// ring at 50 %; read: surface and a surface3 ring, the dot's slot kept, so the head does not move. `body`
// is a string or a list of parts, each a string or { link, live }: a live link is the body's own size in
// accent-blue, underlined 1 px at offset 3 (the F1 link's look), and opens the browser; a link that is not
// live is the body's plain text.
const INBOX_LINK = { color: 'var(--accent-blue-fg)', textDecoration: 'underline', textDecorationThickness: 1, textUnderlineOffset: 3 };

function InboxText({ body }) {
  const parts = Array.isArray(body) ? body : [body];
  return (
    <span style={{ ...T.body, color: 'var(--strong-muted)', overflowWrap: 'break-word', minWidth: 0 }}>
      {parts.map((part, i) => {
        if (typeof part === 'string') return <React.Fragment key={i}>{part}</React.Fragment>;
        return part.live ? <span key={i} style={INBOX_LINK}>{part.link}</span> : <React.Fragment key={i}>{part.link}</React.Fragment>;
      })}
    </span>
  );
}

// F8's inbox card. An unread card's dot, 8 in a 12 ring of accent-pink at 50 %, pulses twice when its
// container opens (F11: the ring scales 1 → 1.6 and fades .5 → .15 over 0.9s), then stands.
function InboxCard({ title, body, time, action, unread = false, width = '100%', style }) {
  return (
    <div
      style={{
        width,
        boxSizing: 'border-box',
        borderRadius: 12,
        padding: 12,
        display: 'flex',
        flexDirection: 'column',
        gap: 8,
        background: unread ? 'var(--surface2)' : 'var(--surface)',
        boxShadow: ring(unread ? 'var(--border)' : 'var(--surface3)'),
        color: 'var(--fg)',
        flexShrink: 0,
        ...style,
      }}
    >
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, boxShadow: 'inset 0 -1px 0 0 var(--surface3)' }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <span style={{ ...T.label, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
          <span aria-hidden="true" style={{ position: 'relative', width: 16, height: 16, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            {unread && <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 999, background: 'var(--accent-pink)', opacity: 0.5, animation: 'nt-pulse 0.9s ease-in-out 2' }} />}
            {unread && <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)' }} />}
          </span>
          <IconBtn icon="close" dense glyph={12} style={{ color: 'var(--muted-fg)' }} />
        </div>
        {body && <InboxText body={body} />}
      </div>
      <div style={{ minHeight: 'var(--control-compact)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8 }}>
        <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{time}</span>
        {action && <BtnSecondary label={action} size="compact" style={{ flexShrink: 0 }} />}
      </div>
    </div>
  );
}

// A label/value row of the phone card: 24, the label in label-s muted-fg, the value at the right edge.
function SummaryRow({ label, children }) {
  return (
    <div style={{ height: 24, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0 }}>
      <span style={{ ...T.labelS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>{label}</span>
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, minWidth: 0 }}>{children}</div>
    </div>
  );
}

Object.assign(window, {
  SummaryRow,
  ring,
  Loader,
  BtnPrimary,
  BtnSecondary,
  BtnSecondaryIcon,
  BtnDanger,
  BtnLink,
  IconBtn,
  IconBtnToggle,
  Toggle,
  Checkbox,
  Radio,
  Field,
  breakAtTokens,
  TOKEN_WRAP,
  RenameActions,
  Caret,
  ConnectBtn,
  BottomNav,
  NAV_SIZE,
  Ping,
  pingColor,
  SelectServerBtn,
  ContentWarning,
  MenuItem,
  MenuPanel,
  Menu,
  SettingsGroup,
  SettingsGroupRow,
  SettingsGroupValueRow,
  SettingsGroupFactsRow,
  CameraView,
  QrScanner,
  QrScanSheet,
  SCAN_TITLE,
  Sheet,
  SHEET_CHROME,
  SHEET_FOOTER,
  RightDrawer,
  Dialog,
  Toast,
  ToastStack,
  TOAST_LINES,
  InboxCard,
  FOCUS_OUTLINE,
  SEARCH_LOOK,
  FIELD_TEXT,
  MENU_ITEM_HEIGHT,
});
