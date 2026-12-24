// Area: shared | F2 · Fields: app input, config, search and rename, their rings, samples and messages, and how a value wraps —
// replicas of the UI-kit's F2 the app's frames use. The config editor's lines are F2-config-editor.jsx.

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
    warning: { value: 'Office laptop', message: '13/13 — limit' },
    error: { value: '', message: 'Name cannot be empty' },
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
      <span style={{ ...T.bodyS, flexShrink: 0, color: FIELD_MESSAGE_COLOR[state] || 'var(--muted-fg)', ...(editor ? { minHeight: 16 } : { height: 16, whiteSpace: 'nowrap' }) }}>{note}</span>
    </div>
  );
}

Object.assign(window, {
  Field,
  breakAtTokens,
  TOKEN_WRAP,
  RenameActions,
  Caret,
  SEARCH_LOOK,
  FIELD_TEXT,
  FIELD_RING,
});
