// Area: tv | TV8–TV17, TV167–TV169, TV34, TV35, TV50–TV59, TV63–TV65, TV73–TV75, TV81–TV83 · Android TV, choosing a provider and a server on Home,
// a server's or a provider's options and delete, a subscription's details (K33). The choice in force is Example VPN's
// Auto and the tunnel runs through its node Amsterdam 1, as on TV4.

const TV_GERMANY_ON = TV_COUNTRIES.slice(1);

function GlitchPoolPane(props) {
  return <TvPoolPane name="Example VPN" facts={<SubscriptionFacts updating={props.busy === 'update'} />} {...props} />;
}

// TV8 the D-pad on the Example VPN tile: its servers are already under the shelf.
XP.screens.TV8 = () => (
  <TvHome state="connected" tileFocus="Example VPN">
    <GlitchPoolPane>
      <TvServerList connected="Amsterdam 1" />
    </GlitchPoolPane>
  </TvHome>
);

// TV9 the D-pad down in the list, on Amsterdam 2: the shelf has folded into its strip, the countries into their
// flags, and the rows have the width; Auto across Example VPN stays pinned over them.
XP.screens.TV9 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane collapsed>
      <TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 2' }} />
    </GlitchPoolPane>
  </TvHome>
);

// The list without the D-pad and with it again (B-0565). TV73: the D-pad went ← ← from Frankfurt 2 to the mascot.
// The shelf has unfolded, the countries have unfolded with Germany in view, and the list stands where it was left;
// no row holds the D-pad, so the rows keep the ★ slot alone and their pings stand at the list edge.
XP.screens.TV73 = () => (
  <TvHome state="connected" focus="mascot">
    <GlitchPoolPane inView="Germany">
      <TvServerList countries={TV_GERMANY_ON} connected="Amsterdam 1" />
    </GlitchPoolPane>
  </TvHome>
);

// TV74 back in the list: ↓ from the mascot to Auto, the choice in force, and ↓ again to the first row of the country
// in view. The shelf folds into its strip, the countries into their flags, and every row opens its ping button's slot
// at once, so the pings stand one column as the D-pad walks; the focused row fills its two.
XP.screens.TV74 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane collapsed inView="Germany">
      <TvServerList countries={TV_GERMANY_ON} connected="Amsterdam 1" focus={{ row: 'Frankfurt 1' }} />
    </GlitchPoolPane>
  </TvHome>
);

// TV75 the D-pad on the last server of Example VPN (B-0564): the list has scrolled to its end, the fade has given way,
// and Ankara 2 stands on the area's foot, its ring whole.
XP.screens.TV75 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane collapsed inView="Türkiye" end>
      <TvServerList countries={[TV_LAST_COUNTRY]} connected="Amsterdam 1" focus={{ row: 'Ankara 2' }} end />
    </GlitchPoolPane>
  </TvHome>
);

// TV10 → on Amsterdam 3: the favourite button; OK stars it at once.
XP.screens.TV10 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane collapsed>
      <TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 3', part: 'star' }} />
    </GlitchPoolPane>
  </TvHome>
);

// TV11 → again, on ping: Amsterdam 3 is being measured on its own.
XP.screens.TV11 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane collapsed>
      <TvServerList connected="Amsterdam 1" focus={{ row: 'Amsterdam 3', part: 'ping' }} pinging="Amsterdam 3" />
    </GlitchPoolPane>
  </TvHome>
);

// TV12 the D-pad in the countries column, on Germany: the column has unfolded with the names, the list has followed
// it, and Auto across Example VPN is still the first row under the head.
XP.screens.TV12 = () => (
  <TvHome state="connected" scrolled>
    <GlitchPoolPane countryFocus="Germany" inView="Germany">
      <TvServerList countries={TV_GERMANY_ON} connected="Amsterdam 1" />
    </GlitchPoolPane>
  </TvHome>
);

