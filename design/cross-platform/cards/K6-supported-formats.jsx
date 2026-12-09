// Area: add | K6 · Supported formats: the toggle's line and what stands at its right end, the formats by group, the link to the
// docs. App-unique and redesigned (Max: «reinvent it»). Its rules: K6-supported-formats.rules.md.

const DOCS_HOST = 'glitch-vpn.github.io/docs';

const FORMAT_GROUPS = [
  { label: 'Deep links', chips: ['incy://', 'happ://', 'glitch://'], color: 'var(--accent-blue-fg)' },
  { label: 'Server links', chips: ['vless://', 'hysteria2://', 'awg://'], color: 'var(--accent-blue-fg)' },
  { label: 'Config files', chips: ['[Interface] …', '{ "outbound" }'], color: 'var(--fg)' },
];

const FORMAT_OVERLINE = { ...T.overline, color: 'var(--muted-fg)' };
const FORMAT_CHIP = { ...T.codeS, padding: '4px 8px', borderRadius: 4, background: 'var(--surface2)', whiteSpace: 'nowrap' };

// UI-kit F1 link: body-s, accent-blue, underlined, in a 24 row with an outward arrow 12.
function DocsLink() {
  return (
    <div style={{ height: 24, display: 'inline-flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--accent-blue-fg)' }}>
      <span style={{ ...T.bodyS, whiteSpace: 'nowrap', textDecoration: 'underline', textUnderlineOffset: 3 }}>
        Read more on {DOCS_HOST}
      </span>
      <Icon name="arrow_outward" size={12} />
    </div>
  );
}

// The whole row is the button.
function FormatsToggle({ open }) {
  return (
    <div style={{ height: 24, display: 'inline-flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
      <span style={{ ...T.bodyS, whiteSpace: 'nowrap' }}>Supported formats</span>
      <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} />
    </div>
  );
}

// The toggle's line, and at its right end what the stepper puts there (`trailing`: K38's «Send to TV»).
function FormatsLine({ open, trailing }) {
  if (!trailing) return <FormatsToggle open={open} />;
  return (
    <div style={{ width: '100%', display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 'var(--spacing-sm)' }}>
      <FormatsToggle open={open} />
      {trailing}
    </div>
  );
}

// One layout for every width: the drawer's 504 body and the sheet's 358 column wrap the chips alike.
function SupportedFormats({ open = false, trailing }) {
  if (!open) return <FormatsLine open={false} trailing={trailing} />;
  return (
    <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start' }}>
      <FormatsLine open trailing={trailing} />
      <div
        style={{
          width: '100%',
          boxSizing: 'border-box',
          padding: 'var(--spacing-sm)',
          borderRadius: 'var(--round-card)',
          background: 'var(--bg)',
          display: 'flex',
          flexDirection: 'column',
          gap: 'var(--spacing-sm)',
          alignItems: 'flex-start',
        }}
      >
        {FORMAT_GROUPS.map((g) => (
          <div key={g.label} style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start' }}>
            <span style={FORMAT_OVERLINE}>{g.label}</span>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 'var(--spacing-2xs)' }}>
              {g.chips.map((c) => (
                <span key={c} style={{ ...FORMAT_CHIP, color: g.color }}>{c}</span>
              ))}
            </div>
          </div>
        ))}
        <DocsLink />
      </div>
    </div>
  );
}

XP.specs.K6 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start' }}>
      <Specimen caption="collapsed — a row of 24">
        <SupportedFormats />
      </Specimen>
      <Specimen caption="open — in the drawer, body 504">
        <div style={{ width: 504 }}><SupportedFormats open /></div>
      </Specimen>
      <Specimen caption="open — in the sheet, 390 − 32 = 358">
        <div style={{ width: 358 }}><SupportedFormats open /></div>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K6-supported-formats.rules.md')} />
  </Spec>
);

Object.assign(window, {
  SupportedFormats,
});
