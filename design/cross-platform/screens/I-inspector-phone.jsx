// IM10–IM15 · Connection info on the phone, the Routing Inspector's recording (B-0577): before the first recording,
// a recording that has just started, the stopped buffer, the screen found again after other apps while the
// recording runs, the tunnel's notification in Android's shade, and the Info screen's row while it runs. The
// screens are screens-info.jsx's (PhoneInspector, InfoMain); the recording's pieces are K24's.

// Another app in front, under the shade: only its place, as the system's own surfaces are drawn on these pages.
const IM_OTHER_APP = { position: 'absolute', inset: 0, background: 'var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...SPEC_CAPTION };

Object.assign(XP.screens, {
  IM10: () => <PhoneInspector recording="idle" />,
  IM11: () => <PhoneInspector recording="recording" time="4:48" rows={RECORDING_FIRST} />,
  IM12: () => <PhoneInspector recording="stopped" count={1284} rows={RECORDING_LAST} atEnd />,
  IM13: () => <PhoneInspector recording="recording" time="2:31" rows={RECORDING_BACKGROUND} atEnd />,
  IM14: () => (
    <div style={{ ...FILL, position: 'relative' }}>
      <div style={IM_OTHER_APP}>другое приложение</div>
      <AndroidShade time="2:31" />
    </div>
  ),
  IM15: () => <InfoMain links={{ inspector: <RecordingClock time="2:31" /> }} />,
});
