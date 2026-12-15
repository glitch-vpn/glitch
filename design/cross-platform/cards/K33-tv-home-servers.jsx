// Area: tv | K33 · Android TV Home, the servers: the server row, Auto's row, the countries column and the list area.

// ── K33: the server row ──

// One server, a K11 list row at the desktop's 48: the flag, the name over its K8 protocol line (in Favourites, the
// provider and then the protocol line, K11's ProviderProtocolLine), the ping, then two F1 ghost icon-btns — favourite and ping this server (`pulse`). The favourite's
// glyph is its state: `star_outline` for a server that is not a favourite, `star` filled for one that is. A rest row
// keeps their slots and shows only a favourite's filled star, `fg`; the row the D-pad is on shows both buttons, in
// fg. → from the row walks to the star, then to ping; OK on the row picks the server. The choice in force is the selected row's surface3, as everywhere. The server
// the tunnel runs through says so in its second line's place, a green dot and «Connected», so the choice and the
// live node stay two marks; its protocol is in Info.
// `focus`: row | star | ping; `pinging` the one-server ping running: its button shows the loader.
// At touch density (K36) the row is the phone's 56 and every row shows both buttons, 16 apart so their 48 hit
// areas meet: a finger has no focus to reveal them; at the phone's density (K42) the ★ alone, the ping on the long
// press's menu. At rest the outline star and the pulse are muted-fg and a
// favourite's filled star fg, so the column of buttons stays quiet beside the names. `state`: hover surface2, pressed surface3; a selected row
// keeps its surface3 under the finger. `menu` stands the long press's F18 menu over the row.
const BUTTON_SLOT = { width: 'var(--icon-btn)', height: 'var(--icon-btn)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 };

// Whether the list holds the D-pad (B-0565): a row, its ★ or its ping, or a row's open menu. TvListArea sets it for the
// rows under it. On the TV the ping stands at the row's right end, in every state, and the row's two buttons before it,
// ★ then ping, so the pings make one column at the list's edge whether the list holds the D-pad or not, and nothing
// ever stands empty at that edge. While the list holds the D-pad every row keeps the slots of both buttons, so the ★
// marks stand in one column as the D-pad walks the rows and the focused row fills its two. While it does not (the
// D-pad on the mascot, the navigation, the shelf, Auto, its actions or a country), the ping button's slot goes and
// the ★'s alone stays, the filled ★ of a favourite in it; the names take the width. The change
// runs once, as the D-pad enters or leaves the servers, with the countries column's fold and on its curve (200ms;
// reduced motion jumps): one reflow of the list, never a row at a time, and the pings do not move in it. The tablet
// (touch) keeps the ping before its buttons, which always stand there, so it has no empty slot to close.
const TvListHeld = React.createContext(false);

const TOUCH_ROW_LOOK = { calm: 'transparent', hover: 'var(--surface2)', pressed: 'var(--surface3)' };

// On the TV a long OK on a server of the user's own (or the remote's Menu key) opens its options (Rename, Edit config, Share,
// Delete): `focus` 'menu' keeps the row lit, surface2 with its buttons and no ring, since the ring has gone into the
// menu, and `menu` stands the F18 panel at the row (TvOptionsMenu), 8 from the row's right edge, as F18 does on the
// phone. `run` is the long name's marquee under the D-pad (K32): 'mid' a frame of the run, 'end' its pause at the
// end; `mark` draws the run's marker under it. `pingAbove` (approved 2026-12-07, B-0675): the ping on the name's line, 12 after the
// name, and the buttons at the row's end, so the protocol line runs to the buttons (K11's TwoLinesPingAbove).
function TvServerRow({ flag, name, protocol, provider, ping, favourite = false, focus = null, selected = false, connected = false, pinging = false, pending = false, state = 'calm', menu = null, run = null, mark = false, density, pingAbove = false }) {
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
      {connected ? null : provider ? <ProviderProtocolLine provider={provider} protocol={protocol} /> : <ProtocolLine {...protocol} />}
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
          {(!d.touch || d.pulse) && <IconBtn icon="pulse" state={pinging ? 'loading' : focus === 'ping' ? 'focus' : 'calm'} style={pinging && focus === 'ping' ? TV_FOCUS : { color: quiet }} />}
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
        {pingAbove ? (
          <span style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
            {run ? <TvMarquee text={name} run={run} mark={mark} /> : <span style={{ ...ROW_TEXT, flex: 1 }}>{name}</span>}
            {pingSlot}
          </span>
        ) : run ? (
          <TvMarquee text={name} run={run} mark={mark} />
        ) : (
          <span style={ROW_TEXT}>{name}</span>
        )}
        {sub}
      </div>
      {pingAbove ? buttons : d.touch ? <>{pingSlot}{buttons}</> : <>{buttons}{pingSlot}</>}
      {menu}
    </div>
  );
}

// TvListArea pins the pool's Auto across the country and server columns. The leading glyph shares the flag slot,
// and the touch row leaves trailing space for the server list's action columns.
function TvAutoRow({ ping = 87, focused = false, selected = false, density }) {
  const d = useDensity(density);
  const look = focused ? { background: selected ? SELECTED_ROW : 'var(--surface2)', ...TV_FOCUS } : { background: selected ? SELECTED_ROW : 'transparent' };
  return (
    <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: d.touch ? '0 8px 0 12px' : '0 12px', borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, flexShrink: 0, ...look }}>
      <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="vpn_lock" size={16} />
      </span>
      <span style={{ ...ROW_TEXT, flex: 1, minWidth: 0 }}>Auto</span>
      <Ping ms={ping} style={{ minWidth: 40, textAlign: 'right' }} />
      {d.touch && <span style={{ width: d.pulse ? `calc(2 * var(--icon-btn) + ${d.buttonGap}px)` : 'var(--icon-btn)', flexShrink: 0 }} />}
    </div>
  );
}

