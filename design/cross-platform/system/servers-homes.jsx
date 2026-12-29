// Area: servers | S · The homes with a selected server, which the frames of every flow stand on: desktop simple with the mascot
// (F4), the status under it (K9) and the select-server-btn (F5); advanced with the servers table (K5 + K12); the
// phone's with its select column; and the height of the phone's sheet.

const SEARCH_ALL = 'Search by name, protocol or country';

// ── Desktop simple: header 40, rail 56, the body, the bottom-status-bar 48 across the window ──

// The mascot's box (24 of padding around the dog) starts 82 under the body; K9 and the button follow
// at 24, as Figma's 10:6293 stacks them.
const MASCOT_TOP = 82;
const SELECT_BUTTON_WIDTH = 361;

// drawer: the F12 drawer, above the status bar. The body keeps its width and slides left
// by SIMPLE_SLIDE, as SimpleHome does: the stack stays whole, the select button too, and what the 152
// scrim does not hold lies under the panel. unread: the header's bell carries its dot (K1, K30). With Power Comet as
// Connect (K40) the stack is shorter than the mascot's and stands in the body's centre, so the window is not half empty.
// connectHover: the pointer on Connect. dialog: an F13 dialog under the header, the header's app buttons blocked (K47's window).
// allowance: the subscription K4's row names, where the frame's sample is not the bar's own (K52).
// killSwitch: the kill switch holds traffic, K9 carries its line (K15, B-0186); on the phone and in advanced too.
// geoFiles: the state of the provider's geo files in K4's bar (GeoFilesNote).
// cause: why there is no VPN (K9-status-cause.jsx); on the phone and in advanced too.
// duration: the session's time in K4's bar, where the frame's moment is not the bar's own 23m 58s (K9, #840).
function SimpleServerHome({ tunnelGone = false, state = 'disconnected', drawer, dialog, unread = false, mode = 'vpn', selection = SELECTION[state], connectHover = false, allowance, killSwitch = false, duration, geoFiles, cause }) {
  const comet = useConnectLook() === 'comet';
  return (
    <div style={FILL}>
      <WinHeader unread={unread} blocked={Boolean(dialog)} />
      <DesktopBody rail={<Rail active="home" mode="simple" />} footed drawer={drawer}>
        <div
          style={{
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
          <ConnectionStatus state={state} location={selection.title} mode={mode} tunnelGone={tunnelGone} killSwitch={killSwitch} cause={cause} />
          <SelectServerBtn variant="desktop" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
        </div>
      </DesktopBody>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected' || state === 'switching' || state === 'reconnecting'} held={state === 'reconnecting'} allowance={allowance} duration={duration} geoFiles={geoFiles} />
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// ── Desktop advanced: AdvancedHome's geometry with the servers in the table ──

// The table runs to the window's bottom edge and scrolls under it. drawer: the F12 drawer,
// its scrim over the table, as AdvancedHome places it. Between Connect and the details there is no gap: the 16
// F4 keeps under the dog is the room between them (K5).
// favourites: the Favourites group's lines, after Auto. switchingTo: the server the
// `switching` state goes to, which the details name. rows: the footer's rows, where not K4's sample. dialog: as in SimpleServerHome. ipv6: the exit's address, where the frame's is not K5's sample. session: K5's.
function AdvancedServerHome({ tunnelGone = false, connected = false, state = connected ? 'connected' : 'disconnected', groups, inUse = null, drawer, autoSelected = false, unread = false, mode = 'vpn', modeMenu = false, favourites = FAVOURITE_TABLE_ROWS, killSwitch = false, switchingTo, session, ipv6, cause, tableBody, toTop, rows, dialog }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} blocked={Boolean(dialog)} />
      <DesktopBody rail={<Rail active="home" />} drawer={drawer}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ position: 'relative', width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: `${CONTENT_INSET} ${CONTENT_INSET} 0`, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <ServersToolbar placeholder={SEARCH_ALL} />
            <ServersTableHead />
            <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
              {tableBody || <ServersTableBody groups={groups} inUse={inUse} autoSelected={autoSelected} favourites={favourites} />}
            </div>
            {toTop}
          </div>
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
            <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
              <HomeConnect state={state} width={151.9} />
              <AdvancedDetails state={state} tunnelGone={tunnelGone} killSwitch={killSwitch} mode={mode} switchingTo={switchingTo} session={session} ipv6={ipv6} cause={cause} />
            </div>
            <SubscriptionRowsFooter rows={rows} />
            <ModeLine mode={mode} running={state === 'connected' || state === 'switching'} state={modeMenu ? 'open' : 'default'} />
          </div>
        </div>
      </DesktopBody>
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// ── Mobile: header 100, the body, the bottom nav in its 120 ──

// The select column hangs from the bottom of the body, MOBILE_COLUMN_BOTTOM above the navigation's
// container: the button (F5, 56) and, when the selection's provider has a subscription, the K4 status
// 32 under it, 8 below. Without a subscription the bar is not drawn and nothing is reserved for it, so
// the button's bottom stands at frame y 714 and it spans 658-714; with one the bar's bottom does: the
// bar spans 682-714 and the button 618-674. The mascot and K9 centre in the body above the column,
// and scroll there where a large text size leaves them less than they take.
const MOBILE_COLUMN_BOTTOM = 10;
// 10 from the edges on a phone narrower than 390.
const MOBILE_COLUMN = { width: 370, maxWidth: 'calc(100% - 20px)' };

// subscription: false is a server of the user's own, which has no subscription and no status bar. statusBar: false
// leaves the bar out where the choice is a pool whose node is a server of the user's own (SM19, SM20).
// sheet: the F6 sheet at MOBILE_OVERLAY_BOX, at most 675 (80 % of the 844 screen). state `collecting` is
// the start before the core's first status: the layout the saved servers set, the mascot at rest at 60 %
// and not pressable, K9 «Collecting information». status: K9's own values (duration, down, up) where the frame's moment
// needs them, such as the first second of a session. connectPressed: a finger on Connect. allowance: K4's bar, as on the desktop.
// mascot: its width where a cause needs the room, 152 at least; `statusFirst` the body scrolled to K9, where 152 is not enough either.
// dialog: an F13 dialog over it. geoFiles: as on the desktop, `geoFit` how K4's line holds the note on a narrower screen; where no K4 bar is drawn, `geoNote`
// is the note 8 over the button, in the room that is empty there, so nothing moves; `geoFit` 'lines' puts it in the column.
function MobileServerHome({ state = 'disconnected', subscription = true, sheet, unread = false, mode = 'vpn', choice = SELECTION[state], statusBar = subscription, status, connectPressed = false, allowance, killSwitch = false, geoFiles, geoFit, geoNote, cause, dialog, mascot, statusFirst = false }) {
  const selection = subscription ? choice : { ...choice, ...OWN_SERVER };
  const collecting = state === 'collecting';
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', paddingBottom: MOBILE_COLUMN_BOTTOM, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', paddingBottom: statusFirst ? 8 : 0, justifyContent: statusFirst ? 'flex-end' : 'safe center', gap: 'var(--spacing-lg)', clipPath: 'inset(0 -100vw)' }}>
          <div data-text-keeps-size="" style={{ display: 'contents' }}>
            <HomeConnect state={collecting ? 'disconnected' : state} dimmed={collecting} hover={connectPressed} width={mascot} />
          </div>
          <ConnectionStatus layout="mobile" state={state} location={selection.title} mode={mode} killSwitch={killSwitch} cause={cause} {...status} />
        </div>
        <div style={{ ...MOBILE_COLUMN, position: 'relative', flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          {geoNote && <div style={geoFit === 'lines' ? { alignSelf: 'stretch', padding: '8px 8px 0', display: 'flex' } : { position: 'absolute', left: 0, right: 0, bottom: 'calc(100% + 8px)', display: 'flex', justifyContent: 'center' }}>{geoNote}</div>}
          <SelectServerBtn variant="mobile" {...selection} style={{ width: SELECT_BUTTON_WIDTH, maxWidth: '100%' }} />
          {statusBar && <StatusBar variant="mobile-refill" allowance={allowance} geoFiles={geoFiles} geoFit={geoFit} />}
        </div>
      </div>
      <MobileNav active="home" />
      {(sheet || dialog) && <div style={MOBILE_OVERLAY_BOX}>{sheet || dialog}</div>}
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
