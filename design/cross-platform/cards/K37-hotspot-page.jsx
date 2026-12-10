// Area: notify | K37 · The Wi-Fi hotspot (B-0486, Windows only), what its screen is built from: the screen's words, the hotspot's
// states and why it did not start, the bands, the Share Wi-Fi code's text; the state's row and its one action,
// the network's facts row, the block switch, the network's and Share Wi-Fi's panels, the devices, the page.
// The strings are drafts until the copywriter.

const HOTSPOT = {
  name: 'Network name',
  password: 'Password',
  band: 'Band',
  devices: 'Devices',
  retry: 'Retry',
  share: 'Share Wi-Fi',
  blockWithoutVpn: 'Block connections without VPN',
  // The block switch's reason while the kill switch holds it on (q179, approved 2026-12-10 B-0701; hotspot.blockLockedByKillSwitch).
  blockLockedByKillSwitch: 'Kill switch is on',
  network: 'Wi-Fi network',
  save: 'Save',
  block: 'Block',
  unblock: 'Unblock',
  blocked: 'Blocked',
  unnamed: 'Unnamed device',
  none: 'No devices connected',
  // Windows lets at most 8 devices join.
  limit: 8,
  count: (n) => `${n} of 8`,
  nameLimit: 32,
  passwordShort: 'At least 8 characters',
};

// The hotspot's state, the second line of its block's first row, in the state's colour: the words of a state are
// its -fg shade, as K22's status. Running with the tunnel down says what the devices get: no internet (the block
// switch on) or the internet without VPN (off), both in the warning's words.
const HOTSPOT_STATES = {
  running: { label: 'Running', color: 'var(--accent-green-fg)' },
  blocked: { label: 'Running without internet', color: 'var(--warning-fg)' },
  direct: { label: 'Running without VPN', color: 'var(--warning-fg)' },
  starting: { label: 'Starting…', color: 'var(--warning-fg)' },
  error: { label: "Couldn't start", color: 'var(--danger-fg)' },
};
// The states the network is on the air in, so Share Wi-Fi is there and the devices are counted.
const HOTSPOT_ON_AIR = ['running', 'blocked', 'direct'];
// Running is told by the tunnel and the block switch.
const hotspotState = (state, tunnel, blockWithoutVpn) => (state === 'running' && !tunnel ? (blockWithoutVpn ? 'blocked' : 'direct') : state);

// Why it did not start, in a few words: Windows' tethering status, or the message Windows gives with it.
const HOTSPOT_ERRORS = {
  wifiOff: 'Wi-Fi is off',
  busy: 'Wi-Fi adapter is busy',
  noAdapter: 'No Wi-Fi adapter',
  windows: 'The operation is not supported on this network',
};

// The bands Windows offers; the network's facts row names the one chosen.
const HOTSPOT_BANDS = [
  { id: 'auto', label: 'Auto' },
  { id: '2.4', label: '2.4 GHz' },
  { id: '5', label: '5 GHz' },
];
const bandLabel = (band) => HOTSPOT_BANDS.find((b) => b.id === band).label;