// The Auto tile's pane: the head, its one row, the pool across every provider, and under it what that pool leaves out.
function AutoTilePane({ children, ...props }) {
  return (
    <TvPoolPane
      name="Auto"
      columns={false}
      auto={{ selected: false }}
      update="Update all"
      facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>}
      {...props}
    >
      {children}
    </TvPoolPane>
  );
}

// TV13 the Auto tile: its one row, the pool across every provider, and what that pool leaves out.
XP.screens.TV13 = () => (
  <TvHome state="connected" tileFocus="auto">
    <AutoTilePane>
      <div style={{ flex: 1, minWidth: 0 }}>
        <LeftOut expanded />
      </div>
    </AutoTilePane>
  </TvHome>
);

// A long left-out section on a big subscription, paged by the D-pad (proposal B-0703; TvLeftOutPages). The shelf has
// folded into its strip, as for any spot in the list.
// TV167 ↓ from Auto onto the section's line, opened: the line with the ring at the area's top, the first rows under it.
XP.screens.TV167 = () => (
  <TvHome state="connected" scrolled open="auto">
    <AutoTilePane>
      <TvLeftOutPages servers={TV_LEFT_OUT_FIRST} count={TV_LEFT_OUT_COUNT} />
    </AutoTilePane>
  </TvHome>
);

// TV168 ↓ twice: two pages on, the line pinned at the area's top with the ring, the rows from further down going up
// under it into the fade.
XP.screens.TV168 = () => (
  <TvHome state="connected" scrolled open="auto">
    <AutoTilePane>
      <TvLeftOutPages page="pinned" servers={TV_LEFT_OUT_DEEP} count={TV_LEFT_OUT_COUNT} />
    </AutoTilePane>
  </TvHome>
);

// TV169 the alternative to TV167–TV168: no pinned line, every row a D-pad stop; ↓ has walked down the rows, the line
// has scrolled away with them, and the ring is on the row the D-pad stands on.
XP.screens.TV169 = () => (
  <TvHome state="connected" scrolled open="auto">
    <AutoTilePane>
      <TvLeftOutPages page="rows" servers={TV_LEFT_OUT_DEEP} focus="Bosphorus Ankara" />
    </AutoTilePane>
  </TvHome>
);

// Favourites' Auto and its best ping. Example VPN's Auto is selected.
const TV_FAVOURITES_AUTO = { selected: false, ping: 61 };

