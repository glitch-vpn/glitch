// TV76–TV80 · Android TV, the Routing Inspector's recording (B-0577): before the first recording, a recording that
// has just started, the stopped buffer, the screen found again after another app while the recording runs, and
// Info's row while it runs. The screen is TV36's (K35): the band with «Info» and Send, the outcome tabs, K24's rows
// of an Xray-Core session; the recording's pieces are K24's.

// The rows the screen's room shows under the tabs, whole: the list's end, where a filling recording keeps the view and a
// stopped buffer opens, so the newest row is the last one seen and nothing waits below it.
const TV_INSPECTOR_ROWS = 7;

// The band's action: Send, as on TV36; disabled before the first recording, with nothing to send.
function TvInspectorSend({ recording, focus = false }) {
  return <BtnSecondary label="Send" icon="send" state={recording === 'idle' ? 'disabled' : focus ? 'focus' : 'calm'} />;
}

// The recording on the tabs' line, at its end: the status, 12, Stop or Start recording — together, as on the
// desktop's toolbar and the phone's line, and on one centre line with K24's outcome tabs at the line's start. Not in
// the band: «Start recording» beside Send leaves the title no room, and over the list the time left is read with the
// rows it fills. → from the last tab reaches the button, ↑ from it the band's Send.
function TvRecordingControl({ recording, time, count, focus = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <RecordingStatus state={recording} time={time} count={count} />
      <RecordingButton state={recording} focus={focus} />
    </div>
  );
}

// The tabs' line and the list. Before the first recording the tabs are disabled and the empty state holds the room,
// Start recording in focus: the screen's one action.
function TvInspectorBody({ recording, time, count, rows = [], focus = null, tabFocus = null }) {
  const idle = recording === 'idle';
  const tabs = <OutcomeFilter selected="all" disabled={idle} />;
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative' }}>
      <div style={{ height: 32, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 24 }}>
        {tabFocus === null ? tabs : <TvSegmentFocus index={tabFocus} width={72}>{tabs}</TvSegmentFocus>}
        {!idle && <TvRecordingControl recording={recording} time={time} count={count} focus={focus === 'recording'} />}
      </div>
      {idle ? (
        <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <InspectorEmpty layout="desktop" focus />
        </div>
      ) : (
        <div style={{ margin: '0 -8px', minHeight: 0, display: 'flex', flexDirection: 'column' }}>
          <InspectorTable rule={false} rows={rows.slice(-TV_INSPECTOR_ROWS)} />
        </div>
      )}
    </div>
  );
}

const tvInspector = (recording, { time, count, rows, focus, tabFocus } = {}) => (
  <TvScreen back="Info" title="Routing Inspector" actions={<TvInspectorSend recording={recording} focus={focus === 'send'} />}>
    <TvInspectorBody recording={recording} time={time} count={count} rows={rows} focus={focus} tabFocus={tabFocus} />
  </TvScreen>
);

Object.assign(XP.screens, {
  TV76: () => tvInspector('idle'),
  TV77: () => tvInspector('recording', { time: '4:48', rows: RECORDING_FIRST, focus: 'recording' }),
  TV78: () => tvInspector('stopped', { count: 1284, rows: [...RECORDING_BACKGROUND, ...RECORDING_LAST], focus: 'recording' }),
  TV79: () => tvInspector('recording', { time: '2:31', rows: RECORDING_BACKGROUND, focus: 'recording' }),
  TV80: () => (
    <TvPage active="info" lead={<TvInfoLinks focus="inspector" values={{ inspector: <RecordingClock time="2:31" /> }} />}>
      <ConnectionSummaryCard />
    </TvPage>
  ),
});

Object.assign(window, { TvInspectorSend, TvRecordingControl, TvInspectorBody });
