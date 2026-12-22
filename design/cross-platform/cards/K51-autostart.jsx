// Area: settings | K51 · Start automatically (B-0672, a proposal): the switch that lets the system start the
// app — at power-on on the phone, the tablet and the TV, at sign-in on Windows (K49), and an in-app update counts as such a
// start — and, only while it is on, what it needs from the system, each with the state read from it and the way to grant
// what is missing; the update window's lines that follow from it. Its rules: K51-autostart.rules.md.

// ── K51: the switch and what it needs ──

// The strings are drafts for the copywriter. Alone, the switch brings back the tunnel that was up before the system's
// start and otherwise does nothing; with Connect on launch on it connects at every start (AUTOSTART_CASES). The
// description names the system's start alone, the same on every device (the person, 2026-12-07, q127): an in-app update
// is a start the switch helps, and the update window says so. «With the device», not «when it turns on»: a phone or a
// tablet starts the app after the first unlock, when the keystore releases the database's key; a TV, with no lock, at
// power-on.
const AUTOSTART = {
  icon: 'power_settings_new',
  label: 'Start automatically',
  description: 'Starts with the device',
};

// The block's other switch (B-0474): connect to the selected server at every start of the app — the user opening it,
// and with Start automatically on the system's starts too, even when the tunnel was off before. It does nothing when a
// tunnel is up, when the user disconnected by hand this session, or with no server chosen; it needs nothing from the
// system, so no rows follow it. The description says «whenever», which takes the system's starts in. A draft.
const CONNECT_ON_LAUNCH = { icon: 'play_arrow', label: 'Connect on launch', description: 'Connects whenever the app starts' };

// What the two switches do together, by who started the app (the person, 2026-12-07): the table on the card.
const AUTOSTART_CASES = [
  { label: 'Start automatically', system: 'Restores the VPN that was on; Windows opens the app in the tray', user: 'Nothing' },
  { label: 'Connect on launch', system: 'The system does not start the app', user: 'Connects' },
  { label: 'Both', system: 'Connects, even if the VPN was off', user: 'Connects' },
];

// What the switch needs, and the words of the states the app reads. Only the VPN consent stands under the switch, with its
// glyph and label: it has no row anywhere else. The rest have their rows at the head of Settings › Connection (K45's
// SystemStateGroup), which take their words from here (B-0151, q160). A state that cannot be read (MIUI's Autostart is a
// hidden app op) reads AUTOSTART_UNKNOWN.
const AUTOSTART_NEEDS = {
  vpn: { icon: 'vpn_lock', label: 'VPN access', granted: 'Allowed', missing: 'Not allowed' },
  notifications: { granted: 'On', missing: 'Off' },
  battery: { granted: 'Unrestricted', missing: 'Optimized' },
  miui: { granted: 'On', missing: 'Off' },
};
const AUTOSTART_UNKNOWN = "Can't be checked";
const autostartWord = (id, status) => (status === 'unknown' ? AUTOSTART_UNKNOWN : AUTOSTART_NEEDS[id][status]);

// Which needs a system has, for the update window's check and the head's colour: every Android phone and tablet three, a
// Xiaomi (MIUI, HyperOS) its Autostart too; a TV the VPN consent alone — it runs on mains power, so Android never restricts its battery, and it has no shade to show a
// notification in.
const AUTOSTART_PLATFORM_NEEDS = {
  android: ['vpn', 'battery', 'notifications'],
  xiaomi: ['vpn', 'battery', 'notifications', 'miui'],
  tv: ['vpn'],
};

// The samples: everything granted; a Xiaomi with the battery optimised and MIUI's Autostart unread; a TV whose consent
// another VPN app took.
const AUTOSTART_STATES = {
  granted: { vpn: 'granted', battery: 'granted', notifications: 'granted', miui: 'granted' },
  xiaomi: { vpn: 'granted', battery: 'missing', notifications: 'granted', miui: 'unknown' },
  tvMissing: { vpn: 'missing' },
};

// The tunnel comes back by itself only when the switch is on and every need of the platform reads granted: an unread
// state counts as not granted.
const autostartReady = (on, platform, states) => on && AUTOSTART_PLATFORM_NEEDS[platform].every((id) => states[id] === 'granted');

// VPN access, the one row under the switch: its glyph and label, the state read from the system as the second line.
// Granted is a fact in muted-fg, not a target. Missing is warning-fg — the colour of what keeps the tunnel from coming
// back, as the update window then says — and the whole row is the way to grant it, ↗: K45's disclosure as at Connect, then Android's
// dialog (#898).
// `status`: granted or missing; `state` the row's F19 look, which a TV's row sets under the D-pad.
function AutostartNeedRow({ id = 'vpn', status = 'granted', density, state }) {
  const need = AUTOSTART_NEEDS[id];
  const granted = status === 'granted';
  return (
    <SettingsGroupRow
      density={density}
      icon={need.icon}
      label={need.label}
      description={autostartWord(id, status)}
      tone={granted ? undefined : 'var(--warning-fg)'}
      trail={granted ? undefined : 'external'}
      state={granted ? 'calm' : state}
    />
  );
}

