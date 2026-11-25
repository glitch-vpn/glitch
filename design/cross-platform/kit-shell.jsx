// Cross-platform app — window chrome, navigation, empty state, status bar, advanced table.
// Shared parts (buttons, fields, connect-btn, nav pill) come from system.jsx.

// Single-colour art drawn as a mask, so the colour is a token and follows the theme.
function ArtLayer({ file, color, box, style }) {
  const url = `url("${ART_DIR}${file}")`;
  return (
    <span
      aria-hidden="true"
      style={{
        position: 'absolute',
        ...box,
        background: color,
        WebkitMaskImage: url,
        maskImage: url,
        WebkitMaskSize: '100% 100%',
        maskSize: '100% 100%',
        WebkitMaskRepeat: 'no-repeat',
        maskRepeat: 'no-repeat',
        ...style,
      }}
    />
  );
}

function ArtGlyph({ file, width, height, color = 'var(--fg)', style }) {
  return (
    <span style={{ position: 'relative', display: 'inline-block', flexShrink: 0, width, height, ...style }}>
      <ArtLayer file={file} color={color} box={{ inset: 0 }} />
    </span>
  );
}

// ── Logo Text: the extension's glitch-art logo (logo_static.svg), sized to Figma's GLITCH wordmark, in a 40 box ──
const LOGO_HEIGHT = 16.4;

