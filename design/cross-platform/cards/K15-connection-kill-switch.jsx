// Area: settings | K15 · Connection: the kill switch (B-0186, B-0701) — its row on Windows, the dialog that turns it on in two steps, the keep, the toasts
// while it holds, and the line Home, the TV and the tray carry while it holds traffic. The phone's row is KillSwitchRow in
// K15-connection.jsx. Its rules: K15-connection.rules.md, «Kill switch».

// On Windows the service holds every app's traffic outside the tunnel for the whole PC from the moment the switch is on
// until it is off — through Disconnect, Quit, a failed engine and a restart (B-0179, the person's q121) — so the row is an
// F3 toggle that applies at once, in both directions, connected or not. Strings are drafts until the copywriter.
const KILL_SWITCH_WINDOWS = {
  icon: 'block',
  label: 'Kill switch',
  description: 'No internet while the VPN is off',
  unavailable: 'The VPN service is not running',
};

// The row: first in the connection block, the block simple keeps for it alone. `simple` keeps the one line under the label
// (advanced leaves it to the term); `unavailable` locks the toggle off with the reason, as the hotspot's row does; `state`
// focus is the ring the toast's «Show» moves to it (the person's q166).
function KillSwitchDesktopRow({ on = false, simple = false, unavailable = false, state }) {
  const s = KILL_SWITCH_WINDOWS;
  const description = unavailable ? s.unavailable : simple ? s.description : undefined;
  return (
    <SettingsGroupRow
      density="desktop"
      icon={s.icon}
      label={s.label}
      description={description}
      control={<Toggle on={on && !unavailable} state={unavailable ? 'disabled' : state === 'hover' ? 'hover' : 'calm'} />}
      state={unavailable ? 'calm' : state}
    />
  );
}

// Turning it on asks once, a neutral F13 dialog: nothing is lost, but the PC has no internet without the VPN from then on, a
// restart included, and the way out without the app is the Start menu's item (the person's q121, point 5). It turns «Launch
// at sign-in» on with it (q157), and the body says so in one sentence (q166). Turning it off asks nothing.
const KILL_SWITCH_ON = {
  icon: 'block',
  title: 'Turn on kill switch?',
  body: 'Apps reach the internet only through the VPN, even after you disconnect or restart. Glitch also launches at sign-in. If the app does not open, search the Start menu for Kill switch.',
  verb: 'Turn on',
};
// The Start menu's item that turns the block off with no app and no service (B-0179's repair): the name a search for
// «kill switch» finds.
const KILL_SWITCH_START_ITEM = 'Turn off Glitch kill switch';

// Turning it on takes two steps (B-0701, proposal): NS25 shows them with the first run's step bars over the icon (F13
// «steps»); Turn on turns the block on at once and the same card becomes the keep, the second step (NS28).
const KillSwitchOnDialog = ({ desktop = true }) => (
  <Dialog tone="neutral" head={<StepSegments step={1} steps={2} />} icon={KILL_SWITCH_ON.icon} title={KILL_SWITCH_ON.title} body={KILL_SWITCH_ON.body} verb={KILL_SWITCH_ON.verb} desktop={desktop} />
);

// The keep (B-0701): the block is on, and the service turns it off by itself unless Keep reaches it within 15 s — a
// session the block cut, Remote Desktop or a remote tool, cannot answer, so the PC comes back. The seconds count down in
// the body's words, the number in fg with tabular figures, once a second and with no motion: Reduce motion draws it as
// it is. Cancel's place holds the undo; Esc and Enter on the focus (F13: on the left button) undo too.
const KEEP_SECONDS = 15;
const KILL_SWITCH_KEEP = {
  icon: 'block',
  title: 'Keep kill switch on?',
  body: (seconds) => <>Turns off in <Countdown seconds={seconds} /> unless you keep it.</>,
  undo: 'Turn off',
  verb: 'Keep',
};
// Local networks turned off while the block holds cut a session over the LAN in the same way, so they ask the same keep,
// in one step: nothing to explain first. Their control is not on the pages yet (the rules, «The keep»).
const LOCAL_NETWORKS_KEEP = {
  icon: 'lan',
  title: 'Keep local networks blocked?',
  body: (seconds) => <>They open again in <Countdown seconds={seconds} /> unless you keep it.</>,
  undo: 'Allow',
  verb: 'Keep',
};

