// Cross-platform app — K15, connection: HWID, IPv6 and UDP on desktop, the TLS fingerprint and the ping
// address, and the phone's CONNECTION group with the kill switch, the engine and its balancer strategies.

// ── K15: connection ──

const CONNECTION_SETTINGS = {
  hwid: { icon: 'person_alert', label: 'Share HWID with providers', description: HWID_DESCRIPTION },
  ipv6: { icon: 'globe_2_question', label: 'Disable IPv6', description: 'Prevents IPv6 leaks' },
  udp: { icon: 'phone_cancel', label: 'Disable UDP', danger: 'Breaks QUIC, DoH and WebRTC' },
};

const CONNECTION_DEFAULTS = { hwid: true, ipv6: false, udp: false };

// ── K15: TLS fingerprint ──

// The uTLS fingerprints each engine lists (the core plugin's fingerprintsFor); AmneziaWG has none. Under
// Engine Auto the select offers the names both engines list, so a choice holds whichever engine connects.
// The subscription details and a server's link confirmation offer the same names after «From the settings»
// (screens-add-config-more.jsx).
const TLS_FINGERPRINTS = {
  xray: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'randomizednoalpn', 'unsafe'],
  mihomo: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'chrome120', 'firefox120', 'safari16'],
};
const tlsFingerprintsFor = (engine) => {
  if (engine === 'awg') return [];
  if (engine === 'xray' || engine === 'mihomo') return TLS_FINGERPRINTS[engine];
  return TLS_FINGERPRINTS.xray.filter((name) => TLS_FINGERPRINTS.mihomo.includes(name));
};
// The default: every server keeps the fingerprint its own link sets. Strings are drafts.
const FROM_SERVER = 'From the server';
const TLS_FINGERPRINT = { icon: 'shield_lock', label: 'TLS fingerprint', description: 'Replaces the one each server sets', awg: 'Not used by AmneziaWG' };
const fingerprintOptions = (engine) => [FROM_SERVER, ...tlsFingerprintsFor(engine)];

// Desktop: a row of the Connection tab's group (F19, density desktop) ending in the K14 select, 200 wide at the
// control's 32, 12 from the block's edge.
// Opened, the F18 panel hangs under it at its width, the current item checked. With AmneziaWG pinned the
// select is disabled and the description says why.
const FINGERPRINT_SELECT_WIDTH = 200;

function FingerprintDesktopRow({ value = FROM_SERVER, state = 'calm', engine = 'auto' }) {
  const awg = engine === 'awg';
  return (
    <SettingsGroupRow
      density="desktop"
      icon={TLS_FINGERPRINT.icon}
      label={TLS_FINGERPRINT.label}
      description={awg ? TLS_FINGERPRINT.awg : TLS_FINGERPRINT.description}
      control={<SettingsSelect value={value} options={fingerprintOptions(engine)} state={awg ? 'disabled' : state} width={FINGERPRINT_SELECT_WIDTH} />}
    />
  );
}

// The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet
// of the names, as Language does — the list is too long to open in place. The TV draws the same row at its
// `density` and opens the names as a screen (K35).
function FingerprintRow({ value = FROM_SERVER, state, density }) {
  return <SettingsGroupRow icon={TLS_FINGERPRINT.icon} label={TLS_FINGERPRINT.label} value={value} trail="link" state={state} density={density} />;
}

function FingerprintChoices({ value = FROM_SERVER, engine = 'auto' }) {
  return (
    <div role="menu" aria-label={TLS_FINGERPRINT.label} style={{ display: 'flex', flexDirection: 'column' }}>
      {fingerprintOptions(engine).map((label) => <MenuItem key={label} label={label} checked={label === value} />)}
    </div>
  );
}

function FingerprintSheet({ value = FROM_SERVER }) {
  return <Sheet title={TLS_FINGERPRINT.label} icon={TLS_FINGERPRINT.icon} close={false} maxHeight={PHONE_SHEET_MAX}><FingerprintChoices value={value} /></Sheet>;
}

// ── K15: the ping address ──

// The address the core probes through the tunnel: every ping, and with it the connection's liveness check
// and a balancer's health check (B-0391, B-0421). Advanced only, as the other connection settings: Standard
// draws no row and the stored address stays in force. The row reads the address in force — the default,
// the diagnostics' first check address (CHECK_ADDRESSES[0], K26), when none is stored — and opens the
// setting's panel, as Download updates does: the F6 sheet without × on the phone, the F12 drawer on the
// desktop. The pages mark no default in a row's value (K17: the placeholder's tone is the only mark, and a
// row's value is muted-fg already), so the row shows the address alone; the panel's Default says which is in
// force. The panel takes Download updates' shape: K16 choice rows, the chosen one carrying what it holds.
// Default carries the default address as the row's second line, in code-s as an address is drawn everywhere
// (ProbeAddressValue), so the line wraps at its tokens and is never cut; Custom carries
// the F2 address field, inset to the label. An address is typed, not picked, so the panel ends in Save, an F1
// secondary across the footer, disabled while Custom holds no address that reads; closing without Save keeps
// the address in force. The strings are drafts.
const PROBE_ADDRESS = {
  icon: 'pulse',
  label: 'Ping address',
  description: 'Also used to check the connection',
  choices: { default: 'Default', custom: 'Custom' },
  placeholder: 'https://',
  invalid: 'Only http and https addresses are supported',
  save: 'Save',
};
const PROBE_SAMPLES = { own: 'https://cp.cloudflare.com/generate_204', unreadable: 'htps://cp.cloudflare.com/generate_204' };

// The address in force: the stored one, or the default when none is stored ('').
const probeInForce = (stored) => stored || CHECK_ADDRESSES[0];

