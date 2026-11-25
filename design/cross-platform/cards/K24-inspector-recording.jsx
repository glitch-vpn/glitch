// K24 · Routing Inspector, the recording (B-0577): Start, the time left and Stop, the stopped buffer's count, the empty
// Inspector before the first recording, the recording on Info's row, and the line it adds to Android's tunnel
// notification. Its rules: K24-inspector-recording.rules.md; the rest of K24 is in kit-info.jsx.

// The words are drafts for the copywriter. «No connections» is `inspector.noConnections` and the count
// `inspector.connectionCount`, both in the app already; the rest is new.
const RECORDING_WORDS = {
  start: 'Start recording',
  stop: 'Stop',
  left: 'left',
  hint: 'Records connections for 5 minutes, also while you use other apps',
  empty: 'No connections',
  notification: 'Recording connections',
  notificationStop: 'Stop recording',
};

// The advanced Info page's body (1180 − the rail's 56); kit-info.jsx keeps the same number as ADVANCED_BODY.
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

const recordingCount = (count) => `${count.toLocaleString('en-US')} ${count === 1 ? 'connection' : 'connections'}`;

// What the buffer holds once the recording has stopped: body-s muted-fg, the app's `inspector.connectionCount`.
function RecordingCount({ count }) {
  return <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>{recordingCount(count)}</span>;
}

// state: recording — the time left; stopped — the count; idle — nothing (the empty state says it).
function RecordingStatus({ state, time, count }) {
  if (state === 'recording') return <RecordingClock time={time} />;
  if (state === 'stopped') return <RecordingCount count={count} />;
  return null;
}

// Stop while it runs, Start recording once it has stopped: one F1 secondary in one place. `size` compact on the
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

// Before the first recording, and after Clear with no recording running: K3's empty state, centred in the list's
// room — the title, the one line that says what a recording does, and Start recording, the screen's one primary.
// layout: advanced (the desktop table's room) | mobile (the button across 300) | desktop (the TV, at its scale).
function InspectorEmpty({ layout = 'advanced', focus = false }) {
  return <EmptyState layout={layout} focus={focus} title={RECORDING_WORDS.empty} body={RECORDING_WORDS.hint} action={RECORDING_WORDS.start} />;
}

// ── Android's tunnel notification while a recording runs (a proposal: the plugin draws it) ──

// The system draws the notification; this is its place and its words, not its pixels. The tunnel's own
// notification, the one the VPN keeps while connected, takes one more line and one more action while a recording
// runs: «Recording connections» with the system's countdown (Android's chronometer counting down, so the app does not
// post an update a second), and «Stop recording» after «Disconnect». No notification of its own.
const ANDROID_NOTIFICATION_ACTION = { ...T.label, color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' };

function AndroidRecordingNotification({ time = '2:31' }) {
  return (
    <div style={{ boxSizing: 'border-box', padding: 16, borderRadius: 16, background: 'var(--surface2)', display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <Icon name="glitch_icon" size={12} color="var(--fg)" />
        <span style={{ ...T.bodyS, color: 'var(--strong-muted)' }}>Glitch VPN</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <span style={{ ...T.rowTitle, color: 'var(--fg)' }}>Connected</span>
        <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
          <span style={{ ...T.bodyS, color: 'var(--strong-muted)' }}>{RECORDING_WORDS.notification}</span>
          <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{time}</span>
        </span>
      </div>
      <div style={{ display: 'flex', gap: 24, paddingTop: 4 }}>
        <span style={ANDROID_NOTIFICATION_ACTION}>Disconnect</span>
        <span style={ANDROID_NOTIFICATION_ACTION}>{RECORDING_WORDS.notificationStop}</span>
      </div>
    </div>
  );
}

// The shade pulled down over another app: the system's panel with its quick settings left as a caption, and the
// tunnel's notification under them.
function AndroidShade({ time }) {
  return (
    <div style={{ position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column' }}>
      <div style={{ boxSizing: 'border-box', padding: '56px 12px 16px', background: 'var(--surface)', borderRadius: '0 0 24px 24px', display: 'flex', flexDirection: 'column', gap: 12 }}>
        <div style={{ height: 96, borderRadius: 16, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...SPEC_CAPTION }}>быстрые настройки — рисует система</div>
        <AndroidRecordingNotification time={time} />
      </div>
      <div style={{ flex: 1, background: 'var(--overlay)' }} />
    </div>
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
      <Specimen caption="запись · тулбар advanced до первой записи — вкладки, поиск, Clear и Share выключены (0.4), Start — кнопка пустого экрана, не тулбара">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="idle" /></Stage>
      </Specimen>
      <Specimen caption="запись идёт — на месте паузы: точка, «4:12 left», Stop; Clear и Share на своих местах">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="recording" time="4:12" /></Stage>
      </Specimen>
      <Specimen caption="запись остановлена — число записей в буфере и Start recording на том же месте">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="stopped" count={1284} /></Stage>
      </Specimen>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="телефон до первой записи — строки записи нет, всё выключено">{phone('idle')}</Specimen>
        <Specimen caption="телефон, запись идёт — строка записи над вкладками">{phone('recording', '4:12')}</Specimen>
        <Specimen caption="телефон, запись остановлена">{phone('stopped', null, 1284)}</Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="пустой Inspector — K3 со своими словами и Start recording">
          <Stage width={390} padding={24}><div style={{ display: 'flex', justifyContent: 'center' }}><InspectorEmpty layout="mobile" /></div></Stage>
        </Specimen>
        <Specimen caption="строка Routing Inspector на экране Info, пока запись идёт — вторая строка: точка и время">
          <Stage width={390} padding={16}><NavGroup ids={['logs', 'inspector']} values={{ inspector: <RecordingClock time="2:31" /> }} /></Stage>
        </Specimen>
        <Specimen caption="Android: уведомление туннеля со строкой записи и «Stop recording» (предложение; рисует система)">
          <Stage width={390} padding={16}><AndroidRecordingNotification /></Stage>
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
  InspectorEmpty,
  AndroidRecordingNotification,
  AndroidShade,
  InspectorRecordingSpecimens,
});
