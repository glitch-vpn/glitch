// Area: settings | K15 · Connection, the connection mode (VPN, Proxy, System proxy): its row and block, the Proxy row and its
// panel in a sheet or a drawer, the Wi-Fi hotspot's switch, turning auth off.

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

Object.assign(window, {
  CONNECTION_MODES,
  connectionModes,
  connectionModeWord,
  CONNECTION_MODE,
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
});
