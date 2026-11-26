// Area: info | IP8–IP13 · Connection info on the advanced desktop, the Routing Inspector's recording (B-0577): before the first
// recording, a recording that has just started, the stopped buffer, the window brought back while a recording still
// runs, and the toolbar in Russian, its longest locale, over an open record's details — running and stopped. The
// Info page is I-desktop-info.jsx's, its toolbar and its table K22–K24's.

// The rows the table's room shows from a list that runs past it: its end, where a filling recording keeps the view.
const IP_ROWS_IN_VIEW = 16;

Object.assign(XP.screens, {
  IP8: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="idle" />}>
      <InspectorTable rows={[]} />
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
  IP12: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="recording" time="4:12" lang="ru" />} details={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="mihomo" />}>
      <InspectorTable selected={ROUTED_ROW} />
    </InfoWindow>
  ),
  IP13: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar recording="stopped" count={1284} lang="ru" />} details={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="mihomo" />}>
      <InspectorTable selected={ROUTED_ROW} />
    </InfoWindow>
  ),
});
