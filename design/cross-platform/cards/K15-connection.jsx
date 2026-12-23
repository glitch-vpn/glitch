// Area: settings | K15 · Connection: HWID, IPv6 and UDP, the desktop's rows, the phone's CONNECTION group with the kill switch,
// the Connection tab. The TLS fingerprint and the ping address, the updates' route and the connection mode are
// in the K15-connection-*.jsx beside it. Its rules: K15-connection.rules.md.

const CONNECTION_SETTINGS = {
  hwid: { icon: 'person_alert', label: 'Share HWID with providers', description: HWID_DESCRIPTION },
  ipv6: { icon: 'globe_2_question', label: 'Disable IPv6', description: 'Prevents IPv6 leaks' },
  udp: { icon: 'phone_cancel', label: 'Disable UDP', danger: 'Breaks QUIC, DoH and WebRTC' },
};

// A setting's line under its label. In a proxy mode Disable IPv6 has none: the switch refuses IPv6 sent through the proxy,
// while other programs' IPv6 goes direct, so «Prevents IPv6 leaks» holds for the VPN alone (#34).
const connectionSettingLine = (id, mode) => (id === 'ipv6' && mode !== 'vpn' ? undefined : CONNECTION_SETTINGS[id].description || CONNECTION_SETTINGS[id].danger);

const CONNECTION_DEFAULTS = { hwid: true, ipv6: false, udp: false };

// The Connection tab (advanced only): one F19 block of rows, three ending in their toggle, then the TLS
// fingerprint (`fingerprint`: its value, the select's state, the engine whose names it offers), the ping
// address (`probe`: the stored address, '' for the default), and the row of how updates download (`updates`,
// the route); the last two open their drawers. An open select hangs over the block's edge, so the block does
// not clip then.
// `ownTraffic`: K50's row in the place of how updates download (B-0460, a proposal). `killSwitch`: the Windows kill
// switch's row first (KillSwitchDesktopRow's props; B-0186). `mode`: the connection mode, which decides Disable IPv6's line.
function ConnectionRows({ mode = 'vpn', values = CONNECTION_DEFAULTS, fingerprint = {}, probe = '', updates = 'direct', ownTraffic, killSwitch }) {
  return (
    <SettingsGroup style={fingerprint.state === 'open' ? { overflow: 'visible' } : undefined}>
      {killSwitch && <KillSwitchDesktopRow {...killSwitch} />}
      {Object.entries(CONNECTION_SETTINGS).map(([id, s]) => (
        <SettingsGroupRow key={id} density="desktop" icon={s.icon} label={s.label} description={connectionSettingLine(id, mode)} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={values[id]} />} />
      ))}
      <FingerprintDesktopRow {...fingerprint} />
      <ProbeAddressDesktopRow stored={probe} />
      {ownTraffic || <UpdatesDesktopRow route={updates} />}
    </SettingsGroup>
  );
}

// The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under
// the label — the description in muted-fg, or the danger note in danger. `mode` as ConnectionRows'. `density`: the TV's plain list takes the desktop's (K35).
function ConnectionRow({ id, mode = 'vpn', on = CONNECTION_DEFAULTS[id], density }) {
  const s = CONNECTION_SETTINGS[id];
  return <SettingsGroupRow density={density} icon={s.icon} label={s.label} description={connectionSettingLine(id, mode)} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={on} />} />;
}

// ── K15: the kill switch on the phone ──

// Android holds traffic while the VPN is down only through its own «Always-on VPN» with «Block connections
// without VPN», which the user alone can turn on. So the row is not a toggle: it reads the state off the
// service and a tap opens the system's VPN settings, ↗. Android 10 and later tell the service about always-on
// and lockdown only while its tunnel is up, so not connected, or on Android 9 and earlier, the row shows no
// value (`on` null): Off would be a guess. Strings are drafts.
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
// the stored ping address, '' for the default (ProbeAddressRow). `mode` and `blocked`: in a proxy mode the kill
// switch's row stands only while Android reports the block, and Disable IPv6 has no line (#34). The Advanced rows are a list, not a fragment:
// SettingsGroup flattens lists and draws its dividers between the rows it gets, and a fragment is one row.
// `ownTraffic`: K50's row, last in both modes, in the place of Advanced's updates row (B-0460, a proposal).
function ConnectionGroup({ advanced = false, values = CONNECTION_DEFAULTS, wifiOnly = false, engine = 'auto', updates = 'direct', fingerprint = FROM_SERVER, killSwitch = false, probe = '', mode = 'vpn', blocked = false, ownTraffic }) {
  const advancedRows = advanced
    ? [
        Object.keys(CONNECTION_SETTINGS).map((id) => <ConnectionRow key={id} id={id} mode={mode} on={values[id]} />),
        <EngineRow key="engine" selected={engine} />,
        balancerEngines(engine).map((id) => <BalancerStrategyRow key={id} engine={id} />),
        <FingerprintRow key="fingerprint" value={fingerprint} />,
        <ProbeAddressRow key="probe" stored={probe} />,
      ]
    : [];
  return (
    <SettingsGroup>
      {(mode === 'vpn' || blocked) && <KillSwitchRow on={killSwitch} />}
      {advancedRows}
      <WifiOnlyRow on={wifiOnly} />
      {ownTraffic || (advanced && <UpdatesRouteRow route={updates} />)}
    </SettingsGroup>
  );
}

