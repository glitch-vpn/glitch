// Area: servers | K42 · Home with Play, its pages: the phone's (any width), the desktop's Standard window and the tablet in
// portrait, built from the TV Home's servers part (K33) at the `phone` and `pointer` densities, with K42's status at the
// top and Play in the bottom bar. The choice in these samples is Amsterdam 1 of Glitch VPN, picked by hand.

// The open provider's facts in a phone's column: the traffic and the expiry. «Updated at» is left out — at 358 it would
// be cut — and the Update button's loader says an update runs; under 340 the expiry goes too.
function PhoneFacts({ width }) {
  return (
    <>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
        <TrafficBar width={64} fill="62.5%" color="var(--accent-green)" />
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>
      </span>
      {width >= 340 && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 }}>Expires: 01.08.2026</span>}
    </>
  );
}

// The list under the shelf: the open tile's head, its Auto, the countries strip and the servers by country. `rows`
// overrides a row's props by name (a long press's state and menu). `pick` makes the head's name the providers' choice
// (option C of q44): the name with its arrow, `pick` 'open' while the sheet is up, and under the head the search inside
// this provider.
function PlayList({ width, selected, connected, rows = {}, busy = null, pick = null }) {
  const countries = TV_COUNTRIES.map((c) => ({ ...c, rows: c.rows.map((r) => ({ ...r, ...rows[r.name] })) }));
  return (
    <>
      <TvPaneHead name={pick ? <ProviderPickName open={pick === 'open'} /> : 'Glitch VPN'} options busy={busy} facts={<PhoneFacts width={width} />} />
      {pick && <ProviderSearch />}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
        <TvAutoRow selected={selected === 'Auto'} />
        <CountryStrip />
      </div>
      <TvServerList countries={countries} selected={selected} connected={connected} />
    </>
  );
}

// Way 2's second provider, open in LM18: two countries of its own.
const GROUP_SAMPLES = {
  'SecureNet VPN': [
    { code: 'de', name: 'Germany', count: 12, rows: [
      { name: 'Frankfurt 4', ping: 118, protocol: { transport: 'trojan', network: 'ws' } },
      { name: 'Berlin 2', ping: 164, protocol: { transport: 'trojan', network: 'ws' } },
    ] },
    { code: 'pl', name: 'Poland', count: 6, rows: [
      { name: 'Warsaw 1', ping: 141, protocol: { transport: 'hysteria2' } },
      { name: 'Warsaw 2', ping: 152, protocol: { transport: 'hysteria2' } },
    ] },
  ],
};

// The open tile's place on the shelf: Glitch VPN, after Auto and Favourites. At rest the shelf stands where the open tile is
// whole, at the TV's keyline (shelfOffset): in a phone's column it is the third, past the edge, so the row has moved
// left and Auto is cut into the fade.
const OPEN_TILE = TV_TILES.findIndex((t) => t.id === 'Glitch VPN');