// An address as a row's value: code-s muted-fg, wrapping at its tokens and never cut (F2, «Width and wrap»).
const ProbeAddressValue = ({ stored = '' }) => <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...TOKEN_WRAP }}>{breakAtTokens(probeInForce(stored))}</span>;

// The desktop: the phone's row in the Connection tab's group — the address in force as its second line, the
// description under it, › 12; the whole row opens the drawer. `stored`: '' for the default.
function ProbeAddressDesktopRow({ stored = '', state }) {
  return <SettingsGroupRow density="desktop" icon={PROBE_ADDRESS.icon} label={PROBE_ADDRESS.label} value={<ProbeAddressValue stored={stored} />} description={PROBE_ADDRESS.description} trail="link" state={state} />;
}

// The phone: a row of the CONNECTION group, the address in force as its second line and the description
// under it, › 12; a tap raises the sheet.
function ProbeAddressRow({ stored = '', state }) {
  return <SettingsGroupRow icon={PROBE_ADDRESS.icon} label={PROBE_ADDRESS.label} value={<ProbeAddressValue stored={stored} />} description={PROBE_ADDRESS.description} trail="link" state={state} />;
}

// The panel's body: Default with the default address as its second line, Custom with the address field under it when
// chosen. `custom`: the field's value, '' while Default is chosen; `error`: it does not read — the danger ring,
// and the diagnostics' message (url.schemeUnsupported) in the field's message line, empty otherwise.
function ProbeAddressChoices({ custom = '', error = false }) {
  const chosen = custom ? 'custom' : 'default';
  const description = { default: <ProbeAddressValue /> };
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {Object.entries(PROBE_ADDRESS.choices).map(([id, label]) => (
        <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <ChoiceRow label={label} description={description[id]} selected={id === chosen} />
          {id === chosen && id === 'custom' && (
            <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>
              <Field type="config" state={error ? 'error' : 'filled'} value={custom} placeholder={PROBE_ADDRESS.placeholder} message={error ? PROBE_ADDRESS.invalid : ''} />
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

const ProbeAddressFooter = ({ error = false }) => <BtnSecondary label={PROBE_ADDRESS.save} state={error ? 'disabled' : 'calm'} block />;

// The setting's F6 sheet, without × on the phone.
function ProbeAddressSheet(props) {
  return (
    <Sheet title={PROBE_ADDRESS.label} icon={PROBE_ADDRESS.icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={<ProbeAddressFooter {...props} />}>
      <ProbeAddressChoices {...props} />
    </Sheet>
  );
}

// The setting's F12 drawer on the desktop.
function ProbeAddressDrawer(props) {
  return (
    <RightDrawer title={PROBE_ADDRESS.label} footer={<ProbeAddressFooter {...props} />}>
      <ProbeAddressChoices {...props} />
    </RightDrawer>
  );
}

// The Connection tab (advanced only): one F19 block of rows, three ending in their toggle, then the TLS
// fingerprint (`fingerprint`: its value, the select's state, the engine whose names it offers), the ping
// address (`probe`: the stored address, '' for the default), and the row of how updates download (`updates`,
// the route); the last two open their drawers. An open select hangs over the block's edge, so the block does
// not clip then.
function ConnectionRows({ values = CONNECTION_DEFAULTS, fingerprint = {}, probe = '', updates = 'direct' }) {
  return (
    <SettingsGroup style={fingerprint.state === 'open' ? { overflow: 'visible' } : undefined}>
      {Object.entries(CONNECTION_SETTINGS).map(([id, s]) => (
        <SettingsGroupRow key={id} density="desktop" icon={s.icon} label={s.label} description={s.description || s.danger} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={values[id]} />} />
      ))}
      <FingerprintDesktopRow {...fingerprint} />
      <ProbeAddressDesktopRow stored={probe} />
      <UpdatesDesktopRow route={updates} />
    </SettingsGroup>
  );
}

// The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under
// the label — the description in muted-fg, or the danger note in danger.
function ConnectionRow({ id, on = CONNECTION_DEFAULTS[id] }) {
  const s = CONNECTION_SETTINGS[id];
  return <SettingsGroupRow icon={s.icon} label={s.label} description={s.description || s.danger} tone={s.danger ? 'var(--danger-fg)' : undefined} control={<Toggle on={on} />} />;
}

// ── K15: how the phone downloads updates ──

// On Android the app's own traffic stays outside the tunnel, so subscriptions, routing profiles and geo
// files download directly unless this setting routes them (B-0315); Windows has it too, for a proxy of the
// user's own. Advanced only — the desktop's Connection tab, the phone's CONNECTION in Advanced: in Standard
// they always try Auto across all of the user's servers, and the row is not shown. The strings are drafts.
const UPDATES_ROUTE = { icon: 'download', label: 'Download updates', description: 'Subscriptions and geo files' };
const UPDATES_ROUTES = { direct: 'Direct', proxy: 'Through my proxy', server: 'Through a server' };
const UPDATES_PROXY = { value: 'socks5://me:pw@10.0.0.2:1080', placeholder: 'socks5://host:port', formats: 'http://, https://, socks5://' };
const UPDATES_SERVERS = {
  picked: { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', provider: 'Glitch VPN', ping: 87 },
  providerAuto: { title: 'Auto', balancing: true, provider: 'Glitch VPN', ping: 87 },
};
// The notice when the chosen server goes, over Settings once the sheet is closed or on the next refresh:
// a provider's server gone on a refresh falls back to that provider's Auto, a server of the user's own the
// user deleted to Direct.
const UPDATES_RESET = { provider: 'Updates now go through Glitch VPN Auto', own: 'Updates now go directly' };

// The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the
// setting's sheet.
function UpdatesRouteRow({ route = 'direct', state }) {
  return <SettingsGroupRow icon={UPDATES_ROUTE.icon} label={UPDATES_ROUTE.label} value={UPDATES_ROUTES[route]} trail="link" state={state} />;
}

// Desktop: a row of the Connection tab's group — the label, the current route as its second line, «Subscriptions
// and geo files» under it, › 12; the whole row opens the drawer, so the drawer does not repeat the description.
function UpdatesDesktopRow({ route = 'direct', state }) {
  return <SettingsGroupRow density="desktop" icon={UPDATES_ROUTE.icon} label={UPDATES_ROUTE.label} value={UPDATES_ROUTES[route]} description={UPDATES_ROUTE.description} trail="link" state={state} />;
}

// What the chosen route holds, under its choice row and inset to its label (the row's 12, the radio 16 and
// the gap 12): the proxy's F2 field in code, credentials inside the address, with the schemes 4 under it in
// body-s muted-fg as the field's message line (danger on an error); or the chosen server as the home's
// select-server-btn on a surface2 plate, as the What applies sheet shows one — a tap opens the picker in
// the same sheet.
const CHOICE_INSET = 40;

function UpdatesProxyField({ value = UPDATES_PROXY.value, error }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <Field type="config" state={error ? 'error' : 'default'} value={value} placeholder={UPDATES_PROXY.placeholder} messageLine={false} />
      <span style={error ? SET_DANGER : SET_DESCRIPTION}>{error || UPDATES_PROXY.formats}</span>
    </div>
  );
}

// The desktop's button ends in «Change» (32), the phone's in ›.
const UpdatesServerButton = ({ server = UPDATES_SERVERS.picked, desktop = false }) => (
  <SelectServerBtn variant={desktop ? 'desktop' : 'mobile'} title={server.title} flag={server.flag} balancing={server.balancing} provider={server.provider} ping={server.ping} style={{ background: 'var(--surface2)' }} />
);

// The container's body: on the phone the line saying what downloads, then the three routes as K16 choice
// rows, the chosen one carrying its proxy or its server.
function UpdatesChoices({ route = 'direct', server, error, desktop = false }) {
  const extra = { proxy: <UpdatesProxyField error={error} />, server: <UpdatesServerButton server={server} desktop={desktop} /> }[route];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {!desktop && <span style={SET_DESCRIPTION}>{UPDATES_ROUTE.description}</span>}
      <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {Object.entries(UPDATES_ROUTES).map(([id, label]) => (
          <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <ChoiceRow label={label} selected={id === route} />
            {id === route && extra && <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>{extra}</div>}
          </div>
        ))}
      </div>
    </div>
  );
}

// The setting's F6 sheet, without × on the phone. `picker`: the server button replaced the content with the
// home's choose-provider (K10) under ←; a provider leads on to its servers (K11) the same way.
function UpdatesSheet({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <Sheet title="Choose a provider" back close={false} maxHeight={PHONE_SHEET_MAX}>
        <ProviderList selected="Glitch VPN" />
      </Sheet>
    );
  }
  return (
    <Sheet title={UPDATES_ROUTE.label} close={false} maxHeight={PHONE_SHEET_MAX}>
      <UpdatesChoices route={route} server={server} />
    </Sheet>
  );
}

// The setting's F12 drawer on the desktop; `picker` as the sheet's.
function UpdatesDrawer({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <RightDrawer title="Choose a provider" back>
        <ProviderList selected="Glitch VPN" />
      </RightDrawer>
    );
  }
  return (
    <RightDrawer title={UPDATES_ROUTE.label}>
      <UpdatesChoices route={route} server={server} desktop />
    </RightDrawer>
  );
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
function ConnectionGroup({ advanced = false, values = CONNECTION_DEFAULTS, wifiOnly = false, engine = 'auto', updates = 'direct', fingerprint = FROM_SERVER, killSwitch = false, probe = '' }) {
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
      {advanced && <UpdatesRouteRow route={updates} />}
    </SettingsGroup>
  );
}

// ── K15: the connection mode ──

// How the app carries traffic (B-0030): VPN, the tunnel; Proxy, a local SOCKS and HTTP port through the chosen
// server with no tunnel; System proxy, the same port written into Windows' proxy settings. Android has no system
// proxy, so it offers VPN and Proxy alone. The mode is a setting of both depths, the first block of Connection:
// the desktop's Connection tab in simple and advanced alike, the phone's CONNECTION section. The strings are drafts.
const CONNECTION_MODES = [
  { id: 'vpn', label: 'VPN' },
  { id: 'proxy', label: 'Proxy' },
  { id: 'system', label: 'System proxy', windowsOnly: true },
];
const connectionModes = (platform = 'android') => CONNECTION_MODES.filter((m) => platform === 'windows' || !m.windowsOnly);
const connectionModeWord = (mode) => CONNECTION_MODES.find((m) => m.id === mode).label;
const CONNECTION_MODE = { icon: 'lan', label: 'Connection mode' };

// A sample of the proxy's settings: the port, and credentials made unpredictable on the first run.
const PROXY_SAMPLE = { port: '10808', login: 'u5k2m9qd', password: 'Xr7pQ2vLm9KdT4wz' };

// Where the proxy listens: localhost, the default; each interface the device has, by the name the system gives it,
// with its address; or every interface at once. `describe` is the one short line simple keeps where the term
// alone does not say it; advanced has none.
const LISTEN_ON = {
  localhost: { label: 'Localhost', address: '127.0.0.1', describe: 'This device only' },
  wifi: { label: 'Wi-Fi', address: '192.168.1.20' },
  tailscale: { label: 'Tailscale', address: '100.64.0.7' },
  ethernet: { label: 'Ethernet', address: '10.0.0.5' },
  all: { label: 'All interfaces', address: '0.0.0.0', describe: 'Every network this device is on' },
};
// The interfaces a sample device has, between localhost and All interfaces.
const LISTEN_INTERFACES = { windows: ['wifi', 'ethernet'], android: ['wifi', 'tailscale'], tv: ['wifi', 'ethernet'] };
const listenOptions = (platform = 'android') => ['localhost', ...LISTEN_INTERFACES[platform], 'all'];
const proxyAddress = (listen = 'localhost') => `${LISTEN_ON[listen].address}:${PROXY_SAMPLE.port}`;

const PROXY = {
  row: { icon: 'devices', label: 'Proxy' },
  port: 'Port',
  auth: { icon: 'key', label: 'Auth', on: 'Auth', off: 'No auth', required: 'Required off localhost' },
  login: 'Login',
  password: 'Password',
  listenOn: 'Listen on',
  portInUse: 'Port in use by another app',
  // Android's own lockdown: its «Block connections without VPN» keeps a proxy's traffic from leaving.
  blocked: 'Block connections without VPN is on',
};

// A warning by a setting: warning 12 in warning-mark, 4 to the words in body-s warning-fg.
function SettingWarning({ text }) {
  return (
    <span role="note" style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0 }}>
      <Icon name="warning" size={12} color="var(--warning-mark)" />
      <span style={{ ...SET_WARNING, overflowWrap: 'break-word', minWidth: 0 }}>{text}</span>
    </span>
  );
}

// The mode row. The phone's is a tall row (F19): the label line, the segments 12 under it across the row, since
// «Connection mode» and two segments of 88 do not share the phone's 310. The desktop's ends in the segments, 28, at
// the row's right padding, as Engine does. `wide`: the phone's block in a wider column (a tablet's 640, K36), where
// the segments fit at the row's end, as the theme swatches do there (K14). `blocked`: Android reports the app's
// network blocked in Proxy (lockdown) — the warning stands 8 under the segments, or as the row's second line where
// the segments end the row.
function ConnectionModeRow({ mode = 'vpn', platform = 'android', density = 'phone', wide = false, blocked = false }) {
  const options = connectionModes(platform);
  const warning = blocked ? <SettingWarning text={PROXY.blocked} /> : undefined;
  if (density === 'desktop' || wide) {
    return <SettingsGroupRow density={density} icon={CONNECTION_MODE.icon} label={CONNECTION_MODE.label} description={warning} control={<Segmented options={options} selected={mode} plate />} />;
  }
  return (
    <SettingsGroupRow icon={CONNECTION_MODE.icon} label={CONNECTION_MODE.label}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <Segmented options={options} selected={mode} plate fill />
        {warning}
      </div>
    </SettingsGroupRow>
  );
}

// What the Proxy row holds in force, as its second line: the address apps reach in code-s, and 8 after it whether
// they sign in — two slots told apart by face, no separator glyph.
function ProxyInForce({ listen = 'localhost', auth = true }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'baseline', flexWrap: 'wrap', columnGap: 8 }}>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{proxyAddress(listen)}</span>
      <span>{auth ? PROXY.auth.on : PROXY.auth.off}</span>
    </span>
  );
}

