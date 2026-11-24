// Cross-platform app — Android TV (K32 the shell and the focus language, K33 Home: the providers as tiles and
// their servers, K34 the device link and adding a config without a keyboard, K35 Settings and Info). The TV
// draws the app's own components: a TV stage is the desktop scope of the tokens (a remote has no pointer and the
// desktop's rows are 48, not 56) at TV_SCALE, so every row, button and glyph of the other cards stands here as it
// does there, larger. What is TV's own is below: the stage, the focus, the top navigation's place, the hero, the
// tiles, the server row with its two buttons, the countries column, the link's code.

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

// The ring's width on the TV: the F1 focus ring (`FOCUS_OUTLINE`) at 3, so it reads 3.75 dp.
const TV_FOCUS_WIDTH = '3px';
const TV_FOCUS_PX = 3;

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
  return (
    <div data-platform="desktop" style={{ zoom: TV_SCALE, width, '--focus-width': TV_FOCUS_WIDTH, color: 'var(--fg)', ...style }}>
      {children}
    </div>
  );
}

// A frame: `children` stand in the title-safe area, `overlay` (a scrim and a dialog) fills the whole canvas.
function TvStage({ children, overlay }) {
  return (
    <div data-platform="desktop" style={{ position: 'absolute', inset: 0, background: 'var(--bg)', '--focus-width': TV_FOCUS_WIDTH, fontFamily: FONT.tektur, color: 'var(--fg)', overflow: 'hidden' }}>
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

// The ring is F1's — `FOCUS_OUTLINE`, the focus token (strong-muted), 2 clear of the element — at the TV's width, and it always
// stands outside what it rings, so a row's or a tile's own padding (12) lies between the ring and the content:
// ring, 2 clear, the element's edge, 12, the text. A focused row or tile also lifts its fill one step
// (surface2), so the focus reads twice from the couch. Lists keep 8 between rows, and every scroller is inset by
// FOCUS_ROOM, so the ring is never cut.
const TV_FOCUS = FOCUS_OUTLINE;
const FOCUS_ROOM = 6;

const ROW_TEXT = { ...T.rowTitle, color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// ── K32: the shell ──

// The navigation is the F5 pill under the logo, in the lead column, on the mascot's axis: Home, Info, Settings. It
// never scrolls away, so the main column keeps the whole height of the safe area. In the lead it names one item at a
// time (F5's `labelFollowsFocus`): the active one at rest, the one the D-pad holds while the D-pad is in the pill,
// with the ring (F5's `focus`); the active one then keeps its blue fill and its glyph. ↑ from the shelf or from the
// first row of a page's main column reaches the pill on its active item. The pill is F5's compact size, 40: under
// the visor's height, so the navigation never outweighs the mascot, the screen's one main action.
function TvLeadHead({ active = 'home', focus = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: TV_LEAD_LOGO_GAP, flexShrink: 0 }}>
      <LogoText />
      <BottomNav active={active} focus={focus} labelFollowsFocus size="compact" />
    </div>
  );
}

// A page with the navigation: the lead (its head, then the page's `lead`) and the main column beside it from the
// top. Home draws its own lead (the hero), Settings and Info use this one.
function TvPage({ active, navFocus = null, lead, children, overlay }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', gap: TV_GUTTER }}>
        <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', flexDirection: 'column', gap: TV_LEAD_HEAD_GAP, minHeight: 0 }}>
          <TvLeadHead active={active} focus={navFocus} />
          {lead}
        </div>
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>{children}</div>
      </div>
    </TvStage>
  );
}

// The way up from a screen: an F1 secondary with arrow_back and the name of the page Back returns to, standing in the
// band where a page has its logo. It is a button the D-pad lands on — ↑ from the top of the screen's content, ← from
// the band's first action — and it does what the remote's Back does; the screen opens with the focus on its content,
// not here. The name is the parent's short name, about 16 Cyrillic characters, so the button stays inside the lead
// column.
function TvBack({ to, focus = false }) {
  return <BtnSecondary label={to} icon="arrow_back" state={focus ? 'focus' : 'calm'} style={{ maxWidth: TV_LEAD }} />;
}

// A screen opened from a page (adding a config, the link, the logs, a setting's choice, the diagnostics): no
// navigation; its band keeps the page's places — the way up (TvBack) where the logo stands, the title in the
// display role where the navigation stands, the screen's own actions at the band's right end — so going down a
// level changes what the band says, not where it says it. The band does not scroll away: it is the only thing that
// tells the user where they are. `main` sets the content in the main column, under the title, for a list that
// would leave the screen's right half empty; without it the content takes the safe area's width.
function TvScreen({ back, backFocus = false, title, actions, main = false, children, overlay }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', flexDirection: 'column', gap: TV_BAND_GAP }}>
        <TvScreenBand back={back} backFocus={backFocus} title={title} actions={actions} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TV_GUTTER, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
          {main ? <div style={{ marginLeft: TV_LEAD + TV_GUTTER, width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div> : children}
        </div>
      </div>
    </TvStage>
  );
}

// A screen's band: the way up in the lead column, the title in the main column's place, the actions at its end.
function TvScreenBand({ back, backFocus = false, title, actions }) {
  return (
    <div style={{ height: TV_BAND, display: 'flex', alignItems: 'center', gap: TV_GUTTER, flexShrink: 0 }}>
      <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', alignItems: 'center' }}>
        <TvBack to={back} focus={backFocus} />
      </div>
      <span style={{ ...T.display, flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{title}</span>
      {actions}
    </div>
  );
}

// ── K33: the hero ──

// Home's lead column: the logo and the navigation (TvLeadHead), the mascot at D 140 with its focus in the visor's
// shape, and under it what the mascot will connect or has connected — the status (K9's words, the timer in green while connected), the
// server's name in the headline role, its provider (vpn_lock 12 before it when Auto chose the server, as the
// select-server-btn writes it) and the traffic. Nothing here is a button but the mascot: the choice is made in
// the main column.
// D 140 is what the lead's height leaves the mascot under the logo and the compact pill, with the four lines of its
// status and air over its ears.
const TV_MASCOT = 140;

// ── K32 and K36: density ──

// Home's parts — the hero, the tiles and their shelf, the open tile's head, the server row, the countries column,
// the sections — stand on two devices. `tv` is a remote's: the desktop scope at TV_SCALE, a ring on what the D-pad
// holds, a row's buttons shown on the focused row. `touch` is a tablet's (K36): the phone scope at 1:1, a finger
// for the D-pad — no ring, a tap where the TV has focus, a row's buttons on every row, hover and pressed as the
// kit's rows. A page sets the density and its geometry once (TvDensity.Provider: the lead and main columns'
// widths, the mascot's D); each part reads it, and its `density` prop overrides the name.
const TvDensity = React.createContext({ name: 'tv', main: TV_MAIN, lead: TV_LEAD, mascot: TV_MASCOT });

const DENSITY = {
  tv: { tile: 140, buttonGap: 8, statusGap: 4, country: { width: 148, folded: 40, row: 32, gap: 4, radius: 8 }, section: { row: 40, gap: 4, radius: 8 }, bleed: TV_SAFE.x / TV_SCALE },
  touch: { tile: 152, buttonGap: 16, statusGap: 24, country: { width: 200, row: 48, gap: 8, radius: 12 }, section: { row: 48, gap: 8, radius: 12 }, bleed: 24 },
};

function useDensity(density) {
  const page = React.useContext(TvDensity);
  const name = density || page.name;
  return { ...page, ...DENSITY[name], name, touch: name === 'touch' };
}

const TV_HERO = {
  disconnected: { status: 'Not connected', name: 'Amsterdam 1', flag: 'nl', provider: 'Glitch VPN', auto: true },
  connecting: { status: 'Connecting', name: 'Amsterdam 1', flag: 'nl', provider: 'Glitch VPN', auto: true },
  connected: { status: 'Connected', name: 'Amsterdam 1', flag: 'nl', provider: 'Glitch VPN', auto: true, timer: '23m 58s', down: '4.2 MB', up: '429.1 KB' },
  error: { status: 'Error', name: 'Amsterdam 1', flag: 'nl', provider: 'Glitch VPN', auto: true },
};

function TvHeroStatus({ state = 'disconnected', hero = TV_HERO[state], width = TV_LEAD }) {
  const tone = state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)';
  return (
    <div style={{ width, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, textAlign: 'center' }}>
      <span style={{ ...T.bodyS, color: tone, display: 'flex', gap: 8, whiteSpace: 'nowrap' }}>
        {hero.status}
        {hero.timer && <span style={{ ...T.codeS, color: 'var(--accent-green-fg)' }}>{hero.timer}</span>}
      </span>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, maxWidth: '100%', minWidth: 0 }}>
        <Flag code={hero.flag} width={24} />
        <span style={{ ...T.headline, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}>{hero.name}</span>
      </span>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)', display: 'flex', alignItems: 'center', gap: 4, whiteSpace: 'nowrap' }}>
        {hero.auto && <Icon name="vpn_lock" size={12} />}
        {hero.provider}
      </span>
      <span style={{ height: 16, marginTop: 4, display: 'flex', alignItems: 'center', gap: 16, ...T.codeS, color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>
        {hero.down && (
          <>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_downward" size={12} />
              {hero.down}
            </span>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_upward" size={12} />
              {hero.up}
            </span>
          </>
        )}
      </span>
    </div>
  );
}

// On a tablet the logo and the navigation are the band's and the hero is the mascot and its status alone (`head`
// false); the mascot is the phone's D 217, its status 24 under it as K9 stands on the phone.
function TvHero({ state = 'disconnected', focus = false, navFocus = null, empty = false, head = true, density }) {
  const d = useDensity(density);
  return (
    <div style={{ width: d.lead, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
      {head && <TvLeadHead active="home" focus={navFocus} />}
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: d.statusGap }}>
        <ConnectBtn state={empty ? 'disconnected' : state} width={d.mascot} dimmed={empty} focus={focus} focusWidth={TV_FOCUS_PX} focusHover={!d.touch} />
        {!empty && <TvHeroStatus state={state} width={d.lead} />}
      </div>
    </div>
  );
}

// ── K33: the tiles ──

// The providers as tiles on one shelf under the navigation, as a channel app's categories: Auto across all
// providers first, then Favourites, then the providers by last use, then Add. A tile is a card — a surface fill, no
// ring, radius 12 — of 140 × 72: the name in row-title (Auto's vpn_lock, Favourites' star before it), the K10 meta
// under it in its K4 colour, the best ping at the right of the meta. The tile the D-pad is on opens its servers
// under the shelf at once, with no OK: the shelf is the list's tabs.
// States: rest surface; focused surface2 and the ring; open (its servers are below and the D-pad has gone down
// into them) surface3; the provider of the choice in force carries the check 16 at the name's end. At touch
// density (K36) a tile is 152 wide, with the kit's hover surface2 and pressed surface3 and no ring; open is the tile
// tapped last, and the pointer leaves it as it is, as a selected row.
const TILE = { width: 140, height: 72, gap: 12 };

const TV_TILES = [
  { id: 'auto', icon: 'vpn_lock', name: 'Auto', count: 'All providers', ping: 87 },
  { id: 'favourites', icon: 'star', name: 'Favourites', count: '4 servers', ping: 87 },
  { id: 'Glitch VPN', name: 'Glitch VPN', used: 12.5, limit: 20, ping: 87 },
  { id: 'SecureNet VPN', name: 'SecureNet VPN', used: 2.3, limit: 30, ping: 112 },
  { id: 'SpeedyVPN', name: 'SpeedyVPN', ended: true, ping: 87 },
  { id: 'My own servers', name: 'My own servers', count: '5 servers', ping: 61 },
];

// ── K32: the long name's marquee ──

// A name its row or tile cuts runs while the D-pad stands on it (K32, «Длинное имя»). A frame of the run: `run` 'mid'
// the name halfway, its hidden start and end faded over 12 into the fill under it; 'end' the pause at its end, only
// the start faded. `mark` is the pages' marker of motion, an annotation and not product: a dashed accent-blue-fg line
// under the name, its arrow the way the text moves.
const MARQUEE_FADE = 12;

function MarqueeMark() {
  return (
    <span aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: -3, borderTop: '1px dashed var(--accent-blue-fg)' }}>
      <span style={{ position: 'absolute', left: -2, top: -4, width: 0, height: 0, borderTop: '3.5px solid transparent', borderBottom: '3.5px solid transparent', borderRight: '6px solid var(--accent-blue-fg)' }} />
    </span>
  );
}

function TvMarquee({ text, run = 'mid', mark = false, style }) {
  const box = React.useRef(null);
  const [shift, setShift] = React.useState(0);
  React.useLayoutEffect(() => {
    const measure = () => {
      const el = box.current;
      if (!el) return;
      const over = Math.max(0, el.scrollWidth - el.clientWidth);
      setShift(run === 'end' ? over : Math.round(over / 2));
    };
    measure();
    if (document.fonts) document.fonts.ready.then(measure);
  }, [text, run]);
  const edge = (hidden) => (hidden ? 'transparent' : '#000');
  const mask = `linear-gradient(to right, ${edge(shift > 0)}, #000 ${MARQUEE_FADE}px, #000 calc(100% - ${MARQUEE_FADE}px), ${edge(run !== 'end')})`;
  return (
    <span style={{ position: 'relative', display: 'block', minWidth: 0, ...style }}>
      <span ref={box} style={{ ...ROW_TEXT, display: 'block', textOverflow: 'clip', WebkitMaskImage: mask, maskImage: mask }}>
        <span style={{ display: 'inline-block', transform: `translateX(${-shift}px)` }}>{text}</span>
      </span>
      {mark && <MarqueeMark />}
    </span>
  );
}

const TILE_LOOK = {
  rest: { background: 'var(--surface)' },
  focused: { background: 'var(--surface2)', ...TV_FOCUS },
  open: { background: SELECTED_ROW },
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  menu: { background: 'var(--surface2)' },
};

// `look` 'menu' is the tile whose options a long OK has opened: lit, with no ring, the ring gone into the menu. `run`
// and `mark` are the long name's marquee under the D-pad, as the row's (K32).
function TvTile({ tile, look = 'rest', selected = false, run = null, mark = false, density }) {
  const d = useDensity(density);
  return (
    <div
      style={{
        width: d.tile,
        height: TILE.height,
        boxSizing: 'border-box',
        padding: 12,
        borderRadius: 12,
        display: 'flex',
        flexDirection: 'column',
        justifyContent: 'space-between',
        flexShrink: 0,
        ...TILE_LOOK[look],
      }}
    >
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        {tile.icon && <Icon name={tile.icon} size={16} />}
        {run ? <TvMarquee text={tile.name} run={run} mark={mark} style={{ flex: 1 }} /> : <span style={{ ...ROW_TEXT, flex: 1 }}>{tile.name}</span>}
        {selected && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
      </span>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <span style={{ flex: 1, minWidth: 0, display: 'flex' }}>
          <MetaLine {...tile} />
        </span>
        <Ping ms={tile.ping} />
      </span>
    </div>
  );
}

// Add: the last tile, square, the add glyph alone — the one action every launcher draws as a plus.
function TvAddTile({ focused = false }) {
  return (
    <div style={{ width: TILE.height, height: TILE.height, borderRadius: 12, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', ...TILE_LOOK[focused ? 'focused' : 'rest'] }}>
      <Icon name="add" size={24} />
    </div>
  );
}

// Ten subscriptions and more: seven providers by last use, My own servers among them, with Auto, Favourites and
// Add around them — eleven tiles, four screens of shelf. The choice in force is Glitch VPN's Auto, so Glitch VPN is
// the third tile; the provider used longest ago, with a long name, is the last before Add.
const TV_MANY_TILES = [
  TV_TILES[0],
  TV_TILES[1],
  { id: 'Glitch VPN', name: 'Glitch VPN', used: 12.5, limit: 20, ping: 87 },
  { id: 'SecureNet VPN', name: 'SecureNet VPN', used: 2.3, limit: 30, ping: 112 },
  { id: 'My own servers', name: 'My own servers', count: '5 servers', ping: 61 },
  { id: 'Mug VPN', name: 'Mug VPN', used: 41, limit: 50, ping: 94 },
  { id: 'StreamGuard VPN', name: 'StreamGuard VPN', expiresIn: 5, ping: 131 },
  { id: 'SpeedyVPN', name: 'SpeedyVPN', ended: true, ping: 87 },
  { id: 'NotAVPN', name: 'NotAVPN', count: '12 servers', ping: 220 },
  { id: 'Northern Lights Secure Network', name: 'Northern Lights Secure Network', used: 8.1, limit: 50, ping: 148 },
];

// The tiles run past the safe area's right edge to the screen's, as a streaming app's row does, so the next tile
// shows by half and says there is more; text stays inside the safe area, only the cut tile reaches the edge.
const SHELF_BLEED = TV_SAFE.x / TV_SCALE;
const SHELF_FADE = 36;

// Where the row stands: past the keyline, a tile and a half from the left, the tiles slide under the focus and the
// focus stays put, so a cut tile shows on both sides of it and the eye does not chase the ring; at either end the
// row stops and the focus walks to the edge.
const SHELF_KEYLINE = 1.5 * (TILE.width + TILE.gap);

// `add` is the Add tile at the end: the TV's only way to add; a tablet adds from the band (K36) and has none.
function shelfLength(tiles, tile = TILE.width, add = true) {
  return tiles.length * (tile + TILE.gap) + (add ? TILE.height : -TILE.gap);
}

function shelfOffset(tiles, focusIndex, tile = TILE.width, main = TV_MAIN, add = true) {
  const end = Math.max(0, shelfLength(tiles, tile, add) - main);
  return Math.min(end, Math.max(0, focusIndex * (tile + TILE.gap) - SHELF_KEYLINE));
}

// The shelf: `focus` the tile the D-pad is on ('add' for Add), `open` the tile whose servers are below, `selected`
// the provider of the choice in force; `start` holds the row at a tile while the focus is elsewhere. A cut tile
// fades into the page at each side where the row goes on, and under the row the system's thin thumb (F2's, turned
// on its side: 4 high, divider, radius full, on a surface2 track) says how long the shelf is and where the view
// stands in it. It is drawn only when the shelf is longer than the column.
// At touch density (K36) the shelf scrolls under a finger: `scroll` is where a swipe has left it, `swiping` shows
// the thumb, which a touch screen draws only while the row moves; at rest the cut tile and its fade alone say
// there is more. `press` is the tile under the finger; it has no Add tile (`add`).
// `menu` is a provider's options, opened by a long OK on the tile `menuAt`: the panel hangs under the tile, 4 from it,
// left edge on the tile, over the head and the list; it stands outside the row's clip, which would cut it.
function TvShelf({ tiles = TV_TILES, focus = null, open = 'Glitch VPN', selected = 'Glitch VPN', start = 0, add = true, scroll = null, swiping = false, press = null, menuAt = null, menu = null, density }) {
  const d = useDensity(density);
  const total = shelfLength(tiles, d.tile, add);
  const focusIndex = focus === 'add' ? tiles.length : tiles.findIndex((t) => t.id === focus);
  const offset = scroll ?? shelfOffset(tiles, focusIndex >= 0 ? focusIndex : start, d.tile, d.main, add);
  const more = { left: offset > 0, right: offset + d.main < total };
  const thumb = d.touch ? swiping : total > d.main;
  const look = (id) => (menuAt === id ? 'menu' : focus === id ? 'focused' : open === id ? 'open' : press === id ? 'pressed' : 'rest');
  const menuIndex = tiles.findIndex((t) => t.id === menuAt);
  const fade = (side) => (
    <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, [side]: 0, width: SHELF_FADE, background: `linear-gradient(to ${side === 'left' ? 'left' : 'right'}, transparent, var(--bg))`, zIndex: 3 }} />
  );
  return (
    <div style={{ position: 'relative', flexShrink: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ position: 'relative', margin: -FOCUS_ROOM, marginRight: -d.bleed, padding: FOCUS_ROOM, overflow: 'hidden' }}>
        <div style={{ display: 'flex', gap: TILE.gap, transform: `translateX(${-offset}px)` }}>
          {tiles.map((t) => (
            <TvTile key={t.id} tile={t} selected={selected === t.id} look={look(t.id)} density={d.name} />
          ))}
          {add && <TvAddTile focused={focus === 'add'} />}
        </div>
        {more.left && fade('left')}
        {more.right && fade('right')}
      </div>
      {thumb && <ShelfThumb offset={offset} total={total} width={d.main} floating={d.touch} />}
      {menu && menuIndex >= 0 && (
        <div style={{ position: 'absolute', zIndex: 10, top: TILE.height, height: 0, left: menuIndex * (d.tile + TILE.gap) - offset }}>{menu}</div>
      )}
    </div>
  );
}

// The track is surface2 across the main column, so the thumb reads as a place along the shelf and not as an
// underline of the tiles over it. `floating` (touch) lays it in the gap under the shelf, 6 below the tiles, so its
// coming and going while a finger swipes moves nothing under it.
function ShelfThumb({ offset, total, width = TV_MAIN, floating = false }) {
  const place = floating ? { position: 'absolute', left: 0, top: 'calc(100% + 6px)' } : { position: 'relative' };
  return (
    <div aria-hidden="true" style={{ ...place, height: 4, width, borderRadius: 999, background: 'var(--surface2)' }}>
      <div style={{ position: 'absolute', top: 0, height: 4, borderRadius: 999, background: 'var(--divider)', left: (offset / total) * width, width: (width / total) * width }} />
    </div>
  );
}

// The shelf folded: once the D-pad goes down into the list the shelf does not vanish, it folds into a strip of its
// tiles' names over the head, so the user deep in a long list still sees which tile is open among the others and
// that the way up leads there. A strip tab is a tile's name alone — 32, padding 0 12, radius 8, the tile's glyph for
// Auto and Favourites, the name in row-title on one line, at most a tile's width with an ellipsis — on the tile's
// surface; the open one is surface3 with its name in fg, the others strong-muted. The strip takes no focus of its own:
// ↑ from the head reaches it and it unfolds back into the shelf with the ring on the open tile (TV8), and Back from
// anywhere in the list does the same. It keeps the shelf's row: the tabs run to the screen's edge and fade there.
const STRIP = { height: 32, gap: 8 };

// `start` is where the shelf stood when it folded: the strip shows the open tile where the shelf had it, the tile
// before it cut into a fade at the left, as the shelf's row is.
function TvShelfStrip({ tiles = TV_TILES, open = 'Glitch VPN', start = 0, density }) {
  const d = useDensity(density);
  const shown = start > 0 ? tiles.slice(start - 1) : tiles;
  return (
    <div style={{ position: 'relative', flexShrink: 0, marginRight: -d.bleed, overflow: 'hidden' }}>
      <div style={{ display: 'flex', gap: STRIP.gap, marginLeft: start > 0 ? -TILE.width / 2 : 0 }}>
        {shown.map((t) => {
          const here = open === t.id;
          return (
            <span
              key={t.id}
              style={{
                height: STRIP.height,
                maxWidth: TILE.width,
                boxSizing: 'border-box',
                padding: '0 12px',
                borderRadius: 8,
                display: 'flex',
                alignItems: 'center',
                gap: 8,
                flexShrink: 0,
                background: here ? SELECTED_ROW : 'var(--surface)',
                color: here ? 'var(--fg)' : 'var(--strong-muted)',
              }}
            >
              {t.icon && <Icon name={t.icon} size={16} />}
              <span style={{ ...ROW_TEXT, color: 'inherit' }}>{t.name}</span>
            </span>
          );
        })}
      </div>
      {start > 0 && <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: 0, width: SHELF_FADE, background: 'linear-gradient(to left, transparent, var(--bg))' }} />}
      <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, right: 0, width: SHELF_FADE, background: 'linear-gradient(to right, transparent, var(--bg))' }} />
    </div>
  );
}