// The phone's page. The top bar, then the status block, which stays; under it the page scrolls: the shelf, the open
// tile's head, Auto, the countries strip and the servers, ending under the bar, which floats over it. `scrolled` is the
// list deep in a country: the shelf has folded into its strip (TvShelfStrip) and the countries strip holds under it, the
// two pinned under the status with a fade below them; the head and Auto have gone up. `empty` is Home with no servers:
// no status, K3 in the page's centre, Play disabled. `collecting` is the start before the core's first status.
// `providers` is how the page offers the providers (q44): 'shelf' the TV's shelf as drawn first; 'whole' a shelf of whole
// tiles (option A); 'tabs' the names as tabs that wrap (option B); 'pick' none on the page, the head's name opening
// them in a sheet (option C), `sheet` the sheet up. `groups` draws way 2 instead (q46): the list of groups, `groups`
// naming the open ones. `search` is option C's search inside the open provider holding text: the head, the field and the
// results (or, `search` 'none', nothing found); `sheetSearch` the sheet's search across every server holding text.
function PlayHomePhone({ width = 390, state = 'disconnected', selected = 'Amsterdam 1', connected = null, scrolled = false, empty = false, narrow = false, rows, busy, unread = false, providers = 'shelf', sheet = false, sheetSearch = false, groups = null, search = null }) {
  const collecting = state === 'collecting';
  const density = { name: 'phone', main: width - 32, lead: 0, mascot: 0 };
  const shelf = {
    shelf: <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} start={OPEN_TILE} />,
    whole: <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} start={OPEN_TILE} whole />,
    tabs: <TvShelfStrip open="Glitch VPN" selected="Glitch VPN" wrap />,
    pick: null,
  }[providers];
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      {!empty && <PlayStatusHead state={state} name={connected || selected} />}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <TvDensity.Provider value={density}>
          {groups ? (
            <div style={{ padding: '4px var(--spacing-md) 0' }}>
              <ServerGroups open={groups} selected={selected} countries={GROUP_SAMPLES} />
            </div>
          ) : search ? (
            <div style={{ height: '100%', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 12, padding: `4px var(--spacing-md) ${search === 'none' ? MOBILE_NAV_AREA : 0}px` }}>
              <TvPaneHead name={<ProviderPickName />} options facts={<PhoneFacts width={width} />} />
              <ProviderSearch query={search === 'none' ? NO_RESULTS_QUERY : PROVIDER_RESULTS.query} />
              {search === 'none' ? <NoServersFound /> : <SearchResults rows={PROVIDER_RESULTS.rows} selected={selected} />}
            </div>
          ) : empty ? (
            <div style={{ position: 'absolute', inset: `0 var(--spacing-md) ${MOBILE_NAV_AREA}px`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <EmptyState layout="mobile" />
            </div>
          ) : scrolled ? (
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, padding: '4px var(--spacing-md) 0' }}>
              <div style={{ position: 'relative', display: 'flex', flexDirection: 'column', gap: 12, paddingBottom: 4 }}>
                <TvShelfStrip open="Glitch VPN" />
                <CountryStrip inView="Germany" offset={0} />
              </div>
              <TvServerList countries={TV_COUNTRIES.slice(1)} selected={selected} connected={connected} />
            </div>
          ) : (
            <div style={{ display: 'flex', flexDirection: 'column', gap: providers === 'whole' ? 'var(--spacing-lg)' : 16, padding: '4px var(--spacing-md) 0' }}>
              {shelf}
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                <PlayList width={width} selected={selected} connected={connected} rows={rows} busy={busy} pick={providers === 'pick' ? (sheet ? 'open' : 'closed') : null} />
              </div>
            </div>
          )}
        </TvDensity.Provider>
        {scrolled && <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 4 + 32 + 12 + 32 + 4, height: 16, background: 'linear-gradient(to top, transparent, var(--bg))', pointerEvents: 'none' }} />}
      </div>
      <PlayBar floating play={collecting ? 'disconnected' : state} disabled={collecting || empty} narrow={narrow} />
      {sheet && <ProviderChoiceSheet query={sheetSearch ? ALL_RESULTS_QUERY : null} />}
    </div>
  );
}

// The desktop's Standard window: the window header and the rail as they are, the page at 24 from the rail and the
// window's edge, the K4 bar at the bottom as in Standard. The status heads the page with Play at its left; under it the
// TV Home's servers part at the remote's density in a mouse's hands (`pointer`): the shelf, the head with ⋮, Auto with
// Update and Ping all beside it, the countries column at the left of the servers. `hover` lights a row under the pointer:
// its ★ and ping come up, as under the D-pad.
// `providers` is how the window offers the providers (q45): 'shelf' the TV's shelf as drawn first; 'tree' the providers
// in the left column with the open one's countries under it (option A); 'menu' the head's name opening an F18 menu
// (option B), `menu` it open; 'tabs' the names as tabs that wrap over the head (option C). `tileHover` is a provider
// under the pointer. 'groups' is way 2 (q46): the list of groups, `groups` naming the open ones, `hover` a row under the
// pointer. `search` is the tree's search across every server holding text, the caret in it (Ctrl+F): the results in the
// servers' place, or, `search` 'none', nothing found. `playFocus` puts the keyboard's focus on Play.
const STANDARD_COLUMN = SIMPLE_WINDOW - 56 - 48;