// The head of Settings › Connection (K45's SystemStateGroup) as the switch sees it: VPN status, Battery usage and on a
// Xiaomi Autostart, each with the system's state; while the switch is on, a state that keeps the system from starting the
// tunnel reads warning-fg there, so the one row per permission says what the switch is missing.
function AutostartHead({ on = false, platform = 'android', states = AUTOSTART_STATES.granted }) {
  const ids = AUTOSTART_PLATFORM_NEEDS[platform].filter((id) => id !== 'vpn');
  const values = Object.fromEntries(ids.map((id) => [id, autostartWord(id, states[id])]));
  const need = on ? ids.filter((id) => states[id] !== 'granted') : [];
  return <SystemStateGroup xiaomi={platform === 'xiaomi'} values={values} need={need} />;
}

// The switch's row: the glyph K49's «Launch at sign-in» has on Windows, the label, the one line saying when, the F3
// toggler; the whole row toggles. `state` found: the row the update window's link led to (F19).
function AutostartSwitchRow({ on = false, density, state }) {
  return <SettingsGroupRow density={density} icon={AUTOSTART.icon} label={AUTOSTART.label} description={AUTOSTART.description} control={<Toggle on={on} />} state={state} />;
}

// Connect on launch's row: the glyph, the label, its one line, the F3 toggler; the whole row toggles.
function ConnectOnLaunchRow({ on = false, density, state }) {
  return <SettingsGroupRow density={density} icon={CONNECT_ON_LAUNCH.icon} label={CONNECT_ON_LAUNCH.label} description={CONNECT_ON_LAUNCH.description} control={<Toggle on={on} />} state={state} />;
}

// The phone's and the tablet's block, a block of its own in CONNECTION between the mode's and the connection's: how the
// tunnel starts without a tap on Connect. Connect on launch first, then Start automatically with, while it is on, VPN
// access right under it; the other permissions are the head's rows (AutostartHead). `connect`: Connect on launch.
function AutostartGroup({ connect = false, on = false, states = AUTOSTART_STATES.granted, state }) {
  return (
    <SettingsGroup>
      <ConnectOnLaunchRow on={connect} />
      <AutostartSwitchRow on={on} state={state} />
      {on && <AutostartNeedRow status={states.vpn} />}
    </SettingsGroup>
  );
}

// The TV's rows in Connection's plain list (K35): Connect on launch, then Start automatically, OK toggles each in place;
// under it, while it is on, VPN access, the TV's one need, indented to the switch's label so the list reads it as the
// switch's — OK on it, missing, opens the disclosure (TV129), then Android's dialog. `focus`: 'connect', 'autostart' or 'vpn'.
const TV_NEED_INDENT = 28;

function TvAutostartRows({ connect = false, on = false, states = AUTOSTART_STATES.granted, focus = null }) {
  return (
    <>
      <TvListRow on={focus === 'connect'}>
        <ConnectOnLaunchRow on={connect} density="desktop" />
      </TvListRow>
      <TvListRow on={focus === 'autostart'}>
        <AutostartSwitchRow on={on} density="desktop" />
      </TvListRow>
      {on && (
        <div style={{ paddingLeft: TV_NEED_INDENT, display: 'flex', flexDirection: 'column' }}>
          <TvListRow on={focus === 'vpn'}>
            <AutostartNeedRow status={states.vpn} density="desktop" />
          </TvListRow>
        </div>
      )}
    </>
  );
}

// ── The update window's line ──

// The line over the window's buttons at its Install step follows AUTOSTART_CASES. While the tunnel is up: with Start
// automatically on and every need granted, K47's own line (UPDATE_WORDS.en.disconnects); otherwise the tunnel stops with
// the old app and comes back when the app is opened, and the way to the setting follows — on a touch shell the setting's
// name as F1's link, which opens Settings at the block, found; on the TV, a line to read, the path in code-s, as K47's
// leave to install names its path, since a third stop would stand beside Install. While the tunnel is down: with both
// switches on and every need granted, the VPN connects after the install (`connects`); otherwise no line, as K47.
const AUTOSTART_UPDATE = {
  onOpen: 'The VPN stops during the install. Open the app to reconnect.',
  path: 'Settings › Connection › Start automatically',
  connects: 'The VPN connects by itself after the install.',
};

function AutostartUpdateLine({ tv = false, connects = false }) {
  const muted = { ...T.bodyS, color: 'var(--muted-fg)' };
  if (connects) return <span style={muted}>{AUTOSTART_UPDATE.connects}</span>;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'flex-start', minWidth: 0 }}>
      <span style={muted}>{AUTOSTART_UPDATE.onOpen}</span>
      {tv ? <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{AUTOSTART_UPDATE.path}</span> : <BtnLink label={AUTOSTART.label} />}
    </div>
  );
}