// ── K33: the open tile's head ──

// What the open tile is, on two lines over its servers. The first: the name in the title role and, at the right,
// the two actions as labelled F1 secondaries, «Update» and «Ping all» — an icon alone says little from three
// metres. The name is the one place a provider's name is written whole: a tile cuts a long one, so here it wraps
// to a second line (about 26 characters a line beside the buttons) as a container's title does, and only past two
// lines takes an ellipsis. The second: the subscription in one line, its facts as slots 24 apart with no separators — the K4
// traffic scale with its figures, the expiry, the last update. It never wraps: a fact that does not fit is left
// out from the end, the way a K4 bar shortens. `focus`: update | ping; `busy`: update | ping.
// At touch density (K36) the buttons are the phone's 40 and hug their labels; `options` adds the provider's ⋮ after
// them and `menu` draws K10's F18 under it (Account, Support, Details, Delete). The TV has no ⋮ in the head: a
// provider's menu opens by a long OK on its tile, under the tile (TvShelf's `menu`).
function TvPaneHead({ name, facts, update = 'Update', ping = 'Ping all', focus = null, busy = null, disabled = [], options = false, menu = null, density }) {
  const d = useDensity(density);
  // A button that is busy keeps the ring: the loader replaces its label, not the focus.
  const state = (id) => (disabled.includes(id) ? 'disabled' : busy === id ? 'loading' : focus === id ? 'focus' : 'calm');
  const ring = (id) => (busy === id && focus === id ? TV_FOCUS : null);
  const width = (w) => (d.touch ? null : { width: w });
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
      <div style={{ minHeight: 'var(--control)', display: 'flex', alignItems: 'flex-start', gap: 12, minWidth: 0 }}>
        <span style={{ ...T.title, flex: 1, minWidth: 0, paddingTop: 'calc((var(--control) - 24px) / 2)', overflowWrap: 'break-word', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 2, overflow: 'hidden' }}>{name}</span>
        {update && <BtnSecondary label={update} icon="reset" state={state('update')} style={{ ...width(update === 'Update' ? 96 : 116), ...ring('update') }} />}
        {ping && <BtnSecondary label={ping} icon="pulse" state={state('ping')} style={{ ...width(104), ...ring('ping') }} />}
        {options && (
          <span style={{ position: 'relative', height: 'var(--control)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
            <IconBtn icon="more_vert" style={menu ? { color: 'var(--muted-fg)' } : undefined} />
            {menu}
          </span>
        )}
      </div>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 24, overflow: 'hidden', whiteSpace: 'nowrap' }}>{facts}</div>
    </div>
  );
}

const FACT = { ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 };

function SubscriptionFacts({ used = 12.5, limit = 20, expires = '01.08.2026', updated = 'Updated at 13:04', updating = false }) {
  return (
    <>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <TrafficBar width={64} fill={`${(used / limit) * 100}%`} color="var(--accent-green)" />
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{`${used} / ${limit} GB`}</span>
      </span>
      <span style={FACT}>{`Expires: ${expires}`}</span>
      <span style={FACT}>{updating ? 'Updating…' : updated}</span>
    </>
  );
}

// ── K33: the server row ──

