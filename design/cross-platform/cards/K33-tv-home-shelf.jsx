// Area: tv | K33 · Android TV Home, the shelf: the providers' tiles, the shelf they stand on, its thumb and the folded strip.

// ── K33: the tiles ──

// The providers as tiles on one shelf under the navigation, as a channel app's categories: Auto across all
// providers first, then Favourites, then the providers by last use, then Add. A tile is a card — a surface fill, no
// ring, radius 12 — of 172 × 72 with 12 horizontal and 8 vertical padding: the name in row-title (Auto's vpn_lock,
// Favourites' star before it), the K10 meta under it in its K4 colour and the best ping at the right end of its line
// (TileFact, which says when the meta takes two lines). Only data-derived names run under the D-pad. The tile the D-pad is on opens its
// servers under the shelf at once, with no OK: the shelf is the list's tabs.
// States: rest surface; focused surface2 and the ring, grown to the stage's tile scale (1.04, K32); open (its servers are below and the D-pad has gone down
// into them) surface3; the provider of the choice in force carries the check 16 at the name's end. At touch
// density (K36) a tile is 152 wide, with the kit's hover surface2 and pressed surface3 and no ring; open is the tile
// tapped last, and the pointer leaves it as it is, as a selected row.
// The box holds the name and two lines of meta, 4 apart, and grows with the system's text size both ways (`textSize`), so
// a tile that starts to count a subscription's end moves nothing on the shelf.
const TILE = { width: 172, height: 72, gap: 12 };
const TILE_PAD = { x: 12, y: 8 };

function tileBox(d) {
  const size = d.textSize ?? 1;
  const grown = (side, pad) => pad + (side - pad) * size;
  return { width: grown(d.tile, 2 * TILE_PAD.x), height: grown(TILE.height, 2 * TILE_PAD.y + 4) };
}

const TILE_LOOK = {
  rest: { background: 'var(--surface)' },
  focused: { background: 'var(--surface2)', ...TV_FOCUS, transform: 'scale(var(--tv-tile-focus-scale, 1))' },
  open: { background: SELECTED_ROW },
  hover: { background: 'var(--surface2)' },
  pressed: { background: 'var(--surface3)' },
  menu: { background: 'var(--surface2)' },
};

