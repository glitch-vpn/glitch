// Area: servers | K42 · Home with Play, its pages: the phone's (any width), the desktop's Standard window and the tablet in
// portrait, built from the TV Home's servers part (K33) at the `phone`, `pointer` and `portrait` densities, with K42's
// status at the top and Play in the bottom bar. The phone chooses the provider in its head through a sheet (q44, C), the
// desktop lists the providers as a tree (q45, A). The choice in these samples is Amsterdam 1 of Example VPN, picked by hand.

// The open provider's facts in a phone's column: the traffic and the expiry. «Updated at» is left out — at 358 it would
// be cut — and the Update button's loader says an update runs; under 340 the expiry goes too.
// geoFiles: K4's GeoFilesNote in the expiry's place; the head's own Refresh is beside the name. geoFit: where the three do not
// fit, `figures`, the bar gone, or `note`, the note alone, its state under the name if it must.
function PhoneFacts({ width, geoFiles, geoFit }) {
  return (
    <>
      {geoFit !== 'note' && (
        <span style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
          {geoFit !== 'figures' && <TrafficBar width={64} fill="62.5%" color="var(--accent-green)" />}
          <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>12.5 / 20 GB</span>
        </span>
      )}
      {geoFiles && <GeoFilesNote state={geoFiles} wraps={geoFit === 'note'} />}
      {width >= 340 && !geoFiles && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 }}>Expires: 01.08.2026</span>}
    </>
  );
}

// The phone's list: the open provider's head, its name with the arrow that opens the providers' sheet (`sheetOpen` while
// it is up), the search inside this provider, its Auto, the countries strip and the servers by country. `rows` overrides
// a row's props by name (a long press's state and menu).
function PlayList({ width, selected, connected, switching = null, rows = {}, busy = null, sheetOpen = false, geoFiles, geoFit }) {
  const countries = TV_COUNTRIES.map((c) => ({ ...c, rows: c.rows.map((r) => ({ ...r, ...rows[r.name] })) }));
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
      <TvPaneHead name={<ProviderPickName open={sheetOpen} />} options busy={busy} facts={<PhoneFacts width={width} geoFiles={geoFiles} geoFit={geoFit} />} />
      <ProviderSearch />
      <TvAutoRow selected={selected === 'Auto'} />
      <CountryStrip />
      <TvServerList countries={countries} selected={selected} connected={connected} switching={switching} />
    </div>
  );
}

// What stays over the servers while they scroll, from the free height (K42 «What stays while the servers scroll»): `both` the
// state and the provider's block, `provider` the block alone. The block is the open provider's head, its search and
// the countries; Auto is a row of the list and goes up with it. The block's plate is bg with the top bar's line under it, drawn
// once servers run beneath. `underHeader`: the state has gone up, and the top bar's own line is over the block.
function StuckProviderBlock({ width, inView = 'Germany', underHeader = false }) {
  return (
    <div style={{ position: 'relative', zIndex: 1, background: 'var(--bg)', boxShadow: `${underHeader ? 'inset 0 1px 0 0 var(--border), ' : ''}inset 0 -1px 0 0 var(--border)`, padding: '4px var(--spacing-md) 8px', display: 'flex', flexDirection: 'column', gap: 12, flexShrink: 0 }}>
      <TvPaneHead name={<ProviderPickName />} options facts={<PhoneFacts width={width} />} />
      <ProviderSearch />
      <CountryStrip inView={inView} />
    </div>
  );
}