const Countdown = ({ seconds }) => (
  <span style={{ color: 'var(--fg)', fontVariantNumeric: 'tabular-nums', whiteSpace: 'nowrap' }}>{seconds === 1 ? '1 second' : `${seconds} seconds`}</span>
);

const KillSwitchKeepDialog = ({ seconds = 12, desktop = true }) => (
  <Dialog tone="neutral" head={<StepSegments step={2} steps={2} />} icon={KILL_SWITCH_KEEP.icon} title={KILL_SWITCH_KEEP.title} body={KILL_SWITCH_KEEP.body(seconds)} cancel={KILL_SWITCH_KEEP.undo} verb={KILL_SWITCH_KEEP.verb} desktop={desktop} />
);

const LocalNetworksKeepDialog = ({ seconds = 12, desktop = true }) => (
  <Dialog tone="neutral" icon={LOCAL_NETWORKS_KEEP.icon} title={LOCAL_NETWORKS_KEEP.title} body={LOCAL_NETWORKS_KEEP.body(seconds)} cancel={LOCAL_NETWORKS_KEEP.undo} verb={LOCAL_NETWORKS_KEEP.verb} desktop={desktop} />
);

// While it holds traffic: the line Home carries under K9's status (and the K5 details, the TV's hero), and the tray's
// tooltip and menu. `block` 12 and body-s, both strong-muted: the setting doing its job, not a fault.
const KILL_SWITCH_HOLDS = 'Internet blocked by kill switch';

const KillSwitchNote = () => (
  <span style={{ ...T.bodyS, color: 'var(--strong-muted)', display: 'inline-flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap' }}>
    <Icon name="block" size={12} color="var(--strong-muted)" />
    {KILL_SWITCH_HOLDS}
  </span>
);

// The toasts on Windows. `held`: a refresh or a check the user asked for while not connected waits for the tunnel (the
// person's q121, point 4); what the app does on its own waits silently. `launch`: «Launch at sign-in» (K49) turned off while
// the switch is on (the person's q157): after a restart the block holds with no app to say why, so the toast says the
// switch stays, and «Show» opens Settings › Connection with the focus on the switch's row, the focus ring (q166). Turning
// the switch on turns «Launch at sign-in» on with it: the row in General reads on, and NS25's dialog says so.
const KILL_SWITCH_TOASTS = {
  held: { tone: 'warning', title: 'Kill switch is on. Connect first.' },
  launch: { tone: 'warning', title: 'Kill switch stays on after a restart', action: 'Show' },
  // The keep's time ran out (B-0701): the service put the block back as it was and the row reads off; a revert is never
  // silent, since someone who turned it on and left would believe the PC protected. Turn off pressed raises none.
  notKept: { tone: 'warning', title: 'Kill switch is off. It was not kept.' },
  localNotKept: { tone: 'warning', title: 'Local networks are allowed. The change was not kept.' },
};