// One server, a K11 list row at the desktop's 48: the flag, the name over its K8 protocol line (or, in Favourites,
// its provider), the ping, then two F1 ghost icon-btns — favourite and ping this server (`pulse`). The favourite's
// glyph is its state: `star_outline` for a server that is not a favourite, `star` filled for one that is. A rest row
// keeps their slots and shows only a favourite's filled star, `fg`; the row the D-pad is on shows both buttons, in
// fg. → from the row walks to the star, then to ping; OK on the row picks the server. The choice in force is the selected row's surface3, as everywhere. The server
// the tunnel runs through says so in its second line's place, a green dot and «Connected», so the choice and the
// live node stay two marks; its protocol is in Info.
// `focus`: row | star | ping; `pinging` the one-server ping running: its button shows the loader.
// At touch density (K36) the row is the phone's 56 and every row shows both buttons, 16 apart so their 48 hit
// areas meet: a finger has no focus to reveal them. At rest the outline star and the pulse are muted-fg and a
// favourite's filled star fg, so the column of buttons stays quiet beside the names. `state`: hover surface2, pressed surface3; a selected row
// keeps its surface3 under the finger. `menu` stands the long press's F18 menu over the row.
const BUTTON_SLOT = { width: 'var(--icon-btn)', height: 'var(--icon-btn)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 };

// Whether the list holds the D-pad (B-0565): a row, its ★ or its ping, or a row's open menu. TvListArea sets it for the
// rows under it. On the TV the ping stands at the row's right end, in every state, and the row's two buttons before it,
// ★ then ping, so the pings make one column at the list's edge, under Auto's and the head's Ping all, whether the list
// holds the D-pad or not, and nothing ever stands empty at that edge. While the list holds the D-pad every row keeps
// the slots of both buttons, so the ★ marks stand in one column as the D-pad walks the rows and the focused row fills
// its two. While it does not (the D-pad on the mascot, the navigation, the shelf, the head, Auto or a country), the ping
// button's slot goes and the ★'s alone stays, the filled ★ of a favourite in it; the names take the width. The change
// runs once, as the D-pad enters or leaves the servers, with the countries column's fold and on its curve (200ms;
// reduced motion jumps): one reflow of the list, never a row at a time, and the pings do not move in it. The tablet
// (touch) keeps the ping before its buttons, which always stand there, so it has no empty slot to close.
const TvListHeld = React.createContext(false);

const TOUCH_ROW_LOOK = { calm: 'transparent', hover: 'var(--surface2)', pressed: 'var(--surface3)' };

// On the TV a long OK on a server of the user's own (or the remote's Menu key) opens its options (Rename, Share,
// Delete): `focus` 'menu' keeps the row lit, surface2 with its buttons and no ring, since the ring has gone into the
// menu, and `menu` stands the F18 panel at the row (TvOptionsMenu), right edge on its buttons, as F18 does on the
// phone. `run` is the long name's marquee under the D-pad (K32): 'mid' a frame of the run, 'end' its pause at the
// end; `mark` draws the run's marker under it.
function TvServerRow({ flag, name, protocol, provider, ping, favourite = false, focus = null, selected = false, connected = false, pinging = false, pending = false, state = 'calm', menu = null, run = null, mark = false, density }) {
  const d = useDensity(density);
  const live = focus != null || d.touch;
  const held = React.useContext(TvListHeld) || live;
  const quiet = d.touch ? 'var(--muted-fg)' : undefined;
  const look = d.touch
    ? { background: selected ? SELECTED_ROW : TOUCH_ROW_LOOK[state] }
    : focus === 'row'
      ? { background: selected ? SELECTED_ROW : 'var(--surface2)', ...TV_FOCUS }
      : live
        ? { background: selected ? SELECTED_ROW : 'var(--surface2)' }
        : { background: selected ? SELECTED_ROW : 'transparent' };
  const sub = (
    <span style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      {connected ? null : provider ? <span style={ROW_META}>{provider}</span> : <ProtocolLine {...protocol} />}
      {connected && (
        <span style={{ display: 'flex', alignItems: 'center', gap: 4, ...T.bodyS, color: 'var(--accent-green-fg)', whiteSpace: 'nowrap' }}>
          <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green)' }} />
          Connected
        </span>
      )}
    </span>
  );
  const pingSlot = pending || (pinging && !held) ? <span style={{ minWidth: 40, display: 'flex', justifyContent: 'flex-end', flexShrink: 0 }}><Loader bars={3} /></span> : <Ping ms={ping} style={{ minWidth: 40, textAlign: 'right' }} />;
  const buttons = (
    <span style={{ display: 'flex', gap: d.buttonGap, flexShrink: 0 }}>
      {live ? (
        <>
          <IconBtnToggle on={favourite} state={focus === 'star' ? 'focus' : 'calm'} lit={!d.touch} />
          <IconBtn icon="pulse" state={pinging ? 'loading' : focus === 'ping' ? 'focus' : 'calm'} style={pinging && focus === 'ping' ? TV_FOCUS : { color: quiet }} />
        </>
      ) : (
        <>
          <span style={BUTTON_SLOT}>{favourite && <Icon name="star" size={16} />}</span>
          {held && <span style={BUTTON_SLOT}>{pinging && <Loader bars={3} />}</span>}
        </>
      )}
    </span>
  );
  return (
    <div style={{ position: 'relative', height: LIST_ROW_TALL, boxSizing: 'border-box', padding: d.touch ? '0 8px 0 12px' : '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, flexShrink: 0, ...look }}>
      <Flag code={flag} />
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
        {run ? <TvMarquee text={name} run={run} mark={mark} /> : <span style={ROW_TEXT}>{name}</span>}
        {sub}
      </div>
      {d.touch ? <>{pingSlot}{buttons}</> : <>{buttons}{pingSlot}</>}
      {menu}
    </div>
  );
}

// ── K33: options and delete ──

// What the phone's options do that the row's ★ and ping do not, for a remote, behind a long OK (or the Menu key). A
// server of the user's own: Rename (the K34 typing overlay), Share (a screen under Home with K29's code, TV58) and
// Delete, last, in danger-fg. A provider: Details (the subscription's details as a screen under Home) and Delete. A
// subscription is never renamed: its name is the provider's (B-0204). Account and Support are left out: they open a
// browser, and a TV has none. Delete opens the F13 dialog with Cancel in focus: nothing is deleted from the menu
// itself.
const TV_OWN_SERVER_OPTIONS = [
  { icon: 'pencil', label: 'Rename' },
  { icon: 'share', label: 'Share' },
  { icon: 'delete_forever', label: 'Delete', danger: true },
];

const TV_PROVIDER_OPTIONS = [
  { icon: 'info', label: 'Details' },
  { icon: 'delete_forever', label: 'Delete', danger: true },
];

// A subscription's details on the TV: a screen under Home that Details in a provider tile's options opens (TV55),
// titled with the provider's name, as a licence's screen is titled with its component (TV41); Back and «Home» return
// to the tile. The content is AS12's, in the TV's two columns. The lead holds what the subscription is, short and
// always in view: its address masked, with no show and no copy (a TV is a screen across a room, and nothing on it
// takes a copy), and the number of its servers; nothing there takes the D-pad. The main column scrolls, and on the TV
// what acts comes first, since a TV screen opens with the D-pad at its top: UPDATES — «Update», an F1 secondary with
// its word (K32), and Interval, K14's segments, ←→ picking at once as on the phone — then the routing profile with its
// geo files, then the DNS. Those two are read and changed nowhere, and their addresses wrap at their tokens and are
// never cut, so their length is the provider's: each block is one D-pad stop, a reading stop with the hover fill and
// the ring outside it, as the licence's text (TV41), and the column scrolls to hold it whole. OK on it does nothing.
// CONNECTION's TLS fingerprint is left out: on the TV it is the general setting alone, in Settings › Connection (K35,
// TV42), with no choice per provider (the person, 2026-11-23).
const TV_SPEEDY_SUBSCRIPTION = {
  name: 'SpeedyVPN',
  host: 'https://speedyvpn.net/',
  servers: 3,
  updated: '08:40 26.08.2026',
  routing: 'https://speedyvpn.net/api/v2/routing/profile-default.json',
  geoip: 'https://github.com/speedyvpn/geo/releases/latest/download/geoip.dat',
  geosite: 'https://github.com/speedyvpn/geo/releases/latest/download/geosite.dat',
  dns: 'https://dns.speedyvpn.net/dns-query',
  directDns: '77.88.8.8',
};

const TV_UPDATE_FAILED = "Couldn't update — it will retry";

// A read-only block the D-pad stops on to read it: the hover fill and the ring outside it.
const TV_READING_STOP = { ...TV_FOCUS, background: 'var(--surface2)' };

// `focus` is what the D-pad holds: 'update', 'interval', 'routing' or 'dns'; `update` the button's state (calm,
// loading) or 'failed', which puts TV16's warning under the block and keeps the focus on the button; `scroll` how far
// the main column has moved up to hold the focused block whole.
function TvSubscriptionDetails({ subscription = TV_SPEEDY_SUBSCRIPTION, focus = 'update', interval = 'auto', update = 'calm', scroll = 0 }) {
  const s = subscription;
  const value = (text) => <AddressText>{breakAtTokens(text)}</AddressText>;
  const button = update === 'loading' ? 'loading' : focus === 'update' ? 'focus' : 'calm';
  return (
    <>
      <div style={{ width: TV_LEAD, flexShrink: 0, minWidth: 0 }}>
        <DetailsSection title="Subscription">
          <SubscriptionAddressRow label="Address" host={s.host} controls={false} />
          <SettingsGroupValueRow label="Servers">
            <span style={{ ...T.codeS, color: 'var(--fg)' }}>{s.servers}</span>
          </SettingsGroupValueRow>
        </DetailsSection>
      </div>
      <div style={{ position: 'relative', width: TV_MAIN + 2 * FOCUS_ROOM, flexShrink: 0, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
        <div style={{ marginTop: -scroll, display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
          <Section title="Updates">
            <TvGroup>
              <SettingsGroupRow density="desktop" label="Updated" value={s.updated} control={<BtnSecondary label="Update" icon="reset" state={button} />} />
              <TvFocusRow on={focus === 'interval'}>
                <SettingsGroupRow density="desktop" label="Interval" control={<Segmented options={REFRESH_INTERVALS} selected={interval} plate itemWidth={52} />} />
              </TvFocusRow>
            </TvGroup>
            {update === 'failed' && <ContentWarning text={TV_UPDATE_FAILED} />}
          </Section>
          <DetailsSection title="Routing profile" groupStyle={focus === 'routing' ? TV_READING_STOP : undefined}>
            <SettingsGroupValueRow label="Address">{value(s.routing)}</SettingsGroupValueRow>
            <SettingsGroupValueRow label="Geoip.dat">{value(s.geoip)}</SettingsGroupValueRow>
            <SettingsGroupValueRow label="Geosite.dat">{value(s.geosite)}</SettingsGroupValueRow>
          </DetailsSection>
          <DetailsSection title="DNS" groupStyle={focus === 'dns' ? TV_READING_STOP : undefined}>
            <SettingsGroupValueRow label="Through VPN">{value(s.dns)}</SettingsGroupValueRow>
            <SettingsGroupValueRow label="Bypass VPN">{value(s.directDns)}</SettingsGroupValueRow>
          </DetailsSection>
        </div>
        {focus !== 'dns' && <MoreBelow />}
      </div>
    </>
  );
}

// The F18 panel a long OK opens on the TV, at its row or tile, 4 from it: a row's under the row, right edge on its
// buttons (`up` above it where the screen ends first); a tile's under the tile, left edge on it (TvShelf places it).
// The item the D-pad is on lifts its fill one step over the panel's surface2 and takes the ring, as a focused row
// does (K32). ↑↓ walk the items, OK chooses, Back closes it; the ring goes back to the row or the tile.
function TvOptionsMenu({ items, focus = null, up = false, right = 8, left = null }) {
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, ...(left == null ? { right } : { left }), ...(up ? { bottom: 'calc(100% + 4px)' } : { top: 'calc(100% + 4px)' }), gap: 4 }}>
      {items.map((item) => (
        <div key={item.label} style={{ borderRadius: 8, background: focus === item.label ? 'var(--surface3)' : 'transparent' }}>
          <MenuItem {...item} state={focus === item.label ? 'focus' : 'calm'} />
        </div>
      ))}
    </MenuPanel>
  );
}

// My own servers on the TV: a config each, two with no country, one list with no countries column (K33: a provider
// in one country has none, and a user's own servers are not split by country).
const TV_OWN_SERVERS = [
  { flag: null, name: 'Home router', protocol: { transport: 'awg' }, ping: 61, favourite: true },
  { flag: 'de', name: 'Office', protocol: { transport: 'vless', network: 'tcp' }, ping: 84 },
  { flag: 'fi', name: 'Helsinki VPS', protocol: { transport: 'vless', network: 'xhttp' }, ping: 132 },
  { flag: 'us', name: 'Old VPS', protocol: { transport: 'trojan', network: 'ws' }, ping: 240 },
  { flag: null, name: 'Proxy at work', protocol: { transport: 'socks', unencrypted: true }, ping: 310 },
];

// A server of the user's own with a name longer than its row: the marquee's specimen (K32) and TV59.
const TV_LONG_OWN = { flag: 'de', name: 'Office in Frankfurt behind the second router', protocol: { transport: 'vless', network: 'tcp' }, ping: 84 };

// The own server Share shows on the TV (TV58); made up, the key is not real.
const TV_SHARED_OWN = {
  name: 'Office',
  protocol: { transport: 'vless', network: 'tcp' },
  link: 'vless://0c9e4b7a-2f61-4d3e-8b15-6a7c9d2e4f10@office.example.org:443?security=reality&type=tcp&sni=www.example.com&fp=chrome&pbk=Zx4mQ8vT2kLr9WcN6pYh3sJd7fGb1aEu5oKi0nVq-Rw#Office',
};

// Auto of the open provider, as K11's: vpn_lock in the flag's slot, «Auto» over the strategy and the pool it runs
// across — the provider, named, so the row never reads as the Auto of the country under it — and the ping at the
// row's end, over the servers' pings (TvListHeld); Auto has no buttons: it is not a favourite and is pinged with the
// pool. At touch density its button slots stay after the ping, empty, as the rows' buttons stand there. TvListArea
// pins it over the countries and the servers both.
function TvAutoRow({ pool = 'Glitch VPN', caption = autoAcross(pool), ping = 87, focused = false, selected = false, density }) {
  const d = useDensity(density);
  const look = focused ? { background: selected ? SELECTED_ROW : 'var(--surface2)', ...TV_FOCUS } : { background: selected ? SELECTED_ROW : 'transparent' };
  return (
    <div style={{ height: LIST_ROW_TALL, boxSizing: 'border-box', padding: d.touch ? '0 8px 0 12px' : '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, flexShrink: 0, ...look }}>
      <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="vpn_lock" size={16} />
      </span>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
        <span style={ROW_TEXT}>Auto</span>
        <span style={ROW_META}>{caption}</span>
      </div>
      <Ping ms={ping} style={{ minWidth: 40, textAlign: 'right' }} />
      {d.touch && <span style={{ width: `calc(2 * var(--icon-btn) + ${d.buttonGap}px)`, flexShrink: 0 }} />}
    </div>
  );
}

// A country's head inside the list: the name in the overline role and the count, a quiet divider. Not focusable:
// the D-pad goes from the last server of one country to the first of the next.
function TvCountryHead({ name, count }) {
  return (
    <div style={{ height: 24, display: 'flex', alignItems: 'flex-end', gap: 8, padding: '0 12px', flexShrink: 0 }}>
      <span style={{ ...T.overline, color: 'var(--muted-fg)', textTransform: 'uppercase' }}>{name}</span>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)' }}>{count}</span>
    </div>
  );
}

// ── K33: the countries column ──

// A long list is crossed by country, read at a glance: at the left of the servers a column of the provider's
// countries — the flag 16 and the name in body — by best ping, as the list is; the count is on the country's head
// in the list. A flag and a name
// read from the couch; a country code («NL») does not. ↑↓ in the column scroll the
// list to that country at once, → enters it at the country's first server, ← from the list comes back to the
// country in view. The country in view is surface3 with its name in fg, the others strong-muted; the one the D-pad
// is on surface2 and the ring. A provider in one country has no column, and its list takes the width.
// `collapsed`: while the D-pad is in the servers (a row, its star or its ping) the column folds to its flags, 40 wide,
// and the rows take the width it gives up; the country in view keeps its surface3 under its flag, and the list's
// head of that country stands at the list's top beside it, so the marked flag is named. ← from a row unfolds it with
// the ring on the country in view. The flags stay where they were and the names fade: width 200ms on the shared
// curve, the names' opacity 100ms; with reduced motion the width jumps and the names crossfade 150ms.
// At touch density (K36) the column is 200 (160 in a window under 1024, the page's `countryWidth`) and its rows the
// phone's 48, 8 apart: a tap scrolls the list to the country, and the column scrolls on its own beside the list. It
// never folds there: a finger has no focus to follow, and a column that narrowed under a scroll would move the
// countries from under the next tap.

const TV_COUNTRIES = [
  { code: 'nl', name: 'Netherlands', count: 38, rows: [
    { name: 'Amsterdam 1', ping: 87, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Amsterdam 2', ping: 94, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { name: 'Amsterdam 3', ping: 112, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Rotterdam 1', ping: 131, protocol: { transport: 'hysteria2' } },
    { name: 'Rotterdam 2', ping: 148, protocol: { transport: 'hysteria2' } },
  ] },
  { code: 'de', name: 'Germany', count: 44, rows: [
    { name: 'Frankfurt 1', ping: 112, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { name: 'Frankfurt 2', ping: 130, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Berlin 1', ping: 341, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Munich 1', ping: 402, protocol: { transport: 'wg' } },
    { name: 'Munich 2', ping: 455, protocol: { transport: 'wg' } },
  ] },
  { code: 'fi', name: 'Finland', count: 17, rows: [
    { name: 'Helsinki 1', ping: 220, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Helsinki 2', ping: 245, protocol: { transport: 'vless', network: 'xhttp' } },
  ] },
];

const TV_MORE_COUNTRIES = [
  { code: 'gb', name: 'United Kingdom', count: 31 },
  { code: 'us', name: 'United States', count: 64 },
  { code: 'tr', name: 'Türkiye', count: 12 },
];

// The last country of Glitch VPN's list, its last rows: the list scrolled to its end (TV75).
const TV_LAST_COUNTRY = { code: 'tr', name: 'Türkiye', count: 12, rows: [
  { name: 'Istanbul 4', ping: 251, protocol: { transport: 'vless', network: 'xhttp' } },
  { name: 'Istanbul 5', ping: 268, protocol: { transport: 'vless', network: 'xhttp' } },
  { name: 'Izmir 1', ping: 281, protocol: { transport: 'trojan', network: 'ws' } },
  { name: 'Ankara 1', ping: 296, protocol: { transport: 'hysteria2' }, favourite: true },
  { name: 'Ankara 2', ping: 312, protocol: { transport: 'hysteria2' } },
] };

function TvCountryColumn({ countries = TV_COUNTRIES, more = TV_MORE_COUNTRIES, inView = 'Netherlands', focus = null, collapsed = false, density }) {
  const d = useDensity(density);
  const all = [...countries, ...more];
  const folded = collapsed && !d.touch;
  return (
    <div style={{ width: folded ? d.country.folded : d.countryWidth || d.country.width, flexShrink: 0, display: 'flex', flexDirection: 'column', gap: d.country.gap }}>
      {all.map((c) => {
        const focused = focus === c.name;
        const here = inView === c.name;
        return (
          <div
            key={c.name}
            title={folded ? c.name : undefined}
            style={{
              height: d.country.row,
              boxSizing: 'border-box',
              padding: folded ? '0 12px' : '0 8px 0 12px',
              borderRadius: d.country.radius,
              display: 'flex',
              alignItems: 'center',
              gap: 8,
              flexShrink: 0,
              background: focused ? 'var(--surface2)' : here ? SELECTED_ROW : 'transparent',
              ...(focused ? TV_FOCUS : null),
            }}
          >
            <Flag code={c.code} />
            {!folded && <span style={{ ...T.body, color: focused || here ? 'var(--fg)' : 'var(--strong-muted)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.name}</span>}
          </div>
        );
      })}
    </div>
  );
}

// The open provider's servers, each country under its head; the provider's Auto is not among them but pinned over
// the area (TvListArea). `from` is the country the list has scrolled to; `focus` { row, part } is the row the D-pad
// is on (part: row | star | ping), `selected` the choice in force (a name), `connected` the live node.
// `end` draws the list scrolled to its end: the last country's head holds at the top, its rows stand on the area's foot
// and the ones before them have gone up under the head (TvListArea's `end` takes the fade away).
function TvServerList({ countries = TV_COUNTRIES, from = null, focus = null, selected = null, connected = null, pending = [], pinging = null, end = false }) {
  const start = from ? countries.findIndex((c) => c.name === from) : 0;
  const row = (c, r) => (
    <TvServerRow
      key={r.name}
      flag={c.code}
      {...r}
      focus={focus?.row === r.name ? focus.part || 'row' : null}
      selected={selected === r.name}
      connected={connected === r.name}
      pending={pending.includes(r.name)}
      pinging={pinging === r.name}
    />
  );
  if (end) {
    const last = countries[countries.length - 1];
    return (
      <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        <TvCountryHead name={last.name} count={last.count} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', justifyContent: 'flex-end', gap: 8, overflow: 'hidden', margin: -FOCUS_ROOM, padding: FOCUS_ROOM }}>
          {last.rows.map((r) => row(last, r))}
        </div>
      </div>
    );
  }
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
      {countries.slice(start).map((c) => (
        <React.Fragment key={c.code}>
          <TvCountryHead name={c.name} count={c.count} />
          {c.rows.map((r) => row(c, r))}
        </React.Fragment>
      ))}
    </div>
  );
}

// The list's end: a fade into the page where the list goes on.
function MoreBelow({ height = 36 }) {
  return <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height, background: 'linear-gradient(to bottom, transparent, var(--bg))', pointerEvents: 'none', zIndex: 2 }} />;
}

// The area under the head: the provider's Auto pinned across its whole width, then the countries column beside the
// servers; or the servers alone (`columns` false: Auto's tile, Favourites). Favourites has an Auto like a provider's,
// over its servers, pinned the same way when `auto` names its `pool`; Auto's tile pins none. The Auto row does
// not scroll with the list: whichever country is in view, the pool of the whole provider is the first row under the
// head, and the choice in force stays in sight when it is Auto. `auto` { focused, selected, pool, ping } draws it;
// `collapsed` folds the countries to their flags while the D-pad is in the servers. `held` is the D-pad in the servers
// of a list with no countries column (TvListHeld); a column's list holds it exactly while it is `collapsed`.
// `end`: the list is scrolled to its end, or fits whole — the fade gives way (B-0564). The fade says the list goes on
// below; past its last row there is nothing to say, and a focused last row would stand under it. So the fade stands only
// while rows hide below, and fades out (opacity, 150ms, as F14's scrim; reduced motion: at once) as the last row comes
// into view, and back in as the list leaves its end. Above the end the list scrolls a focused row clear of the fade:
// its bottom stays 36 over the area's foot. At the end the last row stands on the area's foot with FOCUS_ROOM under it,
// so its ring is whole. Rejected: a trailing space the fade's height after the last row, which the list scrolls into
// (the fade would lie on empty space and still say «more below» where nothing is, and the end of every list would lose
// a row's height); a shorter fade at the end (a focused row still under a veil, only a thinner one).
function TvListArea({ columns = true, auto = {}, countries, more, countryFocus = null, inView = 'Netherlands', collapsed = false, held = collapsed, end = false, children }) {
  const pinned = auto && (columns || auto.pool);
  return (
    <TvListHeld.Provider value={held}>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 8, margin: -FOCUS_ROOM, padding: FOCUS_ROOM, overflow: 'hidden' }}>
        {pinned && <TvAutoRow selected {...auto} />}
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 16 }}>
          {columns && <TvCountryColumn countries={countries} more={more} inView={inView} focus={countryFocus} collapsed={collapsed} />}
          {children}
        </div>
        {!end && <MoreBelow />}
      </div>
    </TvListHeld.Provider>
  );
}

// ── K33: Home ──

// Home is one page: the hero at the left under the logo and the navigation, at the right the shelf of tiles from
// the top of the safe area, and the open tile's head and servers under it — at rest Auto and two servers.
// `scrolled` is the page with the D-pad gone down into the list: the shelf has folded into its strip (TvShelfStrip),
// the head stands under it and the list takes the rest. The hero stays: ← from the countries or the list reaches the
// mascot.
// `tileMenuAt` and `tileMenu` are a provider's options, opened by a long OK on its tile (TvShelf's `menuAt`, `menu`).
function TvHome({ state = 'disconnected', focus = null, navFocus = null, tiles = TV_TILES, tileFocus = null, open = 'Glitch VPN', selected = 'Glitch VPN', shelfStart = 0, scrolled = false, empty = false, tileMenuAt = null, tileMenu = null, overlay, children }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', gap: TV_GUTTER }}>
        <TvHero state={state} focus={focus === 'mascot'} navFocus={navFocus} empty={empty} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: TV_BAND_GAP }}>
          {!scrolled && !empty && <TvShelf tiles={tiles} focus={tileFocus} open={open} selected={selected} start={shelfStart} menuAt={tileMenuAt} menu={tileMenu} />}
          {scrolled && !empty && <TvShelfStrip tiles={tiles} open={open} start={shelfStart} />}
          <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div>
        </div>
      </div>
    </TvStage>
  );
}

// ── K32: the specimens ──

const tvCell = (label, node, width = 380) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8 }}>{node}</div></TvZoom>] });

