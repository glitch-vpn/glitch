// Area: shell | K1–K5 · What every frame of the app stands on: the boxes a drawer, a dialog, a sheet and a toast are placed in,
// the simple window's width and the slide its body makes for a drawer, a scrolled frame's end, the homes with no
// servers on desktop simple, advanced and the phone, and the stage a card shows its components on.
// Shared parts (buttons, fields, connect-btn, nav pill) come from the UI-kit's replicas, system/F*.jsx.

// ── The boxes overlays stand in ──
const FILL = { position: 'relative', width: '100%', height: '100%', display: 'flex', flexDirection: 'column', background: 'var(--bg)', color: 'var(--fg)', overflow: 'hidden' };

// The right drawer's placement, the same in both desktop modes: the box is the window body right of
// the rail, and the panel runs its full height, from the top bar's bottom edge to the status bar or
// the window's bottom edge. The drawer's own scrim covers the body left of the panel.
const DRAWER_BOX = { position: 'absolute', left: 'var(--rail)', top: 0, right: 0, bottom: 0, display: 'flex' };

// The simple window is 744 wide: settings' 640 column whole between the rail's 56 and 24 either side.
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

// No subscription yet, so no bottom-status-bar: the body takes the window under the top bar and
// centres the mascot and the empty state in it.
// drawer: the F12 drawer at DRAWER_BOX. With it the body keeps its width and slides left by
// SIMPLE_SLIDE, the empty state whole, its button too; what the strip does not hold lies under the
// panel. dialog: an F13 dialog over everything under the top bar.
function SimpleHome({ drawer, dialog }) {
  return (
    <div style={FILL}>
      <WinHeader blocked={Boolean(dialog)} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div
          style={{
            marginLeft: 8,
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
          <EmptyState layout="desktop" />
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// drawer: the same F12 drawer as simple, at DRAWER_BOX; its scrim lies over the servers table, and
// the details column stays drawn under the panel.
function AdvancedHome({ drawer }) {
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" />
        <div style={{ marginLeft: 8, flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: 'var(--spacing-sm)', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <Field type="search" />
            <ServersTableHead />
            <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <EmptyState layout="advanced" />
            </div>
          </div>
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
            <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)' }}>
              <ConnectBtn width={151.9} dimmed />
              <AdvancedDetails />
            </div>
            <SubscriptionsFooter />
            <ModeLine />
          </div>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
    </div>
  );
}

// sheet: the F6 sheet at MOBILE_OVERLAY_BOX. dialog: an F13 dialog in the same box, over the sheet.
function MobileHome({ sheet, dialog }) {
  return (
    <div style={FILL}>
      <MobileHeader />
      <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-xs) 0', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
        <ConnectBtn dimmed />
        <EmptyState layout="mobile" />
      </div>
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
  DRAWER_BOX,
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
  MobileHome,
  Stage,
});
