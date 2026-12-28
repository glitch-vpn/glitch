// Area: shell | K1–K5 · What every frame of the app stands on: the boxes a drawer, a dialog, a sheet and a toast are placed in,
// the simple window's width and the slide its body makes for a drawer, a scrolled frame's end, the homes with no
// servers on desktop simple, advanced and the phone, and the stage a card shows its components on.
// Shared parts (buttons, fields, connect-btn, nav pill) come from the UI-kit's replicas, system/F*.jsx.

// ── The boxes overlays stand in ──
const FILL = { position: 'relative', width: '100%', height: '100%', display: 'flex', flexDirection: 'column', background: 'var(--bg)', color: 'var(--fg)', overflow: 'hidden' };

// ── The desktop's body: the rail and the content's panel ──

// How far the content stands from its panel's top and left edges, the same on every desktop screen (K2).
const CONTENT_INSET = 'var(--spacing-md)';

// The window header, the rail and Standard's status bar are one surface with no line towards the content, which is a bg
// panel on it. The panel's corner is rounded where two of them meet: the top left, and with a status bar under it
// (`footed`) the bottom left.
// drawer: the F12 drawer, the same in both desktop modes. It fills the panel, which cuts its scrim by the corner, and
// stands on the shell's own surface, so its line goes on along the edges it shares with the shell: the header's, and the
// status bar's.
// Content scrolling over the status bar fades into bg while there is more below (OverStatusBar): a surface card cut by a
// surface bar with no line between them would read as one with it.
const PanelFooted = React.createContext(false);

function DesktopBody({ rail, footed = false, drawer, children }) {
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex', background: 'var(--surface)' }}>
      {rail}
      <div
        style={{
          position: 'relative',
          flex: 1,
          minWidth: 0,
          display: 'flex',
          overflow: 'hidden',
          background: 'var(--bg)',
          borderRadius: `var(--round-dialog) 0 0 ${footed ? 'var(--round-dialog)' : 0}`,
          '--drawer-top-line': '1px',
          '--drawer-foot-line': footed ? '1px' : '0px',
        }}
      >
        <PanelFooted.Provider value={footed}>{children}</PanelFooted.Provider>
        {drawer && <div style={{ position: 'absolute', inset: 0, display: 'flex' }}>{drawer}</div>}
      </div>
    </div>
  );
}

// The fade at the foot of the scrolling box `scroller`, over Standard's status bar alone, while rows hide below: the lists'
// own (MoreBelow, 36), laid over the box by its parent, which is positioned.
function OverStatusBar({ scroller }) {
  const footed = React.useContext(PanelFooted);
  const [more, setMore] = React.useState(false);
  React.useLayoutEffect(() => {
    const el = scroller.current;
    if (!footed || !el) return undefined;
    const measure = () => setMore(el.scrollTop + el.clientHeight < el.scrollHeight - 1);
    measure();
    const timer = setTimeout(measure, 250);
    el.addEventListener('scroll', measure);
    return () => {
      clearTimeout(timer);
      el.removeEventListener('scroll', measure);
    };
  });
  return footed && more ? <MoreBelow /> : null;
}

// The simple window is 744 wide: settings' 656 column whole between the rail's 56 and 16 either side.
const SIMPLE_WINDOW = 744;
// The drawer leaves the simple window a 152 scrim (744 − rail 56 − panel 536), and the home body is not
// narrowed to it: it keeps its width and slides left, by what centres its content (the select button's
// 361, the widest) in that strip — half the panel — as far as the body's 16 padding lets the content go.
// What does not fit lies under the panel.
const SIMPLE_SLIDE = Math.min(536 / 2, (SIMPLE_WINDOW - 56 - 361) / 2 - 16);

// A desktop dialog covers the window under the top bar, which stays outside its scrim.
const DESKTOP_DIALOG_BOX = { position: 'absolute', left: 0, right: 0, top: 'var(--win-header)', bottom: 0, display: 'flex' };

// On the phone a sheet and a dialog cover the frame from below the iOS status bar (y 44), 390×800.
const MOBILE_OVERLAY_BOX = { position: 'absolute', left: 0, right: 0, top: 44, bottom: 0, display: 'flex', flexDirection: 'column' };

// The phone's F8 toast stands above every sheet and dialog, 16 under the iOS status bar, 16 from each
// edge: 358 wide (the app's toast layer gives the phone's toast its column; the desktop's and the TV's hug their
// text up to `GlitchToast.desktopMaxWidth` 512 and `GlitchToast.televisionMaxWidth` 420).
const MOBILE_TOAST_BOX = { position: 'absolute', left: 16, right: 16, top: 44 + 16, zIndex: 30, display: 'flex', flexDirection: 'column' };
const MOBILE_TOAST_WIDTH = 358;
// The desktop's F8 toast: centred over the window, 16 under its header, hugging its text.
const DESKTOP_TOAST_BOX = { position: 'absolute', top: 'calc(var(--win-header) + var(--spacing-md))', left: 'var(--spacing-md)', right: 'var(--spacing-md)', display: 'flex', justifyContent: 'center', zIndex: 25 };

