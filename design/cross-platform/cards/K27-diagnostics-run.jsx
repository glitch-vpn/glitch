// Area: link | K27 · Diagnostics, step 2: the progress, the head and a server's row — waiting, checking, done, failed — and the
// run's list. Its rules: K27-diagnostics-run.rules.md.

// ── K27: step 2, the run ──

// The columns right of the server: ping, connect — the time to the first check's response through the
// server, its handshake included — and checks passed; a state that is not a result takes all three, from
// their right edge.
const RESULT_COLUMNS = [
  { id: 'ping', label: 'Ping', width: 56 },
  { id: 'connect', label: 'Connect', width: 72 },
  { id: 'checks', label: 'Checks', width: 56 },
];
const RESULT_GAP = 12;
const STATE_SPAN = RESULT_COLUMNS.reduce((sum, c) => sum + c.width, 0) + RESULT_GAP * (RESULT_COLUMNS.length - 1);
const RESULT_ROW = 32;

const CELL = { flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'flex-end' };

// A number in code-s with «ms» in muted-fg, as K8 writes the ping.
function Millis({ ms }) {
  return (
    <span style={{ ...T.codeS, color: 'var(--fg)', whiteSpace: 'nowrap' }}>
      {ms}
      <span style={{ color: 'var(--muted-fg)' }}>ms</span>
    </span>
  );
}

// «6/6»: every check passed in accent-green, some in accent-yellow.
function ChecksPassed({ passed, total }) {
  return <span style={{ ...T.codeS, color: passed === total ? 'var(--accent-green-fg)' : 'var(--warning-fg)', whiteSpace: 'nowrap' }}>{`${passed}/${total}`}</span>;
}

// One server of the run, 32, padding 0 12, radius 12, no ring: flag 16, the name in body, then its state.
// state: waiting — «Waiting» body-s muted-fg; checking — the F1 loader; done — ping (K8), connect time and
// checks passed in code-s, each in its column; failed — the failure in the app's words
// (diagnostics.failure.*, a timeout addConfig.failure.timeout), body-s danger.
function DiagnosticServerRow({ flag = 'nl', name, state = 'waiting', ping, connect, passed, total = CHECK_ADDRESSES.length, failure }) {
  let result;
  if (state === 'done') {
    result = (
      <>
        <span style={{ ...CELL, width: RESULT_COLUMNS[0].width }}><Ping ms={ping} /></span>
        <span style={{ ...CELL, width: RESULT_COLUMNS[1].width }}><Millis ms={connect} /></span>
        <span style={{ ...CELL, width: RESULT_COLUMNS[2].width }}><ChecksPassed passed={passed} total={total} /></span>
      </>
    );
  } else {
    const word = {
      waiting: <span style={{ ...SUPPORT_MUTED, ...SUPPORT_ONE_LINE }}>Waiting</span>,
      checking: <Loader />,
      failed: <span style={{ ...T.bodyS, color: 'var(--danger-fg)', ...SUPPORT_ONE_LINE }}>{failure}</span>,
    }[state];
    result = <span style={{ ...CELL, width: STATE_SPAN, minWidth: 0 }}>{word}</span>;
  }
  return (
    <div data-state={state} style={{ height: RESULT_ROW, boxSizing: 'border-box', padding: '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: RESULT_GAP, minWidth: 0, flexShrink: 0 }}>
      <span style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: 8 }}>
        <Flag code={flag} />
        <span style={{ ...T.body, color: 'var(--fg)', ...SUPPORT_ONE_LINE }}>{name}</span>
      </span>
      {result}
    </div>
  );
}

// The head over the rows: 24, overline muted-fg, a border line under it, the rows' padding and columns.
function DiagnosticsListHead() {
  const head = { ...T.overline, color: 'var(--muted-fg)', whiteSpace: 'nowrap' };
  return (
    <div style={{ height: 24, boxSizing: 'border-box', padding: '0 12px', display: 'flex', alignItems: 'center', gap: RESULT_GAP, boxShadow: 'inset 0 -1px 0 0 var(--border)', flexShrink: 0 }}>
      <span style={{ ...head, flex: 1, minWidth: 0 }}>Server</span>
      {RESULT_COLUMNS.map((c) => (
        <span key={c.id} style={{ ...head, width: c.width, flexShrink: 0, textAlign: 'right' }}>{c.label}</span>
      ))}
    </div>
  );
}

// The count in the locales the line's width is checked in (diagnostics.progress, lib/i18n/{en,ru}.i18n.json).
const PROGRESS_WORDS = {
  en: (done, total) => `${done} of ${total} servers`,
  ru: (done, total) => `${done} из ${total} серверов`,
};

