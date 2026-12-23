// Area: info | IM1–IM8, IM15, IM16 · Connection info on the phone: the Info screen is the connection card and two link cards; Logs and the
// Routing Inspector are pushed screens, and a record's details and Share are F6 sheets. The Routing Inspector's
// recording is I-phone-inspector.jsx.

// ── Mobile: header 100, the scrolling body under the floating bottom nav with Info active ──

const INFO_PAGE_SCROLL = { overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' };

// proxy: { mode } in a proxy mode, the card's header and first row (K22). links: the link rows' second lines (NavGroup).
function InfoMain({ proxy, links, connection }) {
  return (
    <div style={FILL}>
      <MobileHeader />
      <div style={{ flex: 1, minHeight: 0, ...INFO_PAGE_SCROLL }}>
        <div style={{ boxSizing: 'border-box', padding: `var(--spacing-md) var(--spacing-md) calc(${MOBILE_NAV_AREA}px + var(--spacing-lg))`, display: 'flex', flexDirection: 'column', gap: 24 }}>
          <span style={{ ...T.display, color: 'var(--fg)' }}>Connection info</span>
          <ConnectionSummaryCard proxy={proxy} connection={connection} />
          <NavGroup ids={['logs', 'inspector']} values={links} />
        </div>
      </div>
      <MobileNav active="info" floating />
    </div>
  );
}

// A pushed screen: the back header with the stream actions, the toolbar fixed under it, the list scrolling
// to the nav's room. `actions`: the header's (Logs: pause, Clear, Share; the Routing Inspector: Clear, Share).
// `atEnd` shows the list at its end, where a recording that is still filling keeps the view (K24).
function InfoScreen({ title, toolbar, sheet, actions = <PhoneStreamActions />, atEnd = false, children }) {
  const scroller = React.useRef(null);
  React.useLayoutEffect(() => {
    if (atEnd && scroller.current) scroller.current.scrollTop = scroller.current.scrollHeight;
  }, [atEnd]);
  return (
    <div style={FILL}>
      <ScreenHeader title={title} actions={actions} />
      {toolbar}
      <div ref={scroller} style={{ flex: 1, minHeight: 0, ...INFO_PAGE_SCROLL }}>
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

// recording: idle (before the first recording: Start recording in the recording line over the plain empty list, K24)
// | recording | stopped.
const PhoneInspector = ({ filter = 'all', selected = null, sheet, recording = 'stopped', time, rows = SAMPLE_CONNECTIONS, count = rows.length, atEnd = false }) => {
  const idle = recording === 'idle';
  return (
    <InfoScreen
      title="Routing Inspector"
      actions={<PhoneInspectorActions disabled={idle} />}
      toolbar={<InspectorToolbar phone filter={filter} recording={recording} time={time} count={count} />}
      sheet={sheet}
      atEnd={atEnd}
    >
      <PhoneInspectorList rows={idle ? [] : rows} filter={filter} selected={selected} />
    </InfoScreen>
  );
};

Object.assign(XP.screens, {
  IM1: () => <InfoMain />,
  IM15: () => <InfoMain proxy={{ mode: 'proxy' }} />,
  IM16: () => <InfoMain connection={CONNECTION_UNVERIFIED} />,
  IM2: () => <PhoneLogs />,
  IM3: () => <PhoneLogs selected={STATS_ROW} sheet={<LogDetails log={SAMPLE_LOGS[STATS_ROW]} container="sheet" />} />,
  IM4: () => <PhoneInspector />,
  IM5: () => <PhoneInspector selected={ROUTED_ROW} sheet={<ConnectionDetails connection={SAMPLE_CONNECTIONS[ROUTED_ROW]} engine="xray" container="sheet" />} />,
  IM8: () => <PhoneInspector filter="proxy" />,
  IM6: () => <PhoneLogs rows={logsOnScreen(SHARE_LOGS.android)} sheet={<RecordShare container="sheet" textFor={logsShareText(SHARE_LOGS.android)} />} />,
  IM7: () => <PhoneLogs rows={logsOnScreen(SHARE_LOGS.android)} sheet={<RecordShare container="sheet" textFor={logsShareText(SHARE_LOGS.android)} hideApps />} />,
});

Object.assign(window, { InfoMain, InfoScreen, PhoneInspector });
