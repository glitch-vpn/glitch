// Area: settings | K15 · Connection: HWID, IPv6 and UDP, the desktop's rows, the phone's CONNECTION group with the kill switch,
// the Connection tab. The TLS fingerprint and the ping address, the updates' route and the connection mode are
// in the K15-connection-*.jsx beside it. Its rules: K15-connection.rules.md.

const CONNECTION_SETTINGS = {
  hwid: { icon: 'person_alert', label: 'Share HWID with providers', description: HWID_DESCRIPTION },
  ipv6: { icon: 'globe_2_question', label: 'Disable IPv6', description: 'Prevents IPv6 leaks' },
  udp: { icon: 'phone_cancel', label: 'Disable UDP', danger: 'Breaks QUIC, DoH and WebRTC' },
};

const CONNECTION_DEFAULTS = { hwid: true, ipv6: false, udp: false };

// The Connection tab (advanced only): one F19 block of rows, three ending in their toggle, then the TLS
// fingerprint (`fingerprint`: its value, the select's state, the engine whose names it offers), the ping
// address (`probe`: the stored address, '' for the default), and the row of how updates download (`updates`,
// the route); the last two open their drawers. An open select hangs over the block's edge, so the block does
// not clip then.
// `ownTraffic`: K50's row in the place of how updates download (B-0460, a proposal).
function ConnectionRows({ values = CONNECTION_DEFAULTS, fingerprint = {}, probe = '', updates = 'direct', ownTraffic }) {
  return (
    <SettingsGroup style={fingerprint.state === 'open' ? { overflow: 'visible' } : undefined}>
      {Object.entries(CONNECTION_SETTINGS).map(([id, s]) => (
        <SettingsGroupRow key={id} density="desktop" icon={s.icon} label={s.label} description={s.description || s.danger} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={values[id]} />} />
      ))}
      <FingerprintDesktopRow {...fingerprint} />
      <ProbeAddressDesktopRow stored={probe} />
      {ownTraffic || <UpdatesDesktopRow route={updates} />}
    </SettingsGroup>
  );
}

// The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under
// the label — the description in muted-fg, or the danger note in danger.
function ConnectionRow({ id, on = CONNECTION_DEFAULTS[id] }) {
  const s = CONNECTION_SETTINGS[id];
  return <SettingsGroupRow icon={s.icon} label={s.label} description={s.description || s.danger} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={on} />} />;
}

// ── K15: the kill switch on the phone ──

// Android holds traffic while the VPN is down only through its own «Always-on VPN» with «Block connections
// without VPN», which the user alone can turn on. So the row is not a toggle: it reads the state off the
// service (Android 10 and later report always-on and lockdown to it; with lockdown on the system keeps the
// service running, so a stopped service means Off) and a tap opens the system's VPN settings, ↗. On
// Android 9 and earlier the state cannot be read, and the row shows no value (`on` null). Strings are drafts.
const KILL_SWITCH = { icon: 'block', label: 'Kill switch', description: 'Set in Android VPN settings' };

function KillSwitchRow({ on = false, state, density }) {
  return <SettingsGroupRow icon={KILL_SWITCH.icon} label={KILL_SWITCH.label} description={KILL_SWITCH.description} value={on == null ? null : on ? 'On' : 'Off'} trail="external" state={state} density={density} />;
}

// The background-download switch as a row of the phone's CONNECTION group: icon, label, toggle, 48.
function WifiOnlyRow({ on = false }) {
  return <SettingsGroupRow icon={BACKGROUND_WIFI_ONLY.icon} label={BACKGROUND_WIFI_ONLY.label} control={<Toggle on={on} />} />;
}