// The desktop's Connection tab: the mode's block, and in advanced 24 under it the connection's rows (ConnectionRows).
// Simple has the tab for the mode alone; what advanced set below it stays in force there (B-0368).
// `simpleGroup`: a block under the mode's in simple (K50's row, B-0460, a proposal). `killSwitch`: the kill switch's row
// (KillSwitchDesktopRow's props; B-0186) — in simple the connection block with it alone, in advanced the connection
// block's first row. In a proxy mode it stands only while it is on, and the mode's row warns (#34).
function ConnectionTab({ advanced = false, mode = 'vpn', proxy = {}, hotspot = {}, simpleGroup, killSwitch, ...rows }) {
  const on = Boolean(killSwitch && killSwitch.on);
  const shown = mode === 'vpn' || on ? killSwitch : undefined;
  const simpleKillSwitch = shown && (
    <SettingsGroup>
      <KillSwitchDesktopRow simple {...shown} />
    </SettingsGroup>
  );
  return (
    <Sections>
      <ConnectionModeGroup mode={mode} platform="windows" density="desktop" hotspot={hotspot} killSwitch={on} advanced={advanced} {...proxy} />
      {advanced ? <ConnectionRows mode={mode} killSwitch={shown} {...rows} /> : simpleGroup || simpleKillSwitch}
    </Sections>
  );
}