const TV_FAVOURITES = [
  { flag: 'nl', name: 'Amsterdam 2', provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' }, ping: 94, favourite: true },
  { flag: 'de', name: 'Frankfurt 1', provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' }, ping: 112, favourite: true },
  { flag: 'gb', name: 'Kestrel London', provider: 'SecureNet VPN', protocol: { transport: 'socks', unencrypted: true }, ping: 131, favourite: true },
  { flag: null, name: 'Home router', provider: 'My own servers', protocol: { transport: 'awg' }, ping: 61, favourite: true },
];

// TV14 Favourites, the D-pad on its second server: its Auto pinned under the head, as a provider's, then every starred
// server, its provider and its protocol as the second line.
XP.screens.TV14 = () => (
  <TvHome state="connected" scrolled open="favourites">
    <TvPoolPane name="Favourites" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>4 servers</span>} held columns={false} auto={TV_FAVOURITES_AUTO}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {TV_FAVOURITES.map((s) => (
          <TvServerRow key={s.name} {...s} focus={s.name === 'Frankfurt 1' ? 'row' : null} />
        ))}
      </div>
    </TvPoolPane>
  </TvHome>
);

// TV15 Ping all is running: the button is F1's stop, its gauge at the run's share, and keeps the ring, OK ends the run (K8, proposal #725); the servers
// not measured yet show the loader.
XP.screens.TV15 = () => (
  <TvHome state="connected">
    <GlitchPoolPane focus="ping" busy="ping">
      <TvServerList connected="Amsterdam 1" pending={['Amsterdam 3', 'Rotterdam 1', 'Rotterdam 2', 'Frankfurt 1']} />
    </GlitchPoolPane>
  </TvHome>
);

// TV16 the update failed: a warning that stays under the head, and Update keeps the ring for another try.
XP.screens.TV16 = () => (
  <TvHome state="connected">
    <GlitchPoolPane focus="update" warning="Couldn't update — it will retry">
      <TvServerList connected="Amsterdam 1" />
    </GlitchPoolPane>
  </TvHome>
);

// TV17 a provider with no servers: the shelf has scrolled to its tile, the empty state — its title alone — stands
// in the list's place. The refresh icon holds focus above it.
XP.screens.TV17 = () => (
  <TvHome state="connected" open="SecureNet VPN" shelfStart={3}>
    <TvPoolPane name="SecureNet VPN" columns={false} auto={false} ping={false} facts={<SubscriptionFacts used={2.3} limit={30} expires="14.09.2026" />} focus="update" end>
      <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <EmptyState layout="advanced" title="No servers" body={null} actions={false} />
      </div>
    </TvPoolPane>
  </TvHome>
);

// Ten subscriptions and more (K33, Many subscriptions): seven providers, My own servers among them, with Auto,
// Favourites and Add — eleven tiles on one shelf.

// TV34 at rest, the D-pad on the mascot: the shelf at its start, Example VPN (the choice in force) third and open;
// the next tile runs out to the screen's edge and the thumb under the row says the shelf is about four screens long.
XP.screens.TV34 = () => (
  <TvHome state="connected" focus="mascot" tiles={TV_MANY_TILES}>
    <TvHomeList connected="Amsterdam 1" />
  </TvHome>
);

const NORTHERN_COUNTRIES = [
  { code: 'fi', name: 'Finland', count: 24, rows: [
    { name: 'Helsinki 1', ping: 148, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Helsinki 2', ping: 152, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Espoo 1', ping: 171, protocol: { transport: 'trojan', network: 'ws' } },
  ] },
  { code: 'gb', name: 'United Kingdom', count: 18, rows: [
    { name: 'London 1', ping: 162, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'London 2', ping: 180, protocol: { transport: 'hysteria2' } },
  ] },
];

const NORTHERN_MORE = [
  { code: 'nl', name: 'Netherlands', count: 9 },
  { code: 'us', name: 'United States', count: 6 },
];

// TV35 the D-pad far right, on the tenth tile: the row has slid under the focus and stopped at its end, a cut tile
// fades at the left, the thumb stands at the end. The long name is cut on its tile and written whole, on two lines,
// in the head; its servers are already under the shelf.
XP.screens.TV35 = () => (
  <TvHome state="connected" tiles={TV_MANY_TILES} tileFocus="Northern Lights Secure Network" open="Northern Lights Secure Network">
    <TvPoolPane name="Northern Lights Secure Network" facts={<SubscriptionFacts used={8.1} limit={50} expires="30.11.2026" updated="Updated at 09:12" />} countries={NORTHERN_COUNTRIES} more={NORTHERN_MORE} inView="Finland" auto={{ selected: false, ping: 148 }}>
      <TvServerList countries={NORTHERN_COUNTRIES} />
    </TvPoolPane>
  </TvHome>
);

const TV_LONG_PROVIDER = TV_MANY_TILES.at(-1);
// The shelf as the Russian interface draws it. The names stay in Russian.
const TV_RUSSIAN_SHELF = [
  { ...TV_TILES[0], name: 'Авто', count: 'Все провайдеры' },
  { ...TV_TILES[1], name: 'Избранное', count: '4 сервера', ping: 61 },
  TV_LONG_PROVIDER,
  ...TV_TILES.slice(2),
];

XP.screens.TV81 = () => (
  <TvHome state="connected" focus="mascot" tiles={TV_RUSSIAN_SHELF} open="favourites" selected="favourites">
    <TvPoolPane name={TV_RUSSIAN_SHELF[1].name} update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{TV_RUSSIAN_SHELF[1].count}</span>} columns={false} auto={{ ...TV_FAVOURITES_AUTO, selected: true }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {TV_FAVOURITES.map((server, index) => (
          <TvServerRow key={server.name} {...server} name={index === 0 ? 'Amsterdam 1' : server.name} connected={index === 0} />
        ))}
      </div>
    </TvPoolPane>
  </TvHome>
);

function TvNorthernShelf({ focusAction = null }) {
  const firstCountry = NORTHERN_COUNTRIES[0];
  const choice = { name: firstCountry.rows[0].name, flag: firstCountry.code, provider: TV_LONG_PROVIDER.name };
  return (
    <TvHome tiles={TV_RUSSIAN_SHELF} open={TV_LONG_PROVIDER.id} selected={TV_LONG_PROVIDER.id} tileFocus={focusAction ? null : TV_LONG_PROVIDER.id} shelfStart={TV_RUSSIAN_SHELF.indexOf(TV_LONG_PROVIDER)} focusedTileRun={focusAction ? null : 'mid'} choice={choice}>
      <TvPoolPane name={TV_LONG_PROVIDER.name} focus={focusAction} facts={<SubscriptionFacts used={8.1} limit={50} expires="30.11.2026" updated="Updated at 09:12" />} countries={NORTHERN_COUNTRIES} more={NORTHERN_MORE} inView="Finland" auto={{ ping: 148 }}>
        <TvServerList countries={NORTHERN_COUNTRIES} />
      </TvPoolPane>
    </TvHome>
  );
}

XP.screens.TV82 = () => <TvNorthernShelf />;
XP.screens.TV83 = () => <TvNorthernShelf focusAction="ping" />;

// Options and delete (K33, the person's review of 2026-11-19: «servers cannot be deleted on the TV»). A long OK on a
// server of the user's own, or on a provider's tile, opens an F18 menu at it; there is no visible ⋮. Delete in it opens
// F13 with Cancel in focus, and a delete takes no toast: the focus lands straight on what took the deleted one's place.
// The choice in force is Example VPN's Auto, the tunnel up on Amsterdam 1, as on TV8–TV17.

function OwnPoolPane({ count = '5 servers', ...props }) {
  return <TvPoolPane name="My own servers" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{count}</span>} {...props} />;
}

