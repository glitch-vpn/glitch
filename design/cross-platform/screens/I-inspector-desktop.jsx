// IP8–IP11 · Connection info on the advanced desktop, the Routing Inspector's recording (B-0577): before the first
// recording, a recording that has just started, the stopped buffer, and the window brought back while a recording
// still runs. The Info page, its toolbar and its table are screens-info.jsx's and kit-info.jsx's (K22–K24).

const IP_EMPTY_ROOM = { flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 24 };

// The rows the table's room shows from a list that runs past it: its end, where a filling recording keeps the view.
const IP_ROWS_IN_VIEW = 16;

Object.assign(XP.screens, {
  IP8: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="idle" />}>
      <div style={IP_EMPTY_ROOM}>
        <InspectorEmpty layout="advanced" />
      </div>
    </InfoWindow>
  ),
  IP9: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="recording" time="4:48" />}>
      <InspectorTable rows={RECORDING_FIRST} />
    </InfoWindow>
  ),
  IP10: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="stopped" count={1284} />}>
      <InspectorTable rows={[...RECORDING_BACKGROUND, ...RECORDING_LAST].slice(-IP_ROWS_IN_VIEW)} />
    </InfoWindow>
  ),
  IP11: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="recording" time="1:12" />}>
      <InspectorTable rows={RECORDING_BACKGROUND.slice(-IP_ROWS_IN_VIEW)} />
    </InfoWindow>
  ),
});