// «12 of 30 servers», body-s muted-fg, and at the line's right end the time left as K24 writes it, «1:20 left»
// (TimeLeft, without the recording's dot): the step indicator above is the only bar. `left` is absent until the first
// estimate. Where the two do not fit one line, 12 apart, the time goes under the count, at the left.
function DiagnosticsProgress({ done, total, left, lang = 'en' }) {
  return (
    <div style={{ ...T.bodyS, display: 'flex', flexWrap: 'wrap', alignItems: 'baseline', justifyContent: 'space-between', columnGap: 12, flexShrink: 0, minWidth: 0 }}>
      <span style={SUPPORT_MUTED}>{PROGRESS_WORDS[lang](done, total)}</span>
      {left && <TimeLeft time={left} lang={lang} />}
    </div>
  );
}

// The line at the system's text size 2: the same type at twice its size in the same column.
function ProgressAtDoubleText({ width, ...progress }) {
  return (
    <div style={{ zoom: 2, width: width / 2 }}>
      <DiagnosticsProgress {...progress} />
    </div>
  );
}

// The rows under their head; `height` fixes the list's own scroller (the phone's sheet), else it takes
// what its column leaves (the drawer). `follow` keeps the row being checked in view; a following list
// is a whole number of rows tall, so both its cuts fall between rows.
function DiagnosticsList({ rows, height, follow = false }) {
  const scroller = React.useRef(null);
  const [fitted, setFitted] = React.useState(null);
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!follow || height || !el) return;
    setFitted(Math.floor(el.clientHeight / RESULT_ROW) * RESULT_ROW);
  }, [follow, height]);
  const fixed = height ?? fitted ?? undefined;
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!follow || !el) return undefined;
    const apply = () => {
      const checking = rows.findIndex((r) => r.state === 'checking');
      const wanted = (checking + 3) * RESULT_ROW - el.clientHeight;
      el.scrollTop = Math.max(0, Math.ceil(wanted / RESULT_ROW) * RESULT_ROW);
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  }, [follow, rows, fixed]);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', minHeight: 0, flex: height ? 'none' : '1 1 0' }}>
      <DiagnosticsListHead />
      <div ref={scroller} style={{ height: fixed, flex: fixed ? 'none' : '1 1 0', minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
        {rows.map((r, i) => (
          <DiagnosticServerRow key={i} {...r} />
        ))}
      </div>
    </div>
  );
}

const SAMPLE_ROWS = {
  waiting: { flag: 'us', name: 'New York 2', state: 'waiting' },
  checking: { flag: 'fi', name: 'Helsinki 3', state: 'checking' },
  done: { flag: 'nl', name: 'Amsterdam 1', state: 'done', ping: 87, connect: 412, passed: 6 },
  partial: { flag: 'de', name: 'Frankfurt 2', state: 'done', ping: 320, connect: 790, passed: 4 },
  slow: { flag: 'gb', name: 'London 4', state: 'done', ping: 1200, connect: 2610, passed: 6 },
  failed: { flag: 'tr', name: 'Istanbul 1', state: 'failed', failure: 'TLS handshake failed' },
};
const ROW_CAPTION = { waiting: 'waiting', checking: 'being checked', done: 'ready', partial: 'some checks', slow: 'a high ping', failed: 'did not connect' };
const PROGRESS_SAMPLES = [
  ['before the estimate', { done: 0, total: 30 }],
  ['progress', { done: 12, total: 30, left: '1:20' }],
  ['progress · Russian', { done: 12, total: 30, left: '1:20', lang: 'ru' }],
];

XP.specs.K27 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={[`row · drawer ${DRAWER_INNER}`, `row · sheet ${SHEET_INNER}`]}
        labelWidth={120}
        rows={[
          { label: 'header', cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticsListHead />, 12), supportStage(SHEET_INNER + 24, <DiagnosticsListHead />, 12)] },
          ...Object.keys(SAMPLE_ROWS).map((k) => ({
            label: ROW_CAPTION[k],
            cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticServerRow {...SAMPLE_ROWS[k]} />, 12), supportStage(SHEET_INNER + 24, <DiagnosticServerRow {...SAMPLE_ROWS[k]} />, 12)],
          })),
          ...PROGRESS_SAMPLES.map(([label, progress]) => ({
            label,
            cells: [desktopSupportStage(DRAWER_INNER + 24, <DiagnosticsProgress {...progress} />, 12), supportStage(SHEET_INNER + 24, <DiagnosticsProgress {...progress} />, 12)],
          })),
          ...PROGRESS_SAMPLES.slice(1).map(([label, progress]) => ({
            label: `${label} · text ×2`,
            cells: [null, supportStage(SHEET_INNER + 24, <ProgressAtDoubleText width={SHEET_INNER} {...progress} />, 12)],
          })),
        ]}
      />
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K27-diagnostics-run.rules.md')} />
  </Spec>
);

Object.assign(window, {
  RESULT_ROW,
  DiagnosticServerRow,
  DiagnosticsListHead,
  DiagnosticsProgress,
  DiagnosticsList,
});
