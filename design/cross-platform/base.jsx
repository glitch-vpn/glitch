// Area: shared | Cross-platform app — shared foundation for the kit and screen files.
// Colours are the page's theme variables, named exactly as Figma's GlitchTheme collection
// (var(--surface2), var(--accent-green)…), so every frame follows the theme switch.
// Each script publishes its components on window.
// Pages draw cards and frames through XpSpec and XpScreen.

const XP = window.XP || (window.XP = { specs: {}, screens: {}, flows: {} });

const ART_DIR = './cross-platform/art/';

// The app's own icon font, GlitchIcons (glitch-icons.js): `size` is the artwork's longest side, and
// the element's box is size × size. A name the font lacks falls back to Material Symbols and is
// marked data-missing.
function Icon({ name, size = 16, color, style }) {
  return <glitch-icon name={name} size={String(size)} aria-hidden="true" style={{ color: color || 'inherit', ...style }} />;
}

const FONT = {
  tektur: "'Tektur', sans-serif",
  fira: "'Fira Sans', sans-serif",
  mono: "'JetBrains Mono', monospace",
};

const type = (fontFamily, fontWeight, fontSize, lineHeight, tracking = 0) => ({
  fontFamily,
  fontWeight,
  fontSize,
  lineHeight: `${lineHeight}px`,
  letterSpacing: tracking ? `${+(fontSize * tracking).toFixed(2)}px` : 0,
});

// The one type scale of the UI-kit, shared by the app and the extension. Tracking is a fraction of
// the size (+8 % → 0.08). `display` is a screen's title; `rowTitle` is the title of a row in a list or a
// settings group, in Fira Sans: Tektur stays on buttons, tabs and titles.
const T = {
  display: type(FONT.tektur, 500, 20, 28),
  headline: type(FONT.tektur, 400, 20, 28),
  title: type(FONT.tektur, 400, 16, 24),
  label: type(FONT.tektur, 500, 14, 20),
  rowTitle: type(FONT.fira, 500, 14, 20),
  labelS: type(FONT.tektur, 500, 12, 16),
  overline: { ...type(FONT.tektur, 500, 12, 16, 0.08), textTransform: 'uppercase' },
  body: type(FONT.fira, 400, 14, 20),
  bodyS: type(FONT.fira, 400, 12, 16),
  code: type(FONT.mono, 400, 14, 20, 0.03),
  codeS: type(FONT.mono, 400, 12, 16),
  micro: type(FONT.fira, 500, 10, 12),
};

// ── Spec-card helpers: every K-card is built from these so all cards read alike ──

const SPEC_HEAD = { font: "500 10px/1 'JetBrains Mono', monospace", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' };
const SPEC_ROW = { font: "500 11px/1.3 'JetBrains Mono', monospace", color: 'var(--fg)' };
const SPEC_CAPTION = { font: "400 10px/1.3 'JetBrains Mono', monospace", color: 'var(--muted-fg)' };

function Spec({ children, width }) {
  return <div style={{ display: 'flex', flexDirection: 'column', gap: 16, width, color: 'var(--fg)', fontFamily: FONT.tektur }}>{children}</div>;
}

// columns: header labels; rows: [{ label, cells: [node…] }]. A cell may be null for "no such state".
function SpecGrid({ columns, rows, labelWidth = 112, colWidth = 'max-content', align = 'center', gap = '12px 16px' }) {
  const template = `${labelWidth}px ${columns.map(() => (typeof colWidth === 'number' ? `${colWidth}px` : colWidth)).join(' ')}`;
  return (
    <div style={{ display: 'grid', gridTemplateColumns: template, gap, alignItems: align }}>
      <span />
      {columns.map((c) => (
        <span key={c} style={SPEC_HEAD}>{c}</span>
      ))}
      {rows.map((r, ri) => (
        <React.Fragment key={ri}>
          <span style={SPEC_ROW}>{r.label}</span>
          {r.cells.map((cell, ci) => (
            <div key={ci} style={{ minWidth: 0 }}>{cell == null ? <span style={SPEC_CAPTION}>—</span> : cell}</div>
          ))}
        </React.Fragment>
      ))}
    </div>
  );
}

// A labelled specimen: the element, and a mono caption under it.
function Specimen({ caption, children, gap = 8 }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap, alignItems: 'flex-start' }}>
      {children}
      {caption && <span style={SPEC_CAPTION}>{caption}</span>}
    </div>
  );
}