// The text the Share Wi-Fi code carries: the standard a phone's camera reads (WPA, the name, the password), with
// \ ; , : " in the name or the password escaped by a backslash.
const wifiQrText = (name, password) => {
  const escape = (text) => text.replace(/([\\;,:"])/g, '\\$1');
  return `WIFI:T:WPA;S:${escape(name)};P:${escape(password)};;`;
};

// The state's one action, at the state row's end: an F1 secondary, 32 (the desktop's --control), in every state —
// on the air, with the tunnel up or down, «Share Wi-Fi» with qr_code; starting, the same disabled, so the row does
// not change when the network comes up; a failed start, «Retry».
function HotspotStateAction({ state, action = 'calm' }) {
  if (HOTSPOT_ON_AIR.includes(state)) return <BtnSecondary label={HOTSPOT.share} icon="qr_code" state={action} />;
  if (state === 'starting') return <BtnSecondary label={HOTSPOT.share} icon="qr_code" state="disabled" />;
  return <BtnSecondary label={HOTSPOT.retry} state={action} />;
}

// The state row: «Wi-Fi hotspot», the state as its second line in the state's colour, the state's action at the
// row's end; a failed start reads «Couldn't start» and its reason. No lead glyph: the block's rows start on one
// edge, and the rail's item already carries wifi_tethering.
function HotspotStateRow({ state = 'running', error = 'wifiOff', action = 'calm' }) {
  const look = HOTSPOT_STATES[state];
  const words = state === 'error' ? `${look.label}: ${HOTSPOT_ERRORS[error]}` : look.label;
  return (
    <SettingsGroupRow
      density="desktop"
      label={HOTSPOT_SWITCH.label}
      description={words}
      tone={look.color}
      control={<HotspotStateAction state={state} action={action} />}
    />
  );
}

// The network on the screen: one F19 facts row — Network name, Password masked in code (read whole in Share Wi-Fi
// or in the panel), Band — and one › on its centre line; the whole row opens the «Wi-Fi network» panel on this
// screen. Band only where the adapter has more than one band. `state`: calm, hover, pressed, focus.
function HotspotNetworkRow({ name = HOTSPOT_NETWORK.name, band = 'auto', bands = HOTSPOT_BANDS, state = 'calm' }) {
  return (
    <SettingsGroupFactsRow
      label={HOTSPOT.network}
      state={state}
      facts={[
        { label: HOTSPOT.name, value: name },
        { label: HOTSPOT.password, value: HOTSPOT_NETWORK.mask, code: true },
        bands.length > 1 && { label: HOTSPOT.band, value: bandLabel(band) },
      ]}
    />
  );
}

// What the devices get while the tunnel is down: an F19 row of 40, the label and the F3 toggler, a press anywhere
// on the row toggles it. On by default — no internet, the Wi-Fi stays; off — out directly, without VPN. While the
// tunnel is up it does nothing: the devices' traffic goes through the tunnel. `killSwitch`: the kill switch is on
// (K15), which keeps the guests to the VPN too, so the switch reads on, disabled, its reason as the row's line, as
// the hotspot's switch in Connection writes its own (q179, approved 2026-12-10 B-0701).
function BlockWithoutVpnRow({ on = true, state = 'calm', killSwitch = false }) {
  if (killSwitch) {
    return <SettingsGroupRow density="desktop" label={HOTSPOT.blockWithoutVpn} description={HOTSPOT.blockLockedByKillSwitch} control={<Toggle on state="disabled" />} state="calm" />;
  }
  return <SettingsGroupRow density="desktop" label={HOTSPOT.blockWithoutVpn} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />;
}

// The hotspot's block: the state, the network, the block switch. The first block of the screen, with no overline.
// `network`: the network row's state; `tunnel`: whether the VPN's tunnel is up; `killSwitch`: the kill switch holds
// the block on.
function HotspotBlock({ state = 'running', tunnel = true, blockWithoutVpn = true, killSwitch = false, error, action, network, ...values }) {
  const blocks = blockWithoutVpn || killSwitch;
  return (
    <SettingsGroup>
      <HotspotStateRow state={hotspotState(state, tunnel, blocks)} error={error} action={action} />
      <HotspotNetworkRow state={network} {...values} />
      <BlockWithoutVpnRow on={blocks} killSwitch={killSwitch} />
    </SettingsGroup>
  );
}

// The network's panel body, the proxy's panel's build (ProxySettings, K15): one F19 block. Network name — the F1
// value row with the F2 app-input across it and its message line (a byte counter from 80 % of 32); Password — the
// value row with the F2 field in code on one line, masked until shown, show, regenerate and copy at the label line's
// end; Band — the K14 segments at the row's end, only the bands the adapter has. `focus`: the field the caret is
// in — Network name when the panel opens. The footer is Save (hotspotSave).
function HotspotNetworkSettings({ focus = null, name = HOTSPOT_NETWORK.name, nameMessage = '', shown = false, password = HOTSPOT_NETWORK.password, passwordMessage = '', copied = false, band = 'auto', bands = HOTSPOT_BANDS }) {
  const nameState = nameMessage ? 'warning' : focus === 'name' ? 'focused' : 'filled';
  const passwordState = passwordMessage ? 'error' : focus === 'password' ? 'focused' : 'filled';
  return (
    <SettingsGroup>
      <SettingsGroupValueRow label={HOTSPOT.name} control>
        <Field type="app-input" state={nameState} value={name} message={nameMessage} />
      </SettingsGroupValueRow>
      <SettingsGroupValueRow
        label={HOTSPOT.password}
        control
        actions={
          <>
            <IconBtn icon={shown ? 'visibility_off' : 'visibility'} />
            <IconBtn icon="reset" />
            <IconBtn icon="copy" copied={copied} />
          </>
        }
      >
        <Field type="config" singleLine state={passwordState} value={shown || passwordMessage ? password : HOTSPOT_NETWORK.mask} message={passwordMessage} />
      </SettingsGroupValueRow>
      {bands.length > 1 && <SettingsGroupRow density="desktop" label={HOTSPOT.band} control={<Segmented options={bands} selected={band} plate />} />}
    </SettingsGroup>
  );
}

// Save, the panel's footer: the F1 secondary across the width, disabled until a value is changed and while a value
// has an error.
const hotspotSave = (state = 'calm') => <BtnSecondary label={HOTSPOT.save} state={state} block />;

// The network's panel on the desktop: the F12 drawer «Wi-Fi network» over the hotspot's screen.
function HotspotNetworkDrawer({ save = 'calm', ...settings }) {
  return (
    <RightDrawer title={HOTSPOT.network} footer={hotspotSave(save)}>
      <HotspotNetworkSettings {...settings} />
    </RightDrawer>
  );
}

// Share Wi-Fi's body: the code that joins the network (K29's QR code, 240, centred), 24 under it one F19 block —
// Network name in body fg and Password in code fg, shown whole and wrapping, each with copy at its label line's end
// (F1 «copied», no toast). The password is set in code 14/20, a step above the rows' code-s: it is read off the
// screen and typed with a remote.
function HotspotShare({ name = HOTSPOT_NETWORK.name, password = HOTSPOT_NETWORK.password, copied = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)', minWidth: 0 }}>
      <QrCode seed={37} />
      <SettingsGroup style={{ alignSelf: 'stretch' }}>
        <SettingsGroupValueRow label={HOTSPOT.name} actions={<IconBtn icon="copy" copied={copied === 'name'} />}>
          <span style={{ ...T.body, color: 'var(--fg)', overflowWrap: 'anywhere' }}>{name}</span>
        </SettingsGroupValueRow>
        <SettingsGroupValueRow label={HOTSPOT.password} actions={<IconBtn icon="copy" copied={copied === 'password'} />}>
          <span style={{ ...T.code, color: 'var(--fg)', ...TOKEN_WRAP }}>{password}</span>
        </SettingsGroupValueRow>
      </SettingsGroup>
    </div>
  );
}

// Share Wi-Fi on the desktop: the F12 drawer over the hotspot's screen, no footer: ×, Esc and the scrim close it.
function HotspotShareDrawer(props) {
  return (
    <RightDrawer title={HOTSPOT.share}>
      <HotspotShare {...props} />
    </RightDrawer>
  );
}

// A device's second line: the address and the MAC in code-s, two slots 8 apart with no separator; a blocked device
// shows «Blocked» in place of the address — it has none worth reading, its traffic goes nowhere.
function DeviceFacts({ device }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'baseline', flexWrap: 'wrap', columnGap: 8 }}>
      {device.blocked ? <span>{HOTSPOT.blocked}</span> : <span style={T.codeS}>{device.ip}</span>}
      <span style={T.codeS}>{device.mac}</span>
    </span>
  );
}