// The Proxy row, under the mode row in a proxy mode: the label, what is in force as its second line, › 12; the whole
// row opens the panel (an F12 drawer on the desktop, an F6 sheet on the phone, the touch drawer on a tablet, a
// screen on a TV).
function ProxyRow({ listen = 'localhost', auth = true, density = 'phone', state }) {
  return <SettingsGroupRow density={density} icon={PROXY.row.icon} label={PROXY.row.label} value={<ProxyInForce listen={listen} auth={auth} />} trail="link" state={state} />;
}

// The Wi-Fi hotspot's switch (B-0486, Windows only; K37 is its screen): a row of the mode's block, under the mode
// (and the Proxy row), since the hotspot shares the tunnel while there is one. The switch alone — the network, the
// password, what the devices get without the tunnel and the devices are the hotspot's screen, which the navigation
// shows while the switch is on. It works in every mode: in a proxy mode the tunnel is always down, and the screen's
// block switch decides. It cannot be turned on where Windows offers no hotspot: the toggler at 0.4, off, and the
// reason as the row's second line, as Auth's locked toggler (K15). `unavailable` is a key of HOTSPOT_UNAVAILABLE.
// The strings are drafts.
const HOTSPOT_SWITCH = { icon: 'wifi_tethering', label: 'Wi-Fi hotspot' };
// Why Windows offers no hotspot: no Wi-Fi adapter, or its tethering capability with its reason.
const HOTSPOT_UNAVAILABLE = {
  noAdapter: 'No Wi-Fi adapter',
  hardware: 'Not supported by the Wi-Fi adapter',
  policy: 'Turned off by your organization',
  edition: 'Not available in this edition of Windows',
};