// rules: [{ t: 'Heading', items: ['…'] }]
// The rules take the width the specimens give the card (at least 640) instead of widening it:
// unwrapped paragraphs would otherwise make the card as wide as its longest sentence.
function SpecRules({ rules, columns = rules.length }) {
  return (
    <div style={{ width: 0, minWidth: 'max(100%, 640px)', display: 'grid', gridTemplateColumns: `repeat(${columns}, minmax(0, 1fr))`, gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      {rules.map((r) => (
        <div key={r.t} style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <span style={SPEC_HEAD}>{r.t}</span>
          {r.items.map((item, i) => (
            <span key={i} style={{ font: "400 12px/1.5 'Fira Sans', sans-serif", color: 'var(--strong-muted)' }}>{item}</span>
          ))}
        </div>
      ))}
    </div>
  );
}

// A card's rules are Markdown beside its file (`cards/<file>.rules.md`), read once as the page draws the card:
// `## ` opens a column, `- ` an item, a line indented by two spaces goes on with the item, and any other line —
// the `# ` title — is for the reader. A file the page cannot read shows as a column naming it.
const RULES = {};

function rulesFrom(file) {
  if (!RULES[file]) {
    const columns = [];
    try {
      const request = new XMLHttpRequest();
      request.open('GET', './cross-platform/' + file, false);
      request.overrideMimeType('text/plain; charset=utf-8');
      request.send();
      for (const line of request.responseText.replace(/\r\n/g, '\n').split('\n')) {
        const column = columns[columns.length - 1];
        if (line.startsWith('## ')) columns.push({ t: line.slice(3), items: [] });
        else if (line.startsWith('- ') && column) column.items.push(line.slice(2));
        else if (line.startsWith('  ') && column && column.items.length) column.items[column.items.length - 1] += ' ' + line.slice(2);
      }
    } catch (error) {
      columns.length = 0;
    }
    RULES[file] = columns.length ? columns : [{ t: 'rules not read', items: [file] }];
  }
  return RULES[file];
}

function Missing({ what }) {
  return (
    <div style={{ padding: 16, font: "400 12px/1.4 'JetBrains Mono', monospace", color: 'var(--danger-fg)' }}>
      {what} — not built yet
    </div>
  );
}

// Keyed by theme: <glitch-art> reads its colour token once, so a theme switch remounts the subtree.
function XpSpec({ spec, theme }) {
  const render = XP.specs[spec];
  return <React.Fragment key={theme}>{render ? render() : <Missing what={spec} />}</React.Fragment>;
}

// A frame's platform from its id — the second letter: S simple and P advanced are the desktop, M the phone.
// The desktop scope switches the per-platform metrics of the page's token block (controls 32, icon-btn 28,
// cards radius 8); the phone keeps the defaults.
const platformOf = (screen) => (/^[A-Z][SP]\d/.test(screen) ? 'desktop' : 'phone');

// A frame is drawn with `{ theme }`, the theme it stands in, for a frame whose content names the theme in force (the
// App theme row: NM51–NM60, NM83–NM86, TB11, NS17, NS18, NS21, NP37).
function XpScreen({ screen, theme }) {
  const render = XP.screens[screen];
  return (
    <div key={theme} data-platform={platformOf(screen)} style={{ position: 'absolute', inset: 0, overflow: 'hidden', background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur }}>
      {render ? render({ theme }) : <Missing what={screen} />}
    </div>
  );
}

Object.assign(window, {
  XP,
  ART_DIR,
  Icon,
  FONT,
  T,
  Spec,
  SpecGrid,
  Specimen,
  SpecRules,
  rulesFrom,
  SPEC_HEAD,
  SPEC_ROW,
  SPEC_CAPTION,
  XpSpec,
  XpScreen,
});
