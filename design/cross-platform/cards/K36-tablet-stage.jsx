// Area: tablet | K36 · The app on an Android tablet, its stage: the frame's geometry and the grid it takes from the TV at `touch`
// density, the system's status and gesture bars, the keyboard's place, the stage a frame stands in, the band.

// 1280 × 800 dp is a 10-inch tablet in landscape — the emulator Medium_Tablet, 2560 × 1600 at xhdpi. The layout
// holds from 840 wide and 480 high (the window classes «expanded» and «medium»): a phone turned on its side is
// wider than 840 but under 480 high, and keeps the phone's shell, as a tablet in portrait does.
const TABLET = { width: 1280, height: 800 };
const TABLET_PORTRAIT = { width: 800, height: 1280 };
const TABLET_COMPACT = { width: 960, height: 600 };

// The system's bars, at Android's geometry and drawn edge to edge over the app's bg: the status bar 24 at the top,
// the gesture bar 24 at the bottom with its handle.
const TABLET_STATUS = 24;
const TABLET_GESTURE = 24;

// The app's insets inside them: 24 at the sides, as the desktop's page (the screen is wide), and 16 above and below.
const TABLET_SIDE = 24;
const TABLET_EDGE = 16;
const TABLET_GUTTER = 24;
const TABLET_BAND = 56;

// The lead column holds the hero, the settings' sections or the connection card; the main column the rest. Under
// 1024 wide the lead narrows to 240 with the mascot at D 168 (the extension's), and the countries column to 160, so
// the server's name keeps about 150 of the row.
function tabletGeometry(width = TABLET.width) {
  const compact = width < 1024;
  const lead = compact ? 240 : 320;
  return {
    name: 'touch',
    lead,
    main: width - 2 * TABLET_SIDE - lead - TABLET_GUTTER,
    mascot: compact ? 168 : 217,
    countryWidth: compact ? 160 : 200,
  };
}

// The device's chrome, not the app's: the clock at the left, signal, Wi-Fi and battery at the right.
function TabletStatusBar({ plate = 'transparent' }) {
  return (
    <div style={{ height: TABLET_STATUS, boxSizing: 'border-box', padding: `0 ${TABLET_SIDE}px`, display: 'flex', alignItems: 'center', justifyContent: 'space-between', background: plate, flexShrink: 0 }}>
      <span style={{ ...T.labelS, color: 'var(--fg)' }}>13:04</span>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <ArtGlyph file="ios-signal.svg" width={17} height={11} />
        <ArtGlyph file="ios-wifi.svg" width={15} height={11} />
        <span style={{ position: 'relative', width: 24.5, height: 10.5, flexShrink: 0 }}>
          <ArtLayer file="ios-battery-body.svg" color="var(--fg)" box={{ left: 0, top: 0, width: 22, height: 11 }} style={{ opacity: 0.34 }} />
          <ArtLayer file="ios-battery-cap.svg" color="var(--fg)" box={{ left: 22.49, top: 3.5, width: 2, height: 4 }} style={{ opacity: 0.34 }} />
          <span style={{ position: 'absolute', right: 4.5, top: '50%', transform: 'translateY(-50%)', width: 18, height: 6.5, borderRadius: 1, background: 'var(--fg)' }} />
        </span>
      </span>
    </div>
  );
}

function TabletGestureBar() {
  return (
    <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TABLET_GESTURE, display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 40, pointerEvents: 'none' }}>
      <span style={{ width: 112, height: 4, borderRadius: 999, background: 'var(--divider)' }} />
    </div>
  );
}

// The system keyboard in landscape, about 320 of 800: Android's own surface, which the pages do not draw. The app
// resizes over it, so an overlay ends at its top edge.
const TABLET_KEYBOARD = 320;

function TabletKeyboard() {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TABLET_KEYBOARD, background: 'var(--surface2)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 35, ...SPEC_CAPTION }}>
      системная клавиатура Android, альбомная, около 320 dp
    </div>
  );
}

// A frame: the system's bars, the app inside its insets, and `overlay` (a scrim with a drawer, a dialog) from the
// status bar down to the screen's bottom, or to the keyboard's top while `keyboard` is up.
function TabletStage({ width = TABLET.width, children, overlay, keyboard = false }) {
  return (
    <TvDensity.Provider value={tabletGeometry(width)}>
      <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur, overflow: 'hidden' }}>
        <TabletStatusBar />
        <div style={{ position: 'absolute', left: TABLET_SIDE, right: TABLET_SIDE, top: TABLET_STATUS + TABLET_EDGE, bottom: TABLET_GESTURE + TABLET_EDGE, display: 'flex', flexDirection: 'column' }}>{children}</div>
        {overlay && <div style={{ position: 'absolute', left: 0, right: 0, top: TABLET_STATUS, bottom: keyboard ? TABLET_KEYBOARD : 0, zIndex: 20 }}>{overlay}</div>}
        {keyboard && <TabletKeyboard />}
        {!keyboard && <TabletGestureBar />}
      </div>
    </TvDensity.Provider>
  );
}

// ── K36: the band ──

// The band over both columns, 56: the logo centred over the lead, on the mascot's axis as on the TV; over the main
// the F5 pill at its start and at its end the phone header's actions — Add, QR and the bell (K1), ghost icon-btns 32,
// 16 apart so their 48 hit areas meet. Nothing in it scrolls away: a finger reaches it from anywhere, so a page has
// no way back to scroll for. The pill stays here and does not go under the logo as the TV's does: see K36,
// «Навигация».
function TabletBand({ active = 'home', unread = false }) {
  const d = useTabletGeometry();
  return (
    <div style={{ height: TABLET_BAND, display: 'flex', alignItems: 'center', gap: TABLET_GUTTER, flexShrink: 0 }}>
      <div style={{ width: d.lead, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <LogoText />
      </div>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP }}>
        <BottomNav active={active} />
        <span style={{ flex: 1 }} />
        <IconBtn icon="add" />
        <IconBtn icon="qr_scan" />
        <HeaderBell unread={unread} plate="var(--bg)" />
      </div>
    </div>
  );
}

const useTabletGeometry = () => React.useContext(TvDensity);

Object.assign(window, {
  TABLET,
  TABLET_PORTRAIT,
  TABLET_COMPACT,
  TABLET_STATUS,
  TABLET_GESTURE,
  TABLET_SIDE,
  TABLET_EDGE,
  TABLET_GUTTER,
  TABLET_BAND,
  tabletGeometry,
  TabletStatusBar,
  TabletGestureBar,
  TabletStage,
  TabletBand,
  useTabletGeometry,
});
