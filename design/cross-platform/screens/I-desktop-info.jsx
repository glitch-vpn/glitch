// Area: info | IP1–IP7, IP14, IS1–IS2 · Connection info on the desktop: the Info page — the connection strip (K22) under the window header, K13's
// tabs Logs and Routing Inspector, the tab's toolbar and its table to the window's bottom; a selected row opens the
// details column (K25) inline at the right, and the table narrows beside it; Share opens K31 in the F12 drawer over
// the page. The Routing Inspector's recording is I-desktop-inspector.jsx.

// ── Desktop: header 40, rail 56 with Info active, no status bar ──

// drawer: an F12 drawer, its scrim over the strip, the tabs and the table; the rail stays
// outside it. proxy: { mode } in a proxy mode, the address at the connection strip's end (K22).
// simple (B-0632, a proposal): the 744 window — the rail with Info, the strip in two lines (K22), the subscription's
// status bar under the body; the drawer stops at the status bar, as on the simple window's other pages.
function InfoWindow({ tab = 'logs', toolbar, details, drawer, proxy, connection, simple = false, children }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <DesktopBody rail={<Rail active="info" />} footed={simple} drawer={drawer}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <ConnectionStrip proxy={proxy} connection={connection} twoLines={simple} />
          <SettingsTabStrip tabs={INFO_TABS} active={tab} />
          {toolbar}
          <div style={{ flex: 1, minHeight: 0, display: 'flex' }}>
            <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>{children}</div>
            {details}
          </div>
        </div>
      </DesktopBody>
      {simple && <StatusBar variant="desktop-collapsed" />}
    </div>
  );
}

Object.assign(XP.screens, {
  IP1: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />}>
      <LogsTable hover={2} />
    </InfoWindow>
  ),
  IP14: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />} connection={CONNECTION_UNVERIFIED}>
      <LogsTable />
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
  // The Routing Inspector in the simple window (B-0632, a proposal): the toolbar in K24's two lines, Clear as its
  // icon-btn; the compact table; a connection opens K25 in the F12 drawer over the page, its row selected under the scrim.
  IS1: () => (
    <InfoWindow simple tab="inspector" toolbar={<InspectorToolbar wrap clearIcon />}>
      <InspectorTable compact hover={5} />
    </InfoWindow>
  ),
  IS2: () => (
    <InfoWindow simple tab="inspector" toolbar={<InspectorToolbar wrap clearIcon />} drawer={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="mihomo" container="drawer" />}>
      <InspectorTable compact selected={ROUTED_ROW} />
    </InfoWindow>
  ),
});

Object.assign(window, { InfoWindow });
