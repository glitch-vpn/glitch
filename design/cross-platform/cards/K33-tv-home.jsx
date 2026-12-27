// Area: tv | K33 · Android TV Home: the providers as tiles and their servers. The hero, the page, and the card's specimens;
// the shelf, the servers and the open provider are K33-tv-home-shelf.jsx, -servers.jsx and -provider.jsx. Its rules:
// K33-tv-home.rules.md and K33-tv-home-provider.rules.md.

// ── K33: the hero ──

// Home's lead column: the logo and the navigation (TvLeadHead), the mascot at D 140 with its focus in the visor's
// shape, and under it what the mascot will connect or has connected — the status (K9's words, the timer in green while connected), the
// server's name in the headline role, its provider (vpn_lock 12 before it when Auto chose the server, as the
// select-server-btn writes it) and the traffic. Nothing here is a button but the mascot: the choice is made in
// the main column. Reconnecting (`held`, K9) keeps the session's timer in muted-fg and drops the traffic. Switching
// (K9, #840) keeps the timer in green and the traffic, and names the server it goes to.
const TV_HERO = {
  disconnected: { status: 'Not connected', name: 'Amsterdam 1', flag: 'nl', provider: 'Example VPN', auto: true },
  connecting: { status: 'Connecting', name: 'Amsterdam 1', flag: 'nl', provider: 'Example VPN', auto: true },
  connected: { status: 'Connected', name: 'Amsterdam 1', flag: 'nl', provider: 'Example VPN', auto: true, timer: '23m 58s', down: '4.2 MB', up: '429.1 KB' },
  switching: { status: 'Switching', name: 'Amsterdam 3', flag: 'nl', provider: 'Example VPN', timer: '23m 58s', down: '4.2 MB', up: '429.1 KB' },
  reconnecting: { status: 'Reconnecting', name: 'Amsterdam 1', flag: 'nl', provider: 'Example VPN', auto: true, timer: '23m 58s', held: true },
  error: { status: 'Error', name: 'Amsterdam 1', flag: 'nl', provider: 'Example VPN', auto: true },
};

// `killSwitch`: the kill switch holds traffic (K15, B-0186): not connected or after an error its line takes the
// empty traffic line. `mode` proxy (K15), a tablet's alone, since the TV has the VPN alone: K9's words, the proxy's
// address in the state's place. `cause`: why there is no VPN (K9-status-cause.jsx), in the place of the name, the provider and the
// traffic; `touch` the tablet, which has the cause's step. `hero.balancing`: Auto before the core names a node, a name with no flag.
function TvHeroStatus({ state = 'disconnected', hero = TV_HERO[state], width = TV_LEAD, run = null, mark = false, killSwitch = false, mode = 'vpn', cause, touch = false }) {
  const why = causeOf(cause, !touch);
  const tone = state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)';
  return (
    <div style={{ width, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, textAlign: 'center' }}>
      <span style={{ ...T.bodyS, color: tone, display: 'flex', gap: 8, whiteSpace: 'nowrap' }}>
        <StatusWords state={state} mode={mode} word={causeWord(state, cause) || hero.status} />
        {hero.timer && !why && <span style={{ ...T.codeS, color: hero.held ? 'var(--muted-fg)' : 'var(--accent-green-fg)' }}>{hero.timer}</span>}
      </span>
      {why && <CentredCause cause={why} gap={4} listed />}
      {!why && <>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8, maxWidth: '100%', minWidth: 0 }}>
        {!hero.balancing && <Flag code={hero.flag} width={24} />}
        {run ? (
          <TvMarquee text={hero.name} run={run} mark={mark} textStyle={T.headline} style={{ flex: '0 1 auto', minWidth: 0 }} />
        ) : (
          <span style={{ ...T.headline, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 }}>{hero.name}</span>
        )}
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
        {killSwitch && (state === 'disconnected' || state === 'error') && <KillSwitchNote />}
      </span>
      </>}
    </div>
  );
}

// On a tablet the logo and the navigation are the band's and the hero is the mascot and its status alone (`head`
// false); the mascot is the phone's D 217, its status 24 under it as K9 stands on the phone.
function TvHero({ state = 'disconnected', focus = false, navFocus = null, navDot = null, empty = false, head = true, density, choice, mode, cause }) {
  const d = useDensity(density);
  return (
    <div style={{ width: d.lead, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
      {head && <TvLeadHead active="home" focus={navFocus} dot={navDot} />}
      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: d.statusGap }}>
        <HomeConnect state={empty ? 'disconnected' : state} width={d.mascot} dimmed={empty} focus={focus} focusWidth={TV_FOCUS_PX} focusHover={!d.touch} />
        {!empty && <TvHeroStatus state={state} hero={{ ...TV_HERO[state], ...choice }} width={d.lead} mode={mode} cause={cause} touch={d.touch} />}
      </div>
    </div>
  );
}

// ── K33: Home ──

