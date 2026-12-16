// Area: settings | K14 · Interface: what a segmented switch becomes when its labels do not fit one row — even rows, then a
// column — for K14's plain switch and K16's outbound one, and K14's specimens of it. Its rules: K14-interface.rules.md,
// «Segments that do not fit».

// A type role at a text size: the font and its line grow, the paddings and the icons around it do not.
const atTextSize = (role, textSize) => ({ ...role, fontSize: role.fontSize * textSize, lineHeight: `${parseFloat(role.lineHeight) * textSize}px` });

// A box's height at a text size: the design height plus what its one line grew.
const grown = (height, line, textSize) => `calc(${typeof height === 'number' ? `${height}px` : height} + ${+(line * (textSize - 1)).toFixed(2)}px)`;

// The switch in rows or in a column. `form`: 'row' (one row of natural widths that fills the room), 'rows' (the first
// row takes ceil(n / 2) choices, the second the rest, the cells of a row equal) or 'column' (one choice a row, its label
// at the left, the chosen one with `check` 16 at the right). `look(option, on)` gives a segment's background and color;
// without it the segments are K14's picked green. `outbound` is K16's switch: label, padding 0 8 in rows, and a 1 px gap
// the ground shows through in place of the surface3 line. `press` and `focus` name a segment; the plain switch's ring
// is inside the segment, the outbound's outside it over the neighbours (K16).
function SegmentedForm({ form, options, selected, textSize = 1, height = 'var(--segment)', plate = false, outbound = false, look, press, focus, disabled = false }) {
  const role = outbound ? T.label : T.labelS;
  const line = parseFloat(role.lineHeight);
  const column = form === 'column';
  const first = form === 'row' ? options.length : column ? 1 : Math.ceil(options.length / 2);
  const rows = column ? options.map((option) => [option]) : [options.slice(0, first), options.slice(first)].filter((row) => row.length);
  const rowHeight = grown(column ? 'var(--control)' : height, line, textSize);
  const colours = look || ((option, on) => ({
    background: on ? PICKED.fill : option.id === press ? (plate ? 'var(--border)' : 'var(--surface3)') : 'transparent',
    color: on ? PICKED.text : 'var(--strong-muted)',
  }));
  const rule = outbound ? 'none' : '1px solid var(--surface3)';
  return (
    <div
      role="radiogroup"
      data-form={form}
      style={{ position: 'relative', width: '100%', borderRadius: 8, background: plate ? 'var(--surface2)' : undefined, opacity: disabled ? 0.4 : 1, display: 'flex', flexDirection: 'column', gap: outbound ? 1 : 0 }}
    >
      {rows.map((row, r) => (
        <div key={r} style={{ display: 'flex', gap: outbound && form !== 'row' ? 1 : 0, borderTop: r ? rule : 'none' }}>
          {row.map((option, c) => {
            const on = option.id === selected;
            const corner = (top, left) => (r === (top ? 0 : rows.length - 1) && c === (left ? 0 : row.length - 1) ? 8 : 0);
            return (
              <div
                key={option.id}
                role="radio"
                aria-checked={on}
                style={{
                  ...atTextSize(role, textSize),
                  ...colours(option, on),
                  flex: '1 1 0',
                  minWidth: 'max-content',
                  boxSizing: 'border-box',
                  minHeight: rowHeight,
                  padding: outbound && !column ? '0 8px' : '0 12px',
                  borderLeft: c && form !== 'row' ? rule : 'none',
                  borderRadius: `${corner(true, true)}px ${corner(true, false)}px ${corner(false, false)}px ${corner(false, true)}px`,
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: column ? 'space-between' : 'center',
                  gap: 12,
                  whiteSpace: 'nowrap',
                  position: 'relative',
                  zIndex: option.id === focus ? 1 : 0,
                  ...(option.id === focus ? (outbound ? { ...FOCUS_OUTLINE, boxShadow: '0 0 0 2px var(--bg)' } : { outline: '2px solid var(--focus)', outlineOffset: -2 }) : null),
                }}
              >
                <span>{option.label}</span>
                {column && on && <Icon name="check" size={16} />}
              </div>
            );
          })}
        </div>
      ))}
      {!plate && !outbound && <div style={{ position: 'absolute', inset: 0, borderRadius: 8, boxShadow: ring('var(--surface3)'), pointerEvents: 'none' }} />}
    </div>
  );
}

