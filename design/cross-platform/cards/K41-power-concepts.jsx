// Area: shell | K41 · The power button, six looks side by side for the person to choose from (B-0579): each in its four
// states with K9's status under it, on the phone, on the TV in focus and not, and on the desktop. The looks are
// K41-power-looks.jsx; the rules and each look's pitch, motion and cost: K41-power-concepts.rules.md.

const PC_RULES = 'cards/K41-power-concepts.rules.md';
const PC_IDS = ['A', 'B', 'C', 'D', 'E', 'F'];
const PC_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const PC_STATE_NAMES = ['idle', 'connecting', 'connected', 'error'];

// The rules' columns: one per look (its title is the look's letter and name), and the card's own after them.
const pcColumns = () => rulesFrom(PC_RULES);
const pcConceptColumn = (id) => pcColumns().find((column) => column.t.startsWith(`${id} · `));
const pcCardColumns = () => pcColumns().filter((column) => !/^[A-F] · /.test(column.t));

const pcCell = (node, platform, padding = '8px 16px') => (
  <Stage platform={platform} padding={padding}>
    {node}
  </Stage>
);

const pcWithStatus = (button, status, gap = 'var(--spacing-lg)') => (
  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap }}>
    {button}
    {status}
  </div>
);

const pcTvCell = (concept, state, focus) => (
  <TvZoom>
    <div style={{ width: TV_LEAD, padding: '0 0 12px', background: 'var(--bg)', borderRadius: 8 }}>
      {pcWithStatus(<PowerConcept concept={concept} state={state} size="medium" focus={focus} focusWidth={TV_FOCUS_PX} />, <TvHeroStatus state={state} />, 4)}
    </div>
  </TvZoom>
);

// The desktop's sample: simple's Home with a pointer over idle and the keyboard's focus on connected.
const pcDesktopCell = (concept, state) =>
  pcCell(
    pcWithStatus(
      <PowerConcept concept={concept} state={state} hover={state === 'disconnected'} focus={state === 'connected'} />,
      <ConnectionStatus state={state} />,
    ),
    'desktop',
  );

// A look's head: its letter and name, then its pitch, what stands at rest, what moves and what it costs.
function PcHead({ id }) {
  const column = pcConceptColumn(id);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, maxWidth: 1080 }}>
      <span style={{ ...T.headline, color: 'var(--fg)' }}>{column.t}</span>
      {column.items.map((item, i) => (
        <span key={i} style={{ font: "400 13px/1.5 'Fira Sans', sans-serif", color: i ? 'var(--muted-fg)' : 'var(--strong-muted)' }}>
          {item}
        </span>
      ))}
    </div>
  );
}

// One look whole: its head and its grid. The question page's contact sheet is this alone, in a theme.
function PowerConceptSection({ id }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
      <PcHead id={id} />
      <SpecGrid
        columns={PC_STATE_NAMES}
        labelWidth={128}
        align="start"
        gap="16px 24px"
        rows={[
          { label: 'телефон · 160, статус K9', cells: PC_STATES.map((s) => pcCell(pcWithStatus(<PowerConcept concept={id} state={s} />, <ConnectionStatus layout="mobile" state={s} />))) },
          { label: 'TV · 112 × 1.25, в фокусе', cells: PC_STATES.map((s) => pcTvCell(id, s, true)) },
          { label: 'TV · без фокуса', cells: PC_STATES.map((s) => pcTvCell(id, s, false)) },
          { label: 'desktop simple · курсор на idle, фокус клавиатуры на connected', cells: PC_STATES.map((s) => pcDesktopCell(id, s)) },
        ]}
      />
    </div>
  );
}

// The six looks side by side in the four states, on the phone: the first thing the person compares.
function PowerConceptOverview() {
  return (
    <SpecGrid
      columns={PC_IDS.map((id) => pcConceptColumn(id).t)}
      labelWidth={96}
      align="start"
      gap="12px 16px"
      rows={PC_STATES.map((state, i) => ({
        label: PC_STATE_NAMES[i],
        cells: PC_IDS.map((id) => pcCell(<PowerConcept concept={id} state={state} />, undefined, '8px 12px')),
      }))}
    />
  );
}

XP.specs.K41 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Кнопка питания — шесть вариантов рядом, на телефоне</span>
    <PowerConceptOverview />
    {PC_IDS.map((id) => (
      <div key={id} style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
        <PowerConceptSection id={id} />
      </div>
    ))}
    <SpecRules columns={3} rules={pcCardColumns()} />
  </Spec>
);

Object.assign(window, {
  PowerConceptOverview,
  PowerConceptSection,
});