// Home is one page: the hero at the left under the logo and the navigation, at the right the shelf of tiles from
// the top of the safe area, and the open tile's head and servers under it — at rest Auto and two servers.
// `scrolled` is the page with the D-pad gone down into the list: the shelf has folded into its strip (TvShelfStrip),
// the head stands under it and the list takes the rest. The hero stays: ← from the countries or the list reaches the
// mascot.
// `tileMenuAt` and `tileMenu` are a provider's options, opened by a long OK on its tile (TvShelf's `menuAt`, `menu`).
// `navDot`: the navigation item with the unread dot (K46). `waiting`: a subscription is in and has no servers, so the shelf stands and
// the mascot rests as with none.
function TvHome({ state = 'disconnected', focus = null, navFocus = null, navDot = null, tiles = TV_TILES, tileFocus = null, open = 'Example VPN', selected = 'Example VPN', shelfStart = 0, scrolled = false, empty = false, tileMenuAt = null, tileMenu = null, focusedTileRun = null, overlay, choice, waiting = false, cause, children }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', gap: TV_GUTTER }}>
        <TvHero state={state} focus={focus === 'mascot'} navFocus={navFocus} navDot={navDot} empty={empty || waiting} choice={choice} cause={cause} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: TV_BAND_GAP }}>
          {!scrolled && !empty && <TvShelf tiles={tiles} focus={tileFocus} open={open} selected={selected} start={shelfStart} menuAt={tileMenuAt} menu={tileMenu} focusedRun={focusedTileRun} />}
          {scrolled && !empty && <TvShelfStrip tiles={tiles} open={open} start={shelfStart} />}
          <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
            {children}
          </div>
        </div>
      </div>
    </TvStage>
  );
}

// ── K33: the specimens ──

// The main column's specimens stand on the page's bg, as on the TV, so the shelf's fades meet their own colour.
const tvMainCell = (label, node, width = TV_MAIN + 16, height) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8, height, display: 'flex', flexDirection: 'column', gap: 12, position: 'relative', overflow: 'hidden', background: 'var(--bg)', borderRadius: 8 }}>{node}</div></TvZoom>] });

XP.specs.K33 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['Home · parts · TV']}
        labelWidth={150}
        align="start"
        rows={[
          { label: 'hero · connected', cells: [<TvZoom><div style={{ height: TV_BOX.height, display: 'flex' }}><TvHero state="connected" /></div></TvZoom>] },
          tvMainCell('shelf · focus Example VPN', <TvShelf focus="Example VPN" />),
          tvMainCell('shelf · near the end, in Russian', <TvShelf tiles={TV_ENDING_TILES} start={3} />),
          tvMainCell('shelf · 10 subs, at the start', <TvShelf tiles={TV_MANY_TILES} />),
          tvMainCell('shelf · 10 subs, focus in middle', <TvShelf tiles={TV_MANY_TILES} focus="Mug VPN" />),
          tvMainCell('shelf · 10 subs, focus at end', <TvShelf tiles={TV_MANY_TILES} focus="Northern Lights Secure Network" open="Northern Lights Secure Network" />),
          tvMainCell('shelf · collapsed strip (D-pad in list)', <TvShelfStrip open="Example VPN" />),
          tvMainCell('head · long name', <TvPaneHead name="Northern Lights Secure Network" facts={<SubscriptionFacts used={8.1} limit={50} expires="30.11.2026" updated="Updated at 09:12" />} />),
          tvMainCell('head · sub', <TvPaneHead name="Example VPN" facts={<SubscriptionFacts />} />),
          tvMainCell('actions · Ping all runs', <TvPoolPane name="Example VPN" facts={<SubscriptionFacts />} columns={false} auto={{}} focus="ping" busy="ping" end />),
          tvMainCell('own server · long OK, menu at row', <div style={{ position: 'relative', paddingTop: 128 }}><TvServerRow {...TV_OWN_SERVERS[1]} focus="menu" menu={<TvOptionsMenu items={TV_OWN_SERVER_OPTIONS} focus="Delete" up />} /></div>),
          tvMainCell('provider · long OK on tile, menu under it', <div style={{ height: 190 }}><TvShelf focus="SpeedyVPN" open="SpeedyVPN" menuAt="SpeedyVPN" menu={<TvOptionsMenu items={TV_PROVIDER_OPTIONS} focus="Details" left={0} />} /></div>),
          tvMainCell('row · ★ outline and fill', <><TvServerRow flag="nl" name="Amsterdam 3" protocol={{ transport: 'vless', network: 'xhttp' }} ping={112} focus="star" /><TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite focus="star" /></>),
          tvMainCell('provider Auto · pinned, focus', <TvAutoRow focused selected />),
          tvMainCell('countries open · D-pad in column', <TvListArea countryFocus="Germany" inView="Germany"><TvServerList countries={TV_COUNTRIES.slice(1)} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('countries shut · D-pad in servers', <TvListArea collapsed inView="Netherlands"><TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 2' }} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('list unfocused · ping at edge, ★ slot', <TvListArea inView="Germany"><TvServerList countries={TV_COUNTRIES.slice(1)} /></TvListArea>, TV_MAIN + 16, 300),
          tvMainCell('list end · last row, no fade', <TvListArea collapsed inView="Türkiye" end><TvServerList countries={[TV_LAST_COUNTRY]} focus={{ row: 'Ankara 2' }} end /></TvListArea>, TV_MAIN + 16, 300),
        ]}
      />
    </div>
    <SpecRules columns={4} rules={rulesFrom('cards/K33-tv-home.rules.md').concat(rulesFrom('cards/K33-tv-home-provider.rules.md'))} />
  </Spec>
);

Object.assign(window, {
  TV_HERO,
  TvHeroStatus,
  TvHero,
  TvHome,
});
