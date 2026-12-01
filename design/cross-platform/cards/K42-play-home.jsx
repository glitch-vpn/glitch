// Area: servers | K42 · Home with Play: the round Play button beside the bottom navigation, the connection's status and the
// chosen server at the top of the page, the countries as a strip, the providers chosen from the head or a tree (q44, q45), the search (q49),
// way 2's groups (q46), and the Settings row that switches this Home on. Its rules: K42-play-home.rules.md. The page built from these parts is K42-play-home-pages.jsx.

// ── K42: the Play button ──

// A round button 56 across, the navigation pill's height, on the pill's own plate: bg, the 1px border ring and the pill's
// shadow, the one other element allowed it, since it is a part of the bar. The glyph says the action — play_arrow
// connects, pause disconnects — in the colours of the person's sketch: Play green, Pause yellow, each the token's shade
// for a lone glyph (3:1 or more on bg in every theme). The contour says the state, as K40's Orbit does: a neutral ring
// at rest, closed and yellow while connecting, closed and green while connected, red with one break at the top right
// after an error, where the Orbit has its own. Nothing in it moves in any state, with or without Reduce motion. `label`
// is what a screen reader says.
const PLAY = 56;
const PLAY_CONTOUR = 2;
// The error's break is wider than the Orbit's 32°: on a circle of 56 that arc is 16 px of a 2 px line, which reads as a
// flaw rather than a break; 56° is 27 px.
const PLAY_BREAK = 56;
const PLAY_LOOK = {
  disconnected: { glyph: 'play_arrow', color: 'var(--accent-green-fg)', label: 'Connect' },
  connecting: { glyph: 'pause', color: 'var(--warning-mark)', contour: 'var(--warning-mark)', label: 'Connecting' },
  connected: { glyph: 'pause', color: 'var(--warning-mark)', contour: 'var(--accent-green-fg)', label: 'Disconnect' },
  error: { glyph: 'play_arrow', color: 'var(--danger-fg)', contour: 'var(--danger)', broken: true, label: 'Retry' },
};

