// Area: tablet | TB18, TB19, TB36, TB40, TB44–TB46 · Settings on an Android tablet, flow N's tablet row: the proxy's panel from Connection and the
// open-source licences from About, each in the right drawer at touch density over the 640 column (K36); About with the
// Telegram group.

// TB19 Settings › Connection in Proxy (K15, B-0030): the phone's CONNECTION — the mode's block with the Proxy row,
// then 24 under it the connection's group — in the 640 column; the Proxy row has opened the proxy's panel in the
// right drawer at touch density, in TB19 the login just copied.
const ProxyPanelTablet = (panel) => (
  <TabletSettings
    section="connection"
    more
    overlay={
      <RightDrawer touch title={PROXY.row.label}>
        <ProxySettings {...panel} />
      </RightDrawer>
    }
  >
    <ConnectionModeGroup mode="proxy" wide />
    <ConnectionGroup mode="proxy" />
  </TabletSettings>
);

XP.screens.TB19 = () => <ProxyPanelTablet copied="login" />;
// TB40: the login left out what it cannot hold (#828): «ivan@home» was typed.
XP.screens.TB40 = () => <ProxyPanelTablet leftOut="login" />;


// TB18 Settings › About, the open-source licences (K20): About's blocks in the 640 column, the licences' list in
// the right drawer at touch density — rows 56, the overlines over F19 blocks, Wintun absent on Android.
XP.screens.TB18 = () => (
  <TabletSettings section="about" overlay={<LicencesDrawer touch platform="android" />}>
    <AboutPhone />
  </TabletSettings>
);

// A rule whose geo file is still coming (K16, #1001), the phone's rows in the 640 column: TB44 on its way, TB45 there with the
// tunnel up — the phone's toast, 16 under the status bar and centred on the screen (K36) —, TB46 it did not come.
const RoutingTablet = ({ toast, ...routing }) => (
  <TabletSettings section="routing" more overlay={toast && <div style={{ ...MOBILE_TOAST_BOX, top: 16, alignItems: 'center' }}>{toast}</div>}>
    <StandardRouting form="phone" {...routing} />
  </TabletSettings>
);

XP.screens.TB44 = () => <RoutingTablet entries={waitingEntries(ADS_FILE.downloading)} adsFile={ADS_FILE.downloading} />;
XP.screens.TB45 = () => <RoutingTablet entries={waitingEntries()} toast={<Toast tone="warning" title="Applies on next connection" action="Reconnect" width={MOBILE_TOAST_WIDTH} />} />;
XP.screens.TB46 = () => <RoutingTablet entries={waitingEntries(ADS_FILE.failed)} adsFile={ADS_FILE.failed} />;

// TB36 Settings › About with the Telegram group (K20, B-0687): the phone's blocks in the 640 column, the last
// one «Telegram group» ↗ over Open-source licences ›.
XP.screens.TB36 = () => (
  <TabletSettings section="about">
    <AboutPhone />
  </TabletSettings>
);