function HotspotSwitchRow({ on = false, unavailable = null, state }) {
  const reason = unavailable ? HOTSPOT_UNAVAILABLE[unavailable] : undefined;
  return (
    <SettingsGroupRow
      density="desktop"
      icon={HOTSPOT_SWITCH.icon}
      label={HOTSPOT_SWITCH.label}
      description={reason}
      control={<Toggle on={on && !reason} state={reason ? 'disabled' : state === 'hover' ? 'hover' : 'calm'} />}
      state={reason ? 'calm' : state}
    />
  );
}

// The mode's block: the mode row and, in a proxy mode, the Proxy row. `platform`: windows offers System proxy and
// the Wi-Fi hotspot's switch (`hotspot`: HotspotSwitchRow's props), the block's last row.
function ConnectionModeGroup({ mode = 'vpn', platform = 'android', density = 'phone', wide = false, blocked = false, listen = 'localhost', auth = true, rowState, hotspot = {} }) {
  return (
    <SettingsGroup>
      <ConnectionModeRow mode={mode} platform={platform} density={density} wide={wide} blocked={blocked} />
      {mode !== 'vpn' && <ProxyRow listen={listen} auth={auth} density={density} state={rowState} />}
      {platform === 'windows' && <HotspotSwitchRow {...hotspot} />}
    </SettingsGroup>
  );
}

