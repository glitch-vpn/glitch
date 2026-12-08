// Area: settings | RM1–RM5, RS1–RS4, RP1, TV148–TV151 · App's own traffic (K50, B-0460, a proposal): the setting's row,
// its sheet, drawer and TV level, the toast when the chosen path does not answer, and the row the toast's Settings leads to, found.

// The phone: RM1 Advanced's CONNECTION with the row last, at rest; RM2 Standard's sheet, Through a server with the one
// exception under the server; RM3 Advanced's sheet, the proxy among the choices; RM4 the toast over Home; RM5 the
// toast's Settings led to the settings, CONNECTION in view and the row found.
const OWN_TRAFFIC_TOAST_PHONE = <Toast {...OWN_TRAFFIC_TOAST} width={MOBILE_TOAST_WIDTH} />;

Object.assign(XP.screens, {
  RM1: () => <MobileSettings {...UPDATES_CUT} advanced ownTraffic={<OwnTrafficRow />} />,
  RM2: () => <MobileSettings section="Connection" ownTraffic={<OwnTrafficRow />} sheet={<OwnTrafficSheet />} />,
  RM3: () => <MobileSettings {...UPDATES_CUT} advanced ownTraffic={<OwnTrafficRow />} sheet={<OwnTrafficSheet advanced />} />,
  RM4: () => (
    <div style={FILL}>
      <MobileServerHome state="connected" />
      <div style={MOBILE_TOAST_BOX}>{OWN_TRAFFIC_TOAST_PHONE}</div>
    </div>
  ),
  RM5: () => <MobileSettings section="Connection" ownTraffic={<OwnTrafficRow state="found" />} />,
});

// The desktop: RS1 simple's Connection tab, the row in a block of its own under the mode; RS2 its drawer, Standard's
// two choices; RS3 the toast over Home, 16 under the window's header; RS4 the toast's Settings led to Settings › Connection, the row
// found; RP1 advanced's Connection tab with the row last and its drawer, the proxy among the choices.
const OWN_TRAFFIC_DESKTOP_TOAST_BOX = { position: 'absolute', top: 'calc(var(--win-header) + var(--spacing-md))', left: 'var(--spacing-md)', right: 'var(--spacing-md)', display: 'flex', justifyContent: 'center', zIndex: 25 };

const SimpleConnection = ({ state, drawer }) => (
  <SettingsWindow tab="connection" drawer={drawer}>
    <SettingsPage>
      <ConnectionTab simpleGroup={<OwnTrafficSimpleGroup state={state} />} />
    </SettingsPage>
  </SettingsWindow>
);

Object.assign(XP.screens, {
  RS1: () => <SimpleConnection />,
  RS2: () => <SimpleConnection drawer={<OwnTrafficDrawer />} />,
  RS3: () => (
    <div style={FILL}>
      <SimpleServerHome state="connected" />
      <div style={OWN_TRAFFIC_DESKTOP_TOAST_BOX}>
        <Toast {...OWN_TRAFFIC_TOAST} />
      </div>
    </div>
  ),
  RS4: () => <SimpleConnection state="found" />,
  RP1: () => (
    <SettingsWindow advanced tab="connection" drawer={<OwnTrafficDrawer advanced />}>
      <SettingsPage>
        <ConnectionTab advanced ownTraffic={<OwnTrafficDesktopRow />} />
      </SettingsPage>
    </SettingsWindow>
  ),
});

// The TV: TV148 Settings › Connection with the row last and the D-pad on it — where the toast's Settings lands too; TV149 OK on it,
// the choice in place, Through a server in force with its pool and the exception under the choices; TV150 OK on Through
// a server, the pools in place; TV151 the toast over Home, the D-pad on Settings at once.
XP.screens.TV148 = () => (
  <TvSettingsPage active="connection">
    <TvConnectionBody mode="vpn" focus="ownTraffic" ownTraffic={<OwnTrafficDesktopRow />} />
  </TvSettingsPage>
);

XP.screens.TV149 = () => <TvOwnTrafficChoice />;

XP.screens.TV150 = () => <TvOwnTrafficServers />;

XP.screens.TV151 = () => (
  <TvHome
    state="connected"
    overlay={
      <TvToastLayer>
        <Toast {...OWN_TRAFFIC_TOAST} remote />
      </TvToastLayer>
    }
  >
    <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />}>
      <TvServerList connected="Amsterdam 1" />
    </TvPoolPane>
  </TvHome>
);
