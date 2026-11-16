// Cross-platform app — the «Точка доступа Wi-Fi» flow's frames (HS* simple, HP* advanced; Windows only). The rail
// carries the hotspot's screen while its switch in Settings › Connection is on (K15, frames NS14, NS15, NP36); the
// screen is a settings-like page in the 640 column (K37), with the bottom-status-bar under it on simple. Its panels —
// the network's and Share Wi-Fi — are F12 drawers over the screen itself.

// The window: header, the rail with the hotspot's screen active, the page; simple keeps its status bar, which reads
// connected while the hotspot can run. `drawer`: a K37 panel over the page, the rail and the header outside it.
function HotspotWindow({ advanced = false, connected = true, drawer, children }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="hotspot" mode={advanced ? 'advanced' : 'simple'} hotspot />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <SettingsPage>{children}</SettingsPage>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
      {!advanced && <StatusBar variant="desktop-collapsed" connected={connected} />}
    </div>
  );
}

Object.assign(XP.screens, {
  HS1: () => (
    <HotspotWindow>
      <HotspotPage hovered={1} />
    </HotspotWindow>
  ),
  HS2: () => (
    <HotspotWindow>
      <HotspotPage devices={[]} />
    </HotspotWindow>
  ),
  HS3: () => (
    <HotspotWindow connected={false}>
      <HotspotPage state="waiting" />
    </HotspotWindow>
  ),
  HS4: () => (
    <HotspotWindow>
      <HotspotPage state="starting" devices={[]} />
    </HotspotWindow>
  ),
  HS5: () => (
    <HotspotWindow>
      <HotspotPage state="error" devices={[]} />
    </HotspotWindow>
  ),
  HS6: () => (
    <HotspotWindow drawer={<HotspotNetworkDrawer focus="name" name={HOTSPOT_NETWORK.edited} />}>
      <HotspotPage />
    </HotspotWindow>
  ),
  HS7: () => (
    <HotspotWindow drawer={<HotspotShareDrawer copied="password" />}>
      <HotspotPage />
    </HotspotWindow>
  ),
  HP1: () => (
    <HotspotWindow advanced>
      <HotspotPage band="5" network="hover" />
    </HotspotWindow>
  ),
  HP2: () => (
    <HotspotWindow advanced drawer={<HotspotNetworkDrawer focus="password" password="k7rm2x" passwordMessage={HOTSPOT.passwordShort} band="5" save="disabled" />}>
      <HotspotPage band="5" />
    </HotspotWindow>
  ),
});