// A value the user types and an app is given: an F19 value row, the label on its line with the row's actions at the
// right end, 8 under it the F2 one-line field in code across the row with its message line.
function ProxyValueRow({ label, value, actions, message = '' }) {
  return (
    <SettingsGroupValueRow label={label} actions={actions} control>
      <Field type="config" singleLine state={message ? 'error' : 'filled'} value={value} message={message} />
    </SettingsGroupValueRow>
  );
}

// The port's field: five digits in code and the field's padding, at the end of its row. The panel is a form, not the
// settings list, so a short field may end its row; its message is the row's second line, in danger.
const PORT_FIELD = { width: 96, flexShrink: 0 };

// The panel's body, one content in every container. One block: Port, its field at the row's end; Auth, on by
// default; with it on, Login (copy) and Password (regenerate, copy). 24 under it LISTEN ON, the single choice in one F19 block: localhost, each interface
// found with its address at the row's end, All interfaces. Off localhost Auth is on and locked: the toggler at 0.4
// and its reason as the row's second line. No footer: a field is written when it loses focus, a choice at once.
// `simple`: simple's words — a short line under Localhost and All interfaces; advanced names them alone.
// `copied`: 'login' or 'password'; `portError`: the port's message.
function ProxySettings({ density = 'phone', platform = 'android', simple = false, listen = 'localhost', auth = true, copied = null, portError = '' }) {
  const locked = listen !== 'localhost';
  const on = locked || auth;
  const options = listenOptions(platform).map((id) => ({
    id,
    label: LISTEN_ON[id].label,
    description: simple ? LISTEN_ON[id].describe : undefined,
    hint: <span style={{ ...T.codeS }}>{LISTEN_ON[id].address}</span>,
  }));
  return (
    <Sections>
      <SettingsGroup>
        <SettingsGroupRow density={density} label={PROXY.port} description={portError || undefined} tone="var(--danger-fg)" control={<Field type="config" singleLine messageLine={false} state={portError ? 'error' : 'filled'} value={PROXY_SAMPLE.port} style={PORT_FIELD} />} />
        <SettingsGroupRow density={density} label={PROXY.auth.label} description={locked ? PROXY.auth.required : undefined} control={<Toggle on={on} state={locked ? 'disabled' : 'calm'} />} />
        {on && <ProxyValueRow label={PROXY.login} value={PROXY_SAMPLE.login} actions={<IconBtn icon="copy" copied={copied === 'login'} />} />}
        {on && (
          <ProxyValueRow
            label={PROXY.password}
            value={PROXY_SAMPLE.password}
            actions={
              <>
                <IconBtn icon="reset" />
                <IconBtn icon="copy" copied={copied === 'password'} />
              </>
            }
          />
        )}
      </SettingsGroup>
      <Section title={PROXY.listenOn}>
        <ChoiceList grouped options={options} selected={listen} />
      </Section>
    </Sections>
  );
}

// The panel on the phone: the F6 sheet without ×, titled Proxy with its row's icon, by content up to 80 %.
function ProxySheet(props) {
  return (
    <Sheet title={PROXY.row.label} icon={PROXY.row.icon} close={false} maxHeight={PHONE_SHEET_MAX}>
      <ProxySettings {...props} />
    </Sheet>
  );
}

// The panel on the desktop: the F12 drawer; `touch` is a tablet's, in the phone's scope of the tokens (K36).
function ProxyDrawer({ touch = false, ...props }) {
  return (
    <RightDrawer title={PROXY.row.label} touch={touch}>
      <ProxySettings density={touch ? 'phone' : 'desktop'} {...props} />
    </RightDrawer>
  );
}

// Switching Auth off on localhost asks first: nothing is lost and it switches back, so the F13 dialog is the neutral
// one, but any app on the device could use the proxy then. Off localhost Auth is locked on and nothing asks.
const AUTH_OFF = { icon: 'key', title: 'Turn off auth?', body: 'Any app on this device can use the proxy.', verb: 'Turn off' };
const AuthOffDialog = ({ desktop = false }) => <Dialog tone="neutral" icon={AUTH_OFF.icon} title={AUTH_OFF.title} body={AUTH_OFF.body} verb={AUTH_OFF.verb} desktop={desktop} />;

// The desktop's Connection tab: the mode's block, and in advanced 24 under it the connection's rows (ConnectionRows).
// Simple has the tab for the mode alone; what advanced set below it stays in force there (B-0368).
function ConnectionTab({ advanced = false, mode = 'vpn', proxy = {}, hotspot = {}, ...rows }) {
  return (
    <Sections>
      <ConnectionModeGroup mode={mode} platform="windows" density="desktop" hotspot={hotspot} {...proxy} />
      {advanced && <ConnectionRows {...rows} />}
    </Sections>
  );
}

