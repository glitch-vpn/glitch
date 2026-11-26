// Area: shared | F2 · The config editor: numbered lines, the INI, YAML and JSON colours, folding, the thumb and the growing box —
// the replica of the UI-kit's F2 config editor that K7 draws, read by Field in F2-fields.jsx.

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

Object.assign(window, {
  ConfigEditor,
});