function TvCanvasDiagram() {
  const half = 0.5;
  return (
    <div style={{ position: 'relative', width: TV_CANVAS.width * half, height: TV_CANVAS.height * half, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', borderRadius: 4 }}>
      <div style={{ position: 'absolute', left: TV_SAFE.x * half, top: TV_SAFE.y * half, right: TV_SAFE.x * half, bottom: TV_SAFE.y * half, border: '1px dashed var(--accent-blue-fg)', display: 'flex' }}>
        <div style={{ width: (TV_LEAD * TV_SCALE) * half, borderRight: '1px dashed var(--border)', display: 'flex', flexDirection: 'column' }}>
          <div style={{ height: (40 + TV_LEAD_LOGO_GAP + NAV_SIZE.compact.height) * TV_SCALE * half, borderBottom: '1px dashed var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>логотип{'\n'}навигация F5</span>
          </div>
          <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>lead 244{'\n'}маскот, разделы</span>
          </div>
        </div>
        <div style={{ flex: 1, marginLeft: TV_GUTTER * TV_SCALE * half, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>main ≈ 423{'\n'}с верха безопасной зоны</span>
        </div>
      </div>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: 4, top: 2 }}>48</span>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: TV_CANVAS.width * half * 0.5 - 8, top: 2 }}>27</span>
    </div>
  );
}

XP.specs.K32 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="холст 960 × 540 dp, вполовину; сетка: lead 244 (логотип, навигация и маскот на одной оси) и main с верха">
        <TvCanvasDiagram />
      </Specimen>
      <SpecGrid
        columns={['фокус · TV, ×1.25']}
        labelWidth={150}
        rows={[
          { label: 'маскот · focus: ожидание, подключено, ошибка', cells: [<TvZoom><div style={{ display: 'flex', gap: 16 }}><ConnectBtn width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /><ConnectBtn state="connected" width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /><ConnectBtn state="error" width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /></div></TvZoom>] },
          { label: 'навигация в lead · покой, focus, Settings', cells: [<TvZoom><div style={{ padding: 8, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12, width: TV_LEAD }}><BottomNav active="home" labelFollowsFocus size="compact" /><BottomNav active="home" focus="settings" labelFollowsFocus size="compact" /><BottomNav active="settings" labelFollowsFocus size="compact" /></div></TvZoom>] },
          tvCell('плитка · rest, focus, open', <div style={{ display: 'flex', gap: 12 }}><TvTile tile={TV_TILES[3]} /><TvTile tile={TV_TILES[2]} look="focused" selected /><TvTile tile={TV_TILES[2]} look="open" selected /></div>, 480),
          tvCell('строка · rest', <TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite />),
          tvCell('строка · focus', <TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite focus="row" />),
          tvCell('строка · focus на ★', <TvServerRow flag="nl" name="Amsterdam 3" protocol={{ transport: 'vless', network: 'xhttp' }} ping={112} focus="star" />),
          tvCell('строка · выбрано и подключено', <TvServerRow flag="nl" name="Amsterdam 1" protocol={{ transport: 'vless', network: 'xhttp' }} ping={87} selected connected />),
          tvCell('длинное имя · покой, бег, пауза в конце', <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}><TvServerRow {...TV_LONG_OWN} /><TvServerRow {...TV_LONG_OWN} focus="row" run="mid" mark /><TvServerRow {...TV_LONG_OWN} focus="row" run="end" /></div>),
          tvCell('длинное имя · плитка, бег', <TvTile tile={TV_MANY_TILES[9]} look="focused" run="mid" mark />),
          tvCell('кнопка · focus', <div style={{ display: 'flex', gap: 16 }}><BtnSecondary label="Ping all" icon="pulse" state="focus" /><BtnPrimary label="Add configuration" state="focus" /></div>),
          tvCell('полоса экрана · назад, покой', <TvScreenBand back="Info" title="Logs" actions={<BtnSecondary label="Send" icon="send" />} />, TV_BOX.width + 16),
          tvCell('полоса экрана · назад, focus', <TvScreenBand back="Settings" backFocus title="Language" />, TV_BOX.width + 16),
        ]}
      />
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Масштаб и сетка',
          items: [
            'У TV нет указателя и нет касания, поэтому сцена TV — десктопный охват токенов (--control 32, строка списка 48, F19-строка 40), умноженный на 1.25 (TV_SCALE): тело 14 читается как 17.5 dp, строка 48 — 60 dp. Ни одного нового размера: компоненты карточек стоят на экране как есть. Холст 960 × 540 dp; безопасная зона 48 dp по бокам и 27 dp сверху и снизу — в ней весь контент, за её краем только скрим и срезанная плитка полки, которая уходит к краю экрана, как ряд стримингового приложения (K33).',
            'Каждая страница стоит на одной сетке: колонка lead 244 слева и колонка main справа, 24 между ними. В lead сверху логотип и под ним навигация, оба по центру колонки — на оси маскота; под ними то, что у страницы своё: маскот на Home, разделы в Settings, строки Logs и Routing Inspector в Info. Main начинается с верха безопасной зоны: полка, строки раздела, карточка соединения. Навигация в одном месте на всех страницах; ← из main всегда попадает в lead.',
            'Не показано и решает кодирование: Flutter на TV берёт devicePixelRatio системы (2.0 на 1080p, 1.33 у палки), TV_SCALE — логическое увеличение поверх него.',
          ],
        },
        {
          t: 'Фокус',
          items: [
            'Фокус на экране всегда один и никогда не пропадает: после любого действия он на живом элементе того же экрана (закрыли экран — на элементе, который его открыл). Кольцо — кольцо F1 (токен focus, в каждой теме strong-muted; в 2 от элемента) толщиной --focus-width = 3, то есть 3.75 dp, и всегда снаружи: между кольцом и текстом лежат 2 зазора и собственный отступ строки или плитки, 12. Строка и плитка в фокусе ещё и поднимают заливку на ступень (surface2) — фокус читается дважды.',
            'Цвет кольца — strong-muted, нейтральный, а не accent-blue-fg (решение с человеком после ревью на палке, 16.11.2026): на выключенном VPN синее кольцо лежало вокруг синей рамки визора (brand-blue) и фокус не читался — первое, что видит человек, включив TV-приложение. Нейтральное кольцо отделено от всех четырёх рамок визора, от синей заливки активного пункта навигации, от залитого сегмента и от primary, в тёмной и в светлых темах. strong-muted, а не fg — решение человека (17.11.2026): кольцо на тон легче текста строки и плитки и не спорит с ним, а на surface2 строки в фокусе и на surface3 открытой плитки оно не ниже 8:1 в каждой теме; у визора его держит пояс bg (ниже). Отвергнуто: синее кольцо с подложкой bg в зазоре (кольцо видно, но синее на синем остаётся одним пятном с трёх метров); кольцо в цвете рамки текущего состояния (у каждого состояния свой фокус, а зелёный и розовый уже значат «подключено» и «ошибка»).',
            'Маскот: кольцо по форме визора (F4 focus), а не прямоугольник вокруг пса; визор и есть кнопка. У пульта нет hover, поэтому фокус маскота на TV берёт поведение hover F4 вместе с кольцом: рамка переливается brand-blue → gold → pink → green за 3s, пока фокус стоит на маскоте, а подпись даёт glitch-тень 0.3s в момент прихода фокуса. Перелив — единственное движение на Home в покое, поэтому глаз находит фокус сразу, даже когда кольцо мелкое для комнаты. Отвергнуто: glitch подписи по кругу (дёргающееся слово на экране, на который смотрят долго); одно кольцо толще 3 (кольцо по визору уже 3.75 dp, толще — и оно спорит с рамкой). На планшете (K36) фокуса нет, у клавиатуры только кольцо.',
            'Кольцо визора стоит в поясе bg (F4): зазор 2 между hairline и кольцом и полоса 2 снаружи закрашены bg поверх пса, кольцо в два тона, как фокус Windows. На подключённом псе тёмной темы живой арт — fg, а кольцо strong-muted — тон рядом (1.5:1), и без пояса светлое кольцо сливается со светлыми полосами арта: на палке фокус там выдавал только перелив рамки (17.11.2026). Арт остаётся fg и за кольцом не идёт (F4): он знак «подключено» на каждом экране, а не только под фокусом. Пояс тот же во всех состояниях и темах и на десктопе с клавиатурой; на TV кольцо 3, пояс 2 (2.5 dp). Отвергнуто (подробно в F4): маска арта под кольцом — живой слой тогда должен знать о фокусе; пояс только снаружи — во внутреннем зазоре остаются белые полосы; пояс только у подключённого в тёмной теме — два вида одного кольца; кольцо толще или другого цвета — светлое на светлом сливается при любой толщине, а фокус один цвет. Пояс только у маскота: кольцо F1 на строках, плитках и кнопках стоит на поверхности контейнера, не на арте в fg.',
            'Навигация: кольцо вокруг пункта, и пункт в фокусе называет себя (F5 focus). Кнопка и icon-btn: кольцо F1 как есть.',
            'Списки держат 8 между строками, каждый прокручиваемый блок отступает на 6, поэтому кольцо (2 + 3) никогда не срезается. Отвергнуто: кольцо по краю строки изнутри — оно прижимается к тексту; увеличение 1.05 при фокусе, как в Leanback, — строки разной ширины «дышат».',
          ],
        },
        {
          t: 'Навигация',
          items: [
            'Выбрано: таблетка F5 в колонке lead, по центру под логотипом и над маскотом — логотип, навигация и маскот стоят на одной оси. Main не отдаёт навигации ничего: полка начинается с верха, и на Home в покое (TV1, TV4, TV8) под головой видны Auto и два сервера целиком — было Auto и один, второй срезался. Навигация не уезжает со списком: она в другой колонке.',
            'В lead таблетка называет один пункт (F5 labelFollowsFocus): в покое — активный; пока D-pad в таблетке — тот, на котором фокус, с кольцом, а активный держит синюю заливку и значок. Так таблетка не шире одной подписи: 164 + подпись, самая длинная — «Настройки», около 230; lead 244 (было 200), main около 423. Две подписи сразу («Главная» и «Настройки») дали бы около 280.',
            'Таблетка ниже визора: F5 compact — 40 (50 dp), поле 4, пункт 32, значок 20, подпись label-s (15 dp); визор маскота D 140 — 59 (74 dp). Навигация не должна перевешивать главное действие, а таблетка 56 была выше визора. Высота, что она отдала, вернулась маскоту: D 140 (было 128). Отвергнуто: таблетка 44 с полем 6 — кольцо пункта всё равно ложится на её край, а она выше; пункт 28 со значком 16 — с трёх метров мелко.',
            'D-pad: с маскота ↑ — на таблетку (активный пункт), ↓ с таблетки — на маскота; ←→ по пунктам; → с последнего пункта — на полку (открытая плитка); ↑ с полки — на таблетку, как раньше ↑ с полки вело на навигацию над ней; ← с первой плитки — на маскота. На Settings и Info ↑ с первого раздела или строки lead и с первой строки main — на таблетку. OK или ↓ — на страницу.',
            'Отвергнуто: (a) таблетка меньше на прежнем месте над main — пункт 40 и поле 8 часть F5, самая тесная таблетка 40 освобождает 16, а строке сервера нужно 56 (48 и 8 между строками): лишняя строка не встаёт, а логотип так и стоит не на оси маскота; таблетка над main, как было, — 72 высоты у списка; рейка, что раскрывается в подписи, — лишняя панель и скрим ради трёх пунктов; боковое меню Leanback — то же; три кнопки без подписей — с трёх метров значок без слова не читается.',
          ],
        },
        {
          t: 'Выход с экрана',
          items: [
            'Выбрано: кнопка назад в полосе экрана. Страницы (Home, Info, Settings) — вкладки навигации; всё, что открывается с них (способы добавить, связь, логи, Inspector, выбор языка и DNS, шаги диагностики), — экран, и его полоса держит места страницы: где на странице логотип — кнопка назад, F1 secondary с arrow_back и именем страницы, куда ведёт Back («Info», «Settings», «Home»), у левого края lead: под ней нет маскота, на чьей оси стоят логотип и навигация, и она начинает строку, как содержимое под ней; в начале main — заголовок экрана в display; справа — действия экрана (Send, Stop). Спускаясь на уровень, полоса меняет, что говорит, а не где: «где я» — заголовок, «как вверх» — слово на кнопке. Полоса не уезжает со списком: больше ничто не говорит, где ты.',
            'Пульт: экран открывается с фокусом на содержимом, не на кнопке назад; ↑ с верха содержимого — в полосу на кнопку назад, → по действиям. OK на ней — то же, что Back пульта (и так же спрашивает «Stop adding?» или «Discard the report?»). Своей Cancel у экранов связи нет: её место — кнопка назад, и когда на экране больше нечего выбрать, фокус стоит на ней (TV19, TV29, TV30). Имя — короткое имя страницы, влезает в lead 244, около 20 знаков кириллицы: копирайтер даёт короткую форму («Добавление» вместо «Добавить конфигурацию»).',
            'Отвергнуто: хлебные крошки, где фокус встаёт на каждую крошку, — глубина TV не больше трёх, каждая крошка — лишняя остановка D-pad по пути к содержимому, а «Settings › About › Diagnostics» не влезает по-немецки; навигация F5, оставленная на экранах, — она отвечает «какая вкладка», а не «куда вверх»: на Logs активным был бы Info, выход читался бы как переход по вкладке, и 56 высоты ушли бы у списка; одна icon-btn ← без слова — с трёх метров значок без подписи не читается (то же, что у навигации); подсказка «Back» внизу экрана — не фокусируется и говорит о кнопке пульта, которую человек и так не нашёл.',
          ],
        },
        {
          t: 'Back и пульт',
          items: [
            'Back — на один уровень вверх, всегда. На Home цепочка одна: из списка, столбца стран и головы — на полку (полоса разворачивается, фокус на открытой плитке, список снова с начала, TV8); с полки — на маскота; с маскота — диалог выхода. Навигация в эту цепочку не входит: она выбирает страницу, а не уровень Home; Back с неё — на маскота. На Settings и Info: из main — на раздел или строку в lead, оттуда — на навигацию, с неё — Home на маскота; с экрана — туда, откуда открыли, с фокусом на том, что открыло; кнопка назад в полосе экрана делает то же. С маскота на Home Back открывает F13 «Exit Glitch VPN?»: Cancel (фокус по умолчанию) и Exit; тело «The VPN stays on.», когда туннель поднят. Второй Back подряд — это Cancel.',
            'OK — основное действие. Play/Pause — Ping all открытой плитки; CH+ и CH− (⏩ ⏪) — следующая и предыдущая страна. Что делается со строкой часто, стоит в ней кнопками (★, пинг); остальное, что телефон делает со своим сервером и с провайдером, — в меню, которое открывает долгий OK на строке или плитке, а где у пульта есть клавиша Menu — и она (K33, «Опции и удаление»). Видимой ⋮ на TV нет. D-pad-порядок написан над каждым кадром.',
          ],
        },
        {
          t: 'Длинное имя (ревью человека 2026-11-19)',
          items: [
            'Имя, которое строка или плитка режет многоточием, бежит, пока на нём стоит D-pad: через 1 с после прихода фокуса текст едет влево со скоростью бегущей строки Android (TextView, 30 dp/с) до своего конца, стоит там 1.5 с, возвращается к началу за 300 мс на общей кривой, ждёт 1 с и бежит снова — пока фокус не ушёл. Ушёл фокус — имя сразу стоит в начале с многоточием. Пока имя бежит, многоточия нет: спрятанный край гаснет в заливку под ним на 12, с той стороны, где текст скрыт. Имя, что помещается, и строки не в фокусе не движутся: у них многоточие (TV59).',
            'Где: имя сервера в строке, имя плитки на полке, голова открытой плитки. Голова пишет имя в две строки и режет только после второй; тогда бежит её вторая строка — остаток имени одной строкой, — пока D-pad на голове (Update, Ping all), а первая стоит. Бежит одно имя на экране — то, под которым D-pad: плитка в фокусе бежит, голова под ней стоит. Полоса имён (TvShelfStrip) не бежит: фокуса у неё нет. Системные анимации выключены (Remove animations, масштаб длительности 0) — не бежит ничего: многоточие, как в покое.',
            'Отвергнуто: бег сразу с фокусом — D-pad проходит по строкам, и каждая дёргалась бы на пути; бег туда и обратно с той же скоростью — текст, едущий назад, не читается, а движения вдвое больше; кольцевой бег с зазором, как у TextView, — начало и конец имени на экране разом, имя читается как два; возврат прыжком — глаз теряет начало; перенос имени на вторую строку в фокусе — строка растёт и двигает список под D-pad; бег всех обрезанных имён в виде — экран бегущих строк.',
          ],
        },
      ]}
    />
  </Spec>
);

// ── K33: the specimens ──

// The main column's specimens stand on the page's bg, as on the TV, so the shelf's fades meet their own colour.
const tvMainCell = (label, node, width = TV_MAIN + 16, height) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, height, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative', overflow: 'hidden', background: 'var(--bg)', borderRadius: 8 }}>{node}</div></TvZoom>] });

