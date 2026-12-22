// Area: info | K23 · Logs: the level, the toolbar, the table and its row, the phone's two-line row. Its rules: K23-logs.rules.md.

// ── K23: logs ──

// setLogsVerbosity: Off −1 (the default), Errors 0, Info 1 (with warnings), Debug 2.
const LOG_LEVELS = [
  { id: 'off', label: 'Off' },
  { id: 'errors', label: 'Errors' },
  { id: 'info', label: 'Info' },
  { id: 'debug', label: 'Debug' },
];

const LEVEL_COLOR = {
  error: 'var(--danger-fg)',
  warning: 'var(--warning-fg)',
  info: 'var(--accent-blue-fg)',
  debug: 'var(--strong-muted)',
};

// K14's segmented control, one colour: the selected level is the picked green. It stands at the toolbar's
// control height, 32 on both platforms.
function LogLevelSegmented({ selected = 'off', fill = false }) {
  return <Segmented options={LOG_LEVELS} selected={selected} itemWidth={64} fill={fill} height={TOOLBAR_CONTROL} style={{ alignSelf: 'center', flex: fill ? '1 1 0' : undefined }} />;
}

// The Logs toolbar: «Log level» in label muted-fg and the level, the search, the stream actions. The phone
// puts the level on its own line over the search, which has its line to itself; the stream actions are in
// the screen's header (PhoneStreamActions).
function LogsToolbar({ level = 'info', paused = false, query, phone = false }) {
  const levelLine = (
    <>
      <span style={{ ...T.label, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>Log level</span>
      <LogLevelSegmented selected={level} fill={phone} />
    </>
  );
  const search = <ToolbarSearch placeholder="Search logs" value={query} />;
  if (phone) {
    return (
      <ToolbarStrip phone>
        <ToolbarLine>{levelLine}</ToolbarLine>
        <ToolbarLine>{search}</ToolbarLine>
      </ToolbarStrip>
    );
  }
  return (
    <ToolbarStrip>
      {levelLine}
      {search}
      <StreamActions paused={paused} />
    </ToolbarStrip>
  );
}

// Time 88, Level 56, Component 136, Message the rest. `component` false (LogRow's `withComponent`) leaves the
// Component column out, as the TV does (K35, TV32): the message keeps the width, and the component still leaves
// with Send.
const logTemplate = (component = true) => (component ? '88px 56px 136px minmax(0, 1fr)' : '88px 56px minmax(0, 1fr)');
const LOG_GAP = 24;

function LogsTableHead({ component = true }) {
  const columns = component ? ['Time', 'Level', 'Component', 'Message'] : ['Time', 'Level', 'Message'];
  return <TableHeadLine columns={columns} gap={LOG_GAP} template={logTemplate(component)} />;
}

// A log line: 32, padding 0 8, radius 12, code-s on one line each, cut with an ellipsis: the time in
// muted-fg, the level as the core writes it in its colour, the component in strong-muted, the message in fg.
function LogRow({ time, level, component, message, state = 'default', withComponent = true }) {
  return (
    <div style={{ height: 32, boxSizing: 'border-box', padding: `0 ${RECORD_PAD}`, borderRadius: 12, display: 'grid', gridTemplateColumns: logTemplate(withComponent), gap: LOG_GAP, alignItems: 'center', flexShrink: 0, ...RECORD_LOOK[state] }}>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...INFO_ONE_LINE }}>{time}</span>
      <span style={{ ...T.codeS, color: LEVEL_COLOR[level], ...INFO_ONE_LINE }}>{level}</span>
      {withComponent && <span style={{ ...T.codeS, color: 'var(--strong-muted)', ...INFO_ONE_LINE }}>{component}</span>}
      <span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{message}</span>
    </div>
  );
}

function LogsTable({ rows = SAMPLE_LOGS, selected = null, hover = null }) {
  return (
    <RecordTable head={<LogsTableHead />}>
      {rows.map((r, i) => (
        <LogRow key={i} {...r} state={rowState(i, selected, hover)} />
      ))}
    </RecordTable>
  );
}

// The phone's log line: the time in muted-fg and the level in its colour over the message in fg.
function PhoneLogRow({ time, level, message, state = 'default' }) {
  return (
    <PhoneRecord
      state={state}
      top={
        <>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{time}</span>
          <span style={{ ...T.codeS, color: LEVEL_COLOR[level], whiteSpace: 'nowrap' }}>{level}</span>
        </>
      }
      bottom={<span style={{ ...INFO_CODE, ...INFO_ONE_LINE }}>{message}</span>}
    />
  );
}

// The four levels side by side for the card; debug appears only at Debug.
const LEVEL_SAMPLES = [
  SAMPLE_LOGS[4],
  { time: '12:47:05.949', level: 'debug', component: 'proxy/socks', message: 'send packet to udp:1.1.1.1:53 with 32 bytes' },
  SAMPLE_LOGS[7],
  SAMPLE_LOGS[10],
];

XP.specs.K23 = () => (
  <Spec>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="the advanced logs toolbar — 48, controls 32, level Info, pause, Clear, Share">
        <Stage platform="desktop" width={ADVANCED_BODY}><LogsToolbar /></Stage>
      </Specimen>
      <Specimen caption="the toolbar — level Off (the default), the search filled, the stream paused">
        <Stage platform="desktop" width={ADVANCED_BODY}><LogsToolbar level="off" paused query="api2.cursor" /></Stage>
      </Specimen>
      <Specimen caption="the table — a row calm, hover, selected; the four levels in their colours">
        {tableStage(ADVANCED_BODY, 8 + 24 + 8 + 32 * 6 + 8, <LogsTable rows={[SAMPLE_LOGS[1], SAMPLE_LOGS[2], ...LEVEL_SAMPLES]} hover={1} selected={2} />)}
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="phone — a header with pause, Clear and Share; a toolbar of two lines, the search on its own line, 358">
        <Stage width={INFO_PHONE_COLUMN + 32}>
          <ScreenHeader title="Logs" actions={<PhoneStreamActions />} />
          <LogsToolbar phone />
        </Stage>
      </Specimen>
      <Specimen caption="a phone row — calm, hover, selected, the levels">
        {infoPhoneStage(
          <PhoneRecordList>
            <PhoneLogRow {...SAMPLE_LOGS[1]} />
            <PhoneLogRow {...SAMPLE_LOGS[2]} state="hover" />
            {LEVEL_SAMPLES.map((r, i) => (
              <PhoneLogRow key={i} {...r} state={i === 3 ? 'selected' : 'default'} />
            ))}
          </PhoneRecordList>,
        )}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K23-logs.rules.md')} />
  </Spec>
);

Object.assign(window, {
  LOG_LEVELS,
  LEVEL_COLOR,
  LogLevelSegmented,
  LogsToolbar,
  LogsTableHead,
  LogRow,
  LogsTable,
  PhoneLogRow,
});