// A device: an F19 row of 48 — `devices` 16 (a blocked one `block`), the host name in row-title («Unnamed
// device» when the lease gives none), the facts as its second line, Block or Unblock, the F1 secondary compact, at
// its end. The row itself does nothing, so it takes no hover; the button does.
function DeviceRow({ device, action = 'calm' }) {
  return (
    <SettingsGroupRow
      density="desktop"
      icon={device.blocked ? 'block' : 'devices'}
      label={device.name || HOTSPOT.unnamed}
      value={<DeviceFacts device={device} />}
      control={<BtnSecondary label={device.blocked ? HOTSPOT.unblock : HOTSPOT.block} size="compact" state={action} />}
    />
  );
}

// DEVICES: the overline and, at its line's end, how many are on the network of 8 (Windows' count: a blocked device
// on the network holds a place); the rows in one F19 block. None — one line «No devices connected», body muted-fg,
// no block. While the hotspot is not on the air (starting, a failed start) only the kept blocked devices stand, with no
// count; with none, no section.
function HotspotDevices({ devices = HOTSPOT_DEVICES, running = true, hovered = null }) {
  const listed = running ? devices : devices.filter((d) => d.blocked);
  if (!running && listed.length === 0) return null;
  const on = devices.filter((d) => !d.blocked || d.ip).length;
  const count = running && on > 0 ? <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{HOTSPOT.count(on)}</span> : undefined;
  return (
    <Section title={HOTSPOT.devices} trailing={count}>
      {listed.length ? (
        <SettingsGroup>
          {listed.map((d, i) => (
            <DeviceRow key={d.mac} device={d} action={i === hovered ? 'hover' : 'calm'} />
          ))}
        </SettingsGroup>
      ) : (
        <span style={{ ...T.body, color: 'var(--muted-fg)' }}>{HOTSPOT.none}</span>
      )}
    </Section>
  );
}

// The screen's content, in the page's 640 column: the hotspot's block, 24, the devices. `hovered`: the device whose
// Block is under the pointer; `network`: the network row's state.
function HotspotPage({ state = 'running', devices = HOTSPOT_DEVICES, hovered, ...block }) {
  return (
    <Sections>
      <HotspotBlock state={state} {...block} />
      <HotspotDevices devices={devices} running={HOTSPOT_ON_AIR.includes(state)} hovered={hovered} />
    </Sections>
  );
}

Object.assign(window, {
  HOTSPOT,
  HOTSPOT_STATES,
  HOTSPOT_ON_AIR,
  hotspotState,
  HOTSPOT_ERRORS,
  HOTSPOT_BANDS,
  wifiQrText,
  HotspotStateAction,
  HotspotStateRow,
  HotspotNetworkRow,
  BlockWithoutVpnRow,
  HotspotBlock,
  HotspotNetworkSettings,
  hotspotSave,
  HotspotNetworkDrawer,
  HotspotShare,
  HotspotShareDrawer,
  DeviceFacts,
  DeviceRow,
  HotspotDevices,
  HotspotPage,
});
