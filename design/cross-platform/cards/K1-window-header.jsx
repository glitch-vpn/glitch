// Area: shell | K1 · Window and header: the logo and its art, the window controls, the header's bell, win-header simple and
// advanced, the iOS status bar, the phone's header and a pushed screen's header. Its rules: K1-window-header.rules.md.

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

// In Reduce motion (K40) the wordmark holds one frame of its glitch and never moves.
function LogoText() {
  const still = useReduceMotion();
  return (
    <div style={{ height: 40, display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <div style={{ padding: 4, display: 'flex', alignItems: 'center' }}>
        {still ? <LogoStill height={LOGO_HEIGHT} /> : <glitch-art art="logo" seed="3" height={String(LOGO_HEIGHT)} />}
      </div>
    </div>
  );
}

// ── Desktop win-header ──
// Windows' own minimise and close in form (#1023): 46 wide, as tall as the header and flush with the window's corner, the
// glyph 10 with a line of 1, a whole physical pixel at every scale. The two glyphs are the system's, not the app's icons, so they
// are drawn here from those numbers and stand in no icon font.
// state: calm | hover | pressed | focus. The pointer turns close to `danger`, minimise to surface3.
const WINDOW_CONTROL = 46;
const WINDOW_GLYPH = {
  minimise: <path d="M0 4h10v1H0z" fill="currentColor" shapeRendering="crispEdges" />,
  close: <path d="M.5 .5l9 9M9.5 .5l-9 9" stroke="currentColor" strokeWidth="1.1" strokeLinecap="square" fill="none" />,
};
const WINDOW_CONTROL_FILL = {
  minimise: { hover: 'var(--surface3)', pressed: 'var(--border)' },
  close: { hover: 'var(--danger)', pressed: 'color-mix(in srgb, var(--danger) 80%, var(--surface))' },
};

function WindowControl({ kind, state = 'calm', faded = false }) {
  const fill = WINDOW_CONTROL_FILL[kind][state];
  return (
    <div
      aria-label={kind === 'close' ? 'Close' : 'Minimise'}
      style={{
        width: WINDOW_CONTROL,
        height: 'var(--win-header)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        flexShrink: 0,
        background: fill,
        color: fill && kind === 'close' ? 'var(--on-danger)' : 'var(--fg)',
        ...(state === 'focus' ? { outline: '2px solid var(--focus)', outlineOffset: -2 } : null),
      }}
    >
      <svg aria-hidden="true" width="10" height="10" viewBox="0 0 10 10" style={{ display: 'block', opacity: faded ? INACTIVE : 1 }}>{WINDOW_GLYPH[kind]}</svg>
    </div>
  );
}

// The headers' notifications button, an F1 ghost icon-btn that opens the notification centre (K30). With
// an unread announcement it carries the F8 bell's dot: 8, accent-pink, ringed 2 in the header's surface, at
// the glyph's top right corner. The app's bell does not sway: its window stays open for hours, and a
// looping motion in the header would pull the eye off the screen for as long.
const BELL_DOT_INSET = 'calc((var(--icon-btn) - 16px) / 2 - 2px)';

// `plate` is the colour under the bell, which the dot's ring takes: the headers' surface, the tablet's band bg (K36).
// `header`: F1's look on the desktop window's header.
function HeaderBell({ unread = false, state = 'calm', plate = 'var(--surface)', header = false }) {
  return (
    <span style={{ position: 'relative', display: 'inline-flex', flexShrink: 0 }}>
      <IconBtn icon="notifications" state={state} header={header} />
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

// The bar is 40 (--win-header), on the desktop's 32 grid. At its end, from the corner: close and minimise, 24, and the app's
// notifications and add, icon-btns 28 that stand 8 apart. No line under it: the content's panel ends at it by its own surface (K2,
// DesktopBody).
const WINDOW_BUTTONS = 28 + 8 + 28 + 24 + 2 * WINDOW_CONTROL;
const LOGO_WIDTH = (LOGO_HEIGHT * 182) / 38;
const LOGO_PADDING = 4;
// What an inactive window leaves of the header's content; a control under the pointer or pressed is whole.
const INACTIVE = 0.5;

// Over the middle of the page: of the content's panel, `rail` 56 in, or of the window where there is no rail (the first run,
// K44); and never nearer than 24 to add, which takes over in the narrowest window at an interface scale of 1.5. The moving word
// reaches at most 21 past its box.
const wordmarkLeft = (rail) => `calc(min(50% + ${(rail ? 28 : 0) - LOGO_WIDTH / 2}px, 100% - ${WINDOW_BUTTONS + 24 + LOGO_WIDTH}px) - ${LOGO_PADDING}px)`;

// The header is the desktop's only, so it opens the desktop scope of the page's tokens.
// blocked: a dialog is open below — the bar stays outside its scrim, add and notifications are
// disabled, the window controls stay live and the wordmark goes on moving. unread: an announcement in the notification centre
// not read yet. rail: false on a window with no rail. inactive: another window is in front. at: a control's state by its name
// (add, notifications, minimise, close), where a specimen shows the pointer, a press or the focus.
function WinHeader({ blocked = false, unread = false, rail = true, inactive = false, at = {} }) {
  const appButton = (name) => (blocked ? 'disabled' : at[name] || 'calm');
  const faded = (name) => inactive && !at[name];
  return (
    <div data-platform="desktop" style={{ width: '100%', flexShrink: 0, background: 'var(--surface)' }}>
      <div
        style={{
          position: 'relative',
          height: 'var(--win-header)',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'flex-end',
          overflow: 'hidden',
          borderRadius: 'var(--round-dialog) var(--round-dialog) 0 0',
        }}
      >
        <div style={{ position: 'absolute', top: 0, left: wordmarkLeft(rail), opacity: inactive ? INACTIVE : 1 }}><LogoText /></div>
        <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', marginRight: 'var(--spacing-lg)' }}>
          <span style={{ display: 'flex', opacity: faded('add') ? INACTIVE : 1 }}><IconBtn icon="add" state={appButton('add')} header /></span>
          <span style={{ display: 'flex', opacity: faded('notifications') ? INACTIVE : 1 }}><HeaderBell unread={unread} state={appButton('notifications')} header /></span>
        </div>
        <WindowControl kind="minimise" state={at.minimise} faded={faded('minimise')} />
        <WindowControl kind="close" state={at.close} faded={faded('close')} />
      </div>
    </div>
  );
}

// ── Mobile header: iOS status bar 44 + top-bar 56 ──
// The iOS status bar is the device's own chrome, drawn at Apple's geometry, not the app's scale. `plate` is the colour
// under it: the top bar's surface, or the page's bg on a screen with no top bar (the first run, K44).
function IosStatusBar({ plate = 'var(--surface)' }) {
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
        background: plate,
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

// The header's end alone: the four buttons with 16 before them.
const WINDOW_BUTTONS_SPECIMEN = WINDOW_BUTTONS + 16;

XP.specs.K1 = () => (
  <Spec>
    <Specimen caption="win-header · simple — window 744, 40; the wordmark over the middle of the page, 56 in for the rail">
      <Stage width={SIMPLE_WINDOW}><WinHeader /></Stage>
    </Specimen>
    <Specimen caption="win-header · advanced — window 1180, the same header">
      <Stage width={1180}><WinHeader /></Stage>
    </Specimen>
    <Specimen caption="win-header · no rail — the first run (K44): over the middle of the window">
      <Stage width={SIMPLE_WINDOW}><WinHeader rail={false} /></Stage>
    </Specimen>
    <Specimen caption="win-header · interface scale 1.5 in the narrowest window — the wordmark 24 from add, off the middle">
      <Stage width={SIMPLE_WINDOW}><div style={{ zoom: 1.5 }}><WinHeader /></div></Stage>
    </Specimen>
    <Specimen caption="win-header · unread notice — a dot on the bell (K30)">
      <Stage width={SIMPLE_WINDOW}><WinHeader unread /></Stage>
    </Specimen>
    <Specimen caption="win-header · blocked — under an open F13 dialog: add and notifications disabled, the rest as ever">
      <Stage width={SIMPLE_WINDOW}><WinHeader blocked at={{ close: 'hover' }} /></Stage>
    </Specimen>
    <Specimen caption="win-header · inactive — another window in front: the content at 0.5; under the pointer minimise is whole">
      <Stage width={SIMPLE_WINDOW}><WinHeader inactive unread at={{ minimise: 'hover' }} /></Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap' }}>
      {['calm', 'hover', 'pressed', 'focus'].map((state) => (
        <Specimen key={state} caption={`the four buttons · ${state}`}>
          <Stage width={1.5 * WINDOW_BUTTONS_SPECIMEN}>
            <div style={{ zoom: 1.5, width: WINDOW_BUTTONS_SPECIMEN, display: 'flex', justifyContent: 'flex-end', overflow: 'hidden' }}>
              <div style={{ width: SIMPLE_WINDOW, flexShrink: 0 }}><WinHeader at={{ add: state, notifications: state, minimise: state, close: state }} /></div>
            </div>
          </Stage>
        </Specimen>
      ))}
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="top-bar-with-platform-header · mobile — 390 × 100">
        <Stage width={390}><MobileHeader /></Stage>
      </Specimen>
      <Specimen caption="mobile · unread notice (K30)">
        <Stage width={390}><MobileHeader unread /></Stage>
      </Specimen>
      <Specimen caption="Logo Text — box 40">
        <LogoText />
      </Specimen>
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K1-window-header.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ArtLayer,
  ArtGlyph,
  LogoText,
  HeaderBell,
  WinHeader,
  PHONE_ACTION_GAP,
  IosStatusBar,
  MobileHeader,
  ScreenHeader,
});
