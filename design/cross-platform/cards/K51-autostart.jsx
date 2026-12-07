// Area: settings | K51 · Start automatically (B-0672, a proposal): the switch that lets the system's own starts bring the
// tunnel back — after an in-app update on every Android, and at startup on Android TV — and, only while it is on, what it
// needs from the system, each with the state read from it and the way to grant what is missing; the update window's two
// lines that follow from it. Its rules: K51-autostart.rules.md.

// ── K51: the switch and what it needs ──

// The strings are drafts for the copywriter. The phone's description names the one start it owns there (at boot a phone
// has Always-on VPN, K15's Kill switch row); the TV's names both, since a TV has no Always-on to reach (B-0474).
const AUTOSTART = {
  icon: 'power_settings_new',
  label: 'Start automatically',
  description: { phone: 'Reconnects after app updates', tv: 'Connects at startup and after app updates' },
};

// What the switch needs, as the system names each: its glyph, its label and the two states the app reads. A state that
// cannot be read (MIUI's Autostart is a hidden app op) reads AUTOSTART_UNKNOWN.
const AUTOSTART_NEEDS = {
  vpn: { icon: 'vpn_lock', label: 'VPN connection', granted: 'Allowed', missing: 'Not allowed' },
  battery: { icon: 'bolt', label: 'Battery usage', granted: 'Unrestricted', missing: 'Optimized' },
  notifications: { icon: 'notifications', label: 'Notifications', granted: 'On', missing: 'Off' },
  miui: { icon: 'smartphone', label: 'Autostart', granted: 'On', missing: 'Off' },
};
const AUTOSTART_UNKNOWN = "Can't be checked";

// Which needs a system has: every Android phone and tablet three, a Xiaomi (MIUI, HyperOS) its Autostart too; a TV the VPN
// consent alone — it runs on mains power, so Android never restricts its battery, and it has no shade to show a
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

// One need as a row under the switch: its glyph and label, the state read from the system as the second line. Granted is
// a fact in muted-fg, not a target. Missing or unread is warning-fg — the colour of what keeps the tunnel from coming
// back, as the update window then says — and the whole row is the way to grant it, ↗: Android's dialog for the VPN
// consent and the battery, the app's notification settings, MIUI's Autostart page.
// `status`: granted, missing or unknown; `state` the row's F19 look, which a TV's row sets under the D-pad.
function AutostartNeedRow({ id, status = 'granted', density, state }) {
  const need = AUTOSTART_NEEDS[id];
  const word = status === 'unknown' ? AUTOSTART_UNKNOWN : need[status];
  const granted = status === 'granted';
  return (
    <SettingsGroupRow
      density={density}
      icon={need.icon}
      label={need.label}
      description={word}
      tone={granted ? undefined : 'var(--warning-fg)'}
      trail={granted ? undefined : 'external'}
      state={granted ? 'calm' : state}
    />
  );
}

// The switch's row: the glyph K49's «Launch at sign-in» has on Windows, the label, the one line saying when, the F3
// toggler; the whole row toggles. `state` found: the row the update window's link led to (F19).
function AutostartSwitchRow({ on = false, form = 'phone', density, state }) {
  return <SettingsGroupRow density={density} icon={AUTOSTART.icon} label={AUTOSTART.label} description={AUTOSTART.description[form === 'tv' ? 'tv' : 'phone']} control={<Toggle on={on} />} state={state} />;
}

// The phone's and the tablet's block, a block of its own in CONNECTION between the mode's and the connection's: the switch,
// and while it is on the needs of the platform under it, one object — the switch and what it takes.
function AutostartGroup({ on = false, platform = 'android', states = AUTOSTART_STATES.granted, state, needState }) {
  return (
    <SettingsGroup>
      <AutostartSwitchRow on={on} state={state} />
      {on && AUTOSTART_PLATFORM_NEEDS[platform].map((id) => <AutostartNeedRow key={id} id={id} status={states[id]} state={needState && needState[id]} />)}
    </SettingsGroup>
  );
}

// The TV's rows in Connection's plain list (K35): the switch, OK toggles it in place; under it, while it is on, each need
// a row indented to the switch's label, so the list reads them as the switch's — OK on a missing one opens Android's
// dialog. `focus`: 'autostart' or a need's id.
const TV_NEED_INDENT = 28;

