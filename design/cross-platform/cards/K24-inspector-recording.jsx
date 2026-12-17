// Area: info | K24 · Routing Inspector, the recording (B-0577): Start, the time left and Stop, the buffer's count, what the row says
// before the first recording, and the recording on Info's row. Its rules: K24-inspector-recording.rules.md; the rest
// of K24 is in K24-inspector.jsx.

// The recording's words, and the toolbar's around them, in the locales its width is checked in: English, which every
// frame draws; Russian, the longest line; German, the longest button. Quoted from lib/i18n/{en,ru,de}.i18n.json
// (inspector.*, logs.title, stream.clear, settings.routing.filter.all), as the person approved them on 2026-11-25. The Inspector
// lists routes, not connections. `left` is the time-left string around its time: the Russian and the German put the
// word first («Осталось 4:12», «Noch 4:12»).
const ruPlural = (n, one, few, many) => {
  const tens = n % 100;
  const units = n % 10;
  if (tens >= 11 && tens <= 14) return many;
  if (units === 1) return one;
  return units >= 2 && units <= 4 ? few : many;
};
const INSPECTOR_WORDS = {
  en: { logs: 'Logs', inspector: 'Routing Inspector', all: 'All', search: 'Search hosts', start: 'Start recording', stop: 'Stop', clear: 'Clear', left: ['', 'left'], count: (n) => `${n.toLocaleString('en-US')} ${n === 1 ? 'route' : 'routes'}` },
  ru: { logs: 'Логи', inspector: 'Инспектор маршрутов', all: 'Все', search: 'Поиск по хостам', start: 'Начать запись', stop: 'Остановить', clear: 'Очистить', left: ['Осталось', ''], count: (n) => `${n.toLocaleString('ru-RU')} ${ruPlural(n, 'маршрут', 'маршрута', 'маршрутов')}` },
  de: { logs: 'Logs', inspector: 'Routing-Inspektor', all: 'Alle', search: 'Hosts suchen', start: 'Aufzeichnung starten', stop: 'Stopp', clear: 'Leeren', left: ['Noch', ''], count: (n) => `${n.toLocaleString('de-DE')} ${n === 1 ? 'Route' : 'Routen'}` },
};

// The advanced Info page's body (1180 − the rail's 56); system/info-shared.jsx keeps the same number as
// ADVANCED_BODY.
const RECORDING_DESKTOP_BODY = 1124;
// The toolbar's line where it is short: 780, the width the brief measured, which the body's 1124 comes to at an
// interface scale of about 1.44; and 749, the body at the scale's last stop, 1.5 (1124 / 1.5).
const RECORDING_NARROW_LINE = 780;
const RECORDING_SCALED_LINE = 749;

// The dot is the one sign of a recording that runs: 8, round, the `danger` fill, breathing from 1 to 0.35 and back
// over 1.6 s. Still under Reduce motion, and while the page's pause pill holds every loop.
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

// «4:12 left» — the minutes and seconds in code-s fg, so the digits do not shift as they count, the word in body-s
// strong-muted. One string with the time in it (`$time left`); the Russian puts the word first («Осталось 4:12»),
// which the string carries. The diagnostics' run (K27) writes its time left with it too.
function TimeLeft({ time, lang = 'en' }) {
  const [before, after] = INSPECTOR_WORDS[lang].left;
  const word = (text) => <span style={{ ...T.bodyS, color: 'var(--strong-muted)' }}>{text}</span>;
  return (
    <span style={{ flexShrink: 0, whiteSpace: 'nowrap' }}>
      {before && word(`${before} `)}
      <span style={{ ...T.codeS, color: 'var(--fg)' }}>{time}</span>
      {after && word(` ${after}`)}
    </span>
  );
}

// The recording's time left: the dot, 8, then TimeLeft.
function RecordingClock({ time = '4:12', lang = 'en' }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 8, flexShrink: 0, whiteSpace: 'nowrap' }}>
      <RecordingDot />
      <TimeLeft time={time} lang={lang} />
    </span>
  );
}

const recordingCount = (count, lang = 'en') => INSPECTOR_WORDS[lang].count(count);

