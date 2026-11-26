// Area: info | IM10–IM14 · Connection info on the phone, the Routing Inspector's recording (B-0577): before the first recording,
// a recording that has just started, the stopped buffer, the screen found again after other apps while the
// recording runs, and the Info screen's row while it runs — the recording shows only in the app. The screens are
// I-phone-info.jsx's (PhoneInspector, InfoMain); the recording's pieces are K24's.

Object.assign(XP.screens, {
  IM10: () => <PhoneInspector recording="idle" />,
  IM11: () => <PhoneInspector recording="recording" time="4:48" rows={RECORDING_FIRST} />,
  IM12: () => <PhoneInspector recording="stopped" count={1284} rows={RECORDING_LAST} atEnd />,
  IM13: () => <PhoneInspector recording="recording" time="2:31" rows={RECORDING_BACKGROUND} atEnd />,
  IM14: () => <InfoMain links={{ inspector: <RecordingClock time="2:31" /> }} />,
});
