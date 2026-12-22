// Area: servers | S · The homes with a selected server, which the frames of every flow stand on: desktop simple with the mascot
// (F4), the status under it (K9) and the select-server-btn (F5); advanced with the servers table (K5 + K12); the
// phone's with its select column; and the height of the phone's sheet.

const SEARCH_ALL = 'Search by name, protocol or country';

// ── Desktop simple: header 40, rail 56, the body, the bottom-status-bar 48 across the window ──

// The mascot's box (24 of padding around the dog) starts 82 under the body; K9 and the button follow
// at 24, as Figma's 10:6293 stacks them.
const MASCOT_TOP = 82;
const SELECT_BUTTON_WIDTH = 361;

// drawer: the F12 drawer at DRAWER_BOX, above the status bar. The body keeps its width and slides left
// by SIMPLE_SLIDE, as SimpleHome does: the stack stays whole, the select button too, and what the 152
// scrim does not hold lies under the panel. unread: the header's bell carries its dot (K1, K30). With Power Comet as
// Connect (K40) the stack is shorter than the mascot's and stands in the body's centre, so the window is not half empty.
// connectHover: the pointer on Connect. dialog: an F13 dialog under the header, the header's app buttons blocked (K47's window).
// allowance: the subscription K4's row names, where the frame's sample is not the bar's own (K52).
// killSwitch: the kill switch holds traffic, K9 carries its line (K15, B-0186); on the phone and in advanced too.
// duration: the session's time in K4's bar, where the frame's moment is not the bar's own 23m 58s (K9, #840).
function SimpleServerHome({ state = 'disconnected', drawer, dialog, unread = false, mode = 'vpn', selection = SELECTION[state], connectHover = false, allowance, killSwitch = false, duration }) {
  const comet = useConnectLook() === 'comet';
  return (
    <div style={FILL}>
      <WinHeader unread={unread} blocked={Boolean(dialog)} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div
          style={{
            marginLeft: 8,
            transform: drawer ? `translateX(-${SIMPLE_SLIDE}px)` : undefined,
            flex: 1,
            minWidth: 0,
            boxSizing: 'border-box',
            padding: comet ? '0 var(--spacing-md)' : `${MASCOT_TOP}px var(--spacing-md) 0`,
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: comet ? 'center' : undefined,
            gap: 'var(--spacing-lg)',
          }}
        >
          <HomeConnect state={state} hover={connectHover} />
          <ConnectionStatus state={state} location={selection.title} mode={mode} killSwitch={killSwitch} />
          <SelectServerBtn variant="desktop" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected' || state === 'switching' || state === 'reconnecting'} held={state === 'reconnecting'} allowance={allowance} duration={duration} />
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// ── Desktop advanced: AdvancedHome's geometry with the servers in the table ──

// The table runs to the window's bottom edge and scrolls under it. drawer: the F12 drawer at
// DRAWER_BOX, its scrim over the table, as AdvancedHome places it. Between Connect and the details there is no gap: the 16
// F4 keeps under the dog is the room between them (K5).
// favourites: the Favourites group's lines, after Auto, or 'empty' for its head alone. switchingTo: the server the
// `switching` state goes to, which the details name. ipv6: the exit's address, where the frame's is not K5's sample.
function AdvancedServerHome({ connected = false, state = connected ? 'connected' : 'disconnected', groups, inUse = null, drawer, autoSelected = false, unread = false, mode = 'vpn', modeMenu = false, favourites = FAVOURITE_TABLE_ROWS, killSwitch = false, switchingTo, ipv6 }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" />
        <div style={{ marginLeft: 8, flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: 'var(--spacing-sm) var(--spacing-sm) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <ServersToolbar placeholder={SEARCH_ALL} />
            <ServersTableHead />
            <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
              <ServersTableBody groups={groups} inUse={inUse} autoSelected={autoSelected} favourites={favourites} />
            </div>
          </div>
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
            <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
              <HomeConnect state={state} width={151.9} />
              <AdvancedDetails state={state} killSwitch={killSwitch} mode={mode} switchingTo={switchingTo} ipv6={ipv6} />
            </div>
            <div style={{ flexShrink: 0, padding: 'var(--spacing-md)', borderTop: '1px solid var(--border)' }}>
              <StatusBar variant="advanced-mode" />
            </div>
            <ModeLine mode={mode} running={state === 'connected' || state === 'switching'} state={modeMenu ? 'open' : 'default'} />
          </div>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
    </div>
  );
}

// ── Mobile: header 100, the body, the bottom nav in its 120 ──

// The select column hangs from the bottom of the body, MOBILE_COLUMN_BOTTOM above the navigation's
// container: the button (F5, 56) and, when the selection's provider has a subscription, the K4 status
// 32 under it, 8 below. Without a subscription the bar is not drawn and nothing is reserved for it, so
// the button's bottom stands at frame y 714 and it spans 658-714; with one the bar's bottom does: the
// bar spans 682-714 and the button 618-674. The mascot and K9 centre in the body above the column.
const MOBILE_COLUMN_BOTTOM = 10;
const MOBILE_COLUMN = { width: 370 };

// subscription: false is a server of the user's own, which has no subscription and no status bar. statusBar: false
// leaves the bar out where the choice is a pool whose node is a server of the user's own (SM19, SM20).
// sheet: the F6 sheet at MOBILE_OVERLAY_BOX, at most 675 (80 % of the 844 screen). state `collecting` is
// the start before the core's first status: the layout the saved servers set, the mascot at rest at 60 %
// and not pressable, K9 «Collecting information». status: K9's own values (duration, down, up) where the frame's moment
// needs them, such as the first second of a session. connectPressed: a finger on Connect. allowance: K4's bar, as on the desktop.
function MobileServerHome({ state = 'disconnected', subscription = true, sheet, unread = false, mode = 'vpn', choice = SELECTION[state], statusBar = subscription, status, connectPressed = false, allowance, killSwitch = false }) {
  const selection = subscription ? choice : { ...choice, ...OWN_SERVER };
  const collecting = state === 'collecting';
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', paddingBottom: MOBILE_COLUMN_BOTTOM, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
          <HomeConnect state={collecting ? 'disconnected' : state} dimmed={collecting} hover={connectPressed} />
          <ConnectionStatus layout="mobile" state={state} location={selection.title} mode={mode} killSwitch={killSwitch} {...status} />
        </div>
        <div style={{ ...MOBILE_COLUMN, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <SelectServerBtn variant="mobile" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
          {statusBar && <StatusBar variant="mobile-refill" allowance={allowance} />}
        </div>
      </div>
      <MobileNav active="home" />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
    </div>
  );
}

const PHONE_SHEET_MAX = 675;

Object.assign(window, {
  SimpleServerHome,
  AdvancedServerHome,
  MobileServerHome,
  PHONE_SHEET_MAX,
});