const OWN_AUTO = { selected: false, ping: 61 };

// `part` is where the D-pad is in the focused row (row, star, ping, or menu while its options are open); `run` and
// `mark` are its long name's marquee (K32).
function TvOwnList({ servers = TV_OWN_SERVERS, focus = null, part = 'row', menu = null, run = null, mark = false }) {
  return (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
      {servers.map((server) => (
        <TvServerRow
          key={server.name}
          {...server}
          focus={server.name === focus ? part : null}
          menu={server.name === focus ? menu : null}
          run={server.name === focus ? run : null}
          mark={server.name === focus && mark}
        />
      ))}
    </div>
  );
}

// TV50 My own servers, the D-pad on Office's row: a server of the user's own, whose options a long OK opens. The row
// shows what any row does, ★ and ping; nothing marks the long OK, as on every Android TV row.
XP.screens.TV50 = () => (
  <TvHome state="connected" scrolled open="My own servers" shelfStart={5}>
    <OwnPoolPane held columns={false} auto={OWN_AUTO}>
      <TvOwnList focus="Office" />
    </OwnPoolPane>
  </TvHome>
);

// TV51 a long OK on Office: the F18 menu at the row, 8 from its right edge — over the row, since under it the menu
// would cross the safe area's foot, and over the pane's head where it is taller than the rows above; the row stays
// lit without the ring, the D-pad gone down to Delete.
XP.screens.TV51 = () => (
  <TvHome state="connected" scrolled open="My own servers" shelfStart={5}>
    <OwnPoolPane held columns={false} auto={OWN_AUTO} menuAbove>
      <TvOwnList focus="Office" part="menu" menu={<TvOptionsMenu items={TV_OWN_SERVER_OPTIONS} focus="Delete" up />} />
    </OwnPoolPane>
  </TvHome>
);

