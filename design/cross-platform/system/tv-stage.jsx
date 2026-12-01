// Area: tv | K32–K36 · Android TV's stage: the 960 × 540 canvas, its grid at TV_SCALE, the focus ring and the density every
// TV part reads. A TV stage is the desktop scope of the tokens (a remote has no pointer and the desktop's rows are
// 48, not 56) at TV_SCALE, so every row, button and glyph of the other cards stands on it as it does there, larger.

// ── K32: the stage ──

// 960 × 540 dp is Android TV's logical size: 1920 × 1080 at xhdpi, the person's stick 1280 × 720 at 213 dpi.
// The app is laid out at TV_SCALE on the desktop's grid, so a 14 body reads 17.5 dp from three metres and a
// 48 row is 60 dp. The title-safe inset is 48 dp at the sides and 27 dp above and below; everything the
// viewer must see stands inside it, and only a scrim or a backdrop reaches the edge.
const TV_SCALE = 1.25;
const TV_CANVAS = { width: 960, height: 540 };
const TV_SAFE = { x: 48, y: 27 };
const TV_AREA = { width: TV_CANVAS.width - 2 * TV_SAFE.x, height: TV_CANVAS.height - 2 * TV_SAFE.y };
const TV_BOX = { width: TV_AREA.width / TV_SCALE, height: TV_AREA.height / TV_SCALE };

// The ring's width on the TV: the F1 focus ring (`FOCUS_OUTLINE`) at 2, so it reads 2.5 dp, no heavier than Google
// TV's border (K32, B-0592).
const TV_FOCUS_PX = 2;

// The focus look a stage draws: the ring's width and its offset from the element, a focused tile's scale, and the
// offset of the ring round a round element (the Reduce motion power button, K40). K32's look: the ring flush on the
// element, the shelf's tile alone grown to 1.04, and the round button's ring still 2 clear of its coloured contour.
// The stage carries it down as the CSS variables FOCUS_OUTLINE, the tile and the power button read; K32's record of
// the rejected looks puts another round its specimens.
const TV_FOCUS_LOOK = { width: TV_FOCUS_PX, offset: 0, roundOffset: 2, tileScale: 1.04 };
const TvFocusLook = React.createContext(TV_FOCUS_LOOK);

function useTvFocusVars() {
  const look = React.useContext(TvFocusLook);
  return {
    '--focus-width': `${look.width}px`,
    '--focus-offset': `${look.offset}px`,
    '--focus-offset-round': `${look.roundOffset}px`,
    '--tv-tile-focus-scale': look.tileScale,
  };
}

// Every TV page stands on one grid: a lead column at the left and the main column at the right. A page's lead holds
// the logo and under it the navigation, both centred on the column's axis, then the page's own lead (the mascot on
// Home, the sections in Settings, the record screens in Info); its main column starts at the top of the safe area
// (the tiles, the section's rows, the connection card). The navigation therefore stands in one place on every page,
// and ← from the main column always lands in the lead. The lead is as wide as the navigation at its widest: the
// pill with one label, Russian «Настройки», is 242.
const TV_LEAD = 244;
const TV_GUTTER = 24;
const TV_MAIN = TV_BOX.width - TV_LEAD - TV_GUTTER;
const TV_BAND = 56;
const TV_BAND_GAP = 16;
// The lead's head: the logo's 40 line, 8, the compact pill's 40, then 16 to what the page puts under it. The logo and the
// pill read as one head; the mascot under them keeps more air than the 8 between them.
const TV_LEAD_LOGO_GAP = 8;
const TV_LEAD_HEAD_GAP = 16;

function TvZoom({ children, width, style }) {
  const focusVars = useTvFocusVars();
  return (
    <div data-platform="desktop" style={{ zoom: TV_SCALE, width, ...focusVars, color: 'var(--fg)', ...style }}>
      {children}
    </div>
  );
}

// A frame: `children` stand in the title-safe area, `overlay` (a scrim and a dialog) fills the whole canvas.
function TvStage({ children, overlay }) {
  const focusVars = useTvFocusVars();
  return (
    <div data-platform="desktop" style={{ position: 'absolute', inset: 0, background: 'var(--bg)', ...focusVars, fontFamily: FONT.tektur, color: 'var(--fg)', overflow: 'hidden' }}>
      <div style={{ position: 'absolute', left: TV_SAFE.x, top: TV_SAFE.y, width: TV_AREA.width, height: TV_AREA.height }}>
        <div style={{ position: 'relative', width: TV_BOX.width, height: TV_BOX.height, zoom: TV_SCALE }}>{children}</div>
      </div>
      {overlay && (
        <div style={{ position: 'absolute', inset: 0, zIndex: 10 }}>
          <div style={{ position: 'relative', width: TV_CANVAS.width / TV_SCALE, height: TV_CANVAS.height / TV_SCALE, zoom: TV_SCALE }}>{overlay}</div>
        </div>
      )}
    </div>
  );
}