XP.specs.K15 = () => (
  <Spec>
    <Specimen caption="F3 toggler и чекбокс — реплики system.jsx: calm / hover / focus / disabled, выкл и вкл">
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
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Режим подключения (B-0030, ЧЕРНОВИК)',
          items: [
            'Как приложение ведёт трафик: VPN — туннель; Proxy — локальный порт SOCKS и HTTP через выбранный сервер, без туннеля; System proxy — тот же порт, записанный в системный прокси Windows. На Android системного прокси нет — только VPN и Proxy; на Windows все три. Режим — настройка обеих глубин: первый блок Connection — вкладки desktop в simple и в advanced, секции CONNECTION телефона, раздела Connection планшета и TV. Свой блок F19, через 24 над остальными настройками подключения.',
            'Строка «Connection mode» (иконка lan) с сегментами K14 на плашке surface2 (F19 — контейнер с заливкой). На desktop сегменты 28 в конце строки, как Engine. На телефоне строка высокая F19: подпись на строке 24, через 12 сегменты во всю ширину — подпись и два сегмента по 88 в 310 строки не помещаются. Выбор применяется сразу; при подключении — переподключение в новом режиме, без диалога. Отвергнуто: подпись «Mode» — на главной телефона уже есть Mode (Standard / Advanced) в INTERFACE, две строки «Mode» на одной странице читаются как одна настройка; строка со значением и шторкой — три варианта видны и меняются одним касанием.',
            'Своё у настройки — не в списке (правило «A setting’s own controls»): в строке остаются только сегменты режима. В режиме прокси под ней одна строка «Proxy» (иконка devices): второй строкой то, что в силе, — адрес для приложений code-s и через 8 «Auth» или «No auth» (два слота, без знака-разделителя: брифовое «127.0.0.1:10808 · Auth» записано без «·» по S2 «Разделители»), › 12. Вся строка открывает панель «Proxy»: на desktop дровер F12, на телефоне шторка F6 без ×, на планшете дровер touch, на TV экран с кнопкой назад «Settings» (K35). Отвергнуто: поля порта, логина и пароля в списке — так было в первом рисунке, человек это отклонил.',
            'Панель — одно содержимое везде (ProxySettings). Блок F19: Port — строка-значение с полем F2 в code одной строкой и строкой сообщения («Port in use by another app» в danger); Auth (key, тоглер) — по умолчанию включена, логин и пароль сгенерированы при первом запуске; при включённой — Login с copy и Password с reset (сгенерировать заново) и copy; пароль виден целиком — его вписывают в другое приложение. Через 24 секция LISTEN ON — один выбор в блоке F19, строки K16 choice с радио: Localhost (по умолчанию), каждый найденный интерфейс по имени системы с адресом code-s в конце строки (Wi-Fi 192.168.1.20, Tailscale 100.64.0.7, Ethernet 10.0.0.5), All interfaces (0.0.0.0). Футера нет: поле пишется при потере фокуса, выбор — сразу, как в DNS.',
            'Не localhost — Auth включена и не выключается: тоглер 0.4, второй строкой причина «Required off localhost» — у запертого контрола причина пишется всегда, как «Not in this build». Выбор интерфейса сам включает Auth, если она была выключена. Отвергнуто: строка Auth, исчезающая вне localhost, — пользователь не увидит, почему логин и пароль вдруг обязательны; замок K16 вместо тоглера — здесь та же настройка, только запертая.',
            'Слова (правило «Advanced words»): в advanced — «Listen on», «Auth», имена интерфейсов и адреса, без описаний. Simple (вкладка Connection simple, телефон и планшет в Standard, TV) оставляет одну короткую строку там, где термин сам не говорит: Localhost — «This device only», All interfaces — «Every network this device is on». Больше строк описания в панели нет. Отвергнуто: «Allow connections from the local network» отдельным тоглером — Listen on говорит то же точнее и называет адрес.',
            'Выключение Auth спрашивает — только на localhost: нейтральный диалог F13 (иконка key) «Turn off auth?», «Any app on this device can use the proxy.», Cancel и Turn off (NM48, над шторкой). Нейтральный: ничего не теряется, включается обратно с прежними логином и паролем. Вне localhost тоглер заперт, и диалога нет.',
            'Windows: последняя строка блока режима — переключатель «Wi-Fi hotspot» (B-0486, ЧЕРНОВИК), под строкой режима и строкой Proxy, в simple и в advanced. Только тоглер: сеть, пароль, блокировка без VPN и устройства — на экране точки доступа (K37), который навигация показывает, пока переключатель включён. Работает в любом режиме: в Proxy и System proxy туннеля просто нет, и что получают устройства, решает переключатель блокировки на экране. Где Windows точку доступа не даёт — тоглер 0.4 и выключен, причина второй строкой. Подробно — K37.',
            'Android, блокировка: когда сеть приложения сообщает blocked (onBlockedStatusChanged) в режиме Proxy, или последняя сессия VPN видела lockdown, под сегментами через 8 — предупреждение warning 12 warning-mark и «Block connections without VPN is on» body-s warning-fg (NM50). Это имя системного переключателя, который пользователь ищет; строка Kill switch ниже (↗) открывает системные настройки VPN. Отвергнуто: ContentWarning F5 внутри строки — карточка в карточке; тост — состояние постоянное, тост уйдёт раньше, чем его прочтут.',
          ],
        },
        {
          t: 'Desktop',
          items: [
            'Вкладка Connection — в обоих режимах: первым блоком режим подключения (выше), в advanced через 24 под ним блок F19 (K13) настроек подключения: три строки с описанием — иконка, подпись, под ней описание body-s muted-fg, тоглер F3 в конце; строка 48. В simple на вкладке только режим; остальные значения, заданные в advanced, остаются в силе (B-0368). Отвергнуто: режим во вкладке General simple — при смене Standard / Advanced настройка переезжала бы между вкладками.',
            'Описание — одна короткая строка: HWID «Lets providers enforce device limits», IPv6 «Prevents IPv6 leaks». У Disable UDP описания нет, только строка в danger — «Breaks QUIC, DoH and WebRTC».',
            'По умолчанию HWID включён, IPv6 и UDP не отключены.',
            'Под Disable UDP — «TLS fingerprint» (B-0132, ЧЕРНОВИК): строка с описанием «Replaces the one each server sets» и в конце селект K14 200 × 32. По умолчанию «From the server» — каждый сервер берёт отпечаток из своей ссылки; дальше — имена uTLS движка (fingerprintsFor): при Engine Auto — общие для Xray-Core и Mihomo (chrome, firefox, safari, ios, android, edge, 360, qq, random, randomized), чтобы выбор держался на любом движке; при закреплённом движке — его список (у Xray ещё randomizednoalpn, unsafe; у Mihomo chrome120, firefox120, safari16). Открыт — панель F18 под полем по его ширине, пункты 32, текущий с check accent-green. При Engine AmneziaWG отпечатков нет: селект 0.4, описание «Not used by AmneziaWG».',
            'Выбор провайдера в деталях подписки (CONNECTION, «From the settings» по умолчанию) перекрывает настройку для серверов этого провайдера (B-0133). Имя, которого движок подключения не знает, не передаётся: сервер берёт отпечаток из ссылки. В simple на вкладке Connection только режим подключения — отпечаток из ссылки или от провайдера.',
            'Под TLS fingerprint — «Ping address» (B-0391, B-0421, ЧЕРНОВИК): адрес, который ядро проверяет через туннель, — каждый пинг, а с ним проверка живости соединения и проверка здоровья балансировщика. Строка блока F19, как Download updates: подпись, второй строкой адрес в силе в code-s muted-fg — он переносится по краю токена и не обрезается, — под ним описание «Also used to check the connection» (ЧЕРНОВИК) и › 12 в конце. Пока свой адрес не задан, в силе адрес по умолчанию https://www.google.com/generate_204 — первый из адресов проверки диагностики (K26). Значение по умолчанию на строке ничем не помечено: на страницах значение по умолчанию отличает только тон плейсхолдера в поле (K17), а значение строки и так muted-fg; что в силе — по умолчанию или своё, — говорит выбор в дровере. Вся строка открывает дровер F12 «Ping address» (ниже). В simple строки нет, значение из advanced действует и там.',
            'Последняя строка, под Ping address, — «Download updates» (B-0315, ЧЕРНОВИК): текущее значение второй строкой body-s muted-fg, под ним описание «Subscriptions and geo files», › 12 в конце: вся строка открывает дровер F12 «Download updates» с теми же вариантами, что шторка телефона, — строки выбора 40 без зазора, поле прокси и кнопка сервера с «Change» под выбранным вариантом с отступом до подписи; строки описания в дровере нет — она на строке. «Change» заменяет содержимое дровера выбором провайдера с ← (SS3, SS4).',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Секция CONNECTION — один блок, группа настроек F19. В Standard в нём две строки — Kill switch и Background downloads on Wi-Fi only. В Advanced: Kill switch, Share HWID with providers, Disable IPv6, Disable UDP — строки 56 с иконкой, подписью, строкой описания и тоглером; у UDP строка в danger; под ними Engine (K14, B-0411) — движок второй строкой и ›, открывает шторку F6 с движками; сразу за ним его стратегии балансировщика (K14), строки 56 со значением второй строкой и ›, открывают шторку F6 со стратегиями своего движка: при Auto Xray balancer и Mihomo balancer, при выбранном движке — только его; затем TLS fingerprint; затем Ping address (иконка pulse) — адрес в силе второй строкой в code-s muted-fg (переносится по краю токена), под ним описание «Also used to check the connection» и › 12; нажатие поднимает шторку F6 без × «Ping address» (ниже); за ними Background downloads on Wi-Fi only и последней — Download updates. Переход Routing — следующий блок через 24 (K21).',
            'HWID, IPv6, UDP, движок, отпечаток, Ping address и стратегии балансировщика — настройки Advanced (B-0368), на телефоне и на desktop; выбранный в Advanced движок в Standard остаётся в силе (K14). Что задано в Advanced, остаётся в силе в Standard: строки скрыты, значения не сбрасываются; стратегия, выбранная в Advanced, решает, как выбирает Auto и в Standard. Standard о скрытой включённой настройке ничего не пишет — ни строки, ни метки, как simple на desktop не пишет о вкладке Connection.',
            'Телефон: после Ping address строка 48 блока CONNECTION «Background downloads on Wi-Fi only» (ЧЕРНОВИК, B-0324) — общая настройка приложения, в обеих глубинах: по умолчанию выключена — фоновое обновление geo-файлов идёт в любой сети; включена — ждёт Wi-Fi (сеть без лимита). Загрузка, начатая пользователем (Обновить, новое правило), идёт в любой сети всегда. Иконка mobiledata_arrows, тоглер F3; нажатие на всю строку переключает. Своей вкладки General на телефоне нет — главная настроек и есть общие настройки, а INTERFACE — только вид; поэтому строка стоит рядом с Download updates, второй настройкой загрузок. На desktop переключателя нет: desktop всегда считается сетью без лимита и качает в фоне в любой сети.',
            'Телефон, только Advanced: под стратегиями балансировщика строка 56 «TLS fingerprint» (иконка shield_lock), значение второй строкой и › 12; нажатие поднимает шторку F6 без × «TLS fingerprint», как Language: «From the server» и имена пунктами F18 48, текущий с check accent-green; выбор применяется и закрывает шторку. Имена следуют строке Engine, как на desktop: при Auto — общие для Xray-Core и Mihomo, при выбранном движке — его список. В Standard строки нет.',
            'Kill switch (B-0379, ЧЕРНОВИК) — первая строка CONNECTION в обеих глубинах: иконка block, подпись «Kill switch», описание «Set in Android VPN settings», справа состояние body muted-fg — «On» или «Off» — и ↗ 12 (arrow_outward): строка уводит из приложения. Тоглера нет: держать трафик без VPN Android умеет только своим «Постоянным VPN» с «Блокировать соединения без VPN», и включает их сам пользователь; приложение этого сделать не может. Нажатие на всю строку открывает системные настройки VPN (Settings.ACTION_VPN_SETTINGS). Состояние — то, что сервис узнаёт у системы (Android 10 и выше: постоянный VPN и блокировка): «On» — включены оба, иначе «Off»; при блокировке система сама держит сервис запущенным, поэтому остановленный сервис значит «Off». На Android 9 и ниже состояние не прочитать — значения нет, строка только с описанием и ↗. Вернувшись из системных настроек, строка показывает новое состояние.',
            'Иконки: block, person_alert, globe_2_question, phone_cancel. Тоглер и чекбокс — реплики F3 в system.jsx; переключение — по всей строке, у неё hover и pressed F19.',
          ],
        },
        {
          t: 'Ping address: дровер и шторка (B-0421)',
          items: [
            'Только Advanced, на desktop и телефоне; Standard строки не рисует, а сохранённый адрес остаётся в силе. Строка открывает панель настройки одного значения, как Download updates: дровер F12 на desktop (×, Esc, скрим), шторку F6 без × на телефоне (свайп, Back, скрим; иконка pulse), заголовок «Ping address». Описания в панели нет — оно на строке.',
            'Тело — строки выбора K16 (радио и подпись; 40 без зазора в дровере, 48 через 8 в шторке), как варианты Download updates: «Default» — адрес по умолчанию второй строкой под подписью в code-s muted-fg, как адрес показывают везде, строка в 56 на телефоне и 48 в дровере, адрес переносится по краю токена и не обрезается, в конце строки ничего нет; «Custom» — под ним, с отступом до подписи (40), поле F2 адреса в code: переносится по краю токена, растёт строками по 20, не обрезается. Строка сообщения поля зарезервирована и пуста; адрес не читается — кольцо danger и в строке сообщения сообщение диагностики «Only http and https addresses are supported» (url.schemeUnsupported) в danger. Адрес, набранный в Custom, держится, пока выбран Default, и возвращается с Custom, как Custom в DNS Standard.',
            'Футер — F1 secondary «Save» во всю ширину (ЧЕРНОВИК): адрес набирают, а не выбирают, поэтому, в отличие от Mode, Engine и Download updates, выбор не применяется сразу — Save применяет выбранное и закрывает панель. Save неактивна, пока в Custom нет читаемого адреса. Закрытие без Save оставляет в силе прежний адрес. Вернуться к адресу по умолчанию — выбрать Default и Save.',
            'Строки — ЧЕРНОВИКИ до копирайтера: «Ping address», «Also used to check the connection», «Default», «Custom», «Save»; по-русски человек выбрал «Адрес для пинга».',
          ],
        },
        {
          t: 'Загрузка обновлений (телефон, B-0315)',
          items: [
            'На Android приложение вне туннеля, поэтому подписки, профили маршрутизации и geo-файлы качаются напрямую. Только в Advanced последней строкой блока CONNECTION, под «Background downloads on Wi-Fi only», — «Download updates», 48, иконка download, справа текущее значение (Direct, Through my proxy, Through a server) и › 12. Нажатие поднимает шторку F6 без ×. Строки — ЧЕРНОВИКИ.',
            'Шторка «Download updates»: строка body-s muted «Subscriptions and geo files», через 12 три строки выбора K16 через 8 — радио, подпись; выбор применяется сразу, футера нет. Под выбранным вариантом — то, что он держит, с отступом до подписи (40): у Through my proxy поле F2 в code — адрес прокси одной строкой со схемой, логин и пароль внутри (socks5://user:pass@host:port), через 4 строка схем «http://, https://, socks5://» — она же строка сообщения поля, при ошибке на её месте причина в danger; у Through a server — выбранный сервер кнопкой главной (select-server-btn на плашке surface2, как в What applies): флаг, сервер, провайдер, пинг, ›. Сервер — часть варианта, а не отдельная настройка.',
            'Кнопка сервера заменяет содержимое той же шторки выбором с главной: Choose a provider с ←, затем серверы провайдера с ← (K10, K11); выбор возвращает к вариантам. Можно взять сервер или Auto провайдера (vpn_lock 16 на месте флага). Выбор держится, пока его не сменят.',
            'Сервер провайдера пропал при обновлении подписки — выбор становится Auto этого провайдера, тост F8 warning «Updates now go through Glitch VPN Auto»; свой сервер пользователь удалил — выбор становится Direct, тост «Updates now go directly». Тосты без действия, 3 с, над настройками — после закрытия шторки или при следующем обновлении.',
            'В Standard строки нет: обновления всегда идут через Auto по всем серверам пользователя. На Windows та же настройка — вкладка Connection, дровер (Desktop).',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  CONNECTION_SETTINGS,
  CONNECTION_DEFAULTS,
  TLS_FINGERPRINTS,
  FROM_SERVER,
  tlsFingerprintsFor,
  FingerprintDesktopRow,
  FingerprintRow,
  FingerprintChoices,
  FingerprintSheet,
  ConnectionRows,
  ConnectionRow,
  ConnectionGroup,
  CONNECTION_MODES,
  connectionModes,
  connectionModeWord,
  CONNECTION_MODE,
  PROXY_SAMPLE,
  LISTEN_ON,
  LISTEN_INTERFACES,
  listenOptions,
  proxyAddress,
  PROXY,
  SettingWarning,
  ConnectionModeRow,
  ProxyInForce,
  ProxyRow,
  HOTSPOT_SWITCH,
  HOTSPOT_UNAVAILABLE,
  HotspotSwitchRow,
  ConnectionModeGroup,
  ProxyValueRow,
  ProxySettings,
  ProxySheet,
  ProxyDrawer,
  AUTH_OFF,
  AuthOffDialog,
  ConnectionTab,
  PROBE_ADDRESS,
  PROBE_SAMPLES,
  ProbeAddressDesktopRow,
  ProbeAddressRow,
  ProbeAddressChoices,
  ProbeAddressSheet,
  ProbeAddressDrawer,
  WifiOnlyRow,
  KillSwitchRow,
  UPDATES_SERVERS,
  UPDATES_RESET,
  UpdatesRouteRow,
  UpdatesProxyField,
  UpdatesServerButton,
  UpdatesChoices,
  UpdatesSheet,
  UpdatesDesktopRow,
  UpdatesDrawer,
});