// The phone's page. The top bar, then the status block; under it the page scrolls: the open provider's head,
// the search inside it, Auto, the countries strip and the servers, ending under the bar, which floats over it.
// `scrolled` is the list deep in a country, and `sticks` what stays over it. `keyboard`: the system's keyboard is up, and the bar is away.
// A larger text: `rowGrowth` is what a server's two lines add to its row, `factsWidth` a column the head's facts fit as if it were.
// `empty` is Home with no servers: no status, K3 in the page's centre, Play disabled. `collecting` is the start before the
// core's first status. `sheet` is the providers' sheet up, `sheetSearch` its search across every server holding text.
// `search` is the search inside the open provider holding text: the head, the field and the results (or, `search`
// 'none', nothing found). `playPressed` is a finger on Play. While `state` is switching (K9) the status names
// `selected` and the list keeps `connected` on the last confirmed server. `killSwitch`, on every shell: the kill switch holds
// traffic, and the status block says it (K15). `page` takes the open provider's place in the page: Auto's or Favourites' head and
// rows. `balancing`: the status names the pool. `cause`, `word`: PlayStatusHead's. `waiting`, with `empty`: a subscription is in and has no servers: `page` is its head
// and `waiting` K3's state in the list's place; on the desktop too. A `narrow` bar then leaves Play out: it would float over the
// state's own button, with nothing to connect.
function PlayHomePhone({ width = 390, state = 'disconnected', selected = 'Amsterdam 1', connected = null, scrolled = false, empty = false, narrow = false, rows, busy, unread = false, sheet = false, sheetSearch = false, search = null, playPressed = false, mode = 'vpn', wraps = false, killSwitch = false, geoFiles, geoFit, page, balancing, flag, waiting, cause, word, sticks = 'both', keyboard = false, statusLook, factsWidth = width, rowGrowth = 0 }) {
  const collecting = state === 'collecting';
  const density = { name: 'phone', main: width - 32, lead: 0, mascot: 0 };
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      {!empty && !(scrolled && sticks !== 'both') && <PlayStatusHead look={statusLook} state={state} name={state === 'switching' ? selected : connected || selected} flag={flag} balancing={balancing} traffic={width >= 340} mode={mode} wraps={wraps} killSwitch={killSwitch} cause={cause} word={word} />}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        <LiveRowMode.Provider value={mode}>
          <TvDensity.Provider value={density}>
            {search ? (
              <div style={{ height: '100%', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 12, padding: `4px var(--spacing-md) ${search === 'none' ? MOBILE_NAV_AREA : 0}px` }}>
                <TvPaneHead name={<ProviderPickName />} options facts={<PhoneFacts width={width} />} />
                <ProviderSearch query={search === 'none' ? NO_RESULTS_QUERY : PROVIDER_RESULTS.query} />
                {search === 'none' ? <NoServersFound /> : <SearchResults rows={PROVIDER_RESULTS.rows} selected={selected} />}
              </div>
            ) : empty ? (
              <div style={{ position: 'absolute', inset: `0 var(--spacing-md) ${MOBILE_NAV_AREA}px`, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: waiting ? 'flex-start' : 'center' }}>
                {waiting && <div style={{ alignSelf: 'stretch', paddingTop: 12 }}>{page}</div>}
                {waiting && <span style={{ flex: '1 0 16px' }} />}
                {waiting || <EmptyState layout="mobile" />}
                {waiting && <span style={{ flex: '1 0 0' }} />}
              </div>
            ) : scrolled ? (
              <>
                <StuckProviderBlock width={factsWidth} underHeader={sticks === 'provider'} />
                <div style={{ padding: '0 var(--spacing-md)', '--control': `${40 + rowGrowth}px` }}>
                  <TvServerList countries={TV_COUNTRIES.slice(1)} selected={selected} connected={connected} />
                </div>
              </>
            ) : (
              <div style={{ padding: '4px var(--spacing-md) 0' }}>
                {page || <PlayList width={width} selected={selected} connected={connected} switching={state === 'switching' ? selected : null} rows={rows} busy={busy} sheetOpen={sheet} geoFiles={geoFiles} geoFit={geoFit} />}
              </div>
            )}
          </TvDensity.Provider>
        </LiveRowMode.Provider>
      </div>
      {keyboard ? null : waiting && narrow ? <MobileNav active="home" floating /> : <PlayBar floating play={collecting ? 'disconnected' : state} disabled={collecting || empty} narrow={narrow} pressed={playPressed} />}
      {sheet && <ProviderChoiceSheet query={sheetSearch ? ALL_RESULTS_QUERY : null} />}
    </div>
  );
}

// The desktop's Standard window: the window header and the rail as they are, the page at 16 from the rail, the
// header and the window's edge, the K4 bar at the bottom as in Standard. The status heads the page with Play at its left; under it the
// TV Home's servers part at the remote's density in a mouse's hands (`pointer`): at the left the search across every
// server over the providers' tree, the open provider's countries under it; at the right the head with ⋮, Auto with
// Update and Ping all beside it, and the servers. `hover` lights a row under the pointer: its ★ and ping come up, as under
// the D-pad; `tileHover` is a provider under the pointer. `search` is the search holding text, the caret in it (Ctrl+F):
// the results in the servers' place, or, `search` 'none', nothing found. `playFocus` puts the keyboard's focus on Play,
// `playHover` the pointer. `provider`, `tiles`, `facts` and `allowance` put another sample in the tree, the open provider's
// head and K4's bar, where a frame's sample is not the page's own (K52). `empty` is Home with no servers: K3 alone in the page's
// centre and, while the kill switch holds, the status line over it. `page` and `balancing`: as on the phone, `provider` then the
// open row of the tree, 'auto' or 'favourites'. `folded`: the open provider's countries folded away in the tree. `scrolled`: the
// countries from the one the list has been scrolled to; `toTop` what floats over the list then (ToTopFloat). `dialog`: an F13 dialog
// under the window header, whose app buttons it blocks.
const STANDARD_COLUMN = SIMPLE_WINDOW - 56 - 32;