// Update and Ping all beside the pool's Auto. `busy`: the one that runs — Update shows the loader; Ping all is F1's
// stop, the gauge at the run's share, named «Stop ping, 1,800 of 4,241», and OK on it ends the run with the focus
// left on it (K8, proposal #725).
function TvAutoBar({ update, ping, focus, busy, children }) {
  const actions = [
    ...(update ? [{ id: 'update', icon: 'reset', label: update }] : []),
    ...(ping ? [{ id: 'ping', icon: 'pulse', label: 'Ping all' }] : []),
  ];
  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)', paddingRight: FOCUS_ROOM }}>
      <div style={{ flex: 1, minWidth: 0 }}>{children}</div>
      {actions.map(({ id, icon, label }) => (
        <div key={id} role="button" aria-label={busy === id && id === 'ping' ? stopPingName(PING_RUN) : label}>
          <IconBtn icon={icon} stop={busy === id && id === 'ping'} state={busy === id && id !== 'ping' ? 'loading' : focus === id ? 'focus' : 'calm'} style={{ width: LIST_ROW, height: LIST_ROW, ...(busy === id && focus === id ? TV_FOCUS : {}) }} />
        </div>
      ))}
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

// The same fade at the top of a scroller whose rows go up under a line pinned over them (TvLeftOutPages).
function MoreAbove({ height = 36 }) {
  return <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 0, height, background: 'linear-gradient(to top, transparent, var(--bg))', pointerEvents: 'none', zIndex: 2 }} />;
}

// The Auto tile's left-out section as the D-pad pages it (proposal B-0703, TV167–TV169). The section's rows only show a
// server and take no focus, so a long one (hundreds of links on a big subscription) is crossed by pages: ↓ moves the
// rows on by the area's height less one row, ↑ back, and the D-pad stays on the section's line.
// `page` 'top': the section at its start, its line focused at the top of the area, the first rows under it (TV167).
// 'pinned': paged down; the line stays at the area's top with the ring and the rows scroll under it into MoreAbove's
// fade, so the ring always shows (K32) and the count stays named over the rows (TV168; the person's choice,
// 2026-12-14). In both the line keeps K32's 8 under it, as it has over it to Auto: the rows scroll in a clip that
// starts below that room, so no row reaches the ring and it stands whole, 6 clear of the rows.
// 'rows': the rejected alternative, TV169 — no pinned line: every row is a D-pad stop with the ring, the line scrolled
// away with the rest; `focus` names the row the D-pad is on. As stops the rows keep K32's 8 between them.
// `servers` are the lines drawn; `count` the section's size, which its line names.
function TvLeftOutPages({ servers, count, page = 'top', focus = null }) {
  if (page === 'rows') {
    return (
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        <LeftOutLines servers={servers} focus={focus} />
      </div>
    );
  }
  const pinned = page === 'pinned';
  return (
    <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: LEFT_OUT_RING_ROOM }}>
      <LeftOut servers={[]} count={count} expanded focused />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <div style={{ display: 'flex', flexDirection: 'column', marginTop: pinned ? -LEFT_OUT_PAGE_CUT : 0 }}>
          <LeftOutLines servers={servers} />
        </div>
        {pinned && <MoreAbove />}
      </div>
    </div>
  );
}

// The room under the focused line: K32's 8 between rows, which holds the flush ring (2) and 6 clear of the rows.
const LEFT_OUT_RING_ROOM = 8;

// How far the top row of a paged section has gone up under the pinned line: half a line, so the fade has a row to
// lie on and says there are rows above.
const LEFT_OUT_PAGE_CUT = 16;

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
// `menuAbove`: a row's options open over it and run past the area's top (TV51): the menu is the system's popup over
// the page, so the area clips its rows at the sides and the foot only.
function TvListArea({ columns = true, auto = columns ? {} : false, actions, countries, more, countryFocus = null, inView = 'Netherlands', collapsed = false, held = collapsed, end = false, menuAbove = false, children }) {
  const autoRow = auto && <TvAutoRow selected {...auto} />;
  return (
    <TvListHeld.Provider value={held}>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 8, margin: -FOCUS_ROOM, padding: FOCUS_ROOM, ...(menuAbove ? { clipPath: 'inset(-100vh 0 0 0)', zIndex: 5 } : { overflow: 'hidden' }) }}>
        {actions ? <TvAutoBar {...actions}>{autoRow}</TvAutoBar> : autoRow}
        {(columns || children) && (
          <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 16 }}>
            {columns && <TvCountryColumn countries={countries} more={more} inView={inView} focus={countryFocus} collapsed={collapsed} />}
            {children}
          </div>
        )}
        {!end && <MoreBelow />}
      </div>
    </TvListHeld.Provider>
  );
}

function TvPoolPane({ name, facts, update = 'Update', ping = true, focus, busy, warning, ...list }) {
  return (
    <>
      <TvPaneHead name={name} facts={facts} />
      {warning && <ContentWarning text={warning} />}
      <TvListArea {...list} actions={{ update, ping, focus, busy }} />
    </>
  );
}

Object.assign(window, {
  TvListHeld,
  TvPoolPane,
  TvServerRow,
  TvAutoRow,
  TvCountryColumn,
  TvServerList,
  MoreBelow,
  MoreAbove,
  TvLeftOutPages,
  TvListArea,
});