function TvAutostartRows({ on = false, states = AUTOSTART_STATES.granted, focus = null }) {
  return (
    <>
      <TvListRow on={focus === 'autostart'}>
        <AutostartSwitchRow on={on} form="tv" density="desktop" />
      </TvListRow>
      {on &&
        AUTOSTART_PLATFORM_NEEDS.tv.map((id) => (
          <div key={id} style={{ paddingLeft: TV_NEED_INDENT, display: 'flex', flexDirection: 'column' }}>
            <TvListRow on={focus === id}>
              <AutostartNeedRow id={id} status={states[id]} density="desktop" />
            </TvListRow>
          </div>
        ))}
    </>
  );
}

// ── The update window's line ──

// While the tunnel is up, the line over the window's buttons at its Install step says what the install does to it. With
// the switch on and every need granted it is K47's own line (UPDATE_WORDS.en.disconnects); otherwise the tunnel stops
// with the old app and comes back when the app is opened, and the way to the setting follows: on a touch shell the
// setting's name as F1's link, which opens Settings at the block, found; on the TV, a line to read, the path in code-s,
// as K47's leave to install names its path — a third stop would stand beside Install.
const AUTOSTART_UPDATE = {
  onOpen: 'The VPN stops during the install. Open the app to reconnect.',
  path: 'Settings › Connection › Start automatically',
};

function AutostartUpdateLine({ tv = false }) {
  const muted = { ...T.bodyS, color: 'var(--muted-fg)' };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'flex-start', minWidth: 0 }}>
      <span style={muted}>{AUTOSTART_UPDATE.onOpen}</span>
      {tv ? <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{AUTOSTART_UPDATE.path}</span> : <BtnLink label={AUTOSTART.label} />}
    </div>
  );
}

// The window at its Install step, Android's installer dismissed, as Install opens it again: the line by `ready`.
const AutostartUpdateWindow = ({ ready = false, form = 'phone' }) => <UpdateWindow step="install" connected form={form} status={ready ? undefined : <AutostartUpdateLine />} />;

// ── The card ──

const autostartColumn = (node, width = PHONE_COLUMN) => <div style={{ width }}>{node}</div>;

// The TV's rows in the card, at a width that keeps the card's rows side by side.
const AUTOSTART_TV_COLUMN = 480;

XP.specs.K51 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Переключатель — свой блок в CONNECTION, выключен по умолчанию; под ним, только когда включён, что ему нужно от системы · proposal B-0672</span>
    <Specimen caption="телефон · выключен / включён, всё разрешено / Xiaomi: батарея Optimized и Autostart MIUI не прочитать — строки ведут в систему ↗ / под курсором / найден (после ссылки из окна обновления)">
      <Stage width={PHONE_COLUMN * 3 + 80} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          {autostartColumn(
            <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
              <AutostartGroup />
              <AutostartGroup state="hover" />
              <AutostartGroup state="found" />
            </div>,
          )}
          {autostartColumn(<AutostartGroup on />)}
          {autostartColumn(<AutostartGroup on platform="xiaomi" states={AUTOSTART_STATES.xiaomi} needState={{ battery: 'hover' }} />)}
        </div>
      </Stage>
    </Specimen>
    <Specimen caption="TV · строки в простом списке Connection: выключен / включён, согласие VPN забрало другое приложение — строка с отступом до подписи, D-pad на ней">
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
              <TvAutostartRows on states={AUTOSTART_STATES.tvMissing} focus="vpn" />
            </TvList>,
            AUTOSTART_TV_COLUMN,
          )}
        </div>
      </Stage>
    </Specimen>
    <span style={SPEC_HEAD}>Окно обновления, шаг Install при поднятом туннеле — две строки · proposal B-0672</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="включён и всё разрешено — строка K47: подключится сам">
        <Stage width={390} height={560}>
          <AutostartUpdateWindow ready />
        </Stage>
      </Specimen>
      <Specimen caption="выключен или чего-то нет — подключится, когда откроют приложение; ссылка ведёт к настройке">
        <Stage width={390} height={560}>
          <AutostartUpdateWindow />
        </Stage>
      </Specimen>
      <Specimen caption="TV — путь к настройке строкой code-s, без третьей остановки">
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
  AUTOSTART_NEEDS,
  AUTOSTART_UNKNOWN,
  AUTOSTART_PLATFORM_NEEDS,
  AUTOSTART_STATES,
  autostartReady,
  AutostartNeedRow,
  AutostartSwitchRow,
  AutostartGroup,
  TvAutostartRows,
  AUTOSTART_UPDATE,
  AutostartUpdateLine,
  AutostartUpdateWindow,
});