XP.specs.K33 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['Home · части · TV']}
        labelWidth={150}
        align="start"
        rows={[
          { label: 'hero · connected', cells: [<TvZoom><div style={{ height: TV_BOX.height, display: 'flex' }}><TvHero state="connected" /></div></TvZoom>] },
          tvMainCell('полка · focus Glitch VPN', <TvShelf focus="Glitch VPN" />),
          tvMainCell('полка · 10 подписок, у начала', <TvShelf tiles={TV_MANY_TILES} />),
          tvMainCell('полка · 10 подписок, focus в середине', <TvShelf tiles={TV_MANY_TILES} focus="Mug VPN" />),
          tvMainCell('полка · 10 подписок, focus в конце', <TvShelf tiles={TV_MANY_TILES} focus="Northern Lights Secure Network" open="Northern Lights Secure Network" />),
          tvMainCell('полка · свёрнута в полосу (D-pad в списке)', <TvShelfStrip open="Glitch VPN" />),
          tvMainCell('голова · длинное имя', <TvPaneHead name="Northern Lights Secure Network" facts={<SubscriptionFacts used={8.1} limit={50} expires="30.11.2026" updated="Updated at 09:12" />} />),
          tvMainCell('голова · подписка', <TvPaneHead name="Glitch VPN" facts={<SubscriptionFacts />} />),
          tvMainCell('голова · Ping all идёт', <TvPaneHead name="Glitch VPN" facts={<SubscriptionFacts />} focus="ping" busy="ping" />),
          tvMainCell('свой сервер · долгий OK, меню у строки', <div style={{ position: 'relative', paddingTop: 128 }}><TvServerRow {...TV_OWN_SERVERS[1]} focus="menu" menu={<TvOptionsMenu items={TV_OWN_SERVER_OPTIONS} focus="Delete" up />} /></div>),
          tvMainCell('провайдер · долгий OK на плитке, меню под ней', <div style={{ height: 190 }}><TvShelf focus="SpeedyVPN" open="SpeedyVPN" menuAt="SpeedyVPN" menu={<TvOptionsMenu items={TV_PROVIDER_OPTIONS} focus="Details" left={0} />} /></div>),
          tvMainCell('строка · ★ контур и заливка', <><TvServerRow flag="nl" name="Amsterdam 3" protocol={{ transport: 'vless', network: 'xhttp' }} ping={112} focus="star" /><TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite focus="star" /></>),
          tvMainCell('Auto провайдера · закреплён, фокус', <TvAutoRow focused selected />),
          tvMainCell('страны развёрнуты · D-pad в столбце', <TvListArea countryFocus="Germany" inView="Germany"><TvServerList countries={TV_COUNTRIES.slice(1)} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('страны свёрнуты · D-pad в серверах', <TvListArea collapsed inView="Netherlands"><TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 2' }} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('список без фокуса · пинг у края, слот ★', <TvListArea inView="Germany"><TvServerList countries={TV_COUNTRIES.slice(1)} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('конец списка · последняя строка, затухания нет', <TvListArea collapsed inView="Türkiye" end><TvServerList countries={[TV_LAST_COUNTRY]} focus={{ row: 'Ankara 2' }} end /></TvListArea>, TV_MAIN + 16, 300),
        ]}
      />
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Home — одна страница',
          items: [
            'Слева hero: логотип и навигация (K32), маскот D 140 и под ним то, что он подключит или подключил: статус (слова K9, таймер зелёным при подключении), имя сервера в headline с флагом, провайдер (vpn_lock 12 перед ним, если сервер выбрал Auto, как пишет select-server-btn), трафик. В hero нажимается только маскот. Кнопки «Change» нет: выбор делается справа, на той же странице.',
            'Справа с верха безопасной зоны полка плиток и под ней открытая плитка: голова и её серверы — в покое Auto и два сервера целиком. Пустой половины нет: справа всегда список. Фокус при открытии — на маскоте; ↓ с маскота — на сервер в силе (выбранная строка открытой плитки), → — на полку.',
            'Отвергнуто: отдельный экран выбора — лишний клик и Back; бенто из плиток разного размера — у провайдеров нет картинок, и большая плитка ничего не добавляет к имени и пингу; плитки для серверов — ★ и пинг в плитке D-pad достаёт хуже, чем в строке, а 300 серверов плитками — это прокрутка в два измерения.',
          ],
        },
        {
          t: 'Плитки',
          items: [
            'Полка — провайдеры как категории канального приложения: Auto по всем провайдерам, Favourites, провайдеры по последнему использованию, в конце «+» (Add configuration, K34). Плитка 140 × 72, карточка: заливка surface, радиус 12; имя row-title, под ним мета K10 в цвете K4 и лучший пинг справа. Полка уходит за край экрана в затухание: срезанная плитка показывает, что есть ещё; под полкой бегунок (см. «Много подписок»).',
            'Плитка, на которой стоит D-pad, открывает свои серверы ниже сразу, без OK: полка — вкладки списка. ←→ по полке, ↓ — в список (на строку в силе, иначе на первую), OK = ↓. Состояния: покой surface; фокус surface2 и кольцо; открыта (фокус ушёл в её список) surface3; провайдер выбора в силе — check 16 в конце имени.',
            'Auto по всем провайдерам открывает одну строку Auto и под ней строку «N servers left out» (K10, раскрывается OK). Favourites — плоский список избранного всех провайдеров, второй строкой — провайдер, без столбца стран; у избранного есть Auto, как у провайдера, по его серверам: «Least ping across Favourites», закреплён под головой, как Auto провайдера (TV14; заменяет «без Auto — избранное не пул», просьба человека, 2026-11-17). Пока он выбран, у плитки Favourites — check, как у провайдера выбора в силе; так же, пока выбран сервер, выбранный в списке избранного: выбор помнит, откуда сделан, и check не переходит на плитку провайдера этого сервера (решение человека, 2026-11-17: подсвечивать то, что человек не выбирал, — плохой UX; flow S, шаг 22). Пустое избранное — одна строка «No favourites» body muted, без иллюстрации.',
          ],
        },
        {
          t: 'Много подписок (TV34, TV35)',
          items: [
            'Выбрано: одна полка полноразмерных плиток, сколько бы их ни было. За ключевой линией — полторы плитки от левого края — фокус стоит на месте, а ряд едет под ним: глаз не гоняется за кольцом, и с обеих сторон фокуса видна срезанная плитка; у концов ряд останавливается, и фокус доходит до края. Справа плитки уходят за безопасную зону до края экрана, слева срезанная плитка уходит в затухание. Под полкой бегунок — тонкий бегунок F2 на боку: 4, divider, на дорожке surface2 шириной колонки: длина полки и место вида в ней сразу, без слов и перевода. Рисуется, только когда полка длиннее колонки.',
            'Быстро: порядок по последнему использованию держит нужные впереди — провайдер выбора в силе третья плитка, давно не нужный — в конце. Удержание → прогоняет ряд автоповтором пульта, а серверы под полкой ждут, пока D-pad постоит 300 мс: проходимая плитка ничего не открывает и не грузит. Ряд помнит место: ушёл фокус в список или на маскота — полка стоит, где была (TV17).',
            'Длинное имя: на плитке — одна строка с многоточием (F7), а в фокусе оно бежит (K32, «Длинное имя»); целиком — в голове под полкой, до двух строк (около 26 знаков в строке рядом с кнопками), как заголовок контейнера; многоточие только за второй строкой (TV35).',
            'Отвергнуто: второй ряд плиток — у списка уходит 84 высоты (в покое под головой остались бы Auto и один сервер вместо двух), а ↓ с первого ряда попадает во второй, а не в серверы; мелкие плитки с одним именем — пропадает мета K10 («traffic ended», срок), которая и отличает плитку, длинному имени места меньше, а 4 видимых вместо 3 при десяти подписках ничего не решают; плитка «More» — редкий провайдер прячется за экраном и Back, хотя порядок по использованию и так держит частых впереди;  счётчик «4 of 10» — слова и цифры, которые надо прочесть и перевести, бегунок говорит то же сразу.',
          ],
        },
        {
          t: 'Голова, строка, избранное и пинг',
          items: [
            'Голова открытой плитки — две строки. Первая: имя в title и справа «Update» и «Ping all», F1 secondary с подписью. Вторая — подписка одной строкой, факты слотами через 24 без разделителей: шкала K4 с цифрами, «Expires: …», «Updated at …». Она не переносится: что не влезло — уходит с конца. У Auto — «Update all», у Favourites — только «Ping all».',
            'Строка сервера — строка K11 48: флаг, имя над протоколом K8, две F1 ghost icon-btn — ★ избранное и pulse — пинг этого сервера (B-0471, B-0472) — и пинг в конце строки, у правого края списка (B-0565, правило «Список без фокуса»). В покое их слоты пусты, только у избранного стоит ★ fg; строка под D-pad показывает обе кнопки в fg. Значок ★ и есть состояние: не избранный — контурная star_outline, избранный — залитая star; цвет его не несёт. → со строки — на ★, ещё → — на пинг; OK на строке выбирает сервер (при поднятом туннеле — переподключает), OK на ★ — в избранное и обратно, сразу, без тоста; OK на пинге — лоадер в кнопке, число в слоте пинга обновится.',
            'Контур и заливка, а не цвет: с трёх метров «тот же star в muted-fg» не отличить от неактивной кнопки, а контур против заливки читается и без цвета (решение человека; глиф star_outline в шрифте рядом со star). OK на ★ меняет контур на заливку и обратно, сразу.',
          ],
        },
        {
          t: 'Список без фокуса и конец списка (B-0565, B-0564; ревью человека 2026-11-24)',
          items: [
            'Было: когда D-pad уходил из серверов (на маскота, навигацию, полку, голову, Auto или страну), столбец стран разворачивался и строки сужались слева, а справа у каждой строки стояли пустые слоты двух кнопок, ★ и пинга, — 72 пустых у края списка, под Auto и Ping all, читалось как дыра, будто список обрезан (человек: «в списке серверов видна дыра с правого края»).',
            'Выбрано: на TV пинг стоит в конце строки, у правого края, в любом состоянии, а кнопки ★ и пинг — перед ним; пинги строк, пинг Auto и правый край Ping all в голове — одна линия, и у края никогда ничего не пустует. Пока список держит D-pad (строка, её ★ или пинг, открытое меню строки), у каждой строки оба слота кнопок: ★ стоят одной колонкой, пока D-pad идёт по строкам, у строки в фокусе обе кнопки. Пока не держит — слот кнопки пинга уходит, остаётся слот ★ (залитая ★ у избранного), ширину берут имена (TV73, TV74).',
            'Перестройка одна на весь список, вместе со сворачиванием столбца стран и на его кривой (200ms; при reduced motion — скачком), и пинги в ней не двигаются: движется только левая часть строки и ★ избранного, на ширину слота. Столбец стран, как и был, развёрнут без фокуса в серверах — страны в покое читаются по именам. Планшет (K36) не меняется: его кнопки стоят всегда, пустого слота нет, и пинг остаётся перед ними.',
            'Отвергнуто: прежний порядок «пинг, ★, кнопка пинга» с одним слотом ★ в покое — у не-избранных строк у края всё равно пусто 36, та же дыра, только меньше; кнопки только у строки в фокусе, без слотов у остальных — пинг строки в фокусе прыгал бы на ширину кнопок при каждом шаге D-pad; столбец стран не разворачивать, когда фокус уходит, — дыру справа это не закрывает, а страны в покое теряют имена; порядок «★, пинг, кнопка пинга» — кнопка пинга оторвана от числа, которое обновляет.',
            'Конец списка: нижнее затухание говорит, что ниже ещё строки, поэтому стоит, только пока они есть, и гаснет (opacity 150ms, как скрим F14; при reduced motion — сразу), когда последняя строка входит в вид, и возвращается, когда список уходит от конца. Выше конца список держит строку в фокусе на 36 над затуханием; в конце последняя строка стоит на нижнем крае области, под ней FOCUS_ROOM, кольцо целое (TV75). Так же у списка, который помещается целиком: затухания нет.',
            'Отвергнуто для конца: пустое место высотой затухания после последней строки, в которое список доезжает, — затухание легло бы на пустоту и говорило бы «ниже ещё», где ничего нет, а конец каждого списка терял бы строку; затухание короче у конца — строка в фокусе всё равно под пеленой.',
          ],
        },
        {
          t: 'Длинный список, выбрано и подключено',
          items: [
            'Подписка из сотен серверов разбита по странам; страны и серверы — по лучшему пингу. Слева от серверов столбец стран: флаг и имя — читается с дивана (коды ISO — нет). ↑↓ по столбцу сразу листают список к стране, → входит в неё на первом сервере, ← из списка — на страну в виде. Страна в виде — surface3, её имя fg; остальные strong-muted. В самом списке у страны тихая голова (overline и число), не фокусируется; голова страны в виде держится у верха списка, пока её строки едут под ней. CH± — следующая страна. Провайдер в одной стране — без столбца.',
            'Auto провайдера (ревью человека: «Auto по всему провайдеру пропал»). Выбрано: строка Auto закреплена под головой поперёк всей ширины — над столбцом стран и над серверами — и не листается со списком; подпись называет пул: «Least ping across Glitch VPN», как в K11. Какая бы страна ни была в виде, Auto всего провайдера — первая строка под головой, и выбор в силе (Auto) виден и в глубине списка. D-pad: ↓ с головы — Auto; ↓ с Auto — строка списка в виде; ↑ с первой страны столбца и с первой строки списка — Auto; ↑ с Auto — голова. Auto по стране не делается: такого пула в модели нет (K10–K12 — один Auto на провайдера), лучший сервер страны и так её первая строка (список по пингу), а Auto в каждой стране — лишняя остановка D-pad на страну и пул на каждую страну в ядре. Отвергнуто: Auto первой строкой списка, как было, — у верха он стоит рядом с первой страной столбца и читается как её Auto, а со страной в виде уезжает вверх и пропадает; Auto первым пунктом столбца стран («все страны») — столбец листает, а Auto выбирает, один столбец стал бы делать два разных дела, и в свёрнутом столбце это был бы ещё один значок без имени; Auto только над колонкой серверов — снова встаёт рядом с первой страной.',
            'Столбец сворачивается (ревью человека). Пока D-pad в серверах (строка, её ★ или пинг), столбец стран складывается до флагов: 40 вместо 148, строки серверов берут отданную ширину (имена и протокол не режутся). Флаги стоят на своих местах, имена гаснут: ширина 200 мс на общей кривой, имена opacity 100 мс; при reduced motion ширина прыгает, имена — crossfade 150 мс. Какой флаг какая страна: страна в виде остаётся под surface3 и у верха списка её голова («NETHERLANDS 38») — флаг и имя стоят рядом; на остальные флаги сначала ← — столбец разворачивается с кольцом на стране в виде (TV12). Развёрнут столбец всё остальное время: D-pad в столбце, на голове, на Auto, на полке, на маскоте (TV8, TV12, TV15, TV16). Отвергнуто: столбец пропадает целиком — в глубине списка не видно, где ты и что слева есть куда вернуться; коды стран («NL») в свёрнутом — с дивана не читаются (см. выше); развёрнутый столбец поверх строк, как боковое меню Leanback, — он закрыл бы флаги и имена серверов ровно тогда, когда ↑↓ по странам листает список и на него смотрят. Планшет (K36) не сворачивает: у пальца нет фокуса, а столбец, сужающийся под прокруткой, уводил бы страны из-под следующего тапа; закреплённый Auto провайдера у планшета тот же (TB3).',
            'Ping all (и Play/Pause) меряет все серверы плитки: лоадер в кнопке, у ещё не измеренных — лоадер в слоте пинга. Список не пересортировывается ни во время, ни после: строка под фокусом не уезжает. Update — лоадер в кнопке, «Updating…» ввторой строке головы; ошибка — постоянное предупреждение F5 под головой, фокус остаётся на Update: в ошибке нечего нажать, и тост без действия ушёл бы, пока человек ищет его глазами. Тост с действием на TV забирает фокус и стоит до OK или Back (K35, TV44). Пустой провайдер — пустое состояние K3 без своей кнопки: Update уже в голове и держит фокус.',
            'Где я в длинном списке. Выбрано: полка не исчезает, а сворачивается в полосу имён (TvShelfStrip): 32, вкладка — имя плитки (у Auto и Favourites их значок), открытая — surface3 и fg, остальные — surface и strong-muted; полоса уходит к краю экрана в затухание, как полка. Глубоко в списке видно, какая плитка открыта и среди каких, и что вверху есть куда вернуться. Своего фокуса у полосы нет: ↑ с головы на неё попадает, и она разворачивается в полку с кольцом на открытой плитке (TV8); Back из любого места списка делает то же. Цена — одна строка в глубине списка: под полосой закреплённый Auto и три сервера вместо четырёх; в покое (полка развёрнута) ничего не меняется (TV9, TV12, TV14, TV15, TV16).',
            'Отвергнуто: компактная липкая голова с «‹ Glitch VPN», на которую встаёт фокус, — голова и так стоит над списком и пишет имя целиком, а кнопка «к полке» — лишняя остановка D-pad между списком и полкой и говорит только «вверх», не «среди чего»; полка, что уезжает целиком (как было), — человек в глубине списка не видит, откуда пришёл, и читает состояние Home как отдельный экран без выхода; полка во весь рост всегда — ещё 52 высоты, то есть строка, и в глубине списка; подпись «↑ Providers» внизу — не фокусируется и говорит о кнопке пульта.',
            'Три знака: кольцо — фокус; surface3 — выбор, который запустится (как выбранная строка везде; check — только на плитке, откуда он выбран: его провайдера или Favourites); зелёная точка и «Connected» на месте второй строки — узел, через который идёт туннель (его протокол — в Info). Под Auto выбран Auto, подключён Amsterdam 1 — видны оба.',
          ],
        },
        {
          t: 'Опции и удаление (ревью человека 2026-11-19: «на TV нельзя удалить сервер»; второй круг — 2026-11-19)',
          items: [
            'Вход — долгий OK (ревью человека). Свой сервер: долгий OK на строке, а где у пульта есть клавиша Menu — и она, открывает меню F18 у строки, как долгое нажатие на телефоне: под ней, правый край на её кнопках, а где экран кончается раньше — над ней (TV50, TV51). Строка остаётся поднятой (surface2, её кнопки видны) без кольца: кольцо ушло в меню. Провайдер: долгий OK на его плитке открывает меню под плиткой, левым краем на ней, поверх головы и списка (TV55); плитка поднята так же, без кольца. ↑↓ по пунктам, пункт под D-pad — surface3 и кольцо, OK выбирает, Back закрывает, кольцо возвращается на строку или плитку. Видимой ⋮ на TV нет: ни в строке, ни у Auto, ни в голове открытой плитки. У сервера провайдера, у Auto и у плиток Auto, Favourites, My own servers и «+» долгий OK не открывает ничего: со строкой всё делается её кнопками, а группу не удаляют и не переименовывают. Планшет (K36) ⋮ в голове оставляет: у пальца нет фокуса, который бы её заменил.',
            'Что в меню. Свой сервер: Rename (оверлей набора K34 с именем), Share (экран под Home: код K29 для камеры телефона и ссылка целиком, без Copy и Share — их на TV некуда деть, фокус на кнопке назад, TV58), Delete. Провайдер: Details (детали подписки экраном под Home, TV63–TV65, ниже) и Delete. Подписку не переименовывают: её имя — имя провайдера (B-0204). Account и Support не переносятся: они открывают браузер, а его на TV нет. Delete последним, danger-fg. «Add to favourites» и «Check ping» словами, как в меню телефона, не повторяются: их кнопки стоят в той же строке.',
            'Удаление. Delete открывает F13 со словами приложения: «Delete server?» и имя в scope (TV52); «Delete provider?», «Its servers and routing group are deleted too.» и имя (TV56). Фокус на Cancel, как в TV7; Cancel и Back закрывают диалог, кольцо возвращается на строку или плитку. Delete удаляет сразу и без тоста, сервер так же, как провайдер: подтверждение с Cancel в фокусе уже есть, а тост с Undo на TV взял бы фокус и стоил бы лишний Back после каждого удаления (решение человека 2026-11-19).',
            'Куда встаёт фокус — сразу, как диалог закрылся. После сервера — на строку, вставшую на его место, то есть следующую (TV53); удалён последний в списке — на строку над ним; последний в своей стране — на первую строку следующей страны. Удалён последний свой сервер — плитка My own servers уходит с полки, фокус на плитку, вставшую на её место. После провайдера — его плитка уходит, фокус на ту, что встала на её место, её серверы уже под полкой (TV57); удалена последняя перед «+» — на предыдущую, не на «+». Ушла последняя конфигурация — пустой Home (K3) с Add configuration в фокусе (TV54, тот же Home, что TV6). Удалён провайдер выбора в силе — выбор, до которого больше не дотянуться, сбрасывается, как на телефоне и десктопе.',
            'Отвергнуто: видимая ⋮ в строке своего сервера, у Auto и в голове открытой плитки (первый рисунок) — человек: на Android TV опции открывает долгий OK, это соглашение платформы, а ⋮ — ещё одна остановка D-pad в каждой строке; меню провайдера у головы — голову D-pad достаёт только на Update и Ping all, долгий OK на них значил бы другое, а плитка и есть провайдер; тост «Server deleted» с Undo, державший фокус (первый рисунок), — человек: подтверждения достаточно; Rename провайдера (первый рисунок) — B-0204; кнопка «удалить» третьей в строке — разрушительное в одном нажатии от пинга, а Rename и Share всё равно нужен вход; режим Edit списка с × на строках — лишнее состояние ради редкого действия; боковая панель опций, как в Google TV, — два-три пункта не стоят контейнера, а F18 и есть меню опций на каждой оболочке.',
          ],
        },
        {
          t: 'Детали подписки (B-0469, 2026-11-23)',
          items: [
            'Вход — Details в меню плитки провайдера (долгий OK, TV55). Экран под Home (K32): «Home» в полосе, заголовок — имя провайдера, как у текста лицензии (TV41: имя того, что открыто); Back и «Home» возвращают кольцо на плитку. Содержимое — AS12: подписка, обновления, профиль маршрутизации, DNS; те же строки-значения F19 и те же слова.',
            'Две колонки. В lead — что это за подписка, коротко и всегда на виду: адрес под маской и число серверов; D-pad туда не ходит. В main — сначала то, что действует, потому что экран TV открывается с D-pad наверху: UPDATES — «Update» (F1 secondary со словом, K32; лоадер в кнопке; ошибка — предупреждение TV16 под блоком, фокус остаётся на кнопке, TV65) и Interval (сегменты K14, ←→ выбирают сразу, как на телефоне). Под ними ROUTING PROFILE и DNS: их только читают, а адреса переносятся по токенам и не режутся, так что их длина — провайдерская и на один экран не помещается. Поэтому каждый из двух блоков — одна остановка D-pad для чтения: заливка hover и кольцо снаружи блока, колонка прокручивается, чтобы держать его целиком (TV64), OK ничего не делает — как блок текста лицензии (TV41).',
            'Адрес подписки — под маской, без показа и без копирования: TV — экран через всю комнату, а адрес — ключ к подписке; копировать на TV некуда. CONNECTION (TLS fingerprint провайдера) на TV не переносится: на TV TLS fingerprint — только общая настройка, строка Settings › Connection (K35, TV42, экран выбора TV66), без выбора по провайдеру (решение человека 2026-11-23); выбранный для провайдера на телефоне на TV не переходит.',
            'Отвергнуто: одна колонка в main в порядке телефона (Subscription, Updates, …) — экран открывался бы с фокусом посреди страницы, а пустая lead осталась бы под кнопкой назад; всё на одном экране без прокрутки — пять разделов строк-значений при ×1.25 выше безопасной зоны уже с короткими адресами, а длинный адрес гео-файла (выпуск на GitHub) — две-три строки; каждая строка-значение — своя остановка (как About в настройках Android TV) — девять нажатий там, где хватает двух; без остановок, прокрутка «вслепую» — фокус на экране пропал бы (K32: один фокус, всегда виден); кнопка показа адреса — показать ключ на экране, который видят все в комнате, ради чего — на TV его некуда вписать.',
          ],
        },
      ]}
    />
  </Spec>
);

// ── K34: the device link ──

// One mechanism in both directions: the TV, which has no camera, shows the code; the other device's Glitch VPN — a
// phone's or a computer's — takes the address and the code typed in, and a phone also reads the QR with its camera. Then the config travels to the
// TV (Receive from another device) or the report, the logs or the connections travel from it (Send to another device).
const TV_LINK = { address: '192.168.1.24:41873', code: 'K7Q-M2X' };

// The code: K29's QR at 200 (250 dp on the TV, read across a room) carrying a `glitchvpn://link/…` link — the
// direction, the address, the port and the code — and 8 under it what the phone does with it, «Scan with your
// phone's camera» (body strong-muted); under that, for a device that types them, the address and the code in code
// 14/20, each after its label-s muted-fg label on a line of its own, centred under the QR. The typing device's step is
// the screen's own line at the left (TvLinkText), «In Glitch VPN on the other device, choose …»: a phone types the
// address and the code too, so the line does not say «on a computer». `left` is the time the listener stays open, under them.
const TV_SCAN_WITH_PHONE = "Scan with your phone's camera";

const TV_PEER_LINE = { ...T.body, color: 'var(--strong-muted)', textAlign: 'center', textWrap: 'balance', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: 3, overflow: 'hidden', overflowWrap: 'anywhere', maxWidth: '100%' };

// `peer` is the phone or the computer that has proved the code and is being served (B-0553): the listener pauses
// its lifetime while it serves, so the countdown would jump back to a fresh 2:00 at the very moment the TV is busy.
// In the QR's 200 square stands who the TV is receiving from or sending to: a `surface` card, radius 12, as TV22's
// card stands in the same place, with the F1 loader and, 12 under it, «Receiving from <name>» or «Sending to <name>»
// in body strong-muted, centred and balanced, as K38's receiving state on the phone. The name wraps and is cut with
// an ellipsis only after the third line. The line under the QR and the address and code stay where they stand, at
// 0.4: the code is spent — the listener takes one connection at a time. The countdown's line keeps its height with
// nothing in it. So nothing in the column moves, and the one live thing on the screen is the card. `sending` picks
// the verb. A peer that sends no name (`peer` empty) reads «another device» in the name's place: «Receiving from
// another device», «Sending to another device».
const TV_PEER_UNNAMED = 'another device';

function TvLinkPeer({ peer, sending = false }) {
  const name = peer || TV_PEER_UNNAMED;
  return (
    <div style={{ width: 200, height: 200, boxSizing: 'border-box', padding: 16, borderRadius: 12, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12 }}>
      <Loader />
      <span style={TV_PEER_LINE}>{sending ? `Sending to ${name}` : `Receiving from ${name}`}</span>
    </div>
  );
}

