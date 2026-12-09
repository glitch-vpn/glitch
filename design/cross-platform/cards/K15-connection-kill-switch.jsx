// Area: settings | K15 · Connection: the kill switch (B-0186) — its row on Windows, the dialog that turns it on, the toasts
// while it holds, Wi-Fi sign-in's window (a proposal), and the line Home, the TV and the tray carry while it holds traffic. The phone's row is KillSwitchRow in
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
// (advanced leaves it to the term); `unavailable` locks the toggle off with the reason, as the hotspot's row does.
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
// restart included, and the way out without the app is the Start menu's item (the person's q121, point 5). Turning it off
// asks nothing.
const KILL_SWITCH_ON = {
  icon: 'block',
  title: 'Turn on kill switch?',
  body: 'Apps reach the internet only through the VPN, even after you disconnect or restart. If the app does not open, search the Start menu for Kill switch.',
  verb: 'Turn on',
};
// The Start menu's item that turns the block off with no app and no service (B-0179's repair): the name a search for
// «kill switch» finds.
const KILL_SWITCH_START_ITEM = 'Turn off Glitch kill switch';

const KillSwitchOnDialog = ({ desktop = true }) => <Dialog tone="neutral" icon={KILL_SWITCH_ON.icon} title={KILL_SWITCH_ON.title} body={KILL_SWITCH_ON.body} verb={KILL_SWITCH_ON.verb} desktop={desktop} />;

// While it holds traffic: the line Home carries under K9's status (and the K5 details, the TV's hero), and the tray's
// tooltip and menu. `block` 12 and body-s, both strong-muted: the setting doing its job, not a fault.
const KILL_SWITCH_HOLDS = 'Internet blocked by kill switch';

// `signIn`: Wi-Fi sign-in's window is open, the time left (WIFI_SIGN_IN; B-0186, a proposal) — the line says so instead.
// `action`: option B's link after the line, Home carrying the window's start and end itself (rejected for option A).
function KillSwitchNote({ signIn = null, action = null, style }) {
  const open = signIn !== null;
  return (
    <span style={{ display: 'inline-flex', alignItems: 'center', gap: 'var(--spacing-md)', whiteSpace: 'nowrap', ...style }}>
      <span style={{ ...T.bodyS, color: 'var(--strong-muted)', display: 'inline-flex', alignItems: 'center', gap: 8 }}>
        <Icon name={open ? WIFI_SIGN_IN.icon : 'block'} size={12} color="var(--strong-muted)" />
        {open ? (
          <span>
            {WIFI_SIGN_IN.home} <span style={T.codeS}>{signIn}</span>
          </span>
        ) : (
          KILL_SWITCH_HOLDS
        )}
      </span>
      {action && <BtnLink label={action} />}
    </span>
  );
}
// The props a home passes down as `killSwitch`: true draws the plain line, an object KillSwitchNote's props.
const killSwitchNote = (killSwitch) => (killSwitch && typeof killSwitch === 'object' ? killSwitch : {});

// Wi-Fi sign-in (the person's q158, 2026-12-09; B-0186, a proposal): a window the user opens while the switch holds, two
// minutes in which the block lets Windows' own network check and a browser reach a public Wi-Fi's sign-in page, then
// closes by itself. Windows' check opens the page in the browser, as it does on any network asking to sign in; the app
// opens no address of its own. Drafts until the copywriter.
const WIFI_SIGN_IN = {
  icon: 'avg_time',
  label: 'Sign in to Wi-Fi',
  rest: 'Lets a sign-in page through for 2 minutes',
  open: 'Open without VPN for',
  connected: 'Available while disconnected',
  start: 'Start',
  end: 'End now',
  home: 'Wi-Fi sign-in open for',
};