XP.specs.K15 = () => (
  <Spec>
    <Specimen caption="F3 toggle and checkbox — the replicas in system/F3-toggles.jsx: calm / hover / focus / disabled, off and on">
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
    <Specimen caption="Connection · desktop advanced — the defaults: HWID on, IPv6 off, UDP off, TLS fingerprint — From the server, Ping address — the default address, Download updates — Direct">
      <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
        <ConnectionRows />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Connection mode · phone — VPN: one row / Proxy: the mode's line under the segments, a Proxy row with the value in force and › / Proxy, Android reports a network block — a warning in the line's place">
        <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup /></div>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup mode="proxy" /></div>
            <div style={{ width: PHONE_COLUMN }}><ConnectionModeGroup mode="proxy" blocked /></div>
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Connection mode · desktop — System proxy in Standard, the mode's line / the same in Advanced, no line / Proxy with no Auth, the row under the pointer">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><ConnectionModeGroup mode="system" platform="windows" density="desktop" /></div>
            <div style={{ width: SETTINGS_COLUMN }}><ConnectionModeGroup mode="system" platform="windows" density="desktop" advanced /></div>
            <div style={{ width: SETTINGS_COLUMN }}><ConnectionModeGroup mode="proxy" platform="windows" density="desktop" auth={false} rowState="hover" /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Proxy panel · phone — the password copied">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <ProxySettings copied="password" />
        </Stage>
      </Specimen>
      <Specimen caption="Proxy panel · desktop — the port in use">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 32} padding={16}>
          <ProxySettings density="desktop" portError={PROXY.portInUse} />
        </Stage>
      </Specimen>
      <Specimen caption="Proxy panel · phone — the login, then the password, left a character out (approved 2026-12-22, #828)">
        <Stage width={PHONE_COLUMN * 2 + 56} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: PHONE_COLUMN }}><ProxySettings leftOut="login" /></div>
            <div style={{ width: PHONE_COLUMN }}><ProxySettings leftOut="password" /></div>
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Proxy panel · desktop, System proxy — Port alone: Windows' setting has no place for a login">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 32} padding={16}>
          <ProxySettings density="desktop" mode="system" />
        </Stage>
      </Specimen>
      <Specimen caption="Connection mode · desktop — the kill switch on in a proxy mode: a warning as the row's second line (approved 2026-12-17, #34)">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <ConnectionModeGroup mode="system" platform="windows" density="desktop" killSwitch />
        </Stage>
      </Specimen>
      <Specimen caption="Proxy panel · phone, Port — a number out of range / Connect refused: the port taken, the kill switch, Windows (approved 2026-12-17, #34)">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <Stage width={PHONE_COLUMN + 32} padding={16}>
            <ProxySettings auth={false} port="80" portError={PROXY.portRange} />
          </Stage>
          {Object.keys(PROXY_REFUSALS).map((id) => <Toast key={id} {...PROXY_REFUSALS[id]} />)}
        </div>
      </Specimen>
      <Specimen caption="Turning Auth off — a neutral F13 dialog, Cancel and Turn off">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
          <AuthOffDialog />
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="TLS fingerprint · desktop — the select open (Engine Auto: the names both engines share) / Engine Xray-Core: chrome chosen / Engine AmneziaWG: unavailable">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup style={{ overflow: 'visible' }}>
            <FingerprintDesktopRow state="open" />
            <div style={{ height: 368 }} />
            <FingerprintDesktopRow value="chrome" engine="xray" />
            <FingerprintDesktopRow engine="awg" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="TLS fingerprint · phone, Advanced — a CONNECTION row with the value and › / under the pointer; an F6 sheet, no × — the names as F18 items of 48, the current one marked">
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
      <Specimen caption="Ping address · desktop (DRAFT) — a row with a description, the address in force and › at the end: the default / one's own; the whole row opens an F12 drawer">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <ProbeAddressDesktopRow />
            <ProbeAddressDesktopRow stored={PROBE_SAMPLES.own} />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="Ping address · phone, Advanced — a CONNECTION row: the address in force on a second line, the description under it, ›: the default / one's own / under the pointer">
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
      <Specimen caption="an F6 sheet, no × — Default: the default address on a second line">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 300, overflow: 'hidden' }}>
          <ProbeAddressSheet />
        </Stage>
      </Specimen>
      <Specimen caption="the sheet — Custom: the address field under the choice">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 360, overflow: 'hidden' }}>
          <ProbeAddressSheet custom={PROBE_SAMPLES.own} />
        </Stage>
      </Specimen>
      <Specimen caption="the sheet — the address does not read: a danger ring and message, Save inactive">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 360, overflow: 'hidden' }}>
          <ProbeAddressSheet custom={PROBE_SAMPLES.unreadable} error />
        </Stage>
      </Specimen>
      <Specimen caption="an F12 drawer · desktop — Custom">
        <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 300, overflow: 'hidden' }}>
          <ProbeAddressDrawer custom={PROBE_SAMPLES.own} />
        </Stage>
      </Specimen>
    </div>
    <KillSwitchSpecimens />
    <Specimen caption="Kill switch · phone and tablet — connected: Off / On; not connected, or Android 9 and below: no value, Android tells the app only while its tunnel is up / under the pointer; a press opens the system VPN settings ↗">
      <Stage width={PHONE_COLUMN + 32} padding={16}>
        <SettingsGroup>
          <KillSwitchRow />
          <KillSwitchRow on />
          <KillSwitchRow on={null} />
          <KillSwitchRow state="hover" />
        </SettingsGroup>
      </Stage>
    </Specimen>
    <Specimen caption="CONNECTION · phone — one F19 group: Standard — Kill switch and background downloads; Advanced — Kill switch, HWID, IPv6, UDP, Engine and its strategies, TLS fingerprint, Ping address, background downloads, Download updates (the Routing link is the next block, K21); on the right, Advanced with Engine Mihomo — one strategy row">
      <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup advanced killSwitch /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup advanced killSwitch engine="mihomo" /></Section></div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Download updates · a CONNECTION row, Advanced — the value and ›; under the pointer">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <UpdatesRouteRow />
            <UpdatesRouteRow route="proxy" />
            <UpdatesRouteRow route="server" state="hover" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="the sheet — Direct">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
          <UpdatesSheet />
        </Stage>
      </Specimen>
      <Specimen caption="the sheet — Through my proxy: the address field under the choice">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 410, overflow: 'hidden' }}>
          <UpdatesSheet route="proxy" />
        </Stage>
      </Specimen>
      <Specimen caption="the sheet — Through a server: the server button under the choice; below — the provider's Auto">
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
      <Specimen caption="The choice reset — an F8 warning toast: a provider's server gone / one's own server deleted">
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
