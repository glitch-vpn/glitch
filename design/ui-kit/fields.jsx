// F2 — fields: every type in every state, search compact, the config editor's formats and its height
// limit, and config on one line. The config rows are drawn by the app page's F2 replica, `Field` in
// cross-platform/system/F2-fields.jsx and F2-config-editor.jsx, so the card and the screens wrap, number, colour and fit a value one way. Every type is drawn at its real width
// (FIELD_WIDTH), in bands of three states, since seven columns of 400 do not fit the card.

const { cell, head, rowc, fieldBase, GridCard } = UIKIT.grid;

const fstates = ['default', 'hover', 'focused', 'filled', 'warning', 'error', 'disabled'];
// A ring carries a hue only for a warning or an error; focused is the fg ring inside the focus outline.
const ring = (st) => st === 'focused' ? 'inset 0 0 0 1px var(--fg)' : st === 'warning' ? 'inset 0 0 0 1px var(--warning-mark)' : st === 'error' ? 'inset 0 0 0 1px var(--danger)' : st === 'hover' ? 'inset 0 0 0 1px var(--fg)' : 'inset 0 0 0 1px var(--strong-muted)';
const fDefs = {
  'app-input': (st) => ({ text: st === 'filled' || st === 'warning' ? 'youtube.com' : st === 'error' ? 'google' : st === 'focused' ? 'netf' : 'Enter a site URL', tc: st === 'filled' || st === 'focused' || st === 'warning' || st === 'error' ? 'var(--fg)' : 'var(--muted-fg)', caret: st === 'focused', help: st === 'error' ? 'Enter a valid domain' : st === 'warning' ? 'Already in another list' : '', hc: st === 'error' ? 'var(--danger-fg)' : st === 'warning' ? 'var(--warning-fg)' : 'var(--muted-fg)' }),
  'search': (st) => st === 'warning' || st === 'error' ? null : ({ hd: 'inline', h: '40px', r: '8px', bg: st === 'hover' ? 'var(--surface3)' : 'var(--surface2)', lead: true, cut: true, text: st === 'filled' || st === 'focused' ? 'Amst' : 'Search countries', tc: st === 'filled' || st === 'focused' ? 'var(--fg)' : 'var(--muted-fg)', caret: st === 'focused', trail: st === 'filled' || st === 'focused', trailI: 'close', _sh: st === 'focused' ? 'inset 0 0 0 1px var(--fg)' : 'none' }),
  'search · desktop · compact': (st) => { const d = fDefs['search'](st); return d && Object.assign(d, { h: '32px' }); },
  'rename': (st) => ({ text: st === 'error' ? '' : st === 'warning' ? 'Office laptop' : 'Pixel 8', tc: st === 'error' ? 'var(--muted-fg)' : 'var(--fg)', pr: '4px', actions: true, help: st === 'error' ? 'Name cannot be empty' : st === 'warning' ? '13/13 — limit' : st === 'focused' ? '7/13' : '', hc: st === 'error' ? 'var(--danger-fg)' : st === 'warning' ? 'var(--warning-fg)' : 'var(--muted-fg)', caret: st === 'focused' }),
};
const codeDef = (st) => st === 'warning' ? null : ({ text: st === 'error' ? 'k7f3-92mx' : st === 'default' || st === 'hover' ? 'Enter a recovery code' : 'k7f3-92md', ff: "'JetBrains Mono',monospace", ls: '0.03em', tc: st === 'default' || st === 'hover' ? 'var(--muted-fg)' : 'var(--fg)', caret: st === 'focused', help: st === 'error' ? 'Wrong code' : '', hc: 'var(--danger)' });

const specimen = (d, st) => Object.assign({}, fieldBase, d, { sh: d._sh || ring(st), ol: st === 'focused' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, mh: '56px' });