function TvLinkCode({ left = '1:42', link = TV_LINK, peer = null, sending = false }) {
  const serving = peer !== null;
  const spent = serving ? { opacity: 0.4 } : null;
  return (
    <div style={{ width: 232, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
        {serving ? (
          <TvLinkPeer peer={peer} sending={sending} />
        ) : (
          <div style={{ zoom: 200 / 240 }}>
            <QrCode seed={41} />
          </div>
        )}
        <span style={{ ...T.body, color: 'var(--strong-muted)', textAlign: 'center', ...spent }}>{TV_SCAN_WITH_PHONE}</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'auto auto', columnGap: 12, rowGap: 4, alignItems: 'baseline', ...spent }}>
        {[['Address', link.address], ['Code', link.code]].map(([label, value]) => (
          <React.Fragment key={label}>
            <span style={{ ...T.labelS, color: 'var(--muted-fg)', textAlign: 'right' }}>{label}</span>
            <span style={{ ...T.code, color: 'var(--fg)', whiteSpace: 'nowrap' }}>{value}</span>
          </React.Fragment>
        ))}
      </div>
      <span style={{ ...T.codeS, color: 'var(--muted-fg)', visibility: peer ? 'hidden' : 'visible' }}>{`Closes in ${left}`}</span>
    </div>
  );
}

// The TV has no address on its Wi-Fi or Ethernet, so the code has nothing to listen on (B-0551): the reason names the
// one thing the person can fix, and the hint says how.
const TV_NO_NETWORK = { glyph: 'wifi_off', reason: 'No network connection', hint: 'Connect the TV to Wi-Fi or Ethernet' };

// The code once it has closed, or when it could not open: no QR, the glyph and the reason in its place, `hint` in
// body muted-fg 4 under the reason, and one button for a new code, which holds the focus. Closed — the time ran out,
// or three wrong codes were tried (`timer_off`, «Code expired»); could not open — `TV_NO_NETWORK`. New code tries
// again; nothing listens until it is pressed (K34: the listener opens only on the person's action).
function TvLinkClosed({ glyph = 'timer_off', reason = 'Code expired', hint = null }) {
  return (
    <div style={{ width: 232, height: 300, flexShrink: 0, boxSizing: 'border-box', padding: '0 16px', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 12, borderRadius: 12, background: 'var(--surface)' }}>
      <Icon name={glyph} size={32} color="var(--muted-fg)" />
      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, textAlign: 'center' }}>
        <span style={{ ...T.body, color: 'var(--strong-muted)' }}>{reason}</span>
        {hint && <span style={{ ...T.body, color: 'var(--muted-fg)', textWrap: 'balance' }}>{hint}</span>}
      </div>
      <div style={{ marginTop: 12 }}>
        <BtnSecondary label="New code" icon="reset" state="focus" />
      </div>
    </div>
  );
}

// The left of a link screen: what goes where, in a few lines, then what the user can still change (the Hide app
// names row for logs). The band's way up closes the link, as Back does.
function TvLinkText({ lines, what, children }) {
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>
      {what}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {lines.map((l, i) => (
          <span key={i} style={i === 0 ? { ...T.title, color: 'var(--fg)', textWrap: 'balance' } : { ...T.body, color: 'var(--muted-fg)' }}>{l}</span>
        ))}
      </div>
      {children}
    </div>
  );
}

// What leaves the TV, as a card: an icon, the name in label and its size and facts in body-s muted-fg.
function TvPayload({ icon, name, facts }) {
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 12, padding: 16, borderRadius: 12, background: 'var(--surface)' }}>
      <span style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name={icon} size={24} />
      </span>
      <span style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        <span style={T.label}>{name}</span>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{facts}</span>
      </span>
    </div>
  );
}

// The ways to add a config on a box with no keyboard: rows of an F19 group, each label naming its way whole, so no
// row needs a description. Receive from phone or computer is first: it is the quickest.
const TV_ADD_WAYS = [
  { id: 'phone', icon: 'smartphone', label: 'Receive from phone or computer' },
  { id: 'file', icon: 'hard_drive', label: 'Import from file' },
  { id: 'type', icon: 'edit_note', label: 'Type a link' },
];

// `failed` is the message of a way that did not work, on its own row as the row's second line in danger-fg: a picked
// file that does not read («This file could not be read», a draft). The focus comes back to that row, so the message
// stands where the D-pad is; the next OK on the row, or another way, clears it.
const TV_FILE_UNREADABLE = 'This file could not be read';

function TvAddWays({ focus = 'phone', failed = null }) {
  return (
    <TvGroup>
      {TV_ADD_WAYS.map((w) => (
        <TvFocusRow key={w.id} on={focus === w.id}>
          <SettingsGroupRow density="desktop" icon={w.icon} label={w.label} trail="link" description={failed && failed.way === w.id ? failed.message : undefined} tone="var(--danger-fg)" />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

// The system keyboard over the lower half of the screen. It is Android TV's own (Gboard or a D-pad keyboard), a
// system surface that the pages do not draw: this is its place, nothing more. Its height is the canvas's half, so
// what types above it — the typing overlay's panel — keeps the upper half.
const TV_KEYBOARD = TV_CANVAS.height / TV_SCALE / 2;

function TvSystemKeyboard() {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TV_KEYBOARD, background: 'var(--surface2)', borderTop: '1px solid var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', ...SPEC_CAPTION }}>
      системная клавиатура Android TV, нижняя половина экрана
    </div>
  );
}

// ── K34: the typing overlay ──

// A text field on the TV is typed in an overlay, never in its row: OK on the row dims the screen with the `overlay`
// scrim and stands the field with its label over the system keyboard. The panel is F13's card — surface, a border
// ring, radius 16, padding 24, no shadow — 560 wide (700 dp), so an address of about 55 characters stands on one
// line; a link or a config (TV20) takes the safe area's width, about 70 a line. Its title is the field's label
// (title role), 12 above the F2 config field with its caret and its own message line.
// The panel stands on the keyboard, its bottom 16 above the keyboard's top, and grows upward by the field's 20
// lines up to the safe area's top, never past it; there the field gives way and scrolls inside, as the config
// editor at its container's limit, showing its end, where the caret is.
// Two Backs: the first hides the keyboard only (the system's IME takes it); the panel stays with what was typed
// and, 12 under the field, F13's pair Cancel and Save, which the D-pad reaches, the focus on Save. The panel keeps
// its top: the row of buttons takes the place the keyboard left. OK on the field brings the keyboard back; a
// second Back, or Cancel, closes the overlay and the stored value stays as it was. The keyboard's Done and Save
// write alike.
const TV_TYPING_WIDTH = 560;
const TV_TYPING_WIDE = TV_BOX.width;
const TV_TYPING_KEYBOARD_GAP = 16;

// The panel alone. `state` is the F2 field's: focused while typing (a value, or empty with the placeholder), filled
// once the keyboard is hidden, error after Done or Save met a value that does not read. `keyboard` false draws the
// panel the first Back leaves, with Cancel and Save; `focus` names the button the D-pad holds there.
function TvTypingPanel({ label, value, state = 'focused', message, placeholder, width = TV_TYPING_WIDTH, keyboard = true, focus = 'save', style }) {
  const panel = React.useRef(null);
  // Once the field scrolls inside, it shows its end, where the caret stands.
  React.useLayoutEffect(() => {
    const show = () => {
      const scroller = panel.current && panel.current.querySelector('[data-ctl="field"] > div');
      if (scroller) scroller.scrollTop = scroller.scrollHeight;
    };
    show();
    const timer = setTimeout(show, 200);
    return () => clearTimeout(timer);
  });
  return (
    <div ref={panel} style={{ width, maxWidth: '100%', minHeight: 0, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 'var(--round-dialog)', padding: 24, display: 'flex', flexDirection: 'column', gap: 12, ...style }}>
      <span style={{ ...T.title, color: 'var(--fg)', flexShrink: 0 }}>{label}</span>
      <Field type="config" editor state={state} value={value} placeholder={placeholder ?? ''} message={message} />
      {!keyboard && (
        <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12, flexShrink: 0 }}>
          <BtnSecondary label="Cancel" block state={focus === 'cancel' ? 'focus' : 'calm'} />
          <BtnPrimary label="Save" block state={focus === 'save' ? 'focus' : 'calm'} />
        </div>
      )}
    </div>
  );
}

// The overlay over a whole frame (TvStage's `overlay`, the canvas at TV_SCALE): the scrim, the panel standing on the
// keyboard, the keyboard over the lower half. Without the keyboard the panel's bottom moves down by the buttons' row,
// so its top stays where it was; the screen under the scrim shows where the keyboard stood.
const TV_TYPING_BUTTONS = 12 + 32;

function TvTypingOverlay({ keyboard = true, wide = false, ...panel }) {
  const height = TV_CANVAS.height / TV_SCALE;
  const top = TV_SAFE.y / TV_SCALE;
  const bottom = height - TV_KEYBOARD - TV_TYPING_KEYBOARD_GAP + (keyboard ? 0 : TV_TYPING_BUTTONS);
  return (
    <>
      <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
      <div style={{ position: 'absolute', left: 0, right: 0, top, height: bottom - top, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'flex-end' }}>
        <TvTypingPanel width={wide ? TV_TYPING_WIDE : TV_TYPING_WIDTH} keyboard={keyboard} style={{ maxHeight: '100%' }} {...panel} />
      </div>
      {keyboard && <TvSystemKeyboard />}
    </>
  );
}

// The overlay's samples: a check address being typed over the stored one (TV45, TV48), an own DNS server not typed
// yet (TV46), one Done refused (TV47), and a link to add (TV20) — a made-up vless link, long enough to wrap.
const TV_TYPING_ADDRESS = 'https://connectivitycheck.gstatic.com/gen';
const TV_CHECK_ADDRESS_LABEL = 'Check addresses';
const TV_DNS_LABEL = 'DNS server';
const TV_LINK_LABEL = 'Config or subscription link';

const TV_TYPED =
  'vless://3f1c9a2e-7b4d-4e8a-9c61-5d2f0b7a8e13@fra1.spellbox.io:443?type=xhttp&security=reality&sni=www.microsoft.com&fp=chrome&pbk=Zq7Kx2mW9rT4vB8nY3cL6pF1hD5sJ0gA2eU7iO4kM9w&sid=6ba85179e30d4fc2&path=%2Fapi%2Fv2&mode=auto#Amsterdam 1%20Frankfurt%201';

const tvLinkCell = (label, node, width = 560) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, display: 'flex', gap: 24 }}>{node}</div></TvZoom>] });

XP.specs.K34 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['связь с устройством · TV']}
        labelWidth={130}
        align="start"
        rows={[
          tvLinkCell('код · ждёт', <TvLinkCode />, 280),
          tvLinkCell('код · закрыт', <TvLinkClosed />, 280),
          tvLinkCell('код · нет сети', <TvLinkClosed {...TV_NO_NETWORK} />, 280),
          tvLinkCell('код · приём', <TvLinkCode peer="Pixel 8" />, 280),
          tvLinkCell('что уходит', <div style={{ width: 300 }}><TvPayload icon="support_agent" name="Diagnostics report" facts="28 of 30 servers answering" /></div>, 330),
          { label: 'способы добавить', cells: [<TvZoom width={420}><div style={{ padding: 8 }}><TvAddWays focus="phone" /></div></TvZoom>] },
        ]}
      />
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Одна связь в обе стороны',
          items: [
            'У TV нет клавиатуры, камеры, буфера обмена и цели Share, а у телефона и компьютера с Glitch VPN — есть. Связь одна (B-0473): TV показывает код, другое устройство его читает и подключается к TV по локальной сети. Дальше по ней идёт одно из двух: конфиг на TV («Receive from phone or computer», K7 шаг 2.2 на TV) или с TV — отчёт диагностики (About), логи или соединения Routing Inspector (кнопка «Send», экран «Send to another device»).',
            'Код — QR (K29, 200 → 250 dp, читается через комнату) для камеры телефона, в 8 под ним — «Scan with your phone\'s camera» (body strong-muted), ниже адрес и код из 6 знаков для устройства, которое их наберёт: компьютера или телефона. Шаг компьютера — строка экрана слева: «In Glitch VPN on the other device, choose Send to TV and enter the address and code» на приёме (TV19, TV22), «…choose Receive from TV and enter the address and code» на отправке (TV29, TV33), под ней «Same network on both devices». Ниже кода — сколько осталось: «Closes in 1:42». Своей Cancel нет: связь закрывает кнопка назад в полосе экрана (K32) — как Back; пока на экране выбирать нечего, фокус стоит на ней. Получил — сам идёт дальше: конфиг — к шагу 2.2 K7, отправка — к «Sent to …», фокус на кнопке назад.',
            'Время вышло или три неверных кода — код гаснет: на месте QR timer_off, причина и «New code» в фокусе. Новый код — новые порт и код.',
            'Нет сети (B-0551; TV69 на приёме, TV70 на отправке — так же на экранах отправки логов и соединений, TV33, TV36): у TV нет адреса на Wi-Fi или Ethernet, слушать не на чем. Та же карточка, что у погасшего кода, на месте QR: wifi_off, «No network connection» и в 4 под ней, body muted-fg, что сделать — «Connect the TV to Wi-Fi or Ethernet»; «New code» в фокусе пробует снова. Было: сразу «Connection closed», и человек не узнавал единственное, что может исправить. Глиф wifi_off. Отвергнуто: lan — он уже значит «TV not reached» на телефоне (AM28), две причины под одним знаком; public_off — читается «нет интернета», а связи нужна только локальная сеть; слушать самому, когда сеть вернётся, — слушатель открывается только по действию человека (ниже, безопасность); подсказка без причины или причина без подсказки — причина говорит, что не так, подсказка — что сделать, и на TV человек не всегда знает, где это.',
            'Пока обслуживается доказавший код (B-0553; TV71 на приёме, TV72 на отправке): слушатель на это время ставит свой срок на паузу, и «Closes in 1:42» прыгал обратно к «2:00», пока не наступят TV21 или TV30. Вместо этого квадрат QR (200) занимает карточка surface, радиус 12, — на том же месте, что карточка погасшего кода: лоадер F1 и в 12 под ним «Receiving from <name>» (deviceLink.receivingFrom) или «Sending to <name>» в body strong-muted, по центру, balance, как состояние приёма K38 на телефоне; имя переносится и режется многоточием только после третьей строки. Пир, не приславший имени, — «Receiving from another device» и «Sending to another device» (RU «Получение с другого устройства», «Отправка на другое устройство»; решение человека, 2026-11-24): на месте имени, той же строкой. Строка под QR, адрес и код стоят на своих местах при 0.4: код потрачен, слушатель берёт одно соединение за раз. Строка срока держит высоту пустой. Ничто в колонке не двигается, и единственное живое на экране — карточка; фокус остаётся на кнопке назад (OK — закрыть связь и бросить передачу). Отвергнуто: строка «Receiving from …» на месте срока — колонка и так доходит до низа безопасной зоны, а лоадер и имя в две строки ушли бы за неё; та же строка в одну строку — имя компьютера («DESKTOP-4F7K2QX») срезалось бы на половине; QR, приглушённый под карточкой, — модули сквозят сквозь текст; адрес телефона или компьютера под именем, как адрес TV в K38, — тот конец доказал код с этого самого экрана, кто он — решено кодом, а имя он называет сам; замёрзший срок — читается как сбой.',
          ],
        },
        {
          t: 'Безопасность (на проверку до кода)',
          items: [
            'Слушатель открывается только пока экран связи на виду и только по действию пользователя: случайный порт на адресе Wi-Fi или Ethernet TV (не 0.0.0.0 и не интерфейс туннеля: его 10.0.0.2 тоже частный), 2 минуты. Соединения принимаются по одному, на рукопожатие — около 10 с. В фоне ничего не слушает. Нет адреса первой стороны, облака, ретранслятора; нет mDNS-объявления (отвергнуто: оно сообщает всей сети, что на TV стоит VPN-клиент).',
            'Одно рукопожатие CPace (X25519) — и для QR, и для набранного кода. QR несёт ссылку glitchvpn://link/… — направление, адрес, порт и тот же код из 6 знаков (glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X), отдельного ключа нет; камера телефона открывает её в приложении, а путь link/ отличает её от ссылки конфига. Код перебирается только онлайн: три неверные попытки закрывают слушатель. Код живёт в памяти до закрытия, нигде не пишется. Связь живёт в приложении, не в ядре.',
            'Направление (конфиг сюда или отчёт отсюда) входит в рукопожатие, поэтому команд у связи нет. Длина проверяется по префиксу до чтения тела, по единому потолку приложения для данных. Входящий конфиг идёт в те же парсеры, что вставка, и пользователь видит его на TV (шаг 2.2 K7) до того, как что-то сохранено. Исходящее — уже очищенное: отчёт диагностики K28 (без ключей, UUID, адреса подписки, HWID), логи и соединения после RecordRedactor и «Hide app names» (K31). На том конце ничего не уходит дальше без действия пользователя.',
          ],
        },
        {
          t: 'Что нужно телефону и компьютеру (нарисовано: K38)',
          items: [
            'Телефон: «Send to TV» в добавлении конфига (камера F20 читает код TV, затем выбор: подписка или свой сервер, который уходит) и «Receive from TV» (та же камера; пришедший отчёт — в контейнере Save / Share K28, логи — в превью K31). Компьютер: те же два действия, но вместо камеры поля адреса и кода (F2), потому что TV не может прочесть код компьютера.',
            'Обе стороны показывают, с каким устройством связаны, и ничего не делают без подтверждения: принятое на телефоне сохраняется или отправляется только по Save или Share.',
            'Нарисовано в K38 (B-0473): Send to TV — шаг глубже добавления конфига, AS21–AS26, AP16, AM24–AM29; Receive from TV — Settings › About, DS6–DS8, DP4, DM6–DM9.',
          ],
        },
        {
          t: 'Способы добавить конфиг',
          items: [
            'TV18 открывается плиткой «+» в конце полки и единственной кнопкой пустого Home. Строки F19 без описаний — подпись сама называет способ: Receive from phone or computer (первая — самая быстрая; то же слово — заголовок экрана связи TV19, TV22), Import from file (системный выбор файла: память или USB, .txt со ссылкой, .json, .conf, YAML; без сети), Type a link (оверлей набора над TV18, поле F2 «Config or subscription link» в ширину безопасной зоны, многострочное, и системная клавиатура: TV20). Файл, что не прочёлся, — вторая строка Import from file в danger-fg (TV49). Инструкция на экране связи: под QR — «Scan with your phone\'s camera», слева — шаг набирающего устройства «In Glitch VPN on the other device, choose Send to TV and enter the address and code» (при отправке с TV — «…choose Receive from TV and enter the address and code») и под ним «Same network on both devices»; погасший код — «Code expired». Отвергнуто: шаг набирающего устройства под адресом и кодом — в колонке 232 он встаёт в четыре строки и сталкивает «Closes in» за низ безопасной зоны; оба шага слева, без строки под QR, — камера и QR тогда далеко от слов о них.',
            'Отвергнуто: страница по http с TV для браузера телефона — WebCrypto нет вне защищённого контекста, ключ шёл бы открыто; облачная очередь и «код на странице» — эндпойнт первой стороны; голосовой ввод — речь распознаёт сервис Google.',
          ],
        },
      ]}
    />
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['оверлей набора · TV, панель 560 (700 dp) на клавиатуре; ссылка — во всю безопасную зону']}
        labelWidth={130}
        align="start"
        rows={[
          { label: 'набор', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} /></div></TvZoom>] },
          { label: 'пусто', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_DNS_LABEL} value="" placeholder="1.1.1.1" message={DNS_FORMATS} /></div></TvZoom>] },
          { label: 'неверно · Done или Save', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel label={TV_CHECK_ADDRESS_LABEL} state="error" value={INVALID_CHECK_ADDRESS.url} message={INVALID_CHECK_ADDRESS.message} /></div></TvZoom>] },
          { label: 'первый Back · клавиатура спрятана', cells: [<TvZoom width={TV_TYPING_WIDTH + 16}><div style={{ padding: 8 }}><TvTypingPanel keyboard={false} state="filled" label={TV_CHECK_ADDRESS_LABEL} value={TV_TYPING_ADDRESS} /></div></TvZoom>] },
          { label: 'ссылка · строки', cells: [<TvZoom width={TV_TYPING_WIDE + 16}><div style={{ padding: 8 }}><TvTypingPanel width={TV_TYPING_WIDE} label={TV_LINK_LABEL} value={TV_TYPED} /></div></TvZoom>] },
        ]}
      />
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Оверлей набора (решение человека, 2026-11-19)',
          items: [
            'Текстовое поле на TV набирается в оверлее, а не в своей строке: OK на строке-поле гасит экран scrim overlay (как под F13) и ставит поле с его подписью над системной клавиатурой (TvSystemKeyboard, нижняя половина: её рисует система, не приложение). Так везде, где на TV есть ввод: адрес проверки в диагностике (TV45, TV48), свой DNS-сервер (TV46, TV47), ссылка или конфиг в добавлении (TV20).',
            'Панель — карточка F13: surface, кольцо border, радиус 16, padding 24, без тени. Ширина 560 (700 dp): адрес примерно до 55 знаков code 14 стоит одной строкой. Ссылка и конфиг (TV20) берут ширину безопасной зоны, 691 (864 dp), около 70 знаков в строке: это самое длинное, что набирают на TV, и чем шире строка, тем меньше строк над клавиатурой. Заголовок — подпись поля в роли title (секция «Check addresses», экран «DNS server», «Config or subscription link»); 12 под ним поле F2 config в фокусе (кольцо fg и кольцо фокуса K32, каретка) со своей строкой сообщения: у DNS это строка форматов K19.',
            'Панель стоит на клавиатуре: её низ — в 16 над верхом клавиатуры, и она растёт вверх строками поля по 20 (ссылка, вставленный конфиг переносятся по своим токенам, F2), до верха безопасной зоны и не дальше. Там поле уступает и прокручивается внутри, как редактор конфига у предела контейнера, с тонким бегунком, и показывает свой конец — там каретка (TV20). Так строка, которую набирают, стоит прямо над клавишами, а новая строка не сдвигает её. Было: панель по центру верхней половины — растущая панель росла бы в обе стороны, и строка с кареткой ехала бы с каждой новой строкой.',
            'Строка под оверлеем держит сохранённое значение до Done или Save: панель — черновик, а не само значение. Кольца на строке под scrim нет — фокус на экране один.',
          ],
        },
        {
          t: 'Пульт: Done, Back, Cancel и Save',
          items: [
            'Пока клавиатура на экране, D-pad у неё (её клавиши — системные). Где D-pad доходит до поля (клавиатура без своей сетки: приложение Google TV на телефоне, мост ImeBridge), ← и → двигают каретку на знак; ↑ и ↓ никуда не ведут. Done клавиатуры записывает значение и закрывает оверлей, как и прежде.',
            'Первый Back только прячет клавиатуру (его берёт IME Android TV), ничего не теряя: панель стоит с набранным, поле — в спокойном виде заполненного (кольцо strong-muted, без каретки), и 12 под ним две кнопки F13: Cancel (F1 secondary) слева и Save (F1 primary) справа, равной ширины, gap 12 (TV48). Фокус — на Save: человек набирал, чтобы сохранить, и OK сразу делает то, ради чего набирал. Верх панели стоит на месте: ряд кнопок встаёт туда, где была клавиатура, ничто выше не сдвигается.',
            'D-pad без клавиатуры: ← → между Cancel и Save; ↑ с кнопок — поле, OK на поле возвращает клавиатуру (снова TV45, кнопки уходят); ↓ с поля — Save. Save пишет, как Done. Cancel и второй Back закрывают оверлей без записи: сохранённое значение остаётся, каким было; для ссылки в TV20 набранное не хранится — до Add ничего не пишется (K7). Привычный Back, которым прячут клавиатуру, ничего не стирает, а отмена — явная.',
            'После закрытия фокус — на строке, к которой поле принадлежит, с кольцом K32. Done или Save на Custom применяет выбор и возвращает, как любой выбор TV39, на строку DNS server в Routing (с поднятым туннелем — тост TV44). Done или Save на ссылке, что читается, ведёт к шагу 2.2 K7 (TV21).',
            'Пусто и неверно — одинаково под Done и Save. Пусто: плейсхолдер поля в muted-fg (у ссылки его нет: заголовок уже называет поле), каретка, строка сообщения. Done или Save на пустом адресе проверки убирает строку, как сохранение в списке (фокус на следующую строку или «Add address»); на пустом Custom и на пустой ссылке — как Cancel. Неверно: оверлей не закрывается — кольцо danger, сообщение поля в его строке («Only http and https addresses are supported», «Not a DNS server address», «This link could not be read»); после Save клавиатура возвращается сама, и панель такая же, как после Done (TV47): следующее, что нужно, — исправить. Набор снимает ошибку (F2). Отвергнуто: фокус на Save после отказа (второй OK повторит отказ); фокус на поле без клавиатуры (лишний OK до набора).',
          ],
        },
        {
          t: 'Отвергнуто и TV20',
          items: [
            'Отвергнуто: набор в самой строке списка (так было) — клавиатура закрывает половину экрана, строка уходит под неё или прыгает, и человек не видит, что набирает; локальная веб-страница с QR для набора с телефона — второй слушатель в LAN рядом со связью K34, в открытом виде и со своей авторизацией (K34 уже отвергает http-страницу), а приложение Google TV на телефоне и так печатает в поле, где фокус TV; поле прямо на scrim, без карточки — за ним сквозят строки экрана, два слоя текста; кнопка Done в панели при клавиатуре — вторая остановка D-pad рядом с клавишей Done клавиатуры, которая делает то же; Back как отмена — набор с пульта дорог, и одно нажатие клавиши, которой привыкли прятать клавиатуру, стирало бы его; Back, что закрывает оверлей с набранным (было) — отменить набор было нечем.',
            'Без клавиатуры отвергнуто: панель по центру всего экрана — поле уехало бы вниз на 135 dp, глаз теряет его; Cancel и Save и при клавиатуре — D-pad у клавиатуры их не достаёт, а Done уже делает Save; фокус на Cancel — человек набирал не для того, чтобы отменить.',
            'TV20 (Type a link) — оверлей над TV18 (решение человека, 2026-11-19): «Type a link» на TV18 открывает его с подписью «Config or subscription link»; Done — TV21, Back — как везде: первый прячет клавиатуру, второй возвращает к TV18 на строку «Type a link». Экрана с одним полем больше нет: на уровень меньше, и набор на TV везде один.',
            'Файл, что не прочёлся (TV49), раньше открывал TV20 с сообщением вставки. Теперь фокус возвращается на строку Import from file, и сообщение — её вторая строка в danger-fg: «This file could not be read» (черновик для копирайтера). Сообщение стоит там, где D-pad, у способа, который не сработал, — как строка сообщения у поля. Следующий OK на строке или другой способ снимает его. Отвергнуто: предупреждение F5 под строками — оно жёлтое, а это ошибка, и стоит под списком, вдали от строки в фокусе; тост — уходит сам, пока человек ищет, что не так.',
          ],
        },
      ]}
    />
  </Spec>
);

