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
// overrides a row's props by name (a long press's state and menu).
function PlayList({ width, selected, connected, rows = {}, busy = null }) {
  const countries = TV_COUNTRIES.map((c) => ({ ...c, rows: c.rows.map((r) => ({ ...r, ...rows[r.name] })) }));
  return (
    <>
      <TvPaneHead name="Glitch VPN" options busy={busy} facts={<PhoneFacts width={width} />} />
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
        <TvAutoRow selected={selected === 'Auto'} />
        <CountryStrip />
      </div>
      <TvServerList countries={countries} selected={selected} connected={connected} />
    </>
  );
}

// The open tile's place on the shelf: Glitch VPN, after Auto and Favourites. At rest the shelf stands where the open tile is
// whole, at the TV's keyline (shelfOffset): in a phone's column it is the third, past the edge, so the row has moved
// left and Auto is cut into the fade.
const OPEN_TILE = TV_TILES.findIndex((t) => t.id === 'Glitch VPN');

// The phone's page. The top bar, then the status block, which stays; under it the page scrolls: the shelf, the open
// tile's head, Auto, the countries strip and the servers, ending under the bar, which floats over it. `scrolled` is the
// list deep in a country: the shelf has folded into its strip (TvShelfStrip) and the countries strip holds under it, the
// two pinned under the status with a fade below them; the head and Auto have gone up. `empty` is Home with no servers:
// no status, K3 in the page's centre, Play disabled. `collecting` is the start before the core's first status.
function PlayHomePhone({ width = 390, state = 'disconnected', selected = 'Amsterdam 1', connected = null, scrolled = false, empty = false, narrow = false, rows, busy, unread = false }) {
  const collecting = state === 'collecting';
  const density = { name: 'phone', main: width - 32, lead: 0, mascot: 0 };
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      {!empty && <PlayStatusHead state={state} name={connected || selected} />}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <TvDensity.Provider value={density}>
          {empty ? (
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
            <div style={{ display: 'flex', flexDirection: 'column', gap: 16, padding: '4px var(--spacing-md) 0' }}>
              <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} start={OPEN_TILE} />
              <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
                <PlayList width={width} selected={selected} connected={connected} rows={rows} busy={busy} />
              </div>
            </div>
          )}
        </TvDensity.Provider>
        {scrolled && <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, top: 4 + 32 + 12 + 32 + 4, height: 16, background: 'linear-gradient(to top, transparent, var(--bg))', pointerEvents: 'none' }} />}
      </div>
      <PlayBar floating play={collecting ? 'disconnected' : state} disabled={collecting || empty} narrow={narrow} />
    </div>
  );
}

// The desktop's Standard window: the window header and the rail as they are, the page at 24 from the rail and the
// window's edge, the K4 bar at the bottom as in Standard. The status heads the page with Play at its left; under it the
// TV Home's servers part at the remote's density in a mouse's hands (`pointer`): the shelf, the head with ⋮, Auto with
// Update and Ping all beside it, the countries column at the left of the servers. `hover` lights a row under the pointer:
// its ★ and ping come up, as under the D-pad.
const STANDARD_COLUMN = SIMPLE_WINDOW - 56 - 48;

function PlayHomeDesktop({ state = 'disconnected', selected = 'Amsterdam 1', connected = null, hover = null }) {
  const lit = hover ? { row: hover, part: 'menu' } : null;
  return (
    <div style={FILL}>
      <WinHeader />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, boxSizing: 'border-box', padding: '16px var(--spacing-lg) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', overflow: 'hidden' }}>
          <PlayStatusHead layout="desktop" state={state} name={connected || selected} play={{ state }} />
          <TvDensity.Provider value={{ name: 'pointer', main: STANDARD_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)' }}>
              <TvShelf open="Glitch VPN" selected="Glitch VPN" add={false} />
              <TvPaneHead name="Glitch VPN" options facts={<SubscriptionFacts />} />
              <TvListArea auto={{ selected: selected === 'Auto' }} actions={{ update: 'Update', ping: true }}>
                <TvServerList selected={selected} connected={connected} focus={lit} />
              </TvListArea>
            </div>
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