// A switch under its label at a text size: the label over it at the left, 8 apart.
function UnderLabel({ label, role = T.label, color = 'var(--muted-fg)', textSize, children }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: '100%' }}>
      <span style={{ ...atTextSize(role, textSize), color }}>{label}</span>
      {children}
    </div>
  );
}

// The copy is Russian and Turkish, the languages whose labels reach each form on a phone 360 wide.
const LEVELS_RU = [{ id: 'off', label: 'Выкл.' }, { id: 'errors', label: 'Error' }, { id: 'info', label: 'Info' }, { id: 'debug', label: 'Debug' }];
const INTERVAL_RU = [{ id: 'auto', label: 'Авто' }, { id: '1', label: '1 ч' }, { id: '4', label: '4 ч' }, { id: '12', label: '12 ч' }, { id: '24', label: '24 ч' }];
const INTERVAL_TR = [{ id: 'auto', label: 'Otomatik' }, { id: '1', label: '1 sa' }, { id: '4', label: '4 sa' }, { id: '12', label: '12 sa' }, { id: '24', label: '24 sa' }];
const MODE_RU = [{ id: 'proxy', label: 'Всё через VPN' }, { id: 'direct', label: 'Только выбранное' }];

function SegmentedFormSpecimens() {
  const level = (props) => <SegmentedForm options={LEVELS_RU} selected="info" {...props} />;
  const interval = (label, textSize, form, options) => (
    <div style={{ ...CARD, padding: 12 }}>
      <UnderLabel label={label} role={T.labelS} textSize={textSize}><SegmentedForm options={options} selected="4" form={form} textSize={textSize} plate /></UnderLabel>
    </div>
  );
  return (
    <React.Fragment>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="1.4, log level — the label above, still one row: 38.4">
          {stageFor(360, <UnderLabel label="Уровень" textSize={1.4}>{level({ form: 'row', textSize: 1.4 })}</UnderLabel>)}
        </Specimen>
        <Specimen caption="2.0, log level — even rows, 2 and 2: 97">
          {stageFor(360, <UnderLabel label="Уровень" textSize={2}>{level({ form: 'rows', textSize: 2 })}</UnderLabel>)}
        </Specimen>
        <Specimen caption="1.4, routing mode — two choices go straight to the column: 93.8">
          {stageFor(360, <SegmentedForm options={MODE_RU} selected="proxy" form="column" textSize={1.4} />)}
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Five choices on a plate · 1.4, Turkish — rows of 3 and 2: 77.8">
          {stageFor(360, interval('Aralık', 1.4, 'rows', INTERVAL_TR))}
        </Specimen>
        <Specimen caption="2.0, Russian — rows of 3 and 2: 97">
          {stageFor(360, interval('Интервал', 2, 'rows', INTERVAL_RU))}
        </Specimen>
        <Specimen caption="2.0, Turkish — «Otomatik» passes its cell, the column: 284">
          {stageFor(360, interval('Aralık', 2, 'column', INTERVAL_TR))}
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Rows · Error pressed">{stageFor(360, level({ form: 'rows', textSize: 1.4, press: 'errors' }))}</Specimen>
        <Specimen caption="Rows · Error focused, the ring inside its edge">{stageFor(360, level({ form: 'rows', textSize: 1.4, focus: 'errors' }))}</Specimen>
        <Specimen caption="Rows · disabled, 0.4">{stageFor(360, level({ form: 'rows', textSize: 1.4, disabled: true }))}</Specimen>
      </div>
      <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Column · Error pressed">{stageFor(360, level({ form: 'column', textSize: 1.4, press: 'errors' }))}</Specimen>
        <Specimen caption="Column · Off focused, the ring follows the track's corners">{stageFor(360, level({ form: 'column', textSize: 1.4, focus: 'off' }))}</Specimen>
        <Specimen caption="Column · disabled, 0.4">{stageFor(360, level({ form: 'column', textSize: 1.4, disabled: true }))}</Specimen>
      </div>
    </React.Fragment>
  );
}

Object.assign(window, { SegmentedForm, SegmentedFormSpecimens });
