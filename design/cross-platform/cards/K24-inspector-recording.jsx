// K24 · Routing Inspector, the recording (B-0577): Start, the time left and Stop, the buffer's count, what the row says
// before the first recording, and the recording on Info's row. Its rules: K24-inspector-recording.rules.md; the rest
// of K24 is in K24-inspector.jsx.

// The words are drafts; the copywriter writes the final ones. The Inspector lists routes, not connections (the
// person, 2026-11-25): the count reads «1,284 routes».
const RECORDING_WORDS = {
  start: 'Start recording',
  stop: 'Stop',
  left: 'left',
};

// The advanced Info page's body (1180 − the rail's 56); system/info-shared.jsx keeps the same number as
// ADVANCED_BODY.
const RECORDING_DESKTOP_BODY = 1124;

// The dot is the one sign of a recording that runs: 8, round, the `danger` fill, breathing from 1 to 0.35 and back
// over 1.6 s. Still under reduced motion, and while the page's «пауза» pill holds every loop.
const RECORDING_PULSE = `@keyframes xp-recording-pulse { 0%, 100% { opacity: 1 } 50% { opacity: 0.35 } }
html.xp-paused .xp-recording-dot { animation-play-state: paused !important; }
@media (prefers-reduced-motion: reduce) { .xp-recording-dot { animation: none !important; } }`;

function RecordingDot() {
  return (
    <>
      <style>{RECORDING_PULSE}</style>
      <span className="xp-recording-dot" aria-hidden="true" style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--danger)', flexShrink: 0, animation: 'xp-recording-pulse 1.6s ease-in-out infinite' }} />
    </>
  );
}

// The time left: the dot, 8, then «4:12 left» — the minutes and seconds in code-s fg, so the digits do not shift as
// they count, the word in body-s strong-muted. One string with the time in it (`$time left`); the Russian puts the
// word first («Осталось 4:12»), which the string carries.
function RecordingClock({ time = '4:12' }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 8, flexShrink: 0, whiteSpace: 'nowrap' }}>
      <RecordingDot />
      <span>
        <span style={{ ...T.codeS, color: 'var(--fg)' }}>{time}</span>
        <span style={{ ...T.bodyS, color: 'var(--strong-muted)' }}> {RECORDING_WORDS.left}</span>
      </span>
    </span>
  );
}

const recordingCount = (count) => `${count.toLocaleString('en-US')} ${count === 1 ? 'route' : 'routes'}`;

// What the buffer holds once the recording has stopped: body-s muted-fg.
function RecordingCount({ count }) {
  return <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>{recordingCount(count)}</span>;
}

// state: recording — the time left; stopped — the count; idle, before the first recording — nothing: Start recording
// stands alone in its place, and the list under it says «No routes».
function RecordingStatus({ state, time, count }) {
  if (state === 'recording') return <RecordingClock time={time} />;
  if (state === 'stopped') return <RecordingCount count={count} />;
  return <span />;
}

// Stop while it runs, Start recording before the first and once it has stopped: one F1 secondary in one place. `size` compact on the
// phone's line; `focus` is the D-pad's ring on the TV.
function RecordingButton({ state, size, focus = false }) {
  return <BtnSecondary label={state === 'recording' ? RECORDING_WORDS.stop : RECORDING_WORDS.start} size={size} state={focus ? 'focus' : 'calm'} />;
}

// The desktop toolbar's recording, in the place pause holds in Logs: the status, 12, the button.
function RecordingControl({ state, time, count }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <RecordingStatus state={state} time={time} count={count} />
      <RecordingButton state={state} />
    </div>
  );
}

// The phone's recording line, the toolbar's first: 32, the status at the left, the F1 secondary compact (32) at the
// right edge, on one centre line.
function PhoneRecordingLine({ state, time, count }) {
  return (
    <div style={{ height: TOOLBAR_CONTROL, display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 12, minWidth: 0 }}>
      <RecordingStatus state={state} time={time} count={count} />
      <RecordingButton state={state} size="compact" />
    </div>
  );
}

// The phone Inspector's header: Clear and Share, in the places they hold in Logs' header; pause has no place here.
function PhoneInspectorActions({ disabled = false }) {
  const state = disabled ? 'disabled' : 'calm';
  return (
    <>
      <IconBtn icon="delete_forever" state={state} />
      <IconBtn icon="share" state={state} />
    </>
  );
}

// ── K24: the recording's specimens, under the card's own ──

function InspectorRecordingSpecimens() {
  const phone = (recording, time, count) => (
    <Stage width={390}>
      <ScreenHeader title="Routing Inspector" actions={<PhoneInspectorActions disabled={recording === 'idle'} />} />
      <InspectorToolbar phone recording={recording} time={time} count={count} />
    </Stage>
  );
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <Specimen caption="запись · тулбар advanced до первой записи — Start recording один на месте паузы; вкладки, поиск, Clear и Share выключены (0.4)">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="idle" /></Stage>
      </Specimen>
      <Specimen caption="запись идёт — точка, «4:12 left», Stop; Clear и Share на своих местах">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="recording" time="4:12" /></Stage>
      </Specimen>
      <Specimen caption="запись остановлена — число записей в буфере и Start recording на том же месте">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="stopped" count={1284} /></Stage>
      </Specimen>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="телефон до первой записи — строка записи со Start, остальное выключено">{phone('idle')}</Specimen>
        <Specimen caption="телефон, запись идёт">{phone('recording', '4:12')}</Specimen>
        <Specimen caption="телефон, запись остановлена">{phone('stopped', null, 1284)}</Specimen>
        <Specimen caption="строка Routing Inspector на экране Info, пока запись идёт — вторая строка: точка и время">
          <Stage width={390} padding={16}><NavGroup ids={['logs', 'inspector']} values={{ inspector: <RecordingClock time="2:31" /> }} /></Stage>
        </Specimen>
      </div>
    </div>
  );
}

Object.assign(window, {
  RECORDING_WORDS,
  RecordingDot,
  RecordingClock,
  RecordingCount,
  RecordingStatus,
  RecordingButton,
  RecordingControl,
  PhoneRecordingLine,
  PhoneInspectorActions,
  InspectorRecordingSpecimens,
});