// What the buffer holds once the recording has stopped: body-s muted-fg.
function RecordingCount({ count, lang = 'en' }) {
  return <span style={{ ...T.bodyS, color: 'var(--muted-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>{recordingCount(count, lang)}</span>;
}

// state: recording — the time left; stopped — the count; idle, before the first recording — nothing: Start recording
// stands alone in its place, and the list under it says «No routes».
function RecordingStatus({ state, time, count, lang = 'en' }) {
  if (state === 'recording') return <RecordingClock time={time} lang={lang} />;
  if (state === 'stopped') return <RecordingCount count={count} lang={lang} />;
  return <span />;
}

// Stop while it runs, Start recording before the first and once it has stopped: one F1 secondary in one place. `size` compact on the
// phone's line; `focus` is the D-pad's ring on the TV.
function RecordingButton({ state, size, focus = false, lang = 'en' }) {
  const words = INSPECTOR_WORDS[lang];
  return <BtnSecondary label={state === 'recording' ? words.stop : words.start} size={size} state={focus ? 'focus' : 'calm'} />;
}

// The desktop toolbar's recording, in the place pause holds in Logs: the status, 12, the button.
function RecordingControl({ state, time, count, lang = 'en' }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <RecordingStatus state={state} time={time} count={count} lang={lang} />
      <RecordingButton state={state} lang={lang} />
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
      <Specimen caption="recording · the advanced toolbar before the first recording — Start recording alone in the pause's place; the tabs, the search, Clear and Share off (0.4)">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="idle" /></Stage>
      </Specimen>
      <Specimen caption="a recording running — the dot, «4:12 left», Stop; Clear and Share in their places">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="recording" time="4:12" /></Stage>
      </Specimen>
      <Specimen caption="the recording stopped — the buffer's count and Start recording in the same place">
        <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="stopped" count={1284} /></Stage>
      </Specimen>
      <Specimen caption="in Russian, the longest locale, 1124 — one line: the search keeps more than 248, and an open record (K25) does not narrow it: the toolbar over the table and the column (IP12, IP13)">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="recording" time="4:12" lang="ru" /></Stage>
          <Stage platform="desktop" width={RECORDING_DESKTOP_BODY}><InspectorToolbar recording="stopped" count={1284} lang="ru" /></Stage>
        </div>
      </Specimen>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="780 · in Russian, a recording running — the search has less than 248: it is on a second line at the full width">
          <Stage platform="desktop" width={RECORDING_NARROW_LINE}><InspectorToolbar recording="recording" time="4:12" lang="ru" wrap /></Stage>
        </Specimen>
        <Specimen caption="780 · in Russian, stopped — the count and «Начать запись» in the place of the time and Stop">
          <Stage platform="desktop" width={RECORDING_NARROW_LINE}><InspectorToolbar recording="stopped" count={1284} lang="ru" wrap /></Stage>
        </Specimen>
        <Specimen caption="780 · in German, stopped — the longest button">
          <Stage platform="desktop" width={RECORDING_NARROW_LINE}><InspectorToolbar recording="stopped" count={1284} lang="de" wrap /></Stage>
        </Specimen>
        <Specimen caption="749, scale 1.5 · in German — the first line is tight: Clear becomes an icon-btn">
          <Stage platform="desktop" width={RECORDING_SCALED_LINE}><InspectorToolbar recording="stopped" count={1284} lang="de" wrap clearIcon /></Stage>
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="the phone before the first recording — the recording's row with Start, the rest off">{phone('idle')}</Specimen>
        <Specimen caption="the phone, a recording running">{phone('recording', '4:12')}</Specimen>
        <Specimen caption="the phone, the recording stopped">{phone('stopped', null, 1284)}</Specimen>
        <Specimen caption="the Routing Inspector row on the Info screen, while a recording runs — the second line: the dot and the time">
          <Stage width={390} padding={16}><NavGroup ids={['logs', 'inspector']} values={{ inspector: <RecordingClock time="2:31" /> }} /></Stage>
        </Specimen>
      </div>
    </div>
  );
}

Object.assign(window, {
  INSPECTOR_WORDS,
  RecordingDot,
  TimeLeft,
  RecordingClock,
  RecordingCount,
  RecordingStatus,
  RecordingButton,
  RecordingControl,
  PhoneRecordingLine,
  PhoneInspectorActions,
  InspectorRecordingSpecimens,
});
