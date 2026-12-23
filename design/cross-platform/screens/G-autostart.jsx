// Area: settings | GM1–GM8, GB1, TV158–TV161 · Start automatically (K51, B-0672, a proposal): the switch in Settings ›
// Connection off and on, what it needs and its states, the update window's two lines and the setting its link leads to;
// the tablet's Connection; the TV's rows and its update screen.

// The phone: GM1 Standard's CONNECTION, both switches off (the default); GM2 both on, a stock Android with everything granted
// — the head of CONNECTION muted, VPN access under the switch; GM3 on, a Xiaomi with the battery optimised and MIUI's
// Autostart unread, both warning-fg at the head (B-0151, q160); GM4 the update window at Install, connected, ready —
// K47's own line; GM5 the same window not ready, the line with the setting's link; GM6 the link led to the settings,
// CONNECTION in view, the block found; GM7 the window at Install with the tunnel down and both switches on — it connects
// after the install.
const autostartPhone = ({ platform = 'android', ...props }) => (
  <MobileSettings section="Connection" connectionLead={<AutostartHead phone on={props.on} platform={platform} states={props.states} />} autostart={<AutostartGroup phone {...props} />} />
);

const AutostartWindowOverHome = ({ ready, connected = true }) => (
  <div style={FILL}>
    <MobileServerHome state={connected ? 'connected' : 'disconnected'} />
    <div style={MOBILE_OVERLAY_BOX}>
      <AutostartUpdateWindow ready={ready} connected={connected} />
    </div>
  </div>
);

Object.assign(XP.screens, {
  GM1: () => autostartPhone({}),
  GM2: () => autostartPhone({ connect: true, on: true }),
  GM3: () => autostartPhone({ on: true, platform: 'xiaomi', states: AUTOSTART_STATES.xiaomi }),
  GM4: () => <AutostartWindowOverHome ready={autostartReady(true, 'android', AUTOSTART_STATES.granted)} />,
  GM5: () => <AutostartWindowOverHome ready={autostartReady(false, 'android', AUTOSTART_STATES.granted)} />,
  GM6: () => autostartPhone({ state: 'found' }),
  GM8: () => autostartPhone({ on: true, connect: true, state: 'found', states: { ...AUTOSTART_STATES.granted, notifications: 'missing' } }),
  GM7: () => <AutostartWindowOverHome connected={false} ready />,
});

// The tablet: GB1 Settings › Connection in the 640 column — a Xiaomi's head, the battery and Autostart warning-fg while the
// switch is on; the mode's block, the switch with VPN access under it, the connection's group.
XP.screens.GB1 = () => (
  <TabletSettings section="connection" more>
    <AutostartHead on platform="xiaomi" states={AUTOSTART_STATES.xiaomi} />
    <ConnectionModeGroup wide />
    <AutostartGroup on states={AUTOSTART_STATES.xiaomi} />
    <ConnectionGroup />
  </TabletSettings>
);

// The TV: TV158 Settings › Connection, both switches off at the head of the list, the D-pad on Start automatically; TV159 both on, the VPN consent taken by
// another VPN app, the D-pad on its row — OK opens the VPN disclosure, then Android's dialog; TV160 the update screen at Install, connected, not
// ready: the line and the setting's path; TV161 the same, ready — K47's own line.
const TvAutostartConnection = ({ connect, on, states, focus }) => (
  <TvSettingsPage active="connection">
    <TvConnectionBody autostart={<TvAutostartRows connect={connect} on={on} states={states} focus={focus} />} ownTraffic={<OwnTrafficDesktopRow />} />
  </TvSettingsPage>
);

Object.assign(XP.screens, {
  TV158: () => <TvAutostartConnection focus="autostart" />,
  TV159: () => <TvAutostartConnection connect on states={AUTOSTART_STATES.tvMissing} focus="vpn" />,
  TV160: () => <TvUpdateScreen source="apk" step="install" connected status={<AutostartUpdateLine tv />} />,
  TV161: () => <TvUpdateScreen source="apk" step="install" connected />,
});