function PlayHomeDesktop({ state = 'disconnected', selected = 'Amsterdam 1', connected = null, hover = null, providers = 'shelf', menu = false, tileHover = null, groups = ['Glitch VPN'], search = null, playFocus = false }) {
  const lit = hover ? { row: hover, part: 'menu' } : null;
  const servers = <TvServerList selected={selected} connected={connected} focus={lit} />;
  const auto = { selected: selected === 'Auto' };
  const actions = { update: 'Update', ping: true };
  const head = (name) => <TvPaneHead name={name} options facts={<SubscriptionFacts />} />;
  const list = (
    <TvListArea auto={auto} actions={actions}>
      {servers}
    </TvListArea>
  );
  const body = {
    shelf: (
      <>
        <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} />
        {head('Glitch VPN')}
        {list}
      </>
    ),
    tree: (
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 'var(--spacing-md)' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
          <Field type="search" state={search ? 'focused' : 'default'} value={search ? (search === 'none' ? NO_RESULTS_QUERY : ALL_RESULTS_QUERY) : undefined} placeholder="Search all servers" style={{ width: 176 }} />
          <ProviderTree hover={tileHover} open={search ? null : 'Glitch VPN'} />
        </div>
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)' }}>
          {search === 'none' ? (
            <NoServersFound />
          ) : search ? (
            <TvListArea columns={false} auto={false} end>
              <SearchResults countries={ALL_RESULTS} selected={selected} hover={hover} />
            </TvListArea>
          ) : (
            <>
              {head('Glitch VPN')}
              <TvListArea columns={false} auto={auto} actions={actions}>
                {servers}
              </TvListArea>
            </>
          )}
        </div>
      </div>
    ),
    menu: (
      <>
        <div style={{ position: 'relative', zIndex: 4 }}>
          {head(<ProviderPickName open={menu} />)}
          {menu && <ProviderMenu hover={tileHover} />}
        </div>
        {list}
      </>
    ),
    groups: (
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <ServerGroups open={groups} desktop selected={selected} hover={hover} />
        <MoreBelow />
      </div>
    ),
    tabs: (
      <>
        <TvShelfStrip open="Glitch VPN" selected="Glitch VPN" wrap hover={tileHover} />
        {head('Glitch VPN')}
        {list}
      </>
    ),
  }[providers];
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, boxSizing: 'border-box', padding: '16px var(--spacing-lg) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', overflow: 'hidden' }}>
          <PlayStatusHead layout="desktop" state={state} name={connected || selected} play={state === 'collecting' ? { disabled: true } : { state, focus: playFocus }} />
          <TvDensity.Provider value={{ name: 'pointer', main: STANDARD_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)' }}>{body}</div>
          </TvDensity.Provider>
        </div>
      </div>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected'} />
    </div>
  );
}

// The tablet in portrait: the phone's page in the portrait shell — the top-bar across the screen, the status and the list in
// the 500 column at the centre, the bar with Play centred across the screen.
function PlayHomePortrait({ state = 'connected', selected = 'Amsterdam 1', connected = 'Amsterdam 1' }) {
  return (
    <TabletPortraitStage>
      <TabletPortraitBand />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', overflow: 'hidden' }}>
        <div style={{ width: PORTRAIT_COLUMN, flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>
          <PlayStatusHead state={state} name={connected || selected} padding="16px 0 12px" />
          <TvDensity.Provider value={{ name: 'portrait', main: PORTRAIT_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16, paddingTop: 4 }}>
              <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} />
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                <PlayList width={PORTRAIT_COLUMN} selected={selected} connected={connected} />
              </div>
            </div>
          </TvDensity.Provider>
        </div>
        <PlayBar floating play={state} />
      </div>
    </TabletPortraitStage>
  );
}

Object.assign(window, {
  PlayHomePhone,
  PlayHomeDesktop,
  PlayHomePortrait,
});