// `disabled` is Home with no servers and before the core's first status: F1's disabled, 0.4, not pressable, the Play
// glyph on the neutral ring. `hover` (a pointer; pressed the same) lifts the plate to surface2. `focus` is the keyboard's
// ring, 2 clear of the round edge as on the power button (K40).
function PlayBtn({ state = 'disconnected', disabled = false, hover = false, focus = false }) {
  const look = disabled ? PLAY_LOOK.disconnected : PLAY_LOOK[state] || PLAY_LOOK.disconnected;
  const breakFrom = ORBIT_BREAK.at - PLAY_BREAK / 2;
  return (
    <div
      role="button"
      aria-label={look.label}
      aria-disabled={disabled || state === 'connecting' || undefined}
      style={{
        position: 'relative',
        width: PLAY,
        height: PLAY,
        borderRadius: '50%',
        flexShrink: 0,
        background: hover ? 'var(--surface2)' : 'var(--bg)',
        boxShadow: `${ring('var(--border)')}, 0 10px 14px 0 var(--overlay-inv)`,
        opacity: disabled ? 0.4 : 1,
        ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null),
      }}
    >
      {look.contour && !disabled && (
        <OrbitRing
          width={PLAY_CONTOUR}
          background={look.broken ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${PLAY_BREAK}deg, ${look.contour} ${PLAY_BREAK}deg 360deg)` : look.contour}
        />
      )}
      <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name={look.glyph} size={24} color={look.color} />
      </div>
    </div>
  );
}

// ── K42: the bar ──

// The phone's bottom bar with Play: the F5 pill and the button 12 apart, the two centred together in the 120 container,
// on every tab — the pill stands in one place whichever tab is open. `narrow` is a screen where the pill, the 12 and the
// button do not fit between the 16 sides: the pill keeps the bar's centre alone and the button floats over the page at
// the bar's right end, 16 from the screen's edge and 16 over the pill's top (the person's sketch). The app measures the
// pill, whose width the language and the font scale set; in English at 100 % the row needs 310, so the button floats only
// on a narrower screen, in a longer language (Turkish needs 336) or at a large font scale.
// `floating` lays the bar over the bottom of the scrolling page, as MobileNav does.
const PLAY_BAR_GAP = 12;
const PLAY_FLOAT_GAP = 16;

function PlayBar({ active = 'home', play = 'disconnected', disabled = false, narrow = false, floating = false }) {
  const button = <PlayBtn state={play} disabled={disabled} />;
  return (
    <div
      style={{
        position: floating ? 'absolute' : 'relative',
        left: 0,
        bottom: 0,
        width: '100%',
        height: MOBILE_NAV_AREA,
        boxSizing: 'border-box',
        padding: 'var(--spacing-xl) var(--spacing-md)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: PLAY_BAR_GAP,
        flexShrink: 0,
        zIndex: 5,
      }}
    >
      <BottomNav active={active} />
      {narrow ? <div style={{ position: 'absolute', right: 'var(--spacing-md)', top: `calc(var(--spacing-xl) - ${PLAY_FLOAT_GAP + PLAY}px)` }}>{button}</div> : button}
    </div>
  );
}

// ── K42: the status at the top ──

// What Play acts on, at the very top of the page under the top bar: the status in body-s (danger after an error), the
// session's timer in code-s green while connected and, at the line's right end, the traffic as K9 writes it; under it the
// chosen server — the flag 24 × 16 and the name in headline, one line with an ellipsis (F7). Unlike K9 the name stands in
// every state, idle too: the select-server button that named the choice is gone, and Play needs to say what it connects.
// Under Auto, before the core names the node, the flag's slot holds vpn_lock 16 and the line is the pool («Balancing across
// 30 servers»). The block is the page's own, on bg, with no card: one cue — the list's selected row — already marks
// the choice. `layout` desktop puts Play at the left of the two lines (the desktop has no bottom bar) and leaves the timer
// to the K4 bar, as K9 does there.
function PlayStatusHead({ layout = 'phone', state = 'disconnected', flag = 'nl', name = 'Amsterdam 1', balancing = false, duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', play, padding }) {
  const desktop = layout === 'desktop';
  const connected = state === 'connected';
  const lines = (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap' }}>
        <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)' }}>
          {STATUS_WORD[state]}
          {state === 'collecting' && <StatusDots />}
        </span>
        {connected && !desktop && <span style={{ ...T.codeS, color: 'var(--accent-green-fg)' }}>{duration}</span>}
        <span style={{ flex: 1 }} />
        {connected && !desktop && (
          <span style={{ display: 'flex', alignItems: 'center', gap: 16, ...T.codeS, color: 'var(--strong-muted)' }}>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_downward" size={12} />
              {down}
            </span>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_upward" size={12} />
              {up}
            </span>
          </span>
        )}
      </div>
      <div style={{ height: 28, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        {balancing ? (
          <span style={{ width: 24, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
            <Icon name="vpn_lock" size={16} />
          </span>
        ) : (
          <Flag code={flag} width={24} />
        )}
        <span style={{ ...T.headline, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{balancing ? 'Balancing across 30 servers' : name}</span>
      </div>
    </div>
  );
  return (
    <div style={{ boxSizing: 'border-box', padding: padding ?? (desktop ? 0 : '12px var(--spacing-md)'), display: 'flex', alignItems: 'center', gap: 'var(--spacing-md)', flexShrink: 0, minWidth: 0 }}>
      {desktop && <PlayBtn {...play} />}
      {lines}
    </div>
  );
}

// ── K42: the countries as a strip ──

// The TV's countries column (K33) turned on its side for a phone's column: a strip of the provider's countries under the
// pinned Auto, by best ping as the list is, each a flag 16 × 12 and the name in body in a 32 tab, 8 apart so the 48 areas
// of two tabs meet over and under them. The country in view is the selected row's surface3 with its name in fg, the others
// surface and strong-muted — the shelf strip's look (TvShelfStrip), so the two strips read as one language. A tap scrolls
// the list to the country; scrolling the list moves the mark, and the strip brings the marked tab into view. It runs past
// the column to the screen's edge into the shelf's fade, the cut tab saying there is more. A provider in one country has
// no strip, as it has no column.
const COUNTRY_TAB = { height: 32, gap: 8 };

function CountryStrip({ countries = [...TV_COUNTRIES, ...TV_MORE_COUNTRIES], inView = 'Netherlands', offset = 0, density }) {
  const d = useDensity(density);
  return (
    <div style={{ position: 'relative', flexShrink: 0, marginRight: -d.bleed, overflow: 'hidden' }}>
      <div style={{ display: 'flex', gap: COUNTRY_TAB.gap, transform: `translateX(${-offset}px)` }}>
        {countries.map((c) => {
          const here = inView === c.name;
          return (
            <span
              key={c.name}
              style={{
                height: COUNTRY_TAB.height,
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
              <Flag code={c.code} />
              <span style={{ ...T.body, whiteSpace: 'nowrap' }}>{c.name}</span>
            </span>
          );
        })}
      </div>
      {offset > 0 && <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: 0, width: SHELF_FADE, background: 'linear-gradient(to left, transparent, var(--bg))' }} />}
      <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, right: 0, width: SHELF_FADE, background: 'linear-gradient(to right, transparent, var(--bg))' }} />
    </div>
  );
}

// ── K42: the provider as a choice in the head (option C of q44, option B of q45) ──

// The open provider's name in its head with keyboard_arrow_down 16 after it, the two one button: a tap (a click) opens
// the providers, a sheet on the phone, an F18 menu under the name on the desktop; the arrow turns up while they are open.
// The name keeps the head's two lines and is never cut in the middle of a word.
function ProviderPickName({ name = 'Glitch VPN', open = false }) {
  return (
    <>
      {name}
      <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={16} style={{ marginLeft: 8, verticalAlign: '-2px' }} />
    </>
  );
}

// The providers in the phone's sheet: K10's choice rows (K26's), one radio for Auto across all providers, Favourites and
// each provider, the meta under the name in its K4 colour. The radio marks the provider the page shows; a tap shows
// another and closes the sheet. Rejected: K10's own rows, whose chevron says «opens its servers here» — on this Home the
// servers open on the page — and whose ⋮ repeats the head's.
const PROVIDER_CHOICES = TV_TILES.map((t) => ({ name: t.name, count: t.count, used: t.used, limit: t.limit, ended: t.ended, expiresIn: t.expiresIn }));

// K10's search across every server stands over the providers, 12 above them, as K10 has it. While it holds text the
// providers give way to the results (SearchResults); a tap on a result picks that server, shows its provider on the
// page and closes the sheet.
function ProviderChoiceSheet({ open = 'Glitch VPN', query = null }) {
  return (
    <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
        <Field type="search" state={query ? 'filled' : 'default'} value={query || undefined} />
        {query ? (
          <TvDensity.Provider value={{ name: 'phone', main: 358, lead: 0, mascot: 0 }}>
            <SearchResults countries={ALL_RESULTS} />
          </TvDensity.Provider>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
            {PROVIDER_CHOICES.map((p) => (
              <ProviderRow key={p.name} choice {...p} selected={p.name === open} />
            ))}
          </div>
        )}
      </div>
    </Sheet>
  );
}

// ── K42: search (way 1) ──

// Two scopes, each where its scope reads. On the phone the field under the open provider's head searches that provider
// alone, as K11's «Search in Glitch VPN» does: a field under one provider's head that found another's servers would
// say the wrong thing (the person). While it holds text, Auto and the countries strip give way to the results as K11
// lists them: one flat list by ping, each row K11's (the flag, the name over its protocol, the ★); Auto is no match for a
// query, and the countries strip has nothing to cross in a short list. The search across every server is K10's, at
// the top of the providers' sheet. On the desktop it is the field at the top of the providers' column (the tree), across
// every server: Ctrl+F puts the caret in it, Esc clears it; while it holds text the results take the servers' place on
// the right and the open provider's branch folds, since the results are not one provider's. A result row is K33's as in
// Favourites: the provider's name in the second line's place, and the country in the head over its rows (overline and
// count), as the list already crosses countries — so every row names its country and its provider.
// `query` is the text; with no match the place shows K3's empty state with its title alone, as the TV's empty provider
// does. The words are drafts until the copywriter.
const PROVIDER_RESULTS = {
  query: 'Amst',
  rows: [
    { flag: 'nl', name: 'Amsterdam 1', ping: 87, protocol: { transport: 'vless', network: 'xhttp' } },
    { flag: 'nl', name: 'Amsterdam 2', ping: 94, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { flag: 'nl', name: 'Amsterdam 3', ping: 112, protocol: { transport: 'vless', network: 'xhttp' } },
    { flag: 'nl', name: 'Amsterdam 4', ping: 118, protocol: { transport: 'hysteria2' } },
    { flag: 'nl', name: 'Amsterdam 5', ping: 126, protocol: { transport: 'hysteria2' } },
    { flag: 'nl', name: 'Amsterdam 6', ping: 139, protocol: { transport: 'trojan', network: 'ws' } },
    { flag: 'nl', name: 'Amsterdam 7', ping: 157, protocol: { transport: 'trojan', network: 'ws' } },
  ],
};

// «United» across every server: two countries by name, each provider's servers in it by ping.
const ALL_RESULTS_QUERY = 'United';
const ALL_RESULTS = [
  { code: 'gb', name: 'United Kingdom', count: 4, rows: [
    { name: 'London 1', ping: 64, provider: 'Glitch VPN' },
    { name: 'London 4', ping: 71, provider: 'SecureNet VPN', favourite: true },
    { name: 'London 2', ping: 83, provider: 'Glitch VPN' },
    { name: 'Manchester 1', ping: 102, provider: 'SecureNet VPN' },
  ] },
  { code: 'us', name: 'United States', count: 3, rows: [
    { name: 'New York 1', ping: 142, provider: 'Glitch VPN' },
    { name: 'New York 3', ping: 156, provider: 'SecureNet VPN' },
    { name: 'Dallas 1', ping: 188, provider: 'Glitch VPN' },
  ] },
];

const NO_RESULTS_QUERY = 'Tokyo';

// The search inside the open provider, the phone's field under the head (F2 search, 40).
function ProviderSearch({ provider = 'Glitch VPN', query = null }) {
  return <Field type="search" state={query ? 'filled' : 'default'} value={query || undefined} placeholder={`Search in ${provider}`} />;
}

// The results: `rows` a flat list by ping (inside one provider), or `countries` under their heads (across every server).
function SearchResults({ rows = null, countries = null, selected = null, hover = null }) {
  if (rows) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {rows.map((r) => (
          <TvServerRow key={r.name} {...r} selected={selected === r.name} />
        ))}
      </div>
    );
  }
  return <TvServerList countries={countries} selected={selected} focus={hover ? { row: hover, part: 'menu' } : null} />;
}

// No match: K3's empty state, its title alone, in the middle of the place the results would take.
function NoServersFound() {
  return (
    <div style={{ flex: 1, minHeight: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <EmptyState layout="advanced" title="No servers found" body={null} actions={false} />
    </div>
  );
}

// The desktop's providers under the name: F18's panel, 4 under the head's first line, its left edge on the name; one item
// per tile, the open one checked, the names alone (Auto's and Favourites' glyphs would stand the providers' names off
// their column).
function ProviderMenu({ open = 'Glitch VPN', hover = 'SecureNet VPN' }) {
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, left: 0, top: 'calc(var(--control) + 4px)' }}>
      {TV_TILES.map((t) => (
        <MenuItem key={t.id} label={t.name} checked={t.id === open} state={t.id === hover ? 'hover' : 'calm'} />
      ))}
    </MenuPanel>
  );
}

// ── K42: the providers as a tree (option A of q45) ──

// The desktop's left column holds the providers, and the open provider's countries under it, one level in: a mail
// client's folders. A provider's row is a desktop list row, 40, padding 0 12, radius 8: its lead slot 16 holds the
// disclosure — keyboard_arrow_down while open, arrow_forward_ios 12 closed — or Auto's and Favourites' glyph, which open
// no countries; the name in row-title, fg while open and strong-muted closed; the check 16 of the choice in force at its
// end. The countries stand under the open provider as the countries column does (K33 at the remote's density): 32, 4
// apart, the flag in line with the providers' names, the country in view surface3; a provider in one country lists none.
// ↑↓ walk the whole column, → enters the servers; the pointer lights a row surface2.
const TREE_WIDTH = 176;
const TREE_INDENT = 16 + 8;

function ProviderTree({ tiles = TV_TILES, open = 'Glitch VPN', selected = 'Glitch VPN', inView = 'Netherlands', hover = null, countries = [...TV_COUNTRIES, ...TV_MORE_COUNTRIES] }) {
  const row = (t) => {
    const isOpen = t.id === open;
    const lead = t.icon ? <Icon name={t.icon} size={16} /> : <Icon name={isOpen ? 'keyboard_arrow_down' : 'arrow_forward_ios'} size={isOpen ? 16 : 12} />;
    return (
      <div key={t.id} style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0, background: hover === t.id ? 'var(--surface2)' : 'transparent', color: isOpen ? 'var(--fg)' : 'var(--strong-muted)' }}>
        <span style={{ width: 16, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>{lead}</span>
        <span style={{ ...ROW_TEXT, color: 'inherit', flex: 1 }}>{t.name}</span>
        {selected === t.id && <Icon name="check" size={16} color="var(--accent-green-fg)" />}
      </div>
    );
  };
  return (
    <div style={{ width: TREE_WIDTH, flexShrink: 0, display: 'flex', flexDirection: 'column' }}>
      {tiles.map((t) => (
        <React.Fragment key={t.id}>
          {row(t)}
          {t.id === open && !t.icon && (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4, padding: `0 0 8px ${TREE_INDENT}px` }}>
              {countries.map((c) => (
                <div key={c.name} style={{ height: 32, boxSizing: 'border-box', padding: '0 12px', borderRadius: 8, display: 'flex', alignItems: 'center', gap: 8, background: inView === c.name ? SELECTED_ROW : 'transparent' }}>
                  <Flag code={c.code} />
                  <span style={{ ...T.body, color: inView === c.name ? 'var(--fg)' : 'var(--strong-muted)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.name}</span>
                </div>
              ))}
            </div>
          )}
        </React.Fragment>
      ))}
    </div>
  );
}

// ── K42: way 2, the groups (q46) ──

// Way 2, «as Happ and INCY do», drawn beside way 1 for the person to compare (q46): Home is one list of groups, with no
// shelf and no countries strip. Every group is a card — surface, --round-card, padding 4 — holding one object: its bar
// and, while open, its servers. The bar is K10's provider row put together from the same parts: the 32 lead (⋮ of the
// provider's options, or Auto's and Favourites' glyph), the name in full over K10's one fact in its K4 colour, the best
// ping, and F19's disclosure in the 32 trailing slot (keyboard_arrow_down 12 closed, keyboard_arrow_up 12 open, as the
// left-out line has it). An open provider's card holds the provider's Auto with K11's two summary actions beside it,
// Update and Ping all, ghost icon-btns 16 apart on the phone and 8 on the desktop, as way 1's Auto line on the desktop
// (K33's Auto bar), then its countries' heads where it has several (K33's head: the overline and the count) and K11's rows: on the phone the ★ alone, a long
// press for the options and one server's ping; on the desktop the ★ and ⋮, filled under the pointer. A tap on the bar
// opens or closes the group; several may be open at once. Auto across all providers is a card of one row, first.
const GROUP_GAP = 8;

function GroupBar({ tile, open = false, desktop = false, state }) {
  const lead = tile.icon ? <Icon name={tile.icon} size={16} /> : <Menu items={tile.appNamed ? MENUS.myConfig : MENUS.provider} open={false} />;
  const facts = { count: tile.count, used: tile.used, limit: tile.limit, ended: tile.ended, expiresIn: tile.expiresIn };
  return (
    <ChoiceListRow state={state}>
      <span style={{ width: 32, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>{lead}</span>
      <TwoLines title={tile.name} sub={<MetaLine {...facts} />} />
      <Ping ms={tile.ping} />
      <TrailingSlot>
        <Icon name={open ? 'keyboard_arrow_up' : 'keyboard_arrow_down'} size={12} />
      </TrailingSlot>
    </ChoiceListRow>
  );
}

const groupCard = { boxSizing: 'border-box', padding: 4, borderRadius: 'var(--round-card)', background: 'var(--surface)', display: 'flex', flexDirection: 'column', gap: 0, flexShrink: 0 };

// One group: its bar and, `open`, its servers by country. `selected` is the choice in force (a server's name or
// 'Auto'), `hover` a row under the pointer, `pressed` a row the finger holds, with its options under it.
function ServerGroup({ tile, open = false, countries = TV_COUNTRIES, desktop = false, selected = null, hover = null, pressed = null }) {
  return (
    <div style={groupCard}>
      <GroupBar tile={tile} open={open} desktop={desktop} />
      {open && (
        <div style={{ display: 'flex', flexDirection: 'column', gap: desktop ? 0 : LIST_GAP, paddingBottom: 4 }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
            <div style={{ flex: 1, minWidth: 0 }}>
              <AutoRow lead={16} trailing={false} selected={selected === 'Auto'} />
            </div>
            <ListHeadActions gap={desktop ? ROW_ACTION_GAP : SUMMARY_ACTION_GAP} />
            <span style={{ width: 'var(--spacing-sm)', flexShrink: 0 }} />
          </div>
          {countries.map((c) => (
            <React.Fragment key={c.code}>
              {countries.length > 1 && <TvCountryHead name={c.name} count={c.count} />}
              {c.rows.map((r) => (
                <ServerRow key={r.name} flag={c.code} {...r} home touch={!desktop} desktop={desktop} selected={selected === r.name} state={hover === r.name ? 'hover' : undefined} longPress={pressed === r.name} />
              ))}
            </React.Fragment>
          ))}
        </div>
      )}
    </div>
  );
}

// The list of groups: Auto across all providers, Favourites, then the providers by last use, as the shelf orders its
// tiles. `open` names the open groups.
function ServerGroups({ open = ['Glitch VPN'], desktop = false, selected, hover, pressed, countries = {} }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: GROUP_GAP }}>
      <div style={groupCard}>
        <AutoRow selected={selected === 'All providers'} />
      </div>
      {TV_TILES.filter((t) => t.id !== 'auto').map((t) => (
        <ServerGroup key={t.id} tile={t} open={open.includes(t.id)} countries={countries[t.id] || TV_COUNTRIES} desktop={desktop} selected={selected} hover={hover} pressed={pressed} />
      ))}
    </div>
  );
}

// ── K42: the specimens ──

const PLAY_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const playCell = (node, platform, padding = 16) => (
  <Stage platform={platform} padding={padding}>
    {node}
  </Stage>
);

function PlayBarSpecimen({ width, height = MOBILE_NAV_AREA, play, narrow, disabled, caption }) {
  return (
    <Specimen caption={caption}>
      <Stage width={width} height={height}>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
          <PlayBar play={play} narrow={narrow} disabled={disabled} />
        </div>
      </Stage>
    </Specimen>
  );
}

// A desktop page's column at the remote's density in a mouse's hands, for the q45 specimens.
function PointerCell({ width = 640, height, children }) {
  return (
    <Stage platform="desktop" width={width + 48} height={height} padding="16px 24px">
      <TvDensity.Provider value={{ name: 'pointer', main: width, lead: 0, mascot: 0 }}>{children}</TvDensity.Provider>
    </Stage>
  );
}

function PhoneCell({ width = 390, children }) {
  return (
    <Stage width={width}>
      <TvDensity.Provider value={{ name: 'phone', main: width - 32, lead: 0, mascot: 0 }}>{children}</TvDensity.Provider>
    </Stage>
  );
}

XP.specs.K42 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Кнопка Play — пять состояний: знак говорит действие, контур — состояние; ничего не движется</span>
    <SpecGrid
      columns={['idle', 'connecting', 'connected', 'error', 'disabled']}
      labelWidth={128}
      gap="16px 24px"
      rows={[
        { label: 'телефон · 56', cells: [...PLAY_STATES.map((s) => playCell(<PlayBtn state={s} />)), playCell(<PlayBtn disabled />)] },
        { label: 'desktop · курсор', cells: [...PLAY_STATES.map((s) => (s === 'connecting' ? null : playCell(<PlayBtn state={s} hover />, 'desktop'))), null] },
        { label: 'desktop · фокус клавиатуры', cells: [...PLAY_STATES.map((s) => playCell(<PlayBtn state={s} focus />, 'desktop')), null] },
      ]}
    />
    <span style={SPEC_HEAD}>Нижняя панель — пилюля F5 и Play рядом, по центру вместе; на узком экране Play над панелью у правого края</span>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-end', flexWrap: 'wrap' }}>
      <PlayBarSpecimen width={390} play="disconnected" caption="390 · не подключено" />
      <PlayBarSpecimen width={390} play="connected" caption="390 · подключено" />
      <PlayBarSpecimen width={300} height={192} play="disconnected" narrow caption="300 · узкий: ряд не влезает между полями 16" />
    </div>
    <span style={SPEC_HEAD}>Состояние и выбранный сервер вверху страницы — под шапкой, во всех состояниях с именем</span>
    <SpecGrid
      columns={['телефон · 390']}
      labelWidth={128}
      gap="12px 24px"
      rows={[
        { label: 'collecting', cells: [<PhoneCell><PlayStatusHead state="collecting" /></PhoneCell>] },
        { label: 'idle', cells: [<PhoneCell><PlayStatusHead state="disconnected" /></PhoneCell>] },
        { label: 'connecting', cells: [<PhoneCell><PlayStatusHead state="connecting" /></PhoneCell>] },
        { label: 'connected', cells: [<PhoneCell><PlayStatusHead state="connected" /></PhoneCell>] },
        { label: 'Auto, узел ещё не назван', cells: [<PhoneCell><PlayStatusHead state="connecting" balancing /></PhoneCell>] },
        { label: 'error', cells: [<PhoneCell><PlayStatusHead state="error" /></PhoneCell>] },
      ]}
    />
    <span style={SPEC_HEAD}>Desktop Standard — Play слева от двух строк, таймер в полосе K4</span>
    {playCell(<div style={{ width: 640 }}><PlayStatusHead layout="desktop" state="connected" play={{ state: 'connected' }} /></div>, 'desktop', '16px 24px')}
    <span style={SPEC_HEAD}>Страны строкой — столбец стран TV, повёрнутый для колонки телефона</span>
    <PhoneCell>
      <div style={{ padding: '12px 16px' }}>
        <CountryStrip />
      </div>
    </PhoneCell>
    <span style={SPEC_HEAD}>Вопрос q44 — имена провайдеров на телефоне целиком, при 360: A, B или C (рекомендую C) — LM12–LM15</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="A · целые плитки, у края только край следующей">
        <PhoneCell width={360}>
          <div style={{ padding: '16px 16px 28px' }}>
            <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} start={2} whole />
          </div>
        </PhoneCell>
      </Specimen>
      <Specimen caption="B · имена вкладками, с переносом строк">
        <PhoneCell width={360}>
          <div style={{ padding: 16 }}>
            <TvShelfStrip open="Glitch VPN" selected="Glitch VPN" wrap />
          </div>
        </PhoneCell>
      </Specimen>
      <Specimen caption="C · имя в голове со стрелкой открывает шторку">
        <PhoneCell width={360}>
          <div style={{ padding: 16 }}>
            <TvPaneHead name={<ProviderPickName />} options facts={<span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>} />
          </div>
        </PhoneCell>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Вопрос q45 — desktop Standard без прокрутки вбок: A, B или C (рекомендую A) — LS4–LS6</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="A · провайдеры деревом в левой колонке, страны открытого под ним">
        <PointerCell width={176}>
          <ProviderTree hover="SecureNet VPN" />
        </PointerCell>
      </Specimen>
      <Specimen caption="B · имя в голове открывает меню F18">
        <PointerCell width={320} height={312}>
          <div style={{ position: 'relative' }}>
            <TvPaneHead name={<ProviderPickName open />} options facts={<SubscriptionFacts />} />
            <ProviderMenu />
          </div>
        </PointerCell>
      </Specimen>
      <Specimen caption="C · имена вкладками, с переносом строк">
        <PointerCell width={640}>
          <TvShelfStrip open="Glitch VPN" selected="Glitch VPN" wrap hover="SecureNet VPN" />
        </PointerCell>
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Строка в Settings › Interface — слова-заглушки до копирайтера</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · выключено">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="телефон · включено">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow on />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K42-play-home.rules.md')} />
  </Spec>
);

Object.assign(window, {
  PLAY,
  PLAY_LOOK,
  PlayBtn,
  PlayBar,
  PlayStatusHead,
  CountryStrip,
  ProviderPickName,
  ProviderChoiceSheet,
  ProviderMenu,
  ProviderTree,
  ServerGroups,
  ProviderSearch,
  SearchResults,
  NoServersFound,
  PROVIDER_RESULTS,
  ALL_RESULTS,
  ALL_RESULTS_QUERY,
  NO_RESULTS_QUERY,
});
