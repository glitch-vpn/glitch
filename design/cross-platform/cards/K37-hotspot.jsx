// Area: notify | K37 · The Wi-Fi hotspot (B-0486, Windows only): Windows Mobile Hotspot, running while its switch is on whatever
// the tunnel does. While the tunnel is up whatever joins it goes through the tunnel and the user's routing; while
// it is down «Block connections without VPN» decides: no internet, or out directly. Its switch is the last row of
// the connection mode's block in Settings › Connection (K15, HotspotSwitchRow); while the switch is on, the rail
// carries the hotspot's screen (K2). The card's specimens, drawn with K37-hotspot-page.jsx. Its rules:
// K37-hotspot.rules.md.

const PANEL_STAGE = { width: SET_DRAWER_BODY, display: 'flex', flexDirection: 'column', gap: 12 };

XP.specs.K37 = () => (
  <Spec>
    <Specimen caption="Switch in Settings › Connection · desktop (DRAFT) — last row of the mode block: VPN, off / VPN, on / Proxy, on — no tunnel, the block on screen decides / no adapter / Windows forbids it">
      <Stage platform="desktop" width={SETTINGS_COLUMN * 2 + 56} padding={16}>
        <div style={{ display: 'grid', gridTemplateColumns: `${SETTINGS_COLUMN}px ${SETTINGS_COLUMN}px`, gap: 24, alignItems: 'start' }}>
          <ConnectionModeGroup platform="windows" density="desktop" />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ on: true }} />
          <ConnectionModeGroup mode="proxy" platform="windows" density="desktop" hotspot={{ on: true }} />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ unavailable: 'noAdapter' }} />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ unavailable: 'policy' }} />
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="State row and its action — running, VPN connected: Share Wi-Fi / same, Share Wi-Fi on hover / running, VPN off, block on / same, block off / starting: Share Wi-Fi 0.4 / did not start: reason and Retry">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <HotspotStateRow state="running" />
            <HotspotStateRow state="running" action="hover" />
            <HotspotStateRow state="blocked" />
            <HotspotStateRow state="direct" />
            <HotspotStateRow state="starting" />
            <HotspotStateRow state="error" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="Hotspot block on the screen — state, network one F19 summary row, one ›, block switch: default / 5 GHz, network row on hover / VPN off, block off, one band — no Band row, name at the 32-byte limit / VPN off, the kill switch on: the block switch held on, disabled, with its reason (approved 2026-12-10 B-0701)">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 4 + 104} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock band="5" network="hover" /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock tunnel={false} blockWithoutVpn={false} bands={HOTSPOT_BANDS.slice(1, 2)} name={HOTSPOT_NETWORK.longName} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock tunnel={false} killSwitch /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption={`Panel «Wi-Fi network» · drawer ${SET_DRAWER_BODY} and Save — focus in Network name, name edited / name at the 32-byte limit, password under 8: Save 0.4 / password shown and copied`}>
      <Stage platform="desktop" width={SET_DRAWER_BODY * 3 + 80} padding={16} style={SET_SURFACE}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={PANEL_STAGE}><HotspotNetworkSettings focus="name" name={HOTSPOT_NETWORK.edited} />{hotspotSave()}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings name={HOTSPOT_NETWORK.longName} nameMessage={`${HOTSPOT.nameLimit}/${HOTSPOT.nameLimit}`} password="k7rm2x" passwordMessage={HOTSPOT.passwordShort} />{hotspotSave('disabled')}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings shown copied />{hotspotSave('disabled')}</div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`Share Wi-Fi · drawer ${SET_DRAWER_BODY} — in code ${wifiQrText(HOTSPOT_NETWORK.name, HOTSPOT_NETWORK.password)} for a phone camera, under it name and password / password copied`}>
        <Stage platform="desktop" width={SET_DRAWER_BODY * 2 + 56} padding={16} style={SET_SURFACE}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare /></div>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare copied="password" /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Devices — three on the network and one blocked, Block on hover / nobody on the network / not running: blocked only, no count">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices hovered={1} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices devices={[]} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices running={false} /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K37-hotspot.rules.md')} />
  </Spec>
);