// The phone's CONNECTION section: one F19 group, its rows depending on the mode. In Advanced the engine (K14)
// and, right under it, the balancer strategies it runs — both under Auto, a pinned engine's alone — then the
// TLS fingerprint, whose names follow the engine. What Advanced set stays in force in Standard: the rows are
// hidden, their values are not reset. `engine`: the Engine row's choice; `updates`: the route of the Advanced
// row of how updates download; `killSwitch`: the state the kill switch row reads (KillSwitchRow); `probe`:
// the stored ping address, '' for the default (ProbeAddressRow). The Advanced rows are a list, not a fragment:
// SettingsGroup flattens lists and draws its dividers between the rows it gets, and a fragment is one row.
// `ownTraffic`: K50's row, last in both modes, in the place of Advanced's updates row (B-0460, a proposal).
function ConnectionGroup({ advanced = false, values = CONNECTION_DEFAULTS, wifiOnly = false, engine = 'auto', updates = 'direct', fingerprint = FROM_SERVER, killSwitch = false, probe = '', ownTraffic }) {
  const advancedRows = advanced
    ? [
        Object.keys(CONNECTION_SETTINGS).map((id) => <ConnectionRow key={id} id={id} on={values[id]} />),
        <EngineRow key="engine" selected={engine} />,
        balancerEngines(engine).map((id) => <BalancerStrategyRow key={id} engine={id} />),
        <FingerprintRow key="fingerprint" value={fingerprint} />,
        <ProbeAddressRow key="probe" stored={probe} />,
      ]
    : [];
  return (
    <SettingsGroup>
      <KillSwitchRow on={killSwitch} />
      {advancedRows}
      <WifiOnlyRow on={wifiOnly} />
      {ownTraffic || (advanced && <UpdatesRouteRow route={updates} />)}
    </SettingsGroup>
  );
}

// The desktop's Connection tab: the mode's block, and in advanced 24 under it the connection's rows (ConnectionRows).
// Simple has the tab for the mode alone; what advanced set below it stays in force there (B-0368).
// `simpleGroup`: a block under the mode's in simple (K50's row, B-0460, a proposal).
function ConnectionTab({ advanced = false, mode = 'vpn', proxy = {}, hotspot = {}, simpleGroup, ...rows }) {
  return (
    <Sections>
      <ConnectionModeGroup mode={mode} platform="windows" density="desktop" hotspot={hotspot} {...proxy} />
      {advanced ? <ConnectionRows {...rows} /> : simpleGroup}
    </Sections>
  );
}