// TV52 OK on Delete: the F13 dialog, the server named in its scope, Cancel in focus.
XP.screens.TV52 = () => (
  <TvHome
    state="connected"
    scrolled
    open="My own servers"
    shelfStart={5}
    overlay={<Dialog desktop icon="delete_forever" title="Delete server?" scope="Office" verb="Delete" focus="cancel" />}
  >
    <OwnPoolPane held columns={false} auto={OWN_AUTO}>
      <TvOwnList focus="Office" part="menu" />
    </OwnPoolPane>
  </TvHome>
);

// TV53 Delete pressed: Office is gone, the rows have closed up and the ring stands on Helsinki VPS, the row that took
// Office's place. No toast: the confirmation was the step back.
XP.screens.TV53 = () => (
  <TvHome state="connected" scrolled open="My own servers" shelfStart={5}>
    <OwnPoolPane count="4 servers" held columns={false} auto={OWN_AUTO}>
      <TvOwnList servers={TV_OWN_SERVERS.filter((s) => s.name !== 'Office')} focus="Helsinki VPS" />
    </OwnPoolPane>
  </TvHome>
);

// TV54 the last configuration of all deleted: Home is empty, the ring straight on «Add configuration» — the same Home
// as TV6.
XP.screens.TV54 = () => (
  <TvHome empty>
    <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <EmptyState layout="desktop" focus />
    </div>
  </TvHome>
);

const SPEEDY_SERVERS = [
  { flag: 'nl', name: 'Amsterdam', protocol: { transport: 'vless', network: 'ws' }, ping: 87 },
  { flag: 'nl', name: 'Rotterdam', protocol: { transport: 'trojan', network: 'ws' }, ping: 104 },
  { flag: 'nl', name: 'Utrecht', protocol: { transport: 'vless', network: 'grpc' }, ping: 133 },
];

const SPEEDY_FACTS = (
  <>
    <span style={{ ...T.bodyS, color: 'var(--danger-fg)', flexShrink: 0 }}>Traffic ended</span>
    <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 }}>Expires: 02.09.2026</span>
    <span style={{ ...T.bodyS, color: 'var(--muted-fg)', flexShrink: 0 }}>Updated at 08:40</span>
  </>
);

