// Area: shared | F19 · The settings group: the block, a row, the value row and the facts row — the replica of the UI-kit's F19.

// ── F19 ──

const GROUP_INSET = 12;

const GROUP_ROW_LOOK = {
  calm: {},
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  focus: { outline: 'var(--focus-width, 2px) solid var(--focus)', outlineOffset: -2 },
  disabled: { opacity: 0.4 },
  found: { background: 'var(--accent-bg-blue)' },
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
// focus | disabled | found; hover and pressed only on a row that navigates or acts; found the row another place's
// action led to (K50), accent-bg-blue for 2 s, then fading over 400 ms. `danger` paints the icon and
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

Object.assign(window, {
  SettingsGroup,
  SettingsGroupRow,
  SettingsGroupValueRow,
  SettingsGroupFactsRow,
});