// The specimens K15's card shows for the kill switch.
function KillSwitchSpecimens() {
  return (
    <>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Kill switch · Windows, simple — the connection block holds it alone: off / under the pointer / on, the focus on it / the service not running, locked off with the reason">
          <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
            <SettingsGroup>
              <KillSwitchDesktopRow simple />
              <KillSwitchDesktopRow simple state="hover" />
              <KillSwitchDesktopRow simple on state="focus" />
              <KillSwitchDesktopRow simple unavailable />
            </SettingsGroup>
          </Stage>
        </Specimen>
        <Specimen caption="Kill switch · Windows, advanced — the first row of the connection block, no line under the label">
          <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
            <ConnectionRows killSwitch={{ on: true }} />
          </Stage>
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Turning it on, step 1 — a neutral F13 dialog, 400, the first run's step bars over the icon: Cancel and Turn on; turning it off asks nothing">
          <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 350, overflow: 'hidden' }}>
            <KillSwitchOnDialog />
          </Stage>
        </Specimen>
        <Specimen caption="Step 2, the keep, in the same card — the block is on; 15 s counted down in the body; Turn off and Keep (proposal B-0701)">
          <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 350, overflow: 'hidden' }}>
            <KillSwitchKeepDialog />
          </Stage>
        </Specimen>
        <Specimen caption="The keep alone — local networks blocked while the switch holds; Allow and Keep (proposal B-0701)">
          <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 350, overflow: 'hidden' }}>
            <LocalNetworksKeepDialog />
          </Stage>
        </Specimen>
        <Specimen caption="Toasts · Windows — a refresh asked for while not connected / Launch at sign-in turned off while the switch is on: Show opens Connection, the focus on the row (q157, q166) / the keep ran out, the switch off / local networks allowed again (B-0701)">
          <Stage platform="desktop" width={480} padding={16}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'flex-start' }}>
              <Toast tone={KILL_SWITCH_TOASTS.held.tone} title={KILL_SWITCH_TOASTS.held.title} />
              <Toast {...KILL_SWITCH_TOASTS.launch} />
              <Toast {...KILL_SWITCH_TOASTS.notKept} />
              <Toast {...KILL_SWITCH_TOASTS.localNotKept} />
            </div>
          </Stage>
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Home while it holds — K9 desktop: not connected, the line in the empty name line / error, a line of its own under the server">
          <Stage platform="desktop" width={360} padding="16px">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 32, alignItems: 'center' }}>
              <ConnectionStatus state="disconnected" killSwitch />
              <ConnectionStatus state="error" killSwitch />
            </div>
          </Stage>
        </Specimen>
        <Specimen caption="K9 phone and tablet: not connected, the empty name line / error, the traffic line">
          <Stage width={PHONE_COLUMN + 32} padding="16px">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 32, alignItems: 'center' }}>
              <ConnectionStatus layout="mobile" state="disconnected" killSwitch />
              <ConnectionStatus layout="mobile" state="error" killSwitch />
            </div>
          </Stage>
        </Specimen>
        <Specimen caption="K5 details, advanced: not connected — 16 after the state, in its row">
          <Stage platform="desktop" padding={16}>
            <AdvancedDetails killSwitch />
          </Stage>
        </Specimen>
        <Specimen caption="TV hero (K33): not connected — the traffic line holds it">
          <TvZoom>
            <div style={{ width: TV_LEAD, padding: '12px 0', background: 'var(--bg)', borderRadius: 8 }}>
              <TvHeroStatus state="disconnected" killSwitch />
            </div>
          </TvZoom>
        </Specimen>
      </div>
      <Specimen caption="The tray while it holds (K49) — the tooltip's third line, and the menu's second greyed item under the status">
        <Stage platform="desktop" width={760} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <TrayTooltip state="disconnected" killSwitch />
            <TrayMenu state="disconnected" killSwitch />
            <TrayMenu state="error" killSwitch hover="Connect" />
          </div>
        </Stage>
      </Specimen>
    </>
  );
}

Object.assign(window, {
  KILL_SWITCH_WINDOWS,
  KillSwitchDesktopRow,
  KILL_SWITCH_ON,
  KILL_SWITCH_START_ITEM,
  KillSwitchOnDialog,
  KEEP_SECONDS,
  KILL_SWITCH_KEEP,
  LOCAL_NETWORKS_KEEP,
  KillSwitchKeepDialog,
  LocalNetworksKeepDialog,
  KILL_SWITCH_HOLDS,
  KillSwitchNote,
  KILL_SWITCH_TOASTS,
  KillSwitchSpecimens,
});