function PlayHomeDesktop({ state = 'disconnected', selected = 'Amsterdam 1', connected = null, hover = null, tileHover = null, search = null, playFocus = false, playHover = false, provider = 'Example VPN', tiles, treeCountries, facts = <SubscriptionFacts />, allowance, mode = 'vpn', killSwitch = false, empty = false, page, balancing, flag, waiting, cause, folded = false, scrolled = null, toTop, dialog }) {
  const lit = hover ? { row: hover, part: 'menu' } : null;
  if (empty) {
    return (
      <div style={FILL}>
        <WinHeader />
        <DesktopBody rail={<Rail active="home" mode="simple" />}>
          <div style={{ position: 'relative', flex: 1, minWidth: 0, boxSizing: 'border-box', padding: CONTENT_INSET, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            {killSwitch && <div style={{ position: 'absolute', inset: `${CONTENT_INSET} ${CONTENT_INSET} auto` }}><PlayStatusHead layout="desktop" killSwitch server={false} mode={mode} /></div>}
            {waiting ? (
              <TvDensity.Provider value={{ name: 'pointer', main: STANDARD_COLUMN, lead: 0, mascot: 0 }}>
                <div style={{ position: 'absolute', inset: CONTENT_INSET, display: 'flex', flexDirection: 'column' }}>
                  {page}
                  <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>{waiting}</div>
                </div>
              </TvDensity.Provider>
            ) : (
              <EmptyState />
            )}
          </div>
        </DesktopBody>
      </div>
    );
  }
  return (
    <div style={FILL}>
      <WinHeader blocked={Boolean(dialog)} />
      <DesktopBody rail={<Rail active="home" mode="simple" />} footed>
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, boxSizing: 'border-box', padding: `${CONTENT_INSET} ${CONTENT_INSET} 0`, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)', overflow: 'hidden' }}>
          <PlayStatusHead layout="desktop" state={state} name={connected || selected} flag={flag} balancing={balancing} play={state === 'collecting' ? { disabled: true } : { state, focus: playFocus, hover: playHover }} mode={mode} killSwitch={killSwitch} cause={cause} />
          <TvDensity.Provider value={{ name: 'pointer', main: STANDARD_COLUMN, lead: 0, mascot: 0 }}>
            <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 'var(--spacing-md)' }}>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)' }}>
                <Field type="search" state={search ? 'focused' : 'default'} value={search ? (search === 'none' ? NO_RESULTS_QUERY : ALL_RESULTS_QUERY) : undefined} placeholder="Search all servers" style={{ width: TREE_WIDTH }} />
                <ProviderTree tiles={tiles} countries={treeCountries} hover={tileHover} open={search ? null : provider} selected={provider} folded={folded} inView={scrolled ? scrolled[0].name : undefined} />
              </div>
              <div style={{ position: 'relative', flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)' }}>
                {toTop}
                {search === 'none' ? (
                  <NoServersFound />
                ) : search ? (
                  <TvListArea columns={false} auto={false} end>
                    <SearchResults countries={ALL_RESULTS} selected={selected} hover={hover} />
                  </TvListArea>
                ) : page || (
                  <>
                    <TvPaneHead name={provider} options facts={facts} />
                    <TvListArea columns={false} auto={{ selected: selected === 'Auto' }} actions={{ update: 'Update', ping: true }}>
                      <LiveRowMode.Provider value={mode}>
                        <TvServerList countries={scrolled || undefined} selected={selected} connected={connected} focus={lit} />
                      </LiveRowMode.Provider>
                    </TvListArea>
                  </>
                )}
              </div>
            </div>
          </TvDensity.Provider>
        </div>
      </DesktopBody>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected' || state === 'reconnecting'} held={state === 'reconnecting'} allowance={allowance} />
      {dialog && <div style={DESKTOP_DIALOG_BOX}>{dialog}</div>}
    </div>
  );
}

// The tablet in portrait, 800 wide, uses the screen's width inside the tablet's own side insets, 24 (K36), at its touch
// density: the status, then the open provider's head with the provider chosen in it through the sheet, all its facts and
// Update and Ping all in words, the search inside the provider, Auto pinned across the width, and the countries as the
// tablet's column (200) beside the servers (536), as landscape and the TV draw them (LB1). The head, the search and Auto
// stand; the column and the list scroll each on its own, as in landscape. The bar with Play is centred across the screen.
const PORTRAIT_PAGE = 800 - 2 * TABLET_SIDE;

function PlayHomePortrait({ state = 'connected', selected = 'Amsterdam 1', connected = 'Amsterdam 1', facts = <SubscriptionFacts />, killSwitch = false, scrolled = null }) {
  return (
    <TabletPortraitStage>
      <TabletPortraitBand />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', overflow: 'hidden' }}>
        <PlayStatusHead state={state} name={connected || selected} padding={`12px ${TABLET_SIDE}px`} killSwitch={killSwitch} />
        <TvDensity.Provider value={{ name: 'touch', main: PORTRAIT_PAGE, lead: 0, mascot: 0 }}>
          <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12, padding: `4px ${TABLET_SIDE}px 0` }}>
            <TvPaneHead name={<ProviderPickName />} options facts={facts} />
            <ProviderSearch />
            <TvListArea auto={{ selected: selected === 'Auto' }} inView={scrolled ? scrolled[0].name : undefined}>
              <TvServerList countries={scrolled || undefined} selected={selected} connected={connected} />
            </TvListArea>
          </div>
        </TvDensity.Provider>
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