// The config editor's specimens, made up: every key is FAKE padded to base64's 44, every id zeros.
const FAKE_KEY = 'FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=';
const FAKE_UUID = '00000000-0000-4000-8000-000000000000';
const EDITOR_INI = ['# AmneziaWG', '[Interface]', `PrivateKey = ${FAKE_KEY}`, 'Address = 10.8.0.2/32', 'Jc = 4', 'H1 = 1033759284', '', '[Peer]', 'Endpoint = 203.0.113.7:51820', 'AllowedIPs = 0.0.0.0/0, ::/0'].join('\n');
const EDITOR_YAML = ['proxies:', '  - name: glitch-ams', '    type: vless', '    server: 203.0.113.7', '    port: 443', '    tls: true # reality', 'rules:', '  - MATCH,glitch-ams'].join('\n');
const EDITOR_JSON = ['{', '  "outbounds": [', '    {', '      "protocol": "vless",', '      "address": "203.0.113.7",', '      "port": 443,', `      "id": "${FAKE_UUID}"`, '    }', '  ]', '}'].join('\n');
const EDITOR_LONG = ['proxies:', ...['ams', 'fra', 'waw', 'hel', 'sto', 'lon', 'par', 'mad'].flatMap((city, i) => [`  - name: glitch-${city}`, '    type: vless', `    server: 203.0.113.${10 + i}`, '    port: 443']), 'rules:', '  - MATCH,glitch-ams'].join('\n');
const EDITOR_LINK = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
// The container the long specimen stands in, at its maximum height: the field fills it and scrolls.
const EDITOR_LIMIT_BOX = { height: 212, display: 'flex', flexDirection: 'column', width: '100%' };
const editorCell = (value, caption) => (st) => st === 'filled' && nodeCell(<Field type="config" editor state={st} value={value} />, caption);

// One line only for a value that fits the field whole: a DNS server's address, K19's placeholder and
// error.
const SHORT_VALUE = {
  default: {},
  hover: {},
  focused: { value: 'tls://1.1' },
  filled: { value: 'tls://1.1.1.1' },
  error: { value: 'tls//1.1.1.1', message: 'Not a DNS server address' },
  disabled: { value: 'tls://1.1.1.1' },
};

// The phone's rename stands in a sheet's row: 358 less the row's padding 12 on each side.
const RENAME_TOUCH_ROW = 334;

// The width each type is drawn at: “Width and wrap” — a URL or an address 400, a name and search 200;
// the code field fills the popup card's inside, 304, where it stands in for F15's cells.
const FIELD_WIDTH = { 'app-input': '400px', search: '200px', 'search · desktop · compact': '200px', rename: '200px', code: '304px' };

// A row's cell per state, or none where the row has no such state.
const nodeCell = (node, caption = '') => node && cell({ isNode: true, node, mh: '56px', hasCap: !!caption, cap: caption });
const specimenCell = (k, def) => (st) => { const d = def(st); return d && cell(Object.assign(specimen(d, st), { fw: FIELD_WIDTH[k] })); };
const rows = {
  ...Object.fromEntries(Object.keys(fDefs).map((k) => [k, specimenCell(k, fDefs[k])])),
  'code': specimenCell('code', codeDef),
  'config': (st) => nodeCell(<Field type="config" editor state={st} />),
  'config · INI': editorCell(EDITOR_INI, 'WireGuard / AmneziaWG'),
  'config · YAML': editorCell(EDITOR_YAML, 'mihomo'),
  'config · JSON': editorCell(EDITOR_JSON, 'xray'),
  'config · at the limit': (st) => st === 'filled' && nodeCell(<div style={EDITOR_LIMIT_BOX}><Field type="config" editor state={st} value={EDITOR_LONG} /></div>, 'container at its max — the field scrolls'),
  'config · link': editorCell(EDITOR_LINK, 'one line — no numbers, no highlight'),
  'config · one line · a short value': (st) => SHORT_VALUE[st] && nodeCell(<Field type="config" state={st} singleLine placeholder="1.1.1.1" {...SHORT_VALUE[st]} />),
  'rename · phone': (st) => st !== 'hover' && nodeCell(<div style={{ width: RENAME_TOUCH_ROW }}><Field type="rename" touch state={st} {...(st === 'warning' ? { value: 'Office laptop', message: '13/13 — limit' } : st === 'error' ? { message: 'Name cannot be empty' } : null)} /></div>, 'sheet row 334 · × and ✓ — icon-btn 32, zone 48'),
};

// Three states of 400 to a band; a row with no state in a band is left out of it.
const BAND = 3;
const grids = [];
for (let from = 0; from < fstates.length; from += BAND) {
  const band = fstates.slice(from, from + BAND);
  const cells = [head(''), ...band.map(head)];
  Object.keys(rows).filter((k) => band.some((st) => rows[k](st))).forEach((k) => { cells.push(rowc(k)); band.forEach((st) => cells.push(rows[k](st) || cell({ mh: '56px' }))); });
  grids.push({ cols: `88px repeat(${band.length},400px)`, cells });
}