// `look` 'menu' is the tile whose options a long OK has opened: lit, with no ring, the ring gone into the menu. `run`
// and `mark` are the long name's marquee under the D-pad, as the row's (K32).
function TvTile({ tile, look = 'rest', selected = false, run = null, mark = false, density }) {
  const d = useDensity(density);
  const nameRuns = run != null && !tile.appNamed;
  return (
    <div
      style={{
        ...tileBox(d),
        boxSizing: 'border-box',
        padding: `${TILE_PAD.y}px ${TILE_PAD.x}px`,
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
        {nameRuns ? <TvMarquee text={tile.name} run={run} mark={mark} style={{ flex: 1 }} /> : <span style={{ ...ROW_TEXT, flex: 1 }}>{tile.name}</span>}
        {selected && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
      </span>
      <TileFact tile={tile} />
    </div>
  );
}

// The meta and the ping. A count to a subscription's end and Auto's caption take one line while they fit beside the
// ping, else two, broken before the last word (a number and its unit are one word): the first line has the tile's whole
// width, the second stands beside the ping. Any other fact keeps one line and an ellipsis.
function TileFact({ tile }) {
  const fact = providerFact(tile);
  const wraps = fact.wraps || tile.id === 'auto';
  const breakAt = fact.text.lastIndexOf(' ');
  const line = React.useRef(null);
  const [broken, setBroken] = React.useState(false);
  React.useLayoutEffect(() => {
    const measure = () => {
      if (!line.current) return;
      const room = line.current.parentElement.getBoundingClientRect().width;
      setBroken(wraps && breakAt > 0 && line.current.getBoundingClientRect().width > room + 0.5);
    };
    measure();
    if (document.fonts) document.fonts.ready.then(measure);
  }, [fact.text, wraps]);
  const text = { ...ROW_META, color: META_TONE[fact.tone] };
  return (
    <span style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
      <span style={{ ...text, display: broken ? 'block' : 'none' }}>{fact.text.slice(0, breakAt)}</span>
      <span style={{ display: 'flex', alignItems: 'flex-end', gap: 8, minWidth: 0 }}>
        <span style={{ position: 'relative', flex: 1, minWidth: 0, display: 'flex' }}>
          <span ref={line} aria-hidden="true" style={{ ...text, position: 'absolute', overflow: 'visible', visibility: 'hidden' }}>{fact.text}</span>
          <span style={text}>{broken ? fact.text.slice(breakAt + 1) : fact.text}</span>
        </span>
        {!tile.waiting && <Ping ms={tile.ping} />}
      </span>
    </span>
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

// The tiles run past the safe area's right edge to the screen's, as a streaming app's row does, so the next tile
// shows by half and says there is more; text stays inside the safe area, only the cut tile reaches the edge.
const SHELF_BLEED = TV_SAFE.x / TV_SCALE;
const SHELF_FADE = 36;

// Where the row stands: past the keyline, a tile and a half from the left, the tiles slide under the focus and the
// focus stays put, so a cut tile shows on both sides of it and the eye does not chase the ring; at either end the
// row stops and the focus walks to the edge.
const SHELF_KEYLINE_TILES = 1.5;

// `add` is the Add tile at the end: the TV's only way to add; a tablet adds from the band (K36) and has none.
function shelfLength(tiles, tile = TILE.width, add = true) {
  return tiles.length * (tile + TILE.gap) + (add ? TILE.height : -TILE.gap);
}

function shelfOffset(tiles, focusIndex, tile = TILE.width, main = TV_MAIN, add = true) {
  const end = Math.max(0, shelfLength(tiles, tile, add) - main);
  const preferredKeyline = SHELF_KEYLINE_TILES * (tile + TILE.gap);
  const keyline = Math.min(preferredKeyline, main - tile - FOCUS_ROOM);
  return Math.min(end, Math.max(0, focusIndex * (tile + TILE.gap) - keyline));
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
function TvShelf({ tiles = TV_TILES, focus = null, open = 'Example VPN', selected = 'Example VPN', start = 0, add = true, scroll = null, swiping = false, press = null, menuAt = null, menu = null, density, focusedRun = null }) {
  const d = useDensity(density);
  const { width: tileWidth } = tileBox(d);
  const total = shelfLength(tiles, tileWidth, add);
  const focusIndex = focus === 'add' ? tiles.length : tiles.findIndex((t) => t.id === focus);
  const offset = scroll ?? shelfOffset(tiles, focusIndex >= 0 ? focusIndex : start, tileWidth, d.main, add);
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
            <TvTile key={t.id} tile={t} selected={selected === t.id} look={look(t.id)} density={d.name} run={focus === t.id ? focusedRun : null} />
          ))}
          {add && <TvAddTile focused={focus === 'add'} />}
        </div>
        {more.left && fade('left')}
        {more.right && fade('right')}
      </div>
      {thumb && <ShelfThumb offset={offset} total={total} width={d.main} floating={d.touch} />}
      {menu && menuIndex >= 0 && (
        <div style={{ position: 'absolute', zIndex: 10, top: TILE.height, height: 0, left: menuIndex * (tileWidth + TILE.gap) - offset }}>{menu}</div>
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
// Auto and Favourites, the name in row-title on one line, capped at STRIP.maxWidth with an ellipsis — on the tile's
// surface; the open one is surface3 with its name in fg, the others strong-muted. The strip takes no focus of its own:
// ↑ from Auto or its actions unfolds back into the shelf with the ring on the open tile (TV8), and Back from
// anywhere in the list does the same. It keeps the shelf's row: the tabs run to the screen's edge and fade there.
const STRIP = { height: 32, gap: 8, maxWidth: 140 };

// `start` is where the shelf stood when it folded: the strip shows the open tile where the shelf had it, the tile
// before it cut into a fade at the left, as the shelf's row is.
function TvShelfStrip({ tiles = TV_TILES, open = 'Example VPN', start = 0, density }) {
  const d = useDensity(density);
  const shown = start > 0 ? tiles.slice(start - 1) : tiles;
  return (
    <div style={{ position: 'relative', flexShrink: 0, marginRight: -d.bleed, overflow: 'hidden' }}>
      <div style={{ display: 'flex', gap: STRIP.gap, marginLeft: start > 0 ? -STRIP.maxWidth / 2 : 0 }}>
        {shown.map((t) => {
          const here = open === t.id;
          return (
            <span
              key={t.id}
              style={{
                height: STRIP.height,
                maxWidth: STRIP.maxWidth,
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

Object.assign(window, {
  TvTile,
  TvAddTile,
  TvShelf,
  TvShelfStrip,
  SHELF_FADE,
});