// ── K32: focus ──

// The ring is F1's — `FOCUS_OUTLINE`, the focus token (strong-muted) — at the TV's width, flush on the element's edge and
// outside it, so a row's or a tile's own padding (12) lies between the ring and the content. A focused row or tile
// also lifts its fill one step (surface2), so the focus reads twice from the couch. Lists keep 8 between rows, and
// every scroller is inset by FOCUS_ROOM, which holds the ring (2) and a focused tile's growth (3.4 at the side) whole.
const TV_FOCUS = FOCUS_OUTLINE;
const FOCUS_ROOM = 6;

const ROW_TEXT = { ...T.rowTitle, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// ── K32 and K36: density ──

// D 140 is what the lead's height leaves the mascot under the logo and the compact pill, with the four lines of its
// status and air over its ears.
const TV_MASCOT = 140;

// Home's parts — the hero, the tiles and their shelf, the open tile's head, the server row, the countries column,
// the sections — stand on two devices. `tv` is a remote's: the desktop scope at TV_SCALE, a ring on what the D-pad
// holds, a row's buttons shown on the focused row. `touch` is a tablet's (K36): the phone scope at 1:1, a finger
// for the D-pad — no ring, a tap where the TV has focus, a row's buttons on every row, hover and pressed as the
// kit's rows. A page sets the density and its geometry once (TvDensity.Provider: the lead and main columns'
// widths, the mascot's D); each part reads it, and its `density` prop overrides the name.
const TvDensity = React.createContext({ name: 'tv', main: TV_MAIN, lead: TV_LEAD, mascot: TV_MASCOT });

const DENSITY = {
  tv: { tile: 172, buttonGap: 8, statusGap: 4, country: { width: 148, folded: 40, row: 32, gap: 4, radius: 8 }, section: { row: 40, gap: 4, radius: 8 }, bleed: TV_SAFE.x / TV_SCALE },
  touch: { tile: 152, buttonGap: 16, statusGap: 24, country: { width: 200, row: 48, gap: 8, radius: 12 }, section: { row: 48, gap: 8, radius: 12 }, bleed: 24 },
};
// Home with Play (K42) stands the same parts on three more: `phone` is the touch density in a phone's column — a 144
// tile, so two whole tiles and a cut third show at 360, and the page's 16 to the screen's edge; a server row there holds
// the ★ alone, its ping on the long press, as the phone's own server list does (K11; the person, q43). `portrait` is the
// phone's page in the tablet's portrait column (LB1), where the row keeps the tablet's ★ and ping. `pointer` is the
// remote's density at 1:1 in the desktop's scope, where a mouse's hover lights a row as the D-pad's focus does, and the
// shelf runs into the window's 24 padding.
DENSITY.touch.pulse = true;
DENSITY.phone = { ...DENSITY.touch, tile: 144, bleed: 16, pulse: false };
DENSITY.portrait = { ...DENSITY.phone, pulse: true };
DENSITY.pointer = { ...DENSITY.tv, bleed: 24 };

const TOUCH_DENSITIES = ['touch', 'phone', 'portrait'];

function useDensity(density) {
  const page = React.useContext(TvDensity);
  const name = density || page.name;
  return { ...page, ...DENSITY[name], name, touch: TOUCH_DENSITIES.includes(name), phone: name === 'phone' || name === 'portrait' };
}

Object.assign(window, {
  TV_SCALE,
  TV_CANVAS,
  TV_SAFE,
  TV_BOX,
  TV_FOCUS_PX,
  TV_FOCUS_LOOK,
  TvFocusLook,
  TV_LEAD,
  TV_GUTTER,
  TV_MAIN,
  TV_BAND,
  TV_BAND_GAP,
  TV_LEAD_LOGO_GAP,
  TV_LEAD_HEAD_GAP,
  TvZoom,
  TvStage,
  TV_FOCUS,
  FOCUS_ROOM,
  ROW_TEXT,
  TV_MASCOT,
  TvDensity,
  useDensity,
});
