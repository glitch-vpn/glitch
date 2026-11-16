// Cross-platform app — the «Сведения о подключении» flow's frames (IP* advanced, IM* mobile). Advanced is the
// Info page: the connection strip (K22) under the window header, K13's tabs Logs and Routing Inspector, the
// tab's toolbar and its table to the window's bottom; a selected row opens the details column (K25) inline at
// the right, and the table narrows beside it; Share opens K31 in the F12 drawer over the page. The phone's
// Info screen is the connection card and two link cards; Logs and the Routing Inspector are pushed screens,
// and a record's details and Share are F6 sheets.

// ── Desktop: header 40, rail 56 with Info active, no status bar ──

// drawer: an F12 drawer at DRAWER_BOX, its scrim over the strip, the tabs and the table; the rail stays
// outside it. proxy: the props of the proxy's strip (K22) under the connection's, in a proxy mode.
function InfoWindow({ tab = 'logs', toolbar, details, drawer, proxy, children }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="info" />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <ConnectionStrip />
          {proxy && <ProxyStrip {...proxy} />}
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

const STATS_ROW = 4;
const ROUTED_ROW = 2;

// ── Mobile: header 100, the scrolling body under the floating bottom nav with Info active ──

const INFO_PAGE_SCROLL = { overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' };

// proxy: the props of the proxy's section (K22) under the card, in a proxy mode.
function InfoMain({ proxy }) {
  return (
    <div style={FILL}>
      <MobileHeader />
      <div style={{ flex: 1, minHeight: 0, ...INFO_PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding: `var(--spacing-md) var(--spacing-md) calc(${MOBILE_NAV_AREA}px + var(--spacing-lg))`, display: 'flex', flexDirection: 'column', gap: 24 }}>
          <span style={{ ...T.display, color: 'var(--fg)' }}>Connection info</span>
          <ConnectionSummaryCard />
          {proxy && <ProxyAccess {...proxy} />}
          <NavGroup ids={['logs', 'inspector']} />
        </div>
      </div>
      <MobileNav active="info" floating />
    </div>
  );
}

// A pushed screen: the back header with the stream actions, the toolbar fixed under it, the list scrolling
// to the nav's room.
function InfoScreen({ title, toolbar, sheet, children }) {
  return (
    <div style={FILL}>
      <ScreenHeader title={title} actions={<PhoneStreamActions />} />
      {toolbar}
      <div style={{ flex: 1, minHeight: 0, ...INFO_PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding: `var(--spacing-xs) var(--spacing-md) ${MOBILE_NAV_AREA}px` }}>{children}</div>
      </div>
      <MobileNav active="info" floating />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
    </div>
  );
}

const PhoneLogs = ({ rows = SAMPLE_LOGS, selected = null, sheet }) => (
  <InfoScreen title="Logs" toolbar={<LogsToolbar phone />} sheet={sheet}>
    <PhoneRecordList>
      {rows.map((r, i) => (
        <PhoneLogRow key={i} {...r} state={i === selected ? 'selected' : 'default'} />
      ))}
    </PhoneRecordList>
  </InfoScreen>
);

const PhoneInspector = ({ filter = 'all', selected = null, sheet }) => (
  <InfoScreen title="Routing Inspector" toolbar={<InspectorToolbar phone filter={filter} />} sheet={sheet}>
    <PhoneInspectorList filter={filter} selected={selected} />
  </InfoScreen>
);

Object.assign(XP.screens, {
  IP1: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />}>
      <LogsTable hover={2} />
    </InfoWindow>
  ),
  IP7: () => (
    <InfoWindow tab="logs" toolbar={<LogsToolbar />} proxy={{ mode: 'system', copied: 'login' }}>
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

  IM1: () => <InfoMain />,
  IM9: () => <InfoMain proxy={{ mode: 'proxy', copied: 'password' }} />,
  IM2: () => <PhoneLogs />,
  IM3: () => <PhoneLogs selected={STATS_ROW} sheet={<LogDetails log={SAMPLE_LOGS[STATS_ROW]} container="sheet" />} />,
  IM4: () => <PhoneInspector />,
  IM5: () => <PhoneInspector selected={ROUTED_ROW} sheet={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="xray" container="sheet" />} />,
  IM8: () => <PhoneInspector filter="proxy" />,
  IM6: () => <PhoneLogs rows={logsOnScreen(SHARE_LOGS.android)} sheet={<RecordShare container="sheet" textFor={logsShareText(SHARE_LOGS.android)} />} />,
  IM7: () => <PhoneLogs rows={logsOnScreen(SHARE_LOGS.android)} sheet={<RecordShare container="sheet" textFor={logsShareText(SHARE_LOGS.android)} hideApps />} />,
});
