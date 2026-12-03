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
