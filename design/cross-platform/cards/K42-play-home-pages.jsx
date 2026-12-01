// Area: servers | K42 · Home with Play, its pages: the phone's (any width), the desktop's Standard window and the tablet in
// portrait, built from the TV Home's servers part (K33) at the `phone`, `pointer` and `portrait` densities, with K42's
// status at the top and Play in the bottom bar. The phone chooses the provider in its head through a sheet (q44, C), the
// desktop lists the providers as a tree (q45, A). The choice in these samples is Amsterdam 1 of Glitch VPN, picked by hand.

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

// The phone's list: the open provider's head, its name with the arrow that opens the providers' sheet (`sheetOpen` while
// it is up), the search inside this provider, its Auto, the countries strip and the servers by country. `rows` overrides
// a row's props by name (a long press's state and menu).
function PlayList({ width, selected, connected, rows = {}, busy = null, sheetOpen = false }) {
  const countries = TV_COUNTRIES.map((c) => ({ ...c, rows: c.rows.map((r) => ({ ...r, ...rows[r.name] })) }));
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
      <TvPaneHead name={<ProviderPickName open={sheetOpen} />} options busy={busy} facts={<PhoneFacts width={width} />} />
      <ProviderSearch />
      <TvAutoRow selected={selected === 'Auto'} />
      <CountryStrip />
      <TvServerList countries={countries} selected={selected} connected={connected} />
    </div>
  );
}

// The phone's page. The top bar, then the status block, which stays; under it the page scrolls: the open provider's head,
// the search inside it, Auto, the countries strip and the servers, ending under the bar, which floats over it.
// `scrolled` is the list deep in a country: the head, the search and Auto have gone up, and the countries strip holds
// pinned under the status with a fade below it — the status names the choice, the strip says where in the list one is.
// `empty` is Home with no servers: no status, K3 in the page's centre, Play disabled. `collecting` is the start before the
// core's first status. `sheet` is the providers' sheet up, `sheetSearch` its search across every server holding text.
// `search` is the search inside the open provider holding text: the head, the field and the results (or, `search`
// 'none', nothing found).
function PlayHomePhone({ width = 390, state = 'disconnected', selected = 'Amsterdam 1', connected = null, scrolled = false, empty = false, narrow = false, rows, busy, unread = false, sheet = false, sheetSearch = false, search = null }) {
  const collecting = state === 'collecting';
  const density = { name: 'phone', main: width - 32, lead: 0, mascot: 0 };
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      {!empty && <PlayStatusHead state={state} name={connected || selected} traffic={width >= 340} />}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <TvDensity.Provider value={density}>
          {search ? (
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
              <div style={{ paddingBottom: 4 }}>
                <CountryStrip inView="Germany" offset={0} />
              </div>
              <TvServerList countries={TV_COUNTRIES.slice(1)} selected={selected} connected={connected} />
            </div>
          ) : (
            <div style={{ padding: '4px var(--spacing-md) 0' }}>
              <PlayList width={width} selected={selected} connected={connected} rows={rows} busy={busy} sheetOpen={sheet} />
            </div>
          )}
        </TvDensity.Provider>
        {scrolled && <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 4 + 32 + 4, height: 16, background: 'linear-gradient(to top, transparent, var(--bg))', pointerEvents: 'none' }} />}
      </div>
      <PlayBar floating play={collecting ? 'disconnected' : state} disabled={collecting || empty} narrow={narrow} />
      {sheet && <ProviderChoiceSheet query={sheetSearch ? ALL_RESULTS_QUERY : null} />}
    </div>
  );
}

// The desktop's Standard window: the window header and the rail as they are, the page at 24 from the rail and the
// window's edge, the K4 bar at the bottom as in Standard. The status heads the page with Play at its left; under it the
// TV Home's servers part at the remote's density in a mouse's hands (`pointer`): at the left the search across every
// server over the providers' tree, the open provider's countries under it; at the right the head with ⋮, Auto with
// Update and Ping all beside it, and the servers. `hover` lights a row under the pointer: its ★ and ping come up, as under
// the D-pad; `tileHover` is a provider under the pointer. `search` is the search holding text, the caret in it (Ctrl+F):
// the results in the servers' place, or, `search` 'none', nothing found. `playFocus` puts the keyboard's focus on Play.
const STANDARD_COLUMN = SIMPLE_WINDOW - 56 - 48;

function PlayHomeDesktop({ state = 'disconnected', selected = 'Amsterdam 1', connected = null, hover = null, tileHover = null, search = null, playFocus = false }) {
  const lit = hover ? { row: hover, part: 'menu' } : null;
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, boxSizing: 'border-box', padding: '16px var(--spacing-lg) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', overflow: 'hidden' }}>
          <PlayStatusHead layout="desktop" state={state} name={connected || selected} play={state === 'collecting' ? { disabled: true } : { state, focus: playFocus }} />
          <TvDensity.Provider value={{ name: 'pointer', main: STANDARD_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 'var(--spacing-md)' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
                <Field type="search" state={search ? 'focused' : 'default'} value={search ? (search === 'none' ? NO_RESULTS_QUERY : ALL_RESULTS_QUERY) : undefined} placeholder="Search all servers" style={{ width: TREE_WIDTH }} />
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
                    <TvPaneHead name="Glitch VPN" options facts={<SubscriptionFacts />} />
                    <TvListArea columns={false} auto={{ selected: selected === 'Auto' }} actions={{ update: 'Update', ping: true }}>
                      <TvServerList selected={selected} connected={connected} focus={lit} />
                    </TvListArea>
                  </>
                )}
              </div>
            </div>
          </TvDensity.Provider>
        </div>
      </div>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected'} />
    </div>
  );
}

// The tablet in portrait follows the phone: its column is 500, a finger's, and the phone's page stands in it as K36 stands
// the phone's Home — the top-bar across the screen, the status and the list in the column at the centre, the bar with Play
// centred across the screen. The desktop's tree would leave the servers 308 beside its 176 column, less than the phone's 358.
function PlayHomePortrait({ state = 'connected', selected = 'Amsterdam 1', connected = 'Amsterdam 1' }) {
  return (
    <TabletPortraitStage>
      <TabletPortraitBand />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', overflow: 'hidden' }}>
        <div style={{ width: PORTRAIT_COLUMN, flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column' }}>
          <PlayStatusHead state={state} name={connected || selected} padding="16px 0 12px" />
          <TvDensity.Provider value={{ name: 'portrait', main: PORTRAIT_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ paddingTop: 4 }}>
              <PlayList width={PORTRAIT_COLUMN} selected={selected} connected={connected} />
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