// A frame of a scrolled state: the nearest scrolling box around it shows its end, or `short` px before
// it so the top cut falls between rows; again once the fonts have settled the heights.
function ScrolledToEnd({ short = 0, children }) {
  const marker = React.useRef(null);
  React.useLayoutEffect(() => {
    const apply = () => {
      let el = marker.current && marker.current.parentElement;
      while (el && !(el.scrollHeight > el.clientHeight && getComputedStyle(el).overflowY === 'auto')) el = el.parentElement;
      if (el) el.scrollTop = el.scrollHeight - el.clientHeight - short;
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  });
  return <div ref={marker} style={{ display: 'contents' }}>{children}</div>;
}

// ── Assembled no-servers homes ──

// K4's advanced footer with its rows; `rows` and `total` as StatusBar takes them.
const SubscriptionRowsFooter = (props) => (
  <div style={{ flexShrink: 0, padding: 'var(--spacing-md)', borderTop: '1px solid var(--border)' }}>
    <StatusBar variant="advanced-mode" {...props} />
  </div>
);

// No subscription yet, so no bottom-status-bar: the body takes the window under the top bar and
// centres the mascot and the empty state in it.
// drawer: the F12 drawer. With it the body keeps its width and slides left by
// SIMPLE_SLIDE, the empty state whole, its button too; what the strip does not hold lies under the
// panel. dialog: an F13 dialog over everything under the top bar.
// waiting: a subscription is in and has no servers: K3's WaitingState in the empty state's place and, under it, `row`, the subscription.
function SimpleHome({ drawer, dialog, waiting, row }) {
  return (
    <div style={FILL}>
      <WinHeader blocked={Boolean(dialog)} />
      <DesktopBody rail={<Rail active="home" mode="simple" />} drawer={drawer}>
        <div
          style={{
            transform: drawer ? `translateX(-${SIMPLE_SLIDE}px)` : undefined,
            flex: 1,
            minWidth: 0,
            padding: '0 var(--spacing-md)',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            gap: 'var(--spacing-lg)',
          }}
        >
          <ConnectBtn dimmed />
          {waiting || <EmptyState layout="desktop" />}
          {row}
        </div>
      </DesktopBody>
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// drawer: the same F12 drawer as simple; its scrim lies over the servers table, and
// the details column stays drawn under the panel.
// waiting: the table's body while a subscription is in and has no servers; subscriptions: the footer's count, where it draws no rows;
// rows: K4's rows, every subscription among them.
function AdvancedHome({ drawer, waiting, subscriptions, rows }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <DesktopBody rail={<Rail active="home" />} drawer={drawer}>
        <div style={{ flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: CONTENT_INSET, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <Field type="search" />
            <ServersTableHead />
            {waiting || (
              <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <EmptyState layout="advanced" />
              </div>
            )}
          </div>
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
            <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
              <ConnectBtn width={151.9} dimmed />
              <AdvancedDetails />
            </div>
            {rows ? <SubscriptionRowsFooter rows={rows} total={rows.length} /> : <SubscriptionsFooter count={subscriptions} />}
            <ModeLine />
          </div>
        </div>
      </DesktopBody>
    </div>
  );
}

// sheet: the F6 sheet at MOBILE_OVERLAY_BOX. dialog: an F13 dialog in the same box, over the sheet.
// waiting, row: as in SimpleHome, the row where the select-server button stands on a Home with servers. mascot false: a screen too
// short for the words and their button, which the mascot leaves, since it cannot be pressed here; a number is its smaller width there. scrolls: the words from their top.
function MobileHome({ sheet, dialog, waiting, row, mascot = true, scrolls = false }) {
  return (
    <div style={FILL}>
      <MobileHeader />
      <div style={{ flex: 1, minHeight: 0, padding: scrolls ? 'var(--spacing-md)' : 'var(--spacing-xs) 0', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: scrolls ? 'flex-start' : 'center', gap: 'var(--spacing-lg)', ...(scrolls ? { position: 'relative', overflow: 'hidden' } : null) }}>
        {mascot && <ConnectBtn dimmed width={mascot === true ? undefined : mascot} />}
        {waiting || <EmptyState layout="mobile" />}
        {scrolls && row}
        {scrolls && <MoreBelow />}
      </div>
      {row && !scrolls && <div style={{ flexShrink: 0, display: 'flex', justifyContent: 'center', padding: '0 10px 10px' }}>{row}</div>}
      <MobileNav active="home" />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
      {dialog && <div style={MOBILE_OVERLAY_BOX}>{dialog}</div>}
    </div>
  );
}

// ── The cards' stage ──

// The card is surface; components are shown on the app background they sit on. `platform` desktop opens
// the desktop scope of the page's tokens for what the stage holds.
function Stage({ width, height, padding = 0, platform, children, style }) {
  return (
    <div data-platform={platform} style={{ width, height, padding, boxSizing: 'border-box', background: 'var(--bg)', borderRadius: 'var(--round-control)', boxShadow: '0 0 0 1px var(--border)', overflow: 'hidden', position: 'relative', flexShrink: 0, ...style }}>
      {children}
    </div>
  );
}

Object.assign(window, {
  FILL,
  CONTENT_INSET,
  DesktopBody,
  OverStatusBar,
  SIMPLE_WINDOW,
  SIMPLE_SLIDE,
  DESKTOP_DIALOG_BOX,
  MOBILE_OVERLAY_BOX,
  MOBILE_TOAST_BOX,
  DESKTOP_TOAST_BOX,
  MOBILE_TOAST_WIDTH,
  ScrolledToEnd,
  SimpleHome,
  AdvancedHome,
  SubscriptionRowsFooter,
  MobileHome,
  Stage,
});
