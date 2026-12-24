// Area: shell | K9 · The cause under the state, on every Home: why there is no VPN and the one step that works from there, in the
// places K9 (Button), K42 (List), K5 (the table) and K33 (the TV, the tablet) keep for the server's name and what follows it. The
// words are data/connect-causes.js, the rules K9-status-cause.rules.md.

// A cause by its id, or a cause as an object where a frame's words are another language's. A TV has no step (`tv`).
const causeOf = (cause, tv = false) => {
  const known = typeof cause === 'string' ? CONNECT_CAUSES[cause] : cause;
  return known && tv ? { ...known, step: null } : known;
};

// The state's word beside a cause: with no network a session waits, in «Reconnecting»'s place.
const causeWord = (state, cause) => (cause && state === 'reconnecting' && causeOf(cause).waits) || undefined;

const CauseTitle = ({ cause, center = false, style }) => (
  <span style={{ ...T.headline, color: 'var(--fg)', minWidth: 0, textWrap: 'balance', textAlign: center ? 'center' : 'left', ...style }}>{cause.title}</span>
);

// The step: F1 primary, since it stands only where Connect cannot help.
const CauseStep = ({ cause, size }) => <BtnPrimary label={cause.step} size={size} />;

// The centred form, under the state's line: the title in the server's name's line, under it the step.
// `listed` drops a step that leads to servers the page already shows.
function CentredCause({ cause, gap = 8, listed = false }) {
  const step = cause.step && !(listed && cause.listed);
  return (
    <div role="status" style={{ maxWidth: '100%', minWidth: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap }}>
      <CauseTitle cause={cause} center />
      {step && <div style={{ paddingTop: 12 - gap }}><CauseStep cause={cause} /></div>}
    </div>
  );
}

// ── K9: the causes' specimens ──

const CAUSE_HEAD = ['wins', 'state', 'English', 'Russian', 'step', 'speaks for'];
const CAUSE_STATE = { device: 'Error', network: 'Waiting for network · Not connected', rest: 'Error' };

function CauseTable() {
  const words = { ...T.body, color: 'var(--fg)' };
  const quiet = { ...T.bodyS, color: 'var(--muted-fg)' };
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '168px 168px 224px 224px 160px minmax(0, 420px)', gap: '8px 24px', alignItems: 'start' }}>
      {CAUSE_HEAD.map((h) => <span key={h} style={SPEC_HEAD}>{h}</span>)}
      {Object.entries(CONNECT_CAUSES).map(([id, c], i, all) => (
        <React.Fragment key={id}>
          <span style={quiet}>{i === 0 || all[i - 1][1].on !== c.on ? CAUSE_ORDER[c.on] : ''}</span>
          <span style={quiet}>{CAUSE_STATE[c.on]}</span>
          <span style={words}>{c.title}</span>
          <span style={words}>{c.ru[0]}</span>
          <span style={words}>{c.step ? `${c.step} · ${c.ru[1]}` : c.on === 'network' ? 'none' : 'Connect'}</span>
          <span style={quiet}>{c.from}</span>
        </React.Fragment>
      ))}
    </div>
  );
}

const CAUSE_CELLS = [
  ['disconnected', 'offline'],
  ['reconnecting', 'offline'],
  ['error', 'permission'],
  ['error', 'server'],
  ['error', 'app'],
];

function CauseSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>The cause under the state (approved 2026-12-24, #1068): the title, then the step where another Connect does not help</span>
      <SpecGrid
        columns={CAUSE_CELLS.map(([state, cause]) => `${state} · ${cause}`)}
        labelWidth={96}
        align="start"
        gap="16px 24px"
        rows={[
          { label: 'desktop simple', cells: CAUSE_CELLS.map(([state, cause]) => <Stage platform="desktop" padding="16px 24px"><ConnectionStatus state={state} cause={cause} /></Stage>) },
          { label: 'mobile', cells: CAUSE_CELLS.map(([state, cause]) => <Stage padding="16px 24px"><ConnectionStatus layout="mobile" state={state} cause={cause} /></Stage>) },
          { label: 'TV', cells: CAUSE_CELLS.map(([state, cause]) => <TvZoom><div style={{ width: TV_LEAD, padding: '8px 0', background: 'var(--bg)', borderRadius: 8 }}><TvHeroStatus state={state} cause={cause} /></div></TvZoom>) },
        ]}
      />
      <span style={SPEC_HEAD}>Every cause, in the order they win; «Connect»: a press on Connect is the step</span>
      <CauseTable />
      <SpecRules columns={3} rules={rulesFrom('cards/K9-status-cause.rules.md')} />
    </>
  );
}

Object.assign(window, { causeOf, causeWord, CauseTitle, CauseStep, CentredCause, CauseSpecimens });
