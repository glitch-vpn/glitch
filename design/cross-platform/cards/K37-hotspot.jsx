// Area: notify | K37 · The Wi-Fi hotspot (B-0486, Windows only): Windows Mobile Hotspot, running while its switch is on whatever
// the tunnel does. While the tunnel is up whatever joins it goes through the tunnel and the user's routing; while
// it is down «Block connections without VPN» decides: no internet, or out directly. Its switch is the last row of
// the connection mode's block in Settings › Connection (K15, HotspotSwitchRow); while the switch is on, the rail
// carries the hotspot's screen (K2). The card's specimens, drawn with K37-hotspot-page.jsx. Its rules:
// K37-hotspot.rules.md.

const PANEL_STAGE = { width: SET_DRAWER_BODY, display: 'flex', flexDirection: 'column', gap: 12 };

XP.specs.K37 = () => (
  <Spec>
    <Specimen caption="Переключатель в Settings › Connection · desktop (ЧЕРНОВИК) — последняя строка блока режима: VPN, выключен / VPN, включён / Proxy, включён — туннеля нет, решает блокировка на экране / нет адаптера / запрещено Windows">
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
      <Specimen caption="Строка состояния и её действие — работает, VPN подключён: Share Wi-Fi / то же, Share Wi-Fi под курсором / работает, VPN отключён, блокировка включена / то же, блокировка выключена / запускается: Share Wi-Fi 0.4 / не запустилась: причина и Retry">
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
      <Specimen caption="Блок точки доступа на экране — состояние, сеть одной строкой-сводкой F19 с одним ›, переключатель блокировки: по умолчанию / 5 GHz, строка сети под курсором / VPN отключён, блокировка выключена, один диапазон — строки Band нет, имя у предела 32 байт">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock band="5" network="hover" /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock tunnel={false} blockWithoutVpn={false} bands={HOTSPOT_BANDS.slice(1, 2)} name={HOTSPOT_NETWORK.longName} /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption={`Панель «Wi-Fi network» · тело дровера ${SET_DRAWER_BODY} и Save — фокус в Network name, имя изменено / имя у предела 32 байт, пароль короче 8: Save 0.4 / пароль показан и скопирован`}>
      <Stage platform="desktop" width={SET_DRAWER_BODY * 3 + 80} padding={16} style={SET_SURFACE}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={PANEL_STAGE}><HotspotNetworkSettings focus="name" name={HOTSPOT_NETWORK.edited} />{hotspotSave()}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings name={HOTSPOT_NETWORK.longName} nameMessage={`${HOTSPOT.nameLimit}/${HOTSPOT.nameLimit}`} password="k7rm2x" passwordMessage={HOTSPOT.passwordShort} />{hotspotSave('disabled')}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings shown copied />{hotspotSave('disabled')}</div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`Share Wi-Fi · тело дровера ${SET_DRAWER_BODY} — в коде ${wifiQrText(HOTSPOT_NETWORK.name, HOTSPOT_NETWORK.password)} для камеры телефона, под ним имя и пароль / пароль скопирован`}>
        <Stage platform="desktop" width={SET_DRAWER_BODY * 2 + 56} padding={16} style={SET_SURFACE}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare /></div>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare copied="password" /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Устройства — три в сети и одно заблокированное, Block под курсором / в сети никого / не работает: только заблокированные, без счёта">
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