// Option A's row: under the kill switch in its block, while the switch is on. At rest «Start»; open, the time left in
// warning-fg (traffic outside the tunnel is allowed, the user's own choice) and «End now»; while the tunnel is up the
// button is locked, the reason as its line. `left`: the time left while open; `hover`: the pointer on the button.
function WifiSignInRow({ left = null, connected = false, hover = false }) {
  const s = WIFI_SIGN_IN;
  const open = left !== null && !connected;
  const description = connected ? (
    s.connected
  ) : open ? (
    <span>
      {s.open} <span style={T.codeS}>{left}</span>
    </span>
  ) : (
    s.rest
  );
  return (
    <SettingsGroupRow
      density="desktop"
      icon={s.icon}
      label={s.label}
      description={description}
      tone={open ? 'var(--warning-fg)' : undefined}
      control={<BtnSecondary label={open ? s.end : s.start} state={connected ? 'disabled' : hover ? 'hover' : 'calm'} />}
    />
  );
}

// The toasts on Windows. `held`: a refresh or a check the user asked for while not connected waits for the tunnel (the
// person's q121, point 4); what the app does on its own waits silently. `launch`: «Launch at sign-in» (K49) turned off while
// the switch is on (the person's q157): after a restart the block holds with no app to say why, so the toast says the
// switch stays, and «Show» opens Settings › Connection with the switch's row found (F19). Turning the switch on turns
// «Launch at sign-in» on with it, silently: the row in General reads on.
const KILL_SWITCH_TOASTS = {
  held: { tone: 'warning', title: 'Kill switch is on. Connect first.' },
  launch: { tone: 'warning', title: 'Kill switch stays on after a restart', action: 'Show' },
};

// The specimens K15's card shows for the kill switch.
function KillSwitchSpecimens() {
  return (
    <>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Kill switch · Windows, simple (proposal B-0186) — the connection block holds it alone: off / under the pointer / on / the service not running, locked off with the reason">
          <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
            <SettingsGroup>
              <KillSwitchDesktopRow simple />
              <KillSwitchDesktopRow simple state="hover" />
              <KillSwitchDesktopRow simple on />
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
        <Specimen caption="Turning it on — a neutral F13 dialog, 400: Cancel and Turn on; turning it off asks nothing">
          <Stage platform="desktop" width={536} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
            <KillSwitchOnDialog />
          </Stage>
        </Specimen>
        <Specimen caption="Toasts · Windows — a refresh asked for while not connected / Launch at sign-in turned off while the switch is on: Show opens Connection, the row found (proposal B-0186, q157)">
          <Stage platform="desktop" width={480} padding={16}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'flex-start' }}>
              <Toast tone={KILL_SWITCH_TOASTS.held.tone} title={KILL_SWITCH_TOASTS.held.title} />
              <Toast {...KILL_SWITCH_TOASTS.launch} />
            </div>
          </Stage>
        </Specimen>
      </div>
      <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
        <Specimen caption="Wi-Fi sign-in · option A, recommended (proposal B-0186, q158) — under the switch while it is on: at rest, the pointer on Start / open, the time left and End now / the tunnel up, locked">
          <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
              <SettingsGroup>
                <KillSwitchDesktopRow simple on />
                <WifiSignInRow hover />
              </SettingsGroup>
              <SettingsGroup>
                <KillSwitchDesktopRow simple on />
                <WifiSignInRow left="1:42" />
              </SettingsGroup>
              <SettingsGroup>
                <KillSwitchDesktopRow simple on />
                <WifiSignInRow connected />
              </SettingsGroup>
            </div>
          </Stage>
        </Specimen>
        <Specimen caption="Home's line while the window is open (both options) / option B: the link on Home's line, Sign in to Wi-Fi, then End now">
          <Stage platform="desktop" width={360} padding="16px">
            <div style={{ display: 'flex', flexDirection: 'column', gap: 32, alignItems: 'center' }}>
              <ConnectionStatus state="disconnected" killSwitch={{ signIn: '1:42' }} />
              <ConnectionStatus state="disconnected" killSwitch={{ action: WIFI_SIGN_IN.label }} />
              <ConnectionStatus state="disconnected" killSwitch={{ signIn: '1:42', action: WIFI_SIGN_IN.end }} />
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
  KILL_SWITCH_HOLDS,
  KillSwitchNote,
  killSwitchNote,
  WIFI_SIGN_IN,
  WifiSignInRow,
  KILL_SWITCH_TOASTS,
  KillSwitchSpecimens,
});
