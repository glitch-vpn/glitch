// Area: info | IP1–IP7 · Connection info on the desktop: the Info page — the connection strip (K22) under the window header, K13's
// tabs Logs and Routing Inspector, the tab's toolbar and its table to the window's bottom; a selected row opens the
// details column (K25) inline at the right, and the table narrows beside it; Share opens K31 in the F12 drawer over
// the page. The Routing Inspector's recording is I-desktop-inspector.jsx.

// ── Desktop: header 40, rail 56 with Info active, no status bar ──

// drawer: an F12 drawer at DRAWER_BOX, its scrim over the strip, the tabs and the table; the rail stays
// outside it. proxy: { mode } in a proxy mode, the address at the connection strip's end (K22).
function InfoWindow({ tab = 'logs', toolbar, details, drawer, proxy, children }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="info" />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <ConnectionStrip proxy={proxy} />
          <SettingsTabStrip tabs={INFO_TABS} active={tab} />
          {toolbar}
          <div style={{ flex: 1, minHeight: 0, display: 'flex' }}>
            <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>{children}</div>
            {details}
          </div>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
    </div>
  );
}

Object.assign(XP.screens, {
  IP1: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />}>
      <LogsTable hover={2} />
    </InfoWindow>
  ),
  IP7: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />} proxy={{ mode: 'system' }}>
      <LogsTable />
    </InfoWindow>
  ),
  IP2: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />} details={<LogDetails log={SAMPLE_LOGS[STATS_ROW]} />}>
      <LogsTable selected={STATS_ROW} />
    </InfoWindow>
  ),
  IP3: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar />} details={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="mihomo" />}>
      <InspectorTable selected={ROUTED_ROW} />
    </InfoWindow>
  ),
  IP6: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar filter="proxy" />}>
      <InspectorTable filter="proxy" />
    </InfoWindow>
  ),
  IP4: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />} drawer={<RecordShare textFor={logsShareText(SHARE_LOGS.windows)} />}>
      <LogsTable rows={logsOnScreen(SHARE_LOGS.windows)} />
    </InfoWindow>
  ),
  IP5: () => (
    <InfoWindow tab="inspector" toolbar={<InspectorToolbar />} drawer={<RecordShare textFor={connectionsShareText(SHARE_CONNECTIONS.windows)} hideApps />}>
      <InspectorTable rows={connectionsOnScreen(SHARE_CONNECTIONS.windows)} />
    </InfoWindow>
  ),
});

Object.assign(window, { InfoWindow });