const fields = { w: '1384px', grids, rcols: 'repeat(4,1fr)', rules: [
  { t: 'Types', items: ['app-input — a single-line value: a site for the lists, a group name. Enter or “+” adds it.', 'search — the server filter, filters as you type, “×” clears. A surface2 fill with no ring (hover — surface3, focused — an fg ring and the focus ring), radius 8. Phone — 40; desktop — 32; compact — 32 on the phone too, in a toolbar where every control in the row is one height.', 'rename — a device, server or provider name: ✓ saves, × or Esc cancels, blur saves; the keyboard’s Done saves, Back cancels.', 'rename · phone — × and ✓ sit outside the field: F1 icon-btn 32 with a 16 glyph and a 48 hit zone — × ghost, ✓ on an accent-bg-green plate in accent-green — 16 from each other and from the field, so the zones meet and do not cover the field. The field takes the rest of the row; in a list row rename takes the whole row: ⋮, ping and the chevron leave, the server flag stays (K10, K11) — the field is 238 of 334, 210 for a server. A row of 56 holds the 48 zone; with the keyboard the sheet scrolls the row above it.', 'code — a 2FA recovery code: one field, not cells. Sign-in codes (16 digits) and 2FA (6 digits), one cell per digit, are a separate type, F15.', 'config — pasting a config or a subscription link (the app, add-config-stepper): multiline, grows in 20px lines for as long as the value needs, and does not collapse in height. In the stepper it is the config editor (K7): line numbers, highlight and vertical scroll at the container’s limit — see “Config editor”. Wrap after / . : , and a space; “://” does not break, nor a hyphenated piece up to 20 characters, nor an IP address (v4 and v6) or a CIDR: “10.8.0.2/32” wraps only after /. A value that was read has the ordinary strong-muted ring; an http link warns “insecure http link”, and Add stays available; a link that could not be read errors “This link could not be read”. config · one line — only for a short value that fits the field’s width whole in all six locales, for example the DNS address “tls://1.1.1.1”; it never has an ellipsis (see “Width and wrap”).'] },
  { t: 'States', items: ['default — a 1px strong-muted ring, placeholder muted-fg.', 'A ring has a hue only for warning and error. A coloured ring for focus or a checked value is too loud and does not read for a colour-vision deficiency.', 'hover — an fg ring. focused — a 1px fg ring + a 2px focus ring (strong-muted), offset 2: a double neutral ring with a gap, distinct from hover (one fg ring) and from a warning or error tone.', 'filled — a strong-muted ring on every type, and on a checked config and code value too; no text under the field.', 'warning — an accent-yellow ring, warning-fg text under the field: an http link in config, the character limit in rename, a site already in another list in app-input (“Already in another list”). A warning, not a block — the action stays available.', 'error — a danger ring, the error text under the field in danger, gone as you type.', 'disabled — 0.4, input blocked.'] },
  { t: 'Width and wrap', items: ['A field never scrolls sideways and never cuts a value. A multiline field grows; the only one that may scroll, and only vertically, is the config editor (K7), and only once its container (sheet, drawer, dialog) has reached its maximum height. A URL, a link, a DNS address, a rule, a key — anything the user types or must check by eye — is visible whole: that field is multiline and grows in lines of 20. Wrap is at a token edge (/ . : , space), not mid-word.', 'An IP address is one token: IPv4, IPv6 and a CIDR (“10.8.0.2/32”, “2606:4700::1111/128”) do not break, and wrap only after /. A domain breaks after a dot, even with digits around it.', 'A token longer than the line — a key of 44 characters, for example — wraps by character and is not cut.', 'An ellipsis is only on search and on a name in a list row; a value field never gets one.', 'Text width follows what the field holds, not its type, and is no less than that: a URL, an address, a rule, a site in app-input — 400 on desktop, the whole column on the phone (334); code — the inside of the popup card, 304 (F15); a name (rename, a group name in app-input) — 200; search — 200. If it does not fit, the field takes its own row and buttons and selects move under it, and do not squeeze it.', 'Beside a field in a row — no more than one icon-btn 32. The rest goes on the next row or into the screen header.', 'One line (config · one line) — only for a value that fits the field’s width whole in all six locales.', 'Every field whose value is checked has its own message line; a field with no room for an error is not drawn.', 'A placeholder fits the field’s width in Cyrillic. The exception is a placeholder that is itself an address: the built-in geo-file address in K17, when none of the user’s own is set, sits in the empty config field in muted-fg, the same code 14/20, and wraps on tokens like a value — the field grows in lines of 20 and cuts nothing.'] },
  { t: 'Input', items: ['One field, one style: placeholder and value at one size. app-input, search, rename — body 14/20, Fira Sans; code and config — code 14/20, JetBrains Mono, the placeholder too.', 'Status is not written inside the field: no badge, no mark, no status icon. The ring carries the tone, the line under the field carries the words.', 'The line under the field is always reserved — a gap of 4 and one body-s 12/16 line, Fira Sans 400; empty when there is nothing to say, so a message that appears moves nothing below. So for app-input, rename, code, config and code field F15; search has no line.', 'A message is one body-s 12/16 line. The budget is counted on the field’s own width, not the container’s: Fira Sans 12, Cyrillic 6.087 px a character (Latin 5.269), rounded down to a multiple of 4; a field of 328 is 52 characters, 358 is 56, 504 is 80. Localised messages are written to the budget; an error is not cut.', 'Height 32 (search: phone 40, desktop and compact 32), radius 8 on all of them, search too, icons 16; ✓ and × in rename are buttons 24 with a 12 icon; the clear × in search is a 12 icon in a 24 zone. config — padding 6 12: one line is 32, each next +20 — 52, 72 and on, for as long as the value needs.', 'An error is shown after blur or submit, not on every character.', 'A character limit shows a counter at the bottom right from 80% of the limit; at the limit it is a warning: an accent-yellow ring, the counter in warning-fg, and further input is not accepted.', 'Codes of 16 and 6 digits are not F2: they are code field F15.'] },
  { t: 'Config editor', items: ['The config field in add-config-stepper (K7). It grows with its content until the container — a sheet on the phone, a drawer or a dialog on desktop — reaches its maximum height; after that it scrolls inside, vertically only, with a thin thumb: 4 wide, divider, radius full, 4 off the ring. It does not collapse in height and does not expand under the pointer. It does not shrink below three lines — then the container’s body scrolls. With the keyboard on the phone the sheet is shorter, and the field hits its limit sooner.', 'Line numbers — when the value is more than one line: a column on the left, code-s muted-fg, aligned right, as wide as the longest number, 12 from the text. A line wrapped by width gets no new number: the continuation sits under the text, not under the column. A single link has no column.', 'Highlight — WireGuard / AmneziaWG INI, mihomo YAML, xray JSON. A link and unknown text are not highlighted. A kind’s colour is a --syntax-* variable, declared per [data-theme] beside the tokens, like --on-danger: derived from the tokens, not a new token.', 'Dark: sections ([Interface], [Peer]; in YAML a top-level key with no value — proxies:, rules:) — accent-blue; keys — fg; = : , and brackets — muted-fg; strings and values — accent-green; numbers, true / false / null — accent-yellow; comments — muted-fg. No italic: JetBrains Mono on these pages has only the roman cut.', 'Light: no accent reaches 4.5:1 on bg (Light Neutral: accent-blue 3.0, accent-green 2.7, accent-yellow 1.8), so the highlight uses darker shades of the same colours: sections rgb(0,105,165), strings rgb(22,121,48), numbers rgb(150,90,0) — each above 5:1 on every light bg and surface; keys — fg, punctuation and comments — muted-fg (5.3:1).', 'Above 2000 lines or 64 KB there is no highlight: the value is plain text, whole, with no message about it. Line numbers stay.', 'Folding — only for highlighted JSON and YAML; INI and plain text do not fold. A line that opens an object or an array (in JSON a { or [ whose closing bracket is below; in YAML a key with an indented block or list under it, and a list item with its fields indented under it: “- name: spellbox-ams” above “type:”, “server:”) gets a 12 muted-fg chevron in the number column, 4 from the number: keyboard_arrow_down — open, arrow_forward_ios — folded. Other lines leave the chevron’s place empty, so the numbers stay aligned. A folded line ends in a muted “…”, and in JSON the closing bracket is on the same line (“"outbounds": [ … ]”); hidden lines have no numbers of their own, and the numbers skip them: the next visible line keeps its real number.'] } ] };

UIKIT.cards.F2 = () => <GridCard {...fields} />;