// TV55 SpeedyVPN, its traffic ended: a long OK on its tile; the menu under the tile, left edge on it, over the head,
// the D-pad on Delete. One country: no countries column.
XP.screens.TV55 = () => (
  <TvHome state="connected" open="SpeedyVPN" shelfStart={4} tileMenuAt="SpeedyVPN" tileMenu={<TvOptionsMenu items={TV_PROVIDER_OPTIONS} focus="Delete" left={0} />}>
    <TvPoolPane name="SpeedyVPN" facts={SPEEDY_FACTS} columns={false} auto={{ selected: false, ping: 87 }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {SPEEDY_SERVERS.map((s) => <TvServerRow key={s.name} {...s} />)}
      </div>
    </TvPoolPane>
  </TvHome>
);

// TV56 OK on Delete: F13 names what goes with the provider, Cancel in focus.
XP.screens.TV56 = () => (
  <TvHome
    state="connected"
    open="SpeedyVPN"
    shelfStart={4}
    tileMenuAt="SpeedyVPN"
    overlay={<Dialog desktop icon="delete_forever" title="Delete provider?" body="Its servers and routing group are deleted too." scope="SpeedyVPN" verb="Delete" focus="cancel" />}
  >
    <TvPoolPane name="SpeedyVPN" facts={SPEEDY_FACTS} columns={false} auto={{ selected: false, ping: 87 }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {SPEEDY_SERVERS.map((s) => <TvServerRow key={s.name} {...s} />)}
      </div>
    </TvPoolPane>
  </TvHome>
);

const TILES_WITHOUT_SPEEDY = TV_TILES.filter((tile) => tile.id !== 'SpeedyVPN');

// TV57 SpeedyVPN deleted: its tile has left the shelf and the ring stands on the tile that took its place, My own
// servers, whose servers are already below. No toast: a provider is not brought back by Undo.
XP.screens.TV57 = () => (
  <TvHome state="connected" tiles={TILES_WITHOUT_SPEEDY} tileFocus="My own servers" open="My own servers">
    <OwnPoolPane columns={false} auto={OWN_AUTO}>
      <TvOwnList />
    </OwnPoolPane>
  </TvHome>
);

// TV58 Share of Office: a screen under Home — K29's code for a phone's camera and the link whole beside it; no copy
// and no Share, which a TV has nowhere to put. Nothing to choose: the ring is on the back button.
XP.screens.TV58 = () => (
  <TvScreen back="Home" backFocus title="Share">
    <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', justifyContent: 'center' }}>
      <QrCode />
    </div>
    <div style={{ width: TV_MAIN, flexShrink: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
      <SettingsGroup>
        <ServerNameRow name={TV_SHARED_OWN.name} protocol={TV_SHARED_OWN.protocol} />
        <SettingsGroupValueRow label="Link">
          <span style={{ ...T.codeS, color: 'var(--fg)', ...TOKEN_WRAP }}>{breakAtTokens(TV_SHARED_OWN.link)}</span>
        </SettingsGroupValueRow>
      </SettingsGroup>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{TV_SCAN_WITH_PHONE}</span>
    </div>
  </TvScreen>
);

// TV63 OK on Details in SpeedyVPN's options (TV55): its details as a screen under Home, titled with the provider; the
// screen opens with the D-pad on Update, the first thing on it that acts.
XP.screens.TV63 = () => (
  <TvScreen back="Home" title={TV_SPEEDY_SUBSCRIPTION.name}>
    <TvSubscriptionDetails />
  </TvScreen>
);

// TV64 ↓ past Interval: the routing profile, then the DNS, each a reading stop; the D-pad on the DNS, the column
// moved up to its end so the block stands whole.
XP.screens.TV64 = () => (
  <TvScreen back="Home" title={TV_SPEEDY_SUBSCRIPTION.name}>
    <TvSubscriptionDetails focus="dns" scroll={TV64_SCROLL} />
  </TvScreen>
);

const TV64_SCROLL = 256;

// TV65 Update did not go through: TV16's warning under the block, standing until the next update, and the D-pad stays
// on Update, where OK tries again.
XP.screens.TV65 = () => (
  <TvScreen back="Home" title={TV_SPEEDY_SUBSCRIPTION.name}>
    <TvSubscriptionDetails update="failed" />
  </TvScreen>
);

// TV59 a long name under the D-pad: an own server named longer than its row, a second after the focus came, halfway
// through its run; the marker under it is the page's, not the TV's (K32, Long name).
XP.screens.TV59 = () => (
  <TvHome state="connected" scrolled open="My own servers" shelfStart={5}>
    <OwnPoolPane held columns={false} auto={OWN_AUTO}>
      <TvOwnList servers={TV_OWN_SERVERS.map((s) => (s.name === 'Office' ? TV_LONG_OWN : s))} focus={TV_LONG_OWN.name} run="mid" mark />
    </OwnPoolPane>
  </TvHome>
);

Object.assign(window, { TV_FAVOURITES, TV_FAVOURITES_AUTO, NORTHERN_COUNTRIES, NORTHERN_MORE, TvOwnList, TV_OWN_AUTO: OWN_AUTO });