XP.specs.K15 = () => (
  <Spec>
    <Specimen caption="F3 toggler и чекбокс — реплики system/F3-toggles.jsx: calm / hover / focus / disabled, выкл и вкл">
      <Stage padding={16}>
        <SpecGrid
          columns={['calm', 'hover', 'focus', 'disabled']}
          labelWidth={96}
          colWidth={72}
          rows={[
            { label: 'toggler off', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Toggle state={s} />) },
            { label: 'toggler on', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Toggle on state={s} />) },
            { label: 'checkbox off', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Checkbox state={s} />) },
            { label: 'checkbox on', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Checkbox on state={s} />) },
          ]}
        />
      </Stage>
    </Specimen>
    <Specimen caption="Connection · desktop advanced — значения по умолчанию: HWID вкл, IPv6 выкл, UDP выкл, TLS fingerprint — From the server, Ping address — адрес по умолчанию, Download updates — Direct">
      <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
        <ConnectionRows />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Connection mode · телефон (ЧЕРНОВИК) — VPN: одна строка / Proxy: строка Proxy со значением в силе и › / Proxy, Android сообщает блокировку сети — предупреждение под сегментами">
        <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup /></div>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup mode="proxy" /></div>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup mode="proxy" blocked /></div>
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Connection mode · desktop (ЧЕРНОВИК) — System proxy, слушает Wi-Fi / Proxy без Auth, строка под курсором">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 2 + 56} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><ConnectionModeGroup mode="system" platform="windows" density="desktop" listen="wifi" /></div>
            <div style={{ width: SETTINGS_COLUMN }}><ConnectionModeGroup mode="proxy" platform="windows" density="desktop" auth={false} rowState="hover" /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Панель Proxy · телефон, Standard — слова simple: строка под Localhost и All interfaces; пароль скопирован">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <ProxySettings simple copied="password" />
        </Stage>
      </Specimen>
      <Specimen caption="Панель Proxy · desktop, advanced — слушает Wi-Fi: Auth включена и заперта; порт занят">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 32} padding={16}>
          <ProxySettings density="desktop" platform="windows" listen="wifi" portError={PROXY.portInUse} />
        </Stage>
      </Specimen>
      <Specimen caption="Выключение Auth — только на localhost: нейтральный диалог F13, Cancel и Turn off">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
          <AuthOffDialog />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="TLS fingerprint · desktop — селект открыт (Engine Auto: имена, общие для обоих движков) / Engine Xray-Core: выбран chrome / Engine AmneziaWG: недоступен">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup style={{ overflow: 'visible' }}>
            <FingerprintDesktopRow state="open" />
            <div style={{ height: 368 }} />
            <FingerprintDesktopRow value="chrome" engine="xray" />
            <FingerprintDesktopRow engine="awg" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="TLS fingerprint · телефон, Advanced — строка CONNECTION со значением и › / под курсором; шторка F6 без × — имена пунктами F18 48, текущий отмечен">
        <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start' }}>
          <Stage width={PHONE_COLUMN + 32} padding={16}>
            <SettingsGroup>
              <FingerprintRow />
              <FingerprintRow value="chrome" state="hover" />
            </SettingsGroup>
          </Stage>
          <Stage width={390} padding={0} style={{ position: 'relative', height: 720, overflow: 'hidden' }}>
            <FingerprintSheet value="chrome" />
          </Stage>
        </div>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Ping address · desktop (ЧЕРНОВИК) — строка с описанием, в конце адрес в силе и ›: адрес по умолчанию / свой адрес; вся строка открывает дровер F12">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <ProbeAddressDesktopRow />
            <ProbeAddressDesktopRow stored={PROBE_SAMPLES.own} />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="Ping address · телефон, Advanced — строка CONNECTION: адрес в силе второй строкой, под ним описание, ›: по умолчанию / свой адрес / под курсором">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <ProbeAddressRow />
            <ProbeAddressRow stored={PROBE_SAMPLES.own} />
            <ProbeAddressRow state="hover" />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="шторка F6 без × — Default: адрес по умолчанию второй строкой">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 300, overflow: 'hidden' }}>
          <ProbeAddressSheet />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Custom: поле адреса под выбором">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 360, overflow: 'hidden' }}>
          <ProbeAddressSheet custom={PROBE_SAMPLES.own} />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — адрес не читается: кольцо и сообщение danger, Save неактивна">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 360, overflow: 'hidden' }}>
          <ProbeAddressSheet custom={PROBE_SAMPLES.unreadable} error />
        </Stage>
      </Specimen>
      <Specimen caption="дровер F12 · desktop — Custom">
        <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 300, overflow: 'hidden' }}>
          <ProbeAddressDrawer custom={PROBE_SAMPLES.own} />
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="Kill switch · телефон — Off / On / Android 9 и ниже, состояние не прочитать / под курсором; нажатие открывает системные настройки VPN ↗">
      <Stage width={PHONE_COLUMN + 32} padding={16}>
        <SettingsGroup>
          <KillSwitchRow />
          <KillSwitchRow on />
          <KillSwitchRow on={null} />
          <KillSwitchRow state="hover" />
        </SettingsGroup>
      </Stage>
    </Specimen>
    <Specimen caption="CONNECTION · phone — одна группа F19: Standard — Kill switch и фоновые загрузки; Advanced — Kill switch, HWID, IPv6, UDP, Engine и его стратегии, TLS fingerprint, Ping address, фоновые загрузки, Download updates (переход Routing — следующий блок, K21); справа Advanced с Engine Mihomo — одна строка стратегии">
      <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup advanced killSwitch /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup advanced killSwitch engine="mihomo" /></Section></div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Download updates · строка CONNECTION, Advanced — значение и ›; под курсором">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <UpdatesRouteRow />
            <UpdatesRouteRow route="proxy" />
            <UpdatesRouteRow route="server" state="hover" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Direct">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
          <UpdatesSheet />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Through my proxy: поле адреса под выбором">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 410, overflow: 'hidden' }}>
          <UpdatesSheet route="proxy" />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Through a server: кнопка сервера под выбором; ниже — Auto провайдера">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <Stage width={390} padding={0} style={{ position: 'relative', height: 400, overflow: 'hidden' }}>
            <UpdatesSheet route="server" />
          </Stage>
          <Stage width={390} padding={16} style={SET_SURFACE}>
            <div style={{ paddingLeft: CHOICE_INSET }}>
              <UpdatesServerButton server={UPDATES_SERVERS.providerAuto} />
            </div>
          </Stage>
        </div>
      </Specimen>
      <Specimen caption="Сброс выбора — тост F8 warning: сервер провайдера пропал / свой сервер удалён">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <Toast tone="warning" title={UPDATES_RESET.provider} width={PHONE_COLUMN} />
            <Toast tone="warning" title={UPDATES_RESET.own} width={PHONE_COLUMN} />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K15-connection.rules.md')} />
  </Spec>
);

Object.assign(window, {
  CONNECTION_SETTINGS,
  CONNECTION_DEFAULTS,
  ConnectionRows,
  ConnectionRow,
  KillSwitchRow,
  WifiOnlyRow,
  ConnectionGroup,
  ConnectionTab,
});
