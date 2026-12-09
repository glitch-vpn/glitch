// Area: tablet | TB18, TB19, TB34 · Settings on an Android tablet, flow N's tablet row: the proxy's panel from Connection and the
// open-source licences from About, each in the right drawer at touch density over the 640 column (K36); About with the
// Telegram group.

// TB19 Settings › Connection in Proxy (K15, B-0030): the phone's CONNECTION — the mode's block with the Proxy row,
// then 24 under it the connection's group — in the 640 column; the Proxy row has opened the proxy's panel in the
// right drawer at touch density, Standard's words, the login just copied.
XP.screens.TB19 = () => (
  <TabletSettings
    section="connection"
    more
    overlay={
      <RightDrawer touch title={PROXY.row.label}>
        <ProxySettings simple copied="login" />
      </RightDrawer>
    }
  >
    <ConnectionModeGroup mode="proxy" wide />
    <ConnectionGroup />
  </TabletSettings>
);


// TB18 Settings › About, the open-source licences (K20): About's blocks in the 640 column, the licences' list in
// the right drawer at touch density — rows 56, the overlines over F19 blocks, Wintun absent on Android.
XP.screens.TB18 = () => (
  <TabletSettings section="about" overlay={<LicencesDrawer touch platform="android" />}>
    <AboutPhone />
  </TabletSettings>
);

// TB34 Settings › About with the Telegram group (K20, B-0687, a proposal): the phone's blocks in the 640 column, the last
// one «Telegram group» ↗ over Open-source licences ›.
XP.screens.TB34 = () => (
  <TabletSettings section="about">
    <AboutPhone community />
  </TabletSettings>
);