// still: the TV's wordmark stands still (K32); elsewhere it runs its glitch.
function LogoText({ still = false } = {}) {
  return (
    <div style={{ height: 40, display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <div style={{ padding: 4, display: 'flex', alignItems: 'center' }}>
        <glitch-art art="logo" seed="3" height={String(LOGO_HEIGHT)} animate={still ? "false" : undefined} />
      </div>
    </div>
  );
}

// ── Desktop win-header: top-bar + window controls ──
function WindowControl({ icon }) {
  return (
    <div style={{ width: 48, height: 'var(--win-header)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0, color: 'var(--fg)' }}>
      <Icon name={icon} size={16} />
    </div>
  );
}

// The headers' notifications button, an F1 ghost icon-btn that opens the notification centre (K30). With
// an unread announcement it carries the F8 bell's dot: 8, accent-pink, ringed 2 in the header's surface, at
// the glyph's top right corner. The app's bell does not sway: its window stays open for hours, and a
// looping motion in the header would pull the eye off the screen for as long.
const BELL_DOT_INSET = 'calc((var(--icon-btn) - 16px) / 2 - 2px)';

// `plate` is the colour under the bell, which the dot's ring takes: the headers' surface, the tablet's band bg (K36).
function HeaderBell({ unread = false, state = 'calm', plate = 'var(--surface)' }) {
  return (
    <span style={{ position: 'relative', display: 'inline-flex', flexShrink: 0 }}>
      <IconBtn icon="notifications" state={state} />
      {unread && (
        <span
          aria-hidden="true"
          style={{
            position: 'absolute',
            top: BELL_DOT_INSET,
            right: BELL_DOT_INSET,
            width: 8,
            height: 8,
            borderRadius: 999,
            background: 'var(--accent-pink)',
            boxShadow: `0 0 0 2px ${plate}`,
            opacity: state === 'disabled' ? 0.4 : 1,
          }}
        />
      )}
    </span>
  );
}

// The bar is 40 (--win-header), on the desktop's 32 grid: the app's add and notifications are ghost
// icon-btns 28, 8 apart; the window controls are 48 × 40 cells. Figma strokes sit inside the frame, so
// the 1px rules here and on the status bar are inset shadows: a CSS border would add a pixel to the bar.
// The header is the desktop's only, so it opens the desktop scope of the page's tokens.
// blocked: a dialog is open below — the bar stays outside its scrim, add and notifications are
// disabled, the window controls stay live. unread: an announcement in the notification centre not read yet.
function WinHeader({ blocked = false, unread = false }) {
  const appButton = blocked ? 'disabled' : 'calm';
  return (
    <div data-platform="desktop" style={{ width: '100%', flexShrink: 0, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)' }}>
      <div
        style={{
          height: 'var(--win-header)',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'flex-end',
          gap: 48,
          overflow: 'hidden',
          borderRadius: 'var(--round-dialog) var(--round-dialog) 0 0',
        }}
      >
        <div style={{ flex: 1, minWidth: 0, padding: '0 var(--spacing-md)', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <LogoText />
          <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
            <IconBtn icon="add" state={appButton} />
            <HeaderBell unread={unread} state={appButton} />
          </div>
        </div>
        <div style={{ display: 'flex', alignItems: 'center', flexShrink: 0 }}>
          <WindowControl icon="remove" />
          <WindowControl icon="close" />
        </div>
      </div>
    </div>
  );
}

// ── Mobile header: iOS status bar 44 + top-bar 56 ──
// The iOS status bar is the device's own chrome, drawn at Apple's geometry, not the app's scale.
function IosStatusBar() {
  return (
    <div
      style={{
        height: 44,
        boxSizing: 'border-box',
        padding: '16px 20px 12px',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'space-between',
        overflow: 'hidden',
        background: 'var(--surface)',
        flexShrink: 0,
      }}
    >
      <div style={{ height: 18, boxSizing: 'border-box', padding: '3px 16px', display: 'flex', alignItems: 'center' }}>
        <ArtGlyph file="ios-clock.svg" width={28} height={11} />
      </div>
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <ArtGlyph file="ios-signal.svg" width={17} height={11} />
        <ArtGlyph file="ios-wifi.svg" width={15} height={11} />
        <span style={{ position: 'relative', width: 24.5, height: 10.5, flexShrink: 0 }}>
          <ArtLayer file="ios-battery-body.svg" color="var(--fg)" box={{ left: 0, top: 0, width: 22, height: 11 }} style={{ opacity: 0.34 }} />
          <ArtLayer file="ios-battery-cap.svg" color="var(--fg)" box={{ left: 22.49, top: 3.5, width: 2, height: 4 }} style={{ opacity: 0.34 }} />
          <span style={{ position: 'absolute', right: 4.5, top: '50%', transform: 'translateY(-50%)', width: 18, height: 6.5, borderRadius: 1, background: 'var(--fg)' }} />
        </span>
      </div>
    </div>
  );
}

// The header's actions are ghost icon-btns 32, each with a 48 hit area round it, so they stand 16 apart:
// the hit areas meet and never overlap.
const PHONE_ACTION_GAP = 16;

function MobileHeader({ unread = false }) {
  return (
    <div style={{ height: 100, width: '100%', display: 'flex', flexDirection: 'column', flexShrink: 0 }}>
      <IosStatusBar />
      <div
        style={{
          height: 56,
          boxSizing: 'border-box',
          background: 'var(--surface)',
          padding: 'var(--spacing-2xs) var(--spacing-md)',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
        }}
      >
        <LogoText />
        <div style={{ display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP }}>
          <IconBtn icon="add" />
          <IconBtn icon="qr_scan" />
          <HeaderBell unread={unread} />
        </div>
      </div>
    </div>
  );
}

// A pushed screen's header (Routing, DNS): the iOS status bar over the 56 top-bar, where the F1 ghost
// icon-btn arrow_back_ios returns to the screen under it and the title sits in the title role. `actions`:
// the screen's own F1 ghost icon-btns 32 at the right edge, 16 apart so their 48 hit areas meet (Logs and
// Routing Inspector: pause, clear, share).
function ScreenHeader({ title, actions }) {
  return (
    <div style={{ height: 100, width: '100%', display: 'flex', flexDirection: 'column', flexShrink: 0 }}>
      <IosStatusBar />
      <div style={{ height: 56, boxSizing: 'border-box', background: 'var(--surface)', padding: '0 var(--spacing-md)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
        <IconBtn icon="arrow_back_ios" />
        <span style={{ ...T.title, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
        {actions && <div style={{ display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP, flexShrink: 0 }}>{actions}</div>}
      </div>
    </div>
  );
}

// ── quick-theme-toggler (161:8732): previews the theme it switches to, so its swatch never follows the active theme ──
function QuickThemeToggler({ target = 'light' }) {
  const toLight = target === 'light';
  return (
    <div
      style={{
        width: 40,
        height: 40,
        boxSizing: 'border-box',
        border: '1px solid var(--border)',
        borderRadius: 'var(--round-control)',
        background: toLight ? 'var(--main-dark-theme)' : 'var(--main-light-theme)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
      }}
    >
      <Icon name={toLight ? 'light_mode' : 'dark_mode'} size={24} color={toLight ? 'var(--main-light-theme)' : 'var(--main-dark-theme)'} />
    </div>
  );
}

const RAIL_DESTINATIONS = [
  { id: 'home', icon: 'home', label: 'Home' },
  { id: 'info', icon: 'mobiledata_arrows', label: 'Info' },
  { id: 'settings', icon: 'settings', label: 'Settings' },
];

// Simple has two destinations: its connection details are the status bar's, and support is
// Settings › About › Support.
const RAIL_SIMPLE = RAIL_DESTINATIONS.filter((d) => d.id !== 'info');

// The Wi-Fi hotspot's screen (K37, Windows): a destination while its switch in Settings › Connection is on,
// before Settings, which stays last.
const RAIL_HOTSPOT = { id: 'hotspot', icon: 'wifi_tethering', label: 'Wi-Fi hotspot' };
const withHotspot = (destinations) => [...destinations.filter((d) => d.id !== 'settings'), RAIL_HOTSPOT, ...destinations.filter((d) => d.id === 'settings')];

// ── Rail: app-bar sidebar, 56 (--rail) ──
// Items are 40 squares (--rail-item), radius 8, 8 apart and 8 from the rail's edges; the active one is a
// surface2 fill with its icon in accent-green. mode: advanced — home, info, settings; simple — home and
// settings; `hotspot` adds the hotspot's screen before settings. The rail is the desktop's only, so it opens the
// desktop scope of the page's tokens.
function Rail({ active = 'home', mode = 'advanced', themeTarget = 'light', hotspot = false }) {
  const base = mode === 'simple' ? RAIL_SIMPLE : RAIL_DESTINATIONS;
  const destinations = hotspot ? withHotspot(base) : base;
  return (
    <div
      data-platform="desktop"
      style={{
        position: 'relative',
        width: 'var(--rail)',
        height: '100%',
        boxSizing: 'border-box',
        padding: 'var(--spacing-xs)',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 'var(--spacing-xs)',
        background: 'var(--surface)',
        borderRight: '1px solid var(--border)',
        flexShrink: 0,
      }}
    >
      {destinations.map((d) => {
        const on = d.id === active;
        return (
          <div
            key={d.id}
            aria-label={d.label}
            style={{
              width: 'var(--rail-item)',
              height: 'var(--rail-item)',
              flexShrink: 0,
              borderRadius: 'var(--round-control)',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              background: on ? 'var(--surface2)' : 'transparent',
              color: on ? 'var(--accent-green-fg)' : 'var(--fg)',
            }}
          >
            <Icon name={d.icon} size={24} />
          </div>
        );
      })}
      <div style={{ flex: 1, display: 'flex', alignItems: 'flex-end', justifyContent: 'center' }}>
        <QuickThemeToggler target={themeTarget} />
      </div>
    </div>
  );
}

// ── Mobile bottom bar: the 120 container around the UI-kit F5 pill ──
const MOBILE_NAV_AREA = 120;

// `floating` lays the bar over the bottom of a scrolling page, which then ends in MOBILE_NAV_AREA of
// padding so its last row can clear the pill.
function MobileNav({ active = 'home', floating = false }) {
  return (
    <div
      style={{
        width: '100%',
        height: MOBILE_NAV_AREA,
        boxSizing: 'border-box',
        padding: 'var(--spacing-xl) var(--spacing-md)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        ...(floating ? { position: 'absolute', left: 0, bottom: 0 } : null),
      }}
    >
      <BottomNav active={active} />
    </div>
  );
}

// ── Empty state "No servers" ──
// layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button).
// actions=false hides the button under an open drawer but keeps its room, so the home does not shift.
// TV (K33): `focus` draws the button as the one the D-pad holds; `title` and `body` are the words of an empty
// provider's list, which is the same state with another cause and no button of its own. `action` is the button's
// label: the Routing Inspector before its first recording says «Start recording» (K24).
function EmptyState({ layout = 'desktop', actions = true, focus = false, title = 'No servers', body = 'Add your VPN subscription or your own config', action = 'Add configuration' }) {
  const mobile = layout === 'mobile';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: layout === 'advanced' ? 'var(--spacing-md)' : 'var(--spacing-lg)', width: mobile ? 300 : undefined, maxWidth: '100%' }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-sm)', width: 300, maxWidth: '100%', color: 'var(--strong-muted)', textAlign: 'center' }}>
        <span style={T.headline}>{title}</span>
        {body && <span style={{ ...T.body, textWrap: 'balance' }}>{body}</span>}
      </div>
      <div style={{ display: 'flex', width: mobile ? '100%' : undefined, visibility: actions ? 'visible' : 'hidden' }}>
        <BtnPrimary label={action} block={mobile} state={focus ? 'focus' : 'calm'} />
      </div>
    </div>
  );
}

// ── bottom-status-bar (11:6747) ──
function TrafficBar({ fill, color, width, grow }) {
  return (
    <div
      style={{
        position: 'relative',
        height: 4,
        width: grow ? undefined : width,
        flex: grow ? '1 0 0' : 'none',
        minWidth: grow ? 0 : undefined,
        borderRadius: 4,
        overflow: 'hidden',
      }}
    >
      <div style={{ position: 'absolute', inset: 0, background: 'var(--border)', opacity: 0.7, borderRadius: 4 }} />
      <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: fill, background: color, borderRadius: 4 }} />
    </div>
  );
}

function DesktopStatusRow({ opened, connected }) {
  return (
    <div style={{ padding: 'var(--spacing-sm) var(--spacing-md)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', whiteSpace: 'nowrap' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-lg)' }}>
        {connected && <span style={{ ...T.code, color: 'var(--accent-green-fg)' }}>23m 58s</span>}
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>Glitch VPN</span>
        <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <TrafficBar width={100} fill="100%" color="var(--danger)" />
          <span style={{ ...T.bodyS, color: 'var(--danger-fg)' }}>20 GB / 20 GB</span>
          <span style={{ ...T.bodyS, color: 'var(--warning-fg)' }}>resets on: 12.08.2026 22:30</span>
        </div>
      </div>
      <div style={{ padding: 'var(--spacing-xs)', borderRadius: 'var(--round-control)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
        <span style={T.bodyS}>Details</span>
        <Icon name={opened ? 'keyboard_arrow_down' : 'keyboard_arrow_up'} size={12} />
      </div>
    </div>
  );
}

function DetailCell({ label, value, valueColor = 'var(--fg)', copy, minWidth }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start', minWidth, whiteSpace: 'nowrap' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', color: 'var(--muted-fg)' }}>
        <span style={T.labelS}>{label}</span>
        {copy && <Icon name="copy" size={12} />}
      </div>
      <span style={{ ...T.code, color: valueColor }}>{value}</span>
    </div>
  );
}

// status-details/desktop (18:8266): floats above the bar when Details is open.
function StatusDetails() {
  return (
    <div
      style={{
        display: 'grid',
        gridTemplateColumns: 'fit-content(100%) fit-content(100%) fit-content(100%) minmax(0, 1fr)',
        gap: 'var(--spacing-md)',
        padding: 'var(--spacing-sm) var(--spacing-md)',
        background: 'var(--surface)',
        borderTop: '1px solid var(--border)',
      }}
    >
      <div style={{ gridColumn: 1, gridRow: 1 }}><DetailCell label="ip v4" value="198.51.100.43" copy /></div>
      <div style={{ gridColumn: 1, gridRow: 2 }}><DetailCell label="ip v6" value="2001:db8:381:76cb::" copy /></div>
      <div style={{ gridColumn: 2, gridRow: 1 }}><DetailCell label="Protocol" value={<>vless<span style={{ color: 'var(--muted-fg)' }}> xhttp</span></>} valueColor="var(--accent-blue-fg)" minWidth={152} /></div>
      <div style={{ gridColumn: 3, gridRow: 1 }}><DetailCell label="Downloaded" value="4.2 MB" /></div>
      <div style={{ gridColumn: 3, gridRow: 2 }}><DetailCell label="Uploaded" value="429.1 KB" /></div>
    </div>
  );
}

// The note's colour follows K4's rules: a refill date is warning-fg at 70–100 % used and muted below;
// an expiry is muted more than a week out, warning-fg from a week to 4 days, danger under 4 days. The
// bar of a nearly spent allowance is accent-yellow, its figures warning-fg.
const MOBILE_STATUS = {
  'mobile-refill': { fill: '100%', barColor: 'var(--danger)', traffic: '20 GB / 20 GB', trafficColor: 'var(--danger-fg)', note: 'refill 12.08', noteColor: 'var(--warning-fg)' },
  type4: { fill: '36%', barColor: 'var(--accent-green)', traffic: '7.2 GB / 20 GB', trafficColor: 'var(--muted-fg)', note: 'expires on 24.08', noteColor: 'var(--muted-fg)' },
};

const SUBSCRIPTION_ROWS = [
  { name: 'Glitch VPN', fill: '80%', color: 'var(--accent-yellow)', traffic: '16 GB / 20 GB', trafficColor: 'var(--warning-fg)', note: 'refill 12.08', noteColor: 'var(--warning-fg)' },
  { name: 'Eazy VPN', fill: '25%', color: 'var(--accent-green)', traffic: '5 GB / 20 GB', trafficColor: 'var(--accent-green-fg)', note: 'refill 30.08', noteColor: 'var(--muted-fg)' },
  { name: 'Not A VPN', fill: '100%', color: 'var(--danger)', traffic: '20 GB / 20 GB', trafficColor: 'var(--danger-fg)', note: 'expires in 3 days', noteColor: 'var(--danger-fg)' },
];

function SubscriptionsHeader({ count }) {
  return (
    <div style={{ padding: 'var(--spacing-xs)', borderRadius: 'var(--round-control)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-sm)', color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>
      <span style={T.overline}>Subscriptions</span>
      <span style={T.labelS}>{count}</span>
    </div>
  );
}

// variant: desktop-collapsed · desktop-opened · mobile-refill · type4 · advanced-mode
// connected: the desktop bar leads with the session's duration only while a session exists.
function StatusBar({ variant = 'desktop-collapsed', connected = true }) {
  if (variant === 'desktop-collapsed' || variant === 'desktop-opened') {
    const opened = variant === 'desktop-opened';
    return (
      <div style={{ position: 'relative', width: '100%', flexShrink: 0, background: 'var(--surface)', boxShadow: opened ? 'none' : 'inset 0 1px 0 0 var(--border)' }}>
        {opened && (
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: '100%' }}>
            <StatusDetails />
          </div>
        )}
        <DesktopStatusRow opened={opened} connected={connected} />
      </div>
    );
  }
  if (variant === 'advanced-mode') {
    return (
      <div style={{ width: ADVANCED_COLUMN, maxWidth: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <SubscriptionsHeader count="7" />
          <div style={{ padding: 'var(--spacing-xs)', display: 'flex', alignItems: 'center', gap: 'var(--spacing-2xs)', color: 'var(--strong-muted)' }}>
            <span style={T.bodyS}>Manage all</span>
            <Icon name="arrow_forward_ios" size={12} />
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column' }}>
          {SUBSCRIPTION_ROWS.map((r) => (
            <div key={r.name} style={{ padding: 'var(--spacing-xs) 0', display: 'flex', alignItems: 'center', gap: 'var(--spacing-sm)', whiteSpace: 'nowrap' }}>
              <span style={{ ...T.bodyS, color: 'var(--strong-muted)', maxWidth: 80, minWidth: 0, overflow: 'hidden', textOverflow: 'ellipsis' }}>{r.name}</span>
              <div style={{ flex: '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
                <TrafficBar grow fill={r.fill} color={r.color} />
                <span style={{ ...T.bodyS, color: r.trafficColor }}>{r.traffic}</span>
              </div>
              <span style={{ ...T.bodyS, color: r.noteColor, minWidth: 96, flexShrink: 0, textAlign: 'right' }}>{r.note}</span>
            </div>
          ))}
        </div>
        <div style={{ padding: '0 var(--spacing-xs)', display: 'flex', gap: 48, ...T.bodyS, color: 'var(--strong-muted)' }}>
          <span>4 more</span>
          <span>nothing running low</span>
        </div>
      </div>
    );
  }
  const m = MOBILE_STATUS[variant] || MOBILE_STATUS['mobile-refill'];
  return (
    <div style={{ width: 500, maxWidth: '100%', padding: 'var(--spacing-xs)', boxSizing: 'border-box', display: 'flex', alignItems: 'center' }}>
      <div style={{ flex: '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-lg)', whiteSpace: 'nowrap' }}>
        <div style={{ flex: '1 0 0', minWidth: 0, display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <TrafficBar grow fill={m.fill} color={m.barColor} />
          <span style={{ ...T.bodyS, color: m.trafficColor }}>{m.traffic}</span>
        </div>
        <span style={{ ...T.bodyS, color: m.noteColor }}>{m.note}</span>
      </div>
    </div>
  );
}

// The advanced footer under the details column, as drawn with no subscriptions (73:16021).
function SubscriptionsFooter() {
  return (
    <div style={{ height: 64, boxSizing: 'border-box', padding: 'var(--spacing-md)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <SubscriptionsHeader count="none yet" />
    </div>
  );
}

// The advanced window's mode line (B-0030): the last line of the details column, under the subscriptions'
// footer and a border line — 40 (the desktop's 32 grid), padding 0 16 — holding the chip of the connection mode
// (K15) and, in a proxy mode, 8 after it the address apps reach as K9 writes it, an F1 link · code that opens K22's drawer with the address and the credentials. The chip is K12's chip — 24,
// radius 8, padding 0 8, label-s, bg with a strong-muted ring and text, surface under the pointer — led by the
// mode row's lan 12 and ending in ⌄ 12, 4 apart; while its menu is open the ring is fg and ⌄ turns ⌃. The menu is
// the F18 panel 4 above it, left-aligned on it (the line is the window's bottom): the modes, the one in force with
// check; a pick applies at once, and while connected reconnects in the new mode.
const MODE_CHIP_LOOK = {
  default: { background: 'var(--bg)', boxShadow: ring('var(--strong-muted)') },
  hover: { background: 'var(--surface)', boxShadow: ring('var(--strong-muted)') },
  open: { background: 'var(--bg)', boxShadow: ring('var(--fg)') },
};
const MODE_LINE = 40;

function ModeChip({ mode = 'vpn', state = 'default' }) {
  const open = state === 'open';
  return (
    <div style={{ position: 'relative', display: 'inline-flex', flexShrink: 0 }}>
      <span style={{ height: 24, boxSizing: 'border-box', padding: '0 8px', borderRadius: 8, display: 'inline-flex', alignItems: 'center', gap: 4, color: 'var(--strong-muted)', ...T.labelS, whiteSpace: 'nowrap', ...MODE_CHIP_LOOK[state] }}>
        <Icon name={CONNECTION_MODE.icon} size={12} />
        {connectionModeWord(mode)}
        <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} />
      </span>
      {open && (
        <MenuPanel style={{ position: 'absolute', zIndex: 10, bottom: 24 + 4, left: 0, transformOrigin: 'bottom left' }}>
          {connectionModes('windows').map((m) => <MenuItem key={m.id} label={m.label} checked={m.id === mode} />)}
        </MenuPanel>
      )}
    </div>
  );
}

function ModeLine({ mode = 'vpn', state = 'default', address = '127.0.0.1:10808' }) {
  return (
    <div style={{ height: MODE_LINE, flexShrink: 0, boxSizing: 'border-box', padding: '0 var(--spacing-md)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', gap: 8 }}>
      <ModeChip mode={mode} state={state} />
      {mode !== 'vpn' && <BtnLink code label={address} />}
    </div>
  );
}

// ── Advanced: servers-table head and details ──
// Advanced 1180: rail 56 + gap 8 + servers table 672 + the details column, which takes the rest (444;
// its content stays 392 at padding 16).
const SERVERS_TABLE = 672;
const ADVANCED_COLUMN = 392;

// The table column's right rule is inset, so the column keeps 648 inside its padding 12.
const TABLE_RULE = 'inset -1px 0 0 0 var(--border)';

// The actions cell every server line keeps at its end (K12): the favourite, a dense icon-btn 24, and 8 after it the
// ⋮ of the server's options, the F18 anchor 32.
const TABLE_ACTIONS = 24 + 8 + 32;

// Server 208 leaves room on the right for the rows' gap 24, the actions cell and padding 16 (K12): 648 inside.
const TABLE_COLUMNS = [
  { label: 'Server', width: 208 },
  { label: 'ping', width: 56, align: 'right' },
  { label: 'Protocol', width: 120 },
  { label: 'Updated', width: 80, align: 'right' },
];

// K5 — the table's toolbar: the F2 search and, 8 after it, two F1 ghost icon-btns 28 — reset refreshes
// every subscription, pulse pings every server; tooltips «Update all» and «Ping all». The one that runs
// shows the loader in its place. A table with no servers has no such pair: there is nothing to refresh
// or ping. F2 allows one icon-btn beside a field; the toolbar's two are an exception to it.
function ServersToolbar({ placeholder, refreshing = false, pinging = false }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
      <Field type="search" placeholder={placeholder} style={{ flex: '1 1 0', minWidth: 0 }} />
      <IconBtn icon="reset" state={refreshing ? 'loading' : 'calm'} />
      <IconBtn icon="pulse" state={pinging ? 'loading' : 'calm'} />
    </div>
  );
}

// The table's column edges are resizable: a handle in the gap before Ping, Protocol and Updated, a
// 24 hit zone (the gap itself) with a 1 x 12 hairline centred on the head's line. Dragging a handle
// to the left widens the column on its right and takes the width from Server, which keeps what the
// others leave; a double click puts the column's default width back. The minimums keep each head
// label and each line's content whole (K12).
const TABLE_COLUMN_MINIMUMS = { Server: 80, ping: 48, Protocol: 96, Updated: 76 };
const HANDLE_COLOR = { rest: 'var(--border)', hover: 'var(--muted-fg)', drag: 'var(--fg)' };
const TABLE_HEAD_GAP = 24;

function ColumnHandle({ state = 'rest' }) {
  return (
    <span
      style={{
        position: 'absolute',
        left: -TABLE_HEAD_GAP,
        top: 0,
        width: TABLE_HEAD_GAP,
        height: '100%',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        cursor: 'col-resize',
      }}
    >
      <span style={{ width: 1, height: 12, background: HANDLE_COLOR[state] }} />
    </span>
  );
}

// `handle` draws one handle in a state, to show it: { column: 'Protocol', state: 'hover' }.
function ServersTableHead({ handle = null }) {
  return (
    <div
      style={{
        width: '100%',
        height: 24,
        boxSizing: 'border-box',
        padding: `0 ${TABLE_HEAD_GAP + TABLE_ACTIONS + 16}px 0 8px`,
        display: 'flex',
        alignItems: 'center',
        gap: 'var(--spacing-lg)',
        borderBottom: '1px solid var(--border)',
        flexShrink: 0,
      }}
    >
      {TABLE_COLUMNS.map((c) => (
        <span
          key={c.label}
          style={{ ...T.overline, position: 'relative', alignSelf: 'stretch', display: 'flex', alignItems: 'center', justifyContent: c.align === 'right' ? 'flex-end' : 'flex-start', width: c.width, flexShrink: c.label === 'Server' ? 1 : 0, minWidth: 0, color: 'var(--muted-fg)' }}
        >
          {c.label}
          {c.label !== 'Server' && <ColumnHandle state={handle && handle.column === c.label ? handle.state : 'rest'} />}
        </span>
      ))}
    </div>
  );
}

const CONNECTED_DETAILS = {
  place: 'Amsterdam 1',
  duration: '23m 58s',
  protocol: (
    <span style={{ color: 'var(--accent-blue-fg)' }}>
      vless<span style={{ color: 'var(--muted-fg)' }}> xhttp</span>
    </span>
  ),
  downloaded: '4.2 MB',
  uploaded: '429.1 KB',
  ipv4: '198.51.100.43',
  ipv6: '2001:db8:381:76cb::',
};

// connected (29:10305): a green dot and the server's place, values in fg and the protocol in its K8
// colour. Disconnected: a grey dot and «Not connected», every value «-» in muted-fg, download and
// upload icons under the traffic values. There is never a user location (K9).
function AdvancedDetails({ connected = false }) {
  const d = connected ? CONNECTED_DETAILS : {};
  const cell = (label, value, { copy, icon } = {}) => (
    <div style={{ minWidth: 152, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', alignItems: 'flex-start', color: 'var(--muted-fg)' }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
        <span style={T.labelS}>{label}</span>
        {copy && <Icon name="copy" size={12} />}
      </div>
      <span style={{ ...T.code, color: connected ? 'var(--fg)' : 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{connected ? value : '-'}</span>
      {icon && !connected && <Icon name={icon} size={12} />}
    </div>
  );
  return (
    <div style={{ width: ADVANCED_COLUMN, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', flexShrink: 0 }}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
        <span style={{ width: 8, height: 8, borderRadius: 999, background: connected ? 'var(--accent-green)' : 'var(--divider)', opacity: 0.8, flexShrink: 0 }} />
        <span style={{ ...T.title, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>{connected ? d.place : 'Not connected'}</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, max-content)', gap: 'var(--spacing-sm)', alignItems: 'start' }}>
        {cell('Duration', d.duration)}
        {cell('Protocol', d.protocol)}
        {cell('Downloaded', d.downloaded, { icon: 'download' })}
        {cell('Uploaded', d.uploaded, { icon: 'upload' })}
        {cell('ip v4', d.ipv4, { copy: true })}
        {cell('ip v6', d.ipv6, { copy: true })}
      </div>
    </div>
  );
}

// ── Assembled no-servers homes ──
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
// edge: 358 wide (the app's toast layer, `GlitchToast.maxWidth` 380, takes the column it is given).
const MOBILE_TOAST_BOX = { position: 'absolute', left: 16, right: 16, top: 44 + 16, zIndex: 30, display: 'flex', flexDirection: 'column' };
const MOBILE_TOAST_WIDTH = 358;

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

// ── Spec cards ──

// The card is surface; components are shown on the app background they sit on. `platform` desktop opens
// the desktop scope of the page's tokens for what the stage holds.
function Stage({ width, height, padding = 0, platform, children, style }) {
  return (
    <div data-platform={platform} style={{ width, height, padding, boxSizing: 'border-box', background: 'var(--bg)', borderRadius: 'var(--round-control)', boxShadow: '0 0 0 1px var(--border)', overflow: 'hidden', position: 'relative', flexShrink: 0, ...style }}>
      {children}
    </div>
  );
}

XP.specs.K1 = () => (
  <Spec>
    <Specimen caption="win-header · simple — окно 744, 40">
      <Stage width={SIMPLE_WINDOW}><WinHeader /></Stage>
    </Specimen>
    <Specimen caption="win-header · advanced — окно 1180, та же шапка">
      <Stage width={1180}><WinHeader /></Stage>
    </Specimen>
    <Specimen caption="win-header · blocked — под открытым диалогом F13">
      <Stage width={SIMPLE_WINDOW}><WinHeader blocked /></Stage>
    </Specimen>
    <Specimen caption="win-header · непрочитанное объявление — точка на колокольчике (K30)">
      <Stage width={SIMPLE_WINDOW}><WinHeader unread /></Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="top-bar-with-platform-header · mobile — 390 × 100">
        <Stage width={390}><MobileHeader /></Stage>
      </Specimen>
      <Specimen caption="mobile · непрочитанное объявление (K30)">
        <Stage width={390}><MobileHeader unread /></Stage>
      </Specimen>
      <Specimen caption="Logo Text — бокс 40">
        <LogoText />
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Шапка окна — desktop',
          items: [
            'win-header 40, одна и та же в simple и advanced: фон surface, нижняя граница border, верхние углы 16 — по рамке окна. Десктоп стоит на сетке 32: шапка 40, контролы 32.',
            'Слева Logo Text, справа add и notifications через 8 — ghost icon-btn F1 (UI-kit) 28: без заливки и кольца, заливка только на hover и нажатии.',
            'notifications открывает центр уведомлений (K30). Есть непрочитанное объявление — на колокольчике точка F8: 8, accent-pink, обводка 2 цвета шапки (surface), у правого верхнего угла глифа. Покачивания F11 в приложении нет: окно открыто часами, и петля в шапке весь этот срок тянула бы взгляд.',
            'Свернуть и закрыть — две ячейки 48 × 40 с иконками remove и close 16, отделены от top-bar отступом 48. Они есть только на десктопе.',
            'Иконки — шрифт приложения GlitchIcons (UI-kit S2): размер — длинная сторона рисунка, поэтому иконка 16 и правда 16.',
          ],
        },
        {
          t: 'Под диалогом',
          items: [
            'Шапка — хром окна и остаётся вне скрима диалога F13: add и notifications рисуются disabled (0.4) и не нажимаются, свернуть и закрыть работают.',
            'Rail, тело и открытый дровер уходят под скрим.',
          ],
        },
        {
          t: 'Шапка — mobile',
          items: [
            'Системный статус-бар iOS 44 (фон surface) рисуется по геометрии устройства, не по шкале приложения.',
            'Под ним top-bar 56: Logo Text слева, padding 4 / 16; справа три ghost icon-btn F1 (UI-kit) — add, qr_scan (открывает шторку «Scan QR code», F20, AM8), notifications — 32 с иконкой 16 и зоной нажатия 48, поэтому через 16: зоны смыкаются, не перекрываясь. Иконки 24 — только у навигации.',
            'Кнопок окна на мобильном нет.',
          ],
        },
        {
          t: 'Режим и Logo Text',
          items: [
            'Переключателя режима в шапке нет: он живёт в Настройках — строка Mode, «Standard» и «Advanced» (K14).',
            'Режим выбирает пользователь, а не ширина окна: simple — окно 744 × 730, advanced — 1180 × 730.',
            'Логотип — glitch-art с пресетом logo (logo_static.svg, цвет fg), тот же, что на Extension New: высота 16.4 — по надписи GLITCH в Figma, бокс 40. По умолчанию на паузе; анимацию включает переключатель «Glitch: пауза / live».',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K2 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['advanced', 'simple']}
        labelWidth={72}
        align="start"
        gap="16px 48px"
        rows={[
          {
            label: 'rail',
            cells: [
              <Stage width={56} height={402}><Rail active="home" /></Stage>,
              <Stage width={56} height={402}><Rail active="home" mode="simple" /></Stage>,
            ],
          },
          {
            label: 'hotspot on',
            cells: [
              <Stage width={56} height={402}><Rail active="hotspot" hotspot /></Stage>,
              <Stage width={56} height={402}><Rail active="hotspot" mode="simple" hotspot /></Stage>,
            ],
          },
        ]}
      />
      <SpecGrid
        columns={['enable-light', 'enable-dark']}
        labelWidth={152}
        rows={[{ label: 'quick-theme-toggler', cells: [<QuickThemeToggler target="light" />, <QuickThemeToggler target="dark" />] }]}
      />
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Rail — desktop',
          items: [
            'Ширина 56, во всю высоту под шапкой окна; фон surface, правая граница border, без размытия; padding 8.',
            'Назначения по режиму: в advanced три — home, mobiledata_arrows (Info), settings; в simple два — home и settings. Своего экрана сведений у simple нет: детали подключения — Details в статус-баре, поддержка — Settings › About › Support. При переходе в simple с Info открывается home.',
            'Windows, пока включён переключатель «Wi-Fi hotspot» в Settings › Connection (K15, B-0486): перед settings — пункт точки доступа wifi_tethering, подсказка «Wi-Fi hotspot» (K37), в обоих режимах; settings остаётся последним. Выключили переключатель или выбрали режим прокси — пункт уходит. Пропавший адаптер Wi-Fi пункт не прячет: экран говорит, почему точка доступа не запустилась (K37). Отвергнуто: пункт всегда (точка доступа — редкая функция, и пустой экран «включите в настройках» занимал бы место в rail у каждого); пункт после settings (settings у rail всегда последний).',
            'Пункты — квадраты 40, радиус 8, через 8, иконка 24. Активный — заливка surface2 и иконка accent-green, неактивный — иконка fg без заливки; кольца нет ни у одного.',
            'Rail не раскрывается: подписей у пунктов нет, ширина всегда 56.',
            'Внизу, с отступом 8, по центру — quick-theme-toggler.',
          ],
        },
        {
          t: 'quick-theme-toggler',
          items: [
            '40 × 40, обводка border, скругление 8, иконка 24.',
            'Показывает тему, на которую переключит: enable-light — фон main-dark-theme и light_mode, enable-dark — фон main-light-theme и dark_mode. Эти два цвета от активной темы не зависят.',
          ],
        },
        {
          t: 'Мобильная навигация',
          items: [
            'На мобильном вместо rail — нижняя навигация F5 (UI-kit) в контейнере 120 с padding 32 / 16.',
            'Три пункта — те же назначения, что у rail в advanced: home (активный, подпись Home), mobiledata_arrows, settings. Режим у телефона меняет только глубину Routing (DNS — его часть) и строки CONNECTION, поэтому пунктов всегда три. Пункт hard_drive скрыт.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K3 = () => (
  <Spec>
    <SpecGrid
      columns={['simple', 'advanced', 'mobile']}
      labelWidth={40}
      align="start"
      gap="16px 32px"
      rows={[
        {
          label: '',
          cells: [
            <Stage padding={24}><EmptyState layout="desktop" /></Stage>,
            <Stage padding={24}><EmptyState layout="advanced" /></Stage>,
            <Stage padding={24}><EmptyState layout="mobile" /></Stage>,
          ],
        },
      ]}
    />
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Текст',
          items: ['Заголовок «No servers» — headline (Tektur 20/28), под ним через 12 пояснение body (Fira Sans 14/20) шириной до 300, строки выровнены по длине (text-wrap: balance); оба по центру, цвет strong-muted.'],
        },
        {
          t: 'Действия',
          items: [
            'Одна кнопка — btn-primary F1 (UI-kit) «Add configuration», без иконки. Import Config скрыт.',
            'Mobile: кнопка на всю ширину колонки 300.',
            'От текста до кнопки 24 на simple и mobile, 16 на advanced.',
          ],
        },
        {
          t: 'На экранах',
          items: [
            'Над текстом — connect-btn F4 (UI-kit) в disconnected с прозрачностью 0.6: подключаться не к чему.',
            'Кнопка как в UI-kit, без переопределений заливки. В старых макетах Figma экраны заливали её surface2; канон — значение системы.',
            'Пока на simple открыт дровер, тело не сужается: оно сдвигается влево вместе с ним на SIMPLE_SLIDE — столько, чтобы содержимое встало по центру видимой части под скримом, но не ближе 16 к краю тела. Что не уместилось, лежит под панелью; ничто в теле не перекладывается.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K4 = () => (
  <Spec>
    <Specimen caption="desktop-collapsed — во всю ширину окна">
      <Stage width={SIMPLE_WINDOW}><StatusBar variant="desktop-collapsed" /></Stage>
    </Specimen>
    <Specimen caption="desktop-opened — status-details/desktop всплывает над баром">
      <Stage width={SIMPLE_WINDOW} style={{ paddingTop: 128 }}><StatusBar variant="desktop-opened" /></Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['mobile']}
        labelWidth={100}
        rows={[
          { label: 'mobile-refill', cells: [<Stage><StatusBar variant="mobile-refill" /></Stage>] },
          { label: 'type4', cells: [<Stage><StatusBar variant="type4" /></Stage>] },
        ]}
      />
      <SpecGrid
        columns={['advanced']}
        labelWidth={128}
        align="start"
        rows={[
          { label: 'advanced-mode', cells: [<Stage padding={16}><StatusBar variant="advanced-mode" /></Stage>] },
          { label: 'футер без подписок', cells: [<Stage width={424}><SubscriptionsFooter /></Stage>] },
        ]}
      />
      <SpecGrid
        columns={['строка режима']}
        labelWidth={128}
        align="start"
        rows={[
          { label: 'VPN', cells: [<Stage platform="desktop" width={424}><ModeLine /></Stage>] },
          { label: 'под курсором', cells: [<Stage platform="desktop" width={424}><ModeLine state="hover" /></Stage>] },
          { label: 'Proxy', cells: [<Stage platform="desktop" width={424}><ModeLine mode="proxy" /></Stage>] },
          { label: 'меню открыто', cells: [<Stage platform="desktop" width={424} style={{ paddingTop: 128 }}><ModeLine mode="proxy" state="open" /></Stage>] },
        ]}
      />
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Desktop, simple',
          items: [
            'Бар во всю ширину окна: фон surface, верхняя граница border, padding 12 / 16. Слева через 24: длительность сессии code (JetBrains Mono 14/20) accent-green — только пока есть подключение, без него бар начинается с имени провайдера; имя провайдера body strong-muted, subscription-info без прозрачности: текст держит 4.5:1, приглушает его только токен (muted-fg).',
            'subscription-info: шкала трафика 100 × 4 (дорожка border 70 %), объём и фраза сброса «resets on: 12.08.2026 22:30» — body-s (Fira Sans 12/16), через 8, без разделителей. Группы бара — через 24. Истёкший срок отдельным словом не пишется: его показывают цвет шкалы и объёма.',
            'Справа «Details» body-s с шевроном 12: свёрнут — keyboard_arrow_up; раскрыт — keyboard_arrow_down и над баром панель ip v4 / ip v6 с копированием (copy 12), Protocol («vless xhttp»: vless accent-blue, xhttp muted-fg через пробел), Downloaded / Uploaded: подписи label-s, значения code.',
            'На экранах добавления (AS0–AS7) бара нет: подписки ещё нет, и тело занимает его высоту.',
          ],
        },
        {
          t: 'Mobile — условный вид',
          items: [
            'Чтобы сэкономить место, статус подписки показывается условно. Пока до окончания меньше недели, на месте даты пополнения трафика — «expires in X days». Если больше недели — дата пополнения. Если даты пополнения нет — снова срок. Если трафик не ограничен — только срок.',
          ],
        },
        {
          t: 'Даты и цвета',
          items: [
            'Даты пополнения и окончания: DD.MM, если в этом году; MM.YYYY, если в следующем; HH:MM, если сегодня. Часовой пояс устройства. Предлоги on / at для даты и времени в en и их аналоги в других языках.',
            'Дата пополнения — warning-fg при расходе трафика 70–100 %, ниже 70 % — muted-fg.',
            'Срок — muted-fg от двух недель до недели, warning-fg от недели до 4 дней, danger меньше 4 дней.',
            'Шкала почти израсходованного трафика — accent-yellow, её цифры — warning-fg: заливка остаётся акцентом, текст берёт текстовый оттенок предупреждения.',
          ],
        },
        {
          t: 'Advanced',
          items: [
            'Футер колонки деталей 64: граница сверху, padding 16, заголовок Subscriptions (overline) и счётчик label-s; без подписок — «none yet».',
            'С подписками — строки во всю ширину колонки 392, весь текст body-s: имя до 80 и уступает первым (обрезается многоточием), шкала берёт остаток, за ней объём, примечание от 96 у правого края — не уже своего слова, слово не режется. Сверху справа «Manage all» с шевроном 12, внизу «4 more» и «nothing running low».',
          ],
        },
        {
          t: 'Advanced: чип режима (B-0030, ЧЕРНОВИК)',
          items: [
            'Последняя строка колонки деталей, под футером подписок через линию border: 40, padding 0 16 — чип режима подключения (K15) и в режиме прокси через 8 адрес для приложений ссылкой F1 link · code, как под маскотом (K9): открывает дровер K22 с адресом и учётными данными («127.0.0.1:10808»). Строка есть всегда, с подписками и без: режим — состояние окна, а не подписки.',
            'Чип — чип K12: 24, радиус 8, padding 0 8, label-s, фон bg, кольцо и текст strong-muted, под курсором surface; впереди lan 12 — глиф строки режима в Connection, — в конце ⌄ 12, через 4. Открыт — кольцо fg, ⌄ становится ⌃.',
            'Меню — панель F18 в 4 над чипом, левым краем по чипу (строка — низ окна): VPN, Proxy, System proxy, текущий с check accent-green. Выбор применяется сразу; при подключении — переподключение в новом режиме, без диалога: смена режима ничего не теряет. Логин, пароль и порт — в Connection, у чипа их нет.',
            'Только advanced desktop: в simple, на телефоне, планшете и TV режим — только в настройках. Отвергнуто: чип в шапке деталей рядом с «● Amsterdam 1» — там состояние сервера, а режим относится ко всему окну; переключатель на маскоте — на главной переключателя нет по решению; сегменты вместо чипа — три подписи занимают 280 из 392 ради настройки, которую меняют редко.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.specs.K5 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="верх servers-table — поиск F2 (UI-kit) с двумя icon-btn и шапка, 648">
        <Stage width={672} padding={12} platform="desktop" style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
          <ServersToolbar />
          <ServersTableHead />
        </Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — без подключения, 392">
        <Stage padding={16}><AdvancedDetails /></Stage>
      </Specimen>
      <Specimen caption="advanced-mode-details — подключено, 392">
        <Stage padding={16}><AdvancedDetails connected /></Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'servers-table',
          items: [
            'Колонка 672 с правой границей border, padding 12, gap 16: поиск, шапка таблицы, содержимое. От rail её отделяет 8.',
            'Поиск — поле F2 search (UI-kit) десктопа, 32: заливка surface2 без кольца, радиус 8; плейсхолдер «Search by name, protocol or country». За ним через 8 два F1 ghost icon-btn 28 на одной оси: reset — обновить все подписки, pulse — замерить пинг всех серверов, подсказки «Update all» и «Ping all»; работающий показывает лоадер на месте иконки. F2 допускает у поля один icon-btn; два в тулбаре таблицы — исключение. Без серверов пары нет — одно поле.',
            'Шапка 24, нижняя граница border, overline (Tektur 500 12/16, +8 %, верхний регистр), muted-fg: Server 208 · ping 56 вправо · Protocol 120 · Updated 80 вправо, gap 24, отступы 8 / 104 — справа gap 24, ячейка действий строк K12 (звезда 24, через 8 ⋮ 32) и 16.',
          ],
        },
        {
          t: 'advanced-mode-details',
          items: [
            'Строка статуса: точка 8 (0.8) и текст title strong-muted, gap 8. Без подключения — точка divider и «Not connected»: локации пользователя нет (K9). Подключено — точка accent-green и место сервера, «Amsterdam 1».',
            'Сетка 2 колонки, ячейки от 152, gap 12: Duration | Protocol; Downloaded | Uploaded; ip v4 | ip v6 с иконкой copy 12 через 8 от подписи. Без подключения под Downloaded и Uploaded — иконки download / upload 12.',
            'Подпись label-s muted-fg, значение code. Без подключения — «-» в muted-fg; подключено — значения fg, протокол как в K8: «vless xhttp», vless в цвете K8, через пробел xhttp в muted-fg.',
          ],
        },
        {
          t: 'Колонка деталей',
          items: [
            'Справа от таблицы, остаток окна (444 при rail 56): сверху connect-btn F4 (UI-kit) шириной 151.9 и детали (padding 16, gap 24), снизу футер SUBSCRIPTIONS.',
            'В шагах добавления поверх тела выезжает тот же дровер F12, что в simple: 536, от rail до правого края, во всю высоту тела. Скрим лежит на таблице, колонка деталей остаётся под панелью; после Done дровер закрывается и главная advanced возвращается.',
          ],
        },
      ]}
    />
  </Spec>
);

XP.screens.AS0 = () => <SimpleHome />;
XP.screens.AP0 = () => <AdvancedHome />;
XP.screens.AM0 = () => <MobileHome />;

Object.assign(window, {
  ScreenHeader,
  HeaderBell,
  PHONE_ACTION_GAP,
  ArtLayer,
  ArtGlyph,
  LogoText,
  WinHeader,
  MobileHeader,
  QuickThemeToggler,
  Rail,
  MobileNav,
  MOBILE_NAV_AREA,
  EmptyState,
  StatusBar,
  SubscriptionsFooter,
  TrafficBar,
  ModeChip,
  ModeLine,
  TABLE_COLUMNS,
  TABLE_COLUMN_MINIMUMS,
  TABLE_ACTIONS,
  ServersTableHead,
  ServersToolbar,
  AdvancedDetails,
  FILL,
  DRAWER_BOX,
  DESKTOP_DIALOG_BOX,
  MOBILE_OVERLAY_BOX,
  MOBILE_TOAST_BOX,
  MOBILE_TOAST_WIDTH,
  ScrolledToEnd,
  SERVERS_TABLE,
  TABLE_RULE,
  SIMPLE_WINDOW,
  SIMPLE_SLIDE,
  SimpleHome,
  AdvancedHome,
  MobileHome,
  Stage,
});