// ── K35: Settings and Info for a remote ──

// Settings stand on the TV's grid: the sections in the lead column, the one under the D-pad in the main column as
// the F19 blocks every other shell draws. ↑↓ walk the sections and the main column follows at once; → goes into it,
// ← and Back come back. A row that opens a choice opens it as a screen (TvScreen, «Settings» as its way up) with the
// list in the main column; a pick applies and returns to the row.
const TV_SECTIONS = [
  { id: 'interface', icon: 'palette', label: 'Interface' },
  { id: 'connection', icon: 'globe', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'notifications', icon: 'notifications', label: 'Announcements' },
  { id: 'about', icon: 'info', label: 'About' },
];

// The sections: rows of 40 with a 16 icon and the label, 4 apart, no block — the shown one surface3, the one under the
// D-pad surface2 and the ring.
// At touch density (K36) the rows are the phone's 48, 8 apart, radius 12, and `sections` are the phone's own.
function TvSectionList({ active, focus = null, sections = TV_SECTIONS, density }) {
  const d = useDensity(density);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: d.section.gap, padding: FOCUS_ROOM, margin: -FOCUS_ROOM }}>
      {sections.map((s) => {
        const focused = focus === s.id;
        return (
          <div
            key={s.id}
            style={{
              height: d.section.row,
              boxSizing: 'border-box',
              padding: '0 12px',
              borderRadius: d.section.radius,
              display: 'flex',
              alignItems: 'center',
              gap: 12,
              background: focused ? 'var(--surface2)' : active === s.id ? SELECTED_ROW : 'transparent',
              color: focused || active === s.id ? 'var(--fg)' : 'var(--strong-muted)',
              ...(focused ? TV_FOCUS : null),
            }}
          >
            <Icon name={s.icon} size={16} />
            <span style={{ ...T.rowTitle }}>{s.label}</span>
          </div>
        );
      })}
    </div>
  );
}

function TvSettingsPage({ active = 'interface', focus = null, navFocus = null, children }) {
  return (
    <TvPage active="settings" navFocus={navFocus} lead={<TvSectionList active={active} focus={focus} />}>
      {children}
    </TvPage>
  );
}

// An F19 block whose rows a D-pad walks: the block lets the ring out (`TvGroup`), and the row with the D-pad on it
// takes the hover fill, rounded to the block's radius, and the ring outside it, over the block's edge or the line to
// the next row.
function TvGroup({ children }) {
  return <SettingsGroup style={{ overflow: 'visible' }}>{children}</SettingsGroup>;
}

function TvFocusRow({ on, children }) {
  return <div style={on ? { ...TV_FOCUS, borderRadius: 'var(--round-card)', overflow: 'hidden', position: 'relative', zIndex: 2 } : undefined}>{React.cloneElement(children, { state: on ? 'hover' : 'calm' })}</div>;
}

// A single choice a D-pad walks (a setting's own screen: the DNS server): K16's choice rows in one F19 block, the
// radio alone marking the one in force; the row under the D-pad takes the hover fill and the ring outside it.
function TvChoiceGroup({ options, selected, focus }) {
  return (
    <TvGroup>
      {options.map((o) => (
        <div key={o.id} style={o.id === focus ? { ...TV_FOCUS, borderRadius: 'var(--round-card)', background: 'var(--surface2)', position: 'relative', zIndex: 2 } : undefined}>
          <ChoiceRow grouped label={o.label} description={o.description} lead={o.lead} selected={o.id === selected} disabled={o.disabled} hint={o.hint} />
        </div>
      ))}
    </TvGroup>
  );
}

// The ring on one tab of a segmented control (K14), which clips its own segments: drawn over the control, on the
// tab's box, `index` tabs of `width` from its start.
function TvSegmentFocus({ index, width, height = 32, children }) {
  return (
    <div style={{ position: 'relative', display: 'inline-flex', alignSelf: 'flex-start' }}>
      {children}
      <span aria-hidden="true" style={{ position: 'absolute', top: 0, left: index * width, width, height, borderRadius: 8, ...TV_FOCUS }} />
    </div>
  );
}

function TvInterfaceBody({ focus = null }) {
  return (
    <TvGroup>
      <TvFocusRow on={focus === 'language'}>
        <LanguageRow density="desktop" value="English" />
      </TvFocusRow>
      <TvFocusRow on={focus === 'theme'}>
        <SettingsGroupRow density="desktop" icon="dark_mode" label="App theme" control={<ThemePicker selected="dark" />} />
      </TvFocusRow>
    </TvGroup>
  );
}