// The window at its Install step, Android's installer dismissed, as Install opens it again. `connected`: the tunnel is
// up, and `ready` picks K47's line or the way to the setting; down, `ready` (both switches on, every need granted) gives
// the line that it connects after the install, and otherwise there is none.
const AutostartUpdateWindow = ({ ready = false, connected = true, form = 'phone' }) => {
  if (!connected) return <UpdateWindow step="install" form={form} status={ready ? <AutostartUpdateLine connects /> : undefined} />;
  return <UpdateWindow step="install" connected form={form} status={ready ? undefined : <AutostartUpdateLine />} />;
};

// ── The card ──

const autostartColumn = (node, width = PHONE_COLUMN) => <div style={{ width }}>{node}</div>;

// The TV's rows in the card, at a width that keeps the card's rows side by side.
const AUTOSTART_TV_COLUMN = 480;

XP.specs.K51 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Switch — own block in CONNECTION, off by default; under it, only while on, VPN access; the rest at the head · approved 2026-12-07 B-0672; GM2, GM3, GB1 approved 2026-12-10 B-0151; VPN access alone under it, B-0151 q160</span>
    <Specimen caption="phone · Connect on launch first, no rows under it; Start automatically off / under cursor / found (after the update-window link) · both on, all granted: the head muted, VPN access under the switch · Xiaomi, on: battery Optimized and MIUI Autostart unreadable read warning-fg at the head, ↗ to the system">
      <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          {autostartColumn(
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
              <AutostartGroup />
              <AutostartGroup state="hover" />
              <AutostartGroup state="found" />
            </div>,
          )}
          {autostartColumn(
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
              <AutostartHead on />
              <AutostartGroup connect on />
            </div>,
          )}
          {autostartColumn(
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
              <AutostartHead on platform="xiaomi" states={AUTOSTART_STATES.xiaomi} />
              <AutostartGroup on states={AUTOSTART_STATES.xiaomi} />
            </div>,
          )}
        </div>
      </Stage>
    </Specimen>
    <Specimen caption="TV · rows in Connection plain list: both off / both on, another app took the VPN consent — row indented to the label, D-pad on it">
      <Stage platform="desktop" width={AUTOSTART_TV_COLUMN * 2 + 56} padding={16} style={{ '--round-card': '8px' }}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          {autostartColumn(
            <TvList>
              <TvAutostartRows focus="autostart" />
            </TvList>,
            AUTOSTART_TV_COLUMN,
          )}
          {autostartColumn(
            <TvList>
              <TvAutostartRows connect on states={AUTOSTART_STATES.tvMissing} focus="vpn" />
            </TvList>,
            AUTOSTART_TV_COLUMN,
          )}
        </div>
      </Stage>
    </Specimen>
    <span style={SPEC_HEAD}>Two switches together — who started the app · approved 2026-12-07 B-0672</span>
    <Stage width={920} padding={16}>
      <SpecGrid
        columns={['system: device power-on, Windows sign-in; an in-app update too', 'the user opened the app']}
        labelWidth={160}
        colWidth={360}
        align="start"
        rows={AUTOSTART_CASES.map((c) => ({ label: c.label, cells: [c.system, c.user].map((text) => <span style={{ ...T.bodyS, color: 'var(--fg)' }}>{text}</span>) }))}
      />
    </Stage>
    <span style={SPEC_HEAD}>Update window, Install step — line per table · approved 2026-12-07 B-0672</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="on and all granted — K47 line: connects by itself">
        <Stage width={390} height={560}>
          <AutostartUpdateWindow ready />
        </Stage>
      </Specimen>
      <Specimen caption="off or a need missing — connects when the app is opened; link leads to the setting">
        <Stage width={390} height={560}>
          <AutostartUpdateWindow />
        </Stage>
      </Specimen>
      <Specimen caption="tunnel down, both on, all granted — connects after the install">
        <Stage width={390} height={560}>
          <AutostartUpdateWindow connected={false} ready />
        </Stage>
      </Specimen>
      <Specimen caption="TV — path to the setting as a code-s line, no third stop">
        <Stage platform="desktop" width={SETTINGS_COLUMN} padding={16}>
          <AutostartUpdateLine tv />
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K51-autostart.rules.md')} />
  </Spec>
);

Object.assign(window, {
  AUTOSTART,
  CONNECT_ON_LAUNCH,
  AUTOSTART_CASES,
  ConnectOnLaunchRow,
  AUTOSTART_NEEDS,
  AUTOSTART_UNKNOWN,
  autostartWord,
  AUTOSTART_PLATFORM_NEEDS,
  AUTOSTART_STATES,
  autostartReady,
  AutostartNeedRow,
  AutostartHead,
  AutostartSwitchRow,
  AutostartGroup,
  TvAutostartRows,
  AUTOSTART_UPDATE,
  AutostartUpdateLine,
  AutostartUpdateWindow,
});