function TvRoutingBody({ focus = null, ads = true, apps = '3 apps' }) {
  return (
    <>
      <TvGroup>
        <TvFocusRow on={focus === 'mode'}>
          <SettingsGroupRow density="desktop" icon="route" label="Routing mode" control={<Segmented options={ROUTING_MODES} selected="proxy" itemWidth={112} />} />
        </TvFocusRow>
      </TvGroup>
      <Section title="Block">
        <div style={focus === 'ads' ? { ...TV_FOCUS, borderRadius: 8 } : undefined}>
          <SettingsGroup><PresetRow on={ads} /></SettingsGroup>
        </div>
      </Section>
      <TvGroup>
        <TvFocusRow on={focus === 'split'}>
          <SettingsGroupRow density="desktop" icon="category_search" label="Split tunneling" value={apps} trail="link" />
        </TvFocusRow>
        <TvFocusRow on={focus === 'dns'}>
          <SettingsGroupRow density="desktop" icon="dns" label="DNS server" value="Automatic" trail="link" />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// Split tunneling on the TV (K18 for a remote): a screen under Settings, from Routing's row. The lead holds what shapes
// the list and stays in view while it scrolls: «Hide system apps», the phone's F3 checkbox, on by default and not
// remembered — on, the list is what a person can launch from the TV's home (a Leanback launcher entry), preinstalled
// apps such as YouTube among them; off, every package — and under it the rule type, the list the ticked apps join,
// named as Standard's lists name them: «Bypass VPN» or «Through VPN» (the person, 2026-11-23). The rule type is K16's
// choice rows in one F19 block: ↑↓ walk them and change nothing, OK picks, the radio alone marks the one in force. The
// screen opens on the list the routing mode makes the useful one — in «All through VPN» Bypass VPN, in «Selected
// only» Through VPN — and does not remember a pick. The main column is the apps as K18 rows in one F19 block the D-pad
// walks a row at a time, by name, none lifted: OK ticks the row's checkbox and the row stays where it is. A row is
// ticked when the app is in the chosen list; an app of the other list says so and moves when ticked. There is no
// search: typing goes through K34's overlay, and a TV's launchable apps are a screen or two.
const TV_RULE_TYPES = ['direct', 'proxy'];
const tvRuleTypeFor = (mode) => (mode === 'direct' ? 'proxy' : 'direct');

// The apps by name; `list` is the list that holds the app, if any.
const TV_APPS = [
  { name: 'Kodi', id: 'org.xbmc.kodi', list: 'direct' },
  { name: 'Plex', id: 'com.plexapp.android', list: 'direct' },
  { name: 'Spotify', id: 'com.spotify.tv.android' },
  { name: 'TV Bro', id: 'com.phlox.tvwebbrowser' },
  { name: 'Twitch', id: 'tv.twitch.android.app', list: 'proxy' },
  { name: 'VLC', id: 'org.videolan.vlc', list: 'direct' },
  { name: 'YouTube', id: 'com.google.android.youtube.tv' },
];

// Every package, with Hide system apps off: the system's own among the apps, by name. Casting to the TV runs in
// Chromecast built-in, a system package with no launcher entry: routing what a phone casts takes this list.
const TV_ALL_PACKAGES = [
  { name: 'Android TV Home', id: 'com.google.android.tvlauncher' },
  { name: 'Chromecast built-in', id: 'com.google.android.apps.mediashell' },
  { name: 'Google Play services', id: 'com.google.android.gms' },
  { name: 'Google Play Store', id: 'com.android.vending' },
  ...TV_APPS.slice(0, 2),
  { name: 'Live Channels', id: 'com.google.android.tv' },
  ...TV_APPS.slice(2),
];

// The overline's line and its 12 to the block (K16's Section): the lead's row stands level with the list's block.
const TV_OVERLINE_LINE = 28;

// `ruleType` is the list in force; `focus` what the D-pad holds in the lead: 'hide' or a rule type.
function TvSplitTunnelingLead({ hideSystem = true, ruleType = 'direct', focus = null }) {
  return (
    <div style={{ paddingTop: TV_OVERLINE_LINE, display: 'flex', flexDirection: 'column', gap: 24 }}>
      <TvGroup>
        <TvFocusRow on={focus === 'hide'}>
          <SettingsGroupRow density="desktop" label="Hide system apps" control={<Checkbox on={hideSystem} />} />
        </TvFocusRow>
      </TvGroup>
      <Section title="Rule type">
        <TvChoiceGroup options={TV_RULE_TYPES.map((id) => ({ id, label: OUTCOME_TAG[id] }))} selected={ruleType} focus={focus} />
      </Section>
    </div>
  );
}

// `ruleType` is the list the ticked apps are in; `focus` the app the D-pad holds.
function TvSplitTunnelingList({ ruleType = 'direct', apps = TV_APPS, focus = null }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
      <Section title="Choose apps">
        <TvGroup>
          {apps.map(({ list, ...app }) => (
            <TvFocusRow key={app.id} on={app.name === focus}>
              <AppRow {...app} checked={list === ruleType} conflict={list && list !== ruleType ? list : null} />
            </TvFocusRow>
          ))}
        </TvGroup>
      </Section>
      <MoreBelow />
    </div>
  );
}

// A toast on the TV (F8 `remote`): at the foot of the safe area, on the main column's left edge, under the rows that
// raise it, so the row and its new value stay in view. It takes the D-pad on its action at once and stays until OK
// or Back (K35); `overlay` of a TvPage, in the canvas's own units.
const TV_TOAST_BOX = {
  position: 'absolute',
  left: TV_SAFE.x / TV_SCALE + TV_LEAD + TV_GUTTER,
  width: TV_MAIN,
  bottom: TV_SAFE.y / TV_SCALE,
  display: 'flex',
};

function TvToastLayer({ children }) {
  return <div style={TV_TOAST_BOX}>{children}</div>;
}

// Connection on a TV holds the connection mode (K15): VPN and Proxy, Android's two, and in Proxy the Proxy row with
// what is in force and ›; OK on it opens the proxy's panel as a screen of its own, «Settings» its way up (K32). Under
// that block, TLS fingerprint in a block of its own, since it holds in either mode: its value as the second
// line and ›, a row that opens the names as a screen, as Language does (TvFingerprintChoices).
const TV_NEW_PASSWORD = 'New password';

function TvConnectionBody({ mode = 'proxy', fingerprint = FROM_SERVER, focus = null }) {
  return (
    <>
      <TvGroup>
        <TvFocusRow on={focus === 'mode'}>
          <SettingsGroupRow density="desktop" icon={CONNECTION_MODE.icon} label={CONNECTION_MODE.label} control={<Segmented options={connectionModes('android')} selected={mode} plate />} />
        </TvFocusRow>
        {mode !== 'vpn' && (
          <TvFocusRow on={focus === 'proxy'}>
            <ProxyRow density="desktop" />
          </TvFocusRow>
        )}
      </TvGroup>
      <TvGroup>
        <TvFocusRow on={focus === 'fingerprint'}>
          <FingerprintRow density="desktop" value={fingerprint} />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// The proxy's panel on a TV: K15's content in two columns across the safe area, since the screen is wide and not
// tall — at the left the block of Port, Auth, Login and Password, at the right LISTEN ON. A remote has no clipboard,
// so the port, the login and the password are values to read, another device's app is set by them; the password's
// row carries «New password», an F1 secondary compact with reset, a word beside the glyph as everything a remote
// reaches (K32). A TV is Standard, so LISTEN ON keeps simple's lines. The two blocks start on one line: the left one
// stands as far down as LISTEN ON's overline and its 12 take. `focus`: 'auth', 'password' or a choice's id.
const TV_OVERLINE_ROOM = 16 + 12;

function TvProxyBody({ listen = 'localhost', focus = null }) {
  const value = (v) => <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{v}</span>;
  const locked = listen !== 'localhost';
  const options = listenOptions('tv').map((id) => ({ id, label: LISTEN_ON[id].label, description: LISTEN_ON[id].describe, hint: <span style={T.codeS}>{LISTEN_ON[id].address}</span> }));
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', gap: TV_GUTTER, alignItems: 'flex-start' }}>
      <div style={{ flex: 1, minWidth: 0, paddingTop: TV_OVERLINE_ROOM }}>
        <TvGroup>
          <SettingsGroupValueRow label={PROXY.port}>{value(PROXY_SAMPLE.port)}</SettingsGroupValueRow>
          <TvFocusRow on={focus === 'auth'}>
            <SettingsGroupRow density="desktop" label={PROXY.auth.label} description={locked ? PROXY.auth.required : undefined} control={<Toggle on state={locked ? 'disabled' : 'calm'} />} />
          </TvFocusRow>
          <SettingsGroupValueRow label={PROXY.login}>{value(PROXY_SAMPLE.login)}</SettingsGroupValueRow>
          <SettingsGroupValueRow label={PROXY.password} actions={<div style={focus === 'password' ? { ...TV_FOCUS, borderRadius: 8 } : undefined}><BtnSecondary label={TV_NEW_PASSWORD} icon="reset" size="compact" /></div>}>
            {value(PROXY_SAMPLE.password)}
          </SettingsGroupValueRow>
        </TvGroup>
      </div>
      <div style={{ flex: 1, minWidth: 0 }}>
        <Section title={PROXY.listenOn}>
          <TvChoiceGroup options={options} selected={listen} focus={focus} />
        </Section>
      </div>
    </div>
  );
}

function TvNotificationsBody({ focus = null, providers = ANNOUNCEMENT_SWITCHES }) {
  return (
    <TvGroup>
      {providers.map((p) => (
        <TvFocusRow key={p.name} on={focus === p.name}>
          <SettingsGroupRow density="desktop" label={p.name} control={<Toggle on={p.on} />} />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

// A setting's choice on a screen of its own (Language, TLS fingerprint): the values as F18 items, the current one
// marked, the one under the D-pad ringed; the screen opens with the D-pad on the current one, and a pick applies and
// returns to the row. A list taller than the column runs under its foot into a fade and scrolls with the D-pad.
function TvMenuChoices({ items, current, focus = current }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
      <div style={{ background: 'var(--surface)', borderRadius: 'var(--round-card)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
        {items.map((label) => (
          <div key={label} style={focus === label ? { ...TV_FOCUS, borderRadius: 8 } : undefined}>
            <MenuItem label={label} checked={label === current} state={focus === label ? 'hover' : 'calm'} />
          </div>
        ))}
      </div>
      <MoreBelow />
    </div>
  );
}

function TvLanguageChoices({ focus = 'English' }) {
  return <TvMenuChoices items={LANGUAGES} current="English" focus={focus} />;
}

// TLS fingerprint on the TV is the general setting alone (the person, 2026-11-23): no provider sets its own here.
// The TV has no Engine row, so the names are K15's under Engine Auto, after «From the server».
function TvFingerprintChoices({ current = FROM_SERVER, focus = current }) {
  return <TvMenuChoices items={[FROM_SERVER, ...tlsFingerprintsFor('auto')]} current={current} focus={focus} />;
}

// About: the versions with no copy buttons (nothing to paste them into), then Support with «Collect diagnostics», then
// the licences' row (K20), which opens their screen under Settings (TvLicencesList).
function TvAboutBody({ focus = null }) {
  return (
    <>
      <VersionsList copyable={false} />
      <SettingsGroup>
        <SettingsGroupRow density="desktop" icon="support_agent" label="Support" control={<BtnSecondary label="Collect diagnostics" state={focus === 'diagnostics' ? 'focus' : 'calm'} />} />
      </SettingsGroup>
      <TvGroup>
        <TvFocusRow on={focus === 'licences'}>
          <SettingsGroupRow density="desktop" icon="description" label="Open-source licences" trail="link" />
        </TvFocusRow>
      </TvGroup>
    </>
  );
}

// The licences on a screen of their own (K20): the note with the source's address written out, the groups as F19
// blocks the D-pad walks; the row under the D-pad takes the hover fill and the ring outside it.
function TvLicencesList({ focus = null }) {
  return (
    <LicencesList
      density="desktop"
      tv
      group={(children) => <TvGroup>{children}</TvGroup>}
      row={(item, node) => <TvFocusRow on={item.name === focus}>{node}</TvFocusRow>}
    />
  );
}

// One licence's text on a screen under the licences: the text in a surface block the D-pad holds — the hover fill
// and the ring outside it — ↑↓ scrolling it; the block's end fades where the text goes on.
function TvLicenceText() {
  return (
    <div style={{ ...TV_FOCUS, position: 'relative', flex: 1, minHeight: 0, borderRadius: 'var(--round-card)', background: 'var(--surface2)', padding: 12, overflow: 'hidden' }}>
      <LicenceText />
      <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to bottom, transparent, var(--surface2))' }} />
    </div>
  );
}

// Info: the two record screens as F19 link rows in the lead, under the navigation, where Settings keeps its
// sections; the K22 card stands in the main column. The logs and the connections are read on the TV and sent from
// it (K34). The rows are the Info page's own entries (INFO_TABS, the phone's NavGroup too): one role, one glyph on
// every shell.
function TvInfoLinks({ focus = null }) {
  return (
    <TvGroup>
      {INFO_TABS.map((tab) => (
        <TvFocusRow key={tab.id} on={focus === tab.id}>
          <SettingsGroupRow density="desktop" icon={tab.icon} label={tab.label} trail="link" />
        </TvFocusRow>
      ))}
    </TvGroup>
  );
}

const tvSettingsCell = (label, node, width = 420) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, display: 'flex', flexDirection: 'column', gap: 16 }}>{node}</div></TvZoom>] });

XP.specs.K35 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['разделы и строки · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvSettingsCell('sections', <TvSectionList active="routing" focus="interface" />, 216),
          tvSettingsCell('interface · focus language', <TvInterfaceBody focus="language" />),
          tvSettingsCell('connection · Proxy, focus proxy', <TvConnectionBody focus="proxy" />),
          tvSettingsCell('connection · focus TLS fingerprint', <TvConnectionBody mode="vpn" focus="fingerprint" />),
          tvSettingsCell('split tunneling · lead, focus Through VPN', <TvSplitTunnelingLead ruleType="direct" focus="proxy" />, 260),
          tvSettingsCell('proxy screen · focus Wi-Fi', <TvProxyBody focus="wifi" />, 720),
          tvSettingsCell('about · focus diagnostics', <TvAboutBody focus="diagnostics" />),
          tvSettingsCell('info · focus logs', <TvInfoLinks focus="logs" />),
          tvSettingsCell('тост K16 · focus Reconnect', <ReconnectToast remote />),
        ]}
      />
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Что остаётся на TV',
          items: [
            'Разделы: Interface (Language, App theme), Connection (режим подключения и TLS fingerprint), Routing в Standard (Routing mode, Ads and trackers, Split tunneling, DNS server: готовые и свой адрес, Custom), Announcements (переключатели K30; так называется раздел в приложении, settings.announcementsSection), About (версии K20 без копирования и Support). Connection — режим подключения и TLS fingerprint (ниже): Kill switch на TV не открыть (на палке нет ACTION_VPN_SETTINGS), остальное в нём — Advanced.',
            'TLS fingerprint (решение человека 2026-11-23) — общая настройка, без выбора по провайдеру: в деталях подписки на TV её нет (TV63). Отдельный блок под блоком режима — она действует в любом режиме: строка K15 телефона (shield_lock, «TLS fingerprint», значение второй строкой, ›), как Language. OK открывает экран выбора под Settings (TV66), как у языка (TV24): «From the server» и имена K15 при Engine Auto (tlsFingerprintsFor(\'auto\'): у TV нет строки Engine), пункты F18, текущий отмечен check и в фокусе при входе; список длиннее колонки и уходит под её низ в затухание, D-pad прокручивает. Выбор применяет и возвращает на строку; Back — на строку без изменений. Отвергнуто: select K14 в строке, как на desktop, — открытая панель на одиннадцать пунктов на пульте та же шторка, только без своего места; сегменты — одиннадцать имён не встают в ряд.',
            'Connection (B-0030, ЧЕРНОВИК) — режим подключения K15: VPN и Proxy, как на Android; в Proxy под ним строка Proxy со значением в силе и › (TV42). OK на ней открывает экран «Proxy» под Settings (TV43, K32: «Settings» в полосе, Back — на строку Proxy): содержимое панели K15 в две колонки по ширине безопасной зоны — слева блок Port, Auth, Login, Password, справа LISTEN ON: Localhost, интерфейсы TV с адресами (Wi-Fi, Ethernet), All interfaces; TV — Standard, поэтому под Localhost и All interfaces по строке simple. Порт, логин и пароль — значения для чтения, без копирования (буфера на TV нет): их вписывают в приложение, которое пойдёт через прокси; у пароля F1 secondary compact «New password» с reset — у пульта глиф всегда со словом (K32). Вне localhost Auth заперта, как в K15; выключение Auth на localhost спрашивает диалогом K15. D-pad: ↑↓ по строкам колонки, → из левой колонки в LISTEN ON на выбранный, ← обратно на Auth. Отвергнуто: одна колонка в main, как у Language, — блок и выбор вместе выше экрана, пришлось бы прокручивать; поле порта с системной клавиатурой — набор с пульта дорог, а свой порт на TV почти не нужен.',
            'Отвергнуто на TV: Mode Advanced и всё его (правила, Geo files, Ping address, Download updates: всё набирается), масштаб (TV задан, K32), Mimic (приложение телефона).',
          ],
        },
        {
          t: 'Две колонки, как на Home',
          items: [
            'Разделы — в колонке lead, под логотипом и навигацией; раздел — в main с верха, F19-блоками строк 40 (×1.25). ↑↓ по разделам меняют main сразу, → входит в него; на переключателе OK переключает, строка с › открывает экран выбора (K32: «Settings» на месте логотипа, заголовок в начале main, список в main) с фокусом на текущем — Language (TV24), TLS fingerprint (TV66), DNS server (TV39: готовые и Custom; свой адрес набирается в оверлее K34, TV46, TV47); выбор применяется и возвращает на строку. Back: выбор → строка → раздел → навигация.',
            'Кольцо строки — снаружи блока F19, поверх его края: блок не режет кольцо; строка под фокусом — hover-заливка.',
          ],
        },
        {
          t: 'Диагностика, логи, Inspector',
          items: [
            'About › Support › Collect diagnostics запускает мастер K26–K28 тремя экранами TV под «Settings», с индикатором шагов: шаг 1 (TV37) — провайдеры строками выбора K10 и Check addresses в main, Run под ними, там, где кончается D-pad; OK на провайдере ставит радио и переводит фокус на Run. Шаг 2 (TV38) — прогон по ширине экрана, Stop справа в полосе и в фокусе; кнопка назад и Back тоже останавливают и ведут к результату. Результат (TV28) вместо Save и Share — одна F1 primary «Send» справа в полосе, она открывает связь K34 — экран «Send to another device» (TV29). Back или «Settings» с неотправленным результатом — F13 «Discard the report?».',
            'Info: строки Logs и Routing Inspector — в lead под навигацией, где в Settings стоят разделы, карточка соединения K22 — в main. Глифы строк — те же, что у Info на телефоне и desktop (INFO_TABS: clarify, category_search): одна роль — один глиф; route — глиф раздела Routing в lead Settings. Экран логов (TV32): «Info» слева в полосе, «Send» справа, уровень K23 над строками K23 по 32 (code-s ×1.25 = 15 dp: прочитать можно, искать нечем — поиск на TV не показывается). Таблица — по ширине безопасной зоны, как полоса, и без колонки Component: Time 88, Level 56, Message — остальное, 467 из 691 (584 dp, около 64 знаков code-s). С Component (136 и зазор 24) сообщению оставалось 307, а в одной колонке main — 39: строку не прочесть; без неё и в main осталось бы 199 (249 dp). Компонент не теряется: он уходит с «Send» (K31). Отвергнуто: компонент приставкой в ячейке сообщения (съедает ширину у того, что читают); две строки на запись, как на телефоне (на экране 5 записей вместо 8); таблица только в main под заголовком (сообщению 199 вместо 467, а слева под кнопкой назад — пусто). Inspector (TV36) — так же, вкладки исхода K24 вместо уровня, сеанс Xray-Core без колонки Rule; работает, пока экран открыт. «Send» открывает связь K34 с «Hide app names» (K31) над кодом.',
          ],
        },
        {
          t: 'Split tunneling (B-0469, 2026-11-23)',
          items: [
            'OK на строке Split tunneling в Routing (TV25) открывает экран под Settings (TV60), а не шторку телефона: у TV нет касания, D-pad идёт по строке за нажатие, набор — только через оверлей K34.',
            'Две колонки. В lead — то, что формирует список и видно, пока он прокручивается. Сверху «Hide system apps», чекбокс F3 телефона, включён по умолчанию и не запоминается. Включён — запускаемые с главного экрана TV (вход Leanback), предустановленные среди них (YouTube); снят — все пакеты (TV61): так достаются системные, например Chromecast built-in, через который идёт трансляция с телефона. Под ним, в 24, тип правила (решение человека 2026-11-23): надчерта «Rule type» и строки выбора K16 одним блоком F19 — «Bypass VPN» и «Through VPN», как называются списки Standard на телефоне (routing.list), а не direct / proxy Advanced. Тип — то, в какой список встают отмеченные: строка отмечена, когда приложение в выбранном списке; приложение другого списка — строка K18 «Moves from Through VPN» (или «Moves from Bypass VPN»), отметить — перенести.',
            'D-pad по типу правила. ↑↓ ходят по строкам и ничего не меняют: кольцо встаёт на «Through VPN», радио и список остаются у «Bypass VPN» (TV67). OK выбирает: радио переходит, список перечитывается — те же строки в том же порядке, меняются галочки и строки «Moves from …» (TV68); фокус остаётся на нажатой строке. → из lead — первая строка списка; ← из списка — строка lead, с которой D-pad ушёл (в первый раз — тип в силе). Экран открывается на списке, полезном при режиме маршрутизации: в All through VPN — Bypass VPN, в Selected only — Through VPN; выбор не запоминается. Отвергнуто: сегменты K14 или K16 — стрелки по сегментам меняют выбор, а → в сторону списка проходило бы через второй сегмент и переключало бы его по пути; строка со значением и ›, открывающая экран выбора, как TLS fingerprint, — лишний экран ради двух значений, которые лучше видеть рядом со списком, что они задают; всегда Bypass VPN при открытии, как на телефоне, — в Selected only нужный список Through VPN, и его пришлось бы выбирать каждый раз.',
            'В main — строки K18 (иконка 32, имя, пакет, чекбокс) одним блоком F19 под надчертой «Choose apps» (routing.chooseApps, как на телефоне); строка под D-pad — заливка hover и кольцо снаружи; OK ставит или снимает галочку, строка остаётся на месте. Порядок — по имени, отмеченные не поднимаются (решение человека 2026-11-23): строка не уезжает ни после OK, ни после смены типа.',
            'Тост K16 «Applies on next connection» с «Reconnect» при поднятом туннеле поднимается один раз — когда с экрана уходят в Routing после правки (TV62), фокус на «Reconnect», после — на строке Split tunneling. На каждую галочку — нет: тост на TV забирает фокус, и каждая галочка стоила бы Back.',
            'Отвергнуто: шторка телефона как есть — поле поиска, в которое с пульта не набрать без оверлея, и шторка по касанию; поиск — запускаемых приложений на TV мало (решение человека 2026-11-23); отмеченные первыми — человек: список идёт по имени; пересортировка сразу после OK — строка уезжала бы из-под кольца; «Hide system apps» переключателем — это фильтр вида, не настройка, как на телефоне.',
          ],
        },
        {
          t: 'Тост с действием',
          items: [
            'Решение человека (2026-11-17). Правка, что применяется со следующим подключением, — Routing mode, Ads and trackers, DNS server, Split tunneling (при выходе с экрана, TV62) — при поднятом туннеле поднимает тост K16 «Applies on next connection» с «Reconnect» (TV44). На TV он сразу забирает фокус на «Reconnect» (кольцо F1) и стоит, пока OK не переподключит или Back не закроет его без переподключения; стрелки фокус из тоста не уводят. После OK и после Back фокус возвращается на строку, что подняла тост. Таймера и × нет (F8 remote): закрывает Back пульта.',
            'Место — у низа безопасной зоны, по левому краю колонки main, под строками раздела: строка с новым значением видна, пока тост стоит. Без scrim: это не диалог, страница под ним та же.',
            'Отвергнуто: тост, до которого фокус не доходит, как на desktop (уходит за 5s, а «Reconnect» с пульта не нажать — правка ждёт следующего подключения, и человек не знает почему); × как вторая остановка D-pad (делает то же, что Back, и лишняя остановка у единственного действия); тост вверху, как на телефоне (закрывает первые строки main — ровно те, что его поднимают); тост по центру со scrim (читается как диалог F13, а он ничего не спрашивает).',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  TV_SCALE,
  TV_CANVAS,
  TV_SAFE,
  TV_BOX,
  TV_MAIN,
  TV_LEAD,
  TV_GUTTER,
  TvZoom,
  TvStage,
  TvPage,
  TvScreen,
  TvHome,
  TvHero,
  TvShelf,
  TvShelfStrip,
  TvPaneHead,
  SubscriptionFacts,
  TvServerRow,
  TvAutoRow,
  TvServerList,
  TvListArea,
  TvCountryColumn,
  TvTile,
  TvSectionList,
  TvDensity,
  TV_TILES,
  TV_MASCOT,
  TV_COUNTRIES,
  TV_LAST_COUNTRY,
  TV_SCAN_WITH_PHONE,
  TvLinkCode,
  TvLinkClosed,
  TV_NO_NETWORK,
  TvLinkText,
  TvPayload,
  TvAddWays,
  TV_FILE_UNREADABLE,
  TvSystemKeyboard,
  TV_KEYBOARD,
  TvTypingPanel,
  TvTypingOverlay,
  TV_TYPING_WIDTH,
  TV_TYPING_WIDE,
  TV_TYPING_ADDRESS,
  TV_CHECK_ADDRESS_LABEL,
  TV_DNS_LABEL,
  TV_LINK_LABEL,
  TV_TYPED,
  TvSettingsPage,
  TvInterfaceBody,
  TvConnectionBody,
  TvProxyBody,
  TvRoutingBody,
  TvNotificationsBody,
  TvMenuChoices,
  TvLanguageChoices,
  TvFingerprintChoices,
  TvAboutBody,
  TvLicencesList,
  TvLicenceText,
  TvInfoLinks,
  TvToastLayer,
  TV_APPS,
  TV_ALL_PACKAGES,
  tvRuleTypeFor,
  TvSplitTunnelingLead,
  TvSplitTunnelingList,
  TV_SPEEDY_SUBSCRIPTION,
  TvSubscriptionDetails,
  TvOptionsMenu,
  TV_OWN_SERVER_OPTIONS,
  TV_PROVIDER_OPTIONS,
  TV_LONG_OWN,
  TvMarquee,
  TV_OWN_SERVERS,
  TV_SHARED_OWN,
  TV_TOAST_BOX,
  TvFocusRow,
  TvGroup,
  TvChoiceGroup,
  TvSegmentFocus,
  TV_FOCUS,
  TV_BAND,
  TV_MANY_TILES,
  MoreBelow,
  FOCUS_ROOM,
});
