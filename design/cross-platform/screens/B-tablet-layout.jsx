// Area: tablet | TB1–TB17, TB20–TB33, TB37–TB39, TB41–TB43, TB57 · The app on an Android tablet (flow B): Home in landscape at a finger's density, Settings and Info as a
// list and its detail with the drawer for every sheet, the portrait home in the phone's shell and the small landscape.
// Built from K36 and Home's TV parts (K33) at touch density. As on the TV, the choice in force is Example VPN's Auto;
// connected, the tunnel runs through its node Amsterdam 1.

// Home's main column: the open tile's head with the provider's ⋮, the search inside it (K42's field) and its servers
// beside the countries column.
function TabletHomeList({ connected = null, head = {}, list = {}, area = {} }) {
  return (
    <>
      <TabletHead name="Example VPN" facts={<SubscriptionFacts updating={head.busy === 'update'} />} {...head} />
      <ProviderSearch />
      <TvListArea {...area}>
        <TvServerList connected={connected} {...list} />
      </TvListArea>
    </>
  );
}

// TB1 not connected: the mascot is the one main action; Example VPN, the provider in force, is open under the shelf.
XP.screens.TB1 = () => (
  <TabletHome state="disconnected">
    <TabletHomeList />
  </TabletHome>
);

// TB2 connected: Auto stays the choice, Amsterdam 1 is the live node; the bell has an announcement.
XP.screens.TB2 = () => (
  <TabletHome state="connected" unread>
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// Home in a proxy mode (K9, K15, #34): TB37 not running; TB38 running, the address a link; TB39 the address tapped —
// what an app needs (K22) in the right drawer at touch density.
XP.screens.TB37 = () => (
  <TabletHome state="disconnected" mode="proxy">
    <TabletHomeList />
  </TabletHome>
);
XP.screens.TB38 = () => (
  <TabletHome state="connected" mode="proxy">
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);
XP.screens.TB39 = () => (
  <TabletHome state="connected" mode="proxy" overlay={<ProxyAccessDrawer touch />}>
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// TB3 a tap on Germany in the countries column: the list has scrolled to it, the column stays where it was.
XP.screens.TB3 = () => (
  <TabletHome state="connected">
    <TabletHomeList list={{ countries: TV_COUNTRIES.slice(1), connected: 'Amsterdam 1' }} area={{ inView: 'Germany' }} />
  </TabletHome>
);

// TB4 the Favourites tile: its Auto pinned under the head, as a provider's, then every starred server, its provider and
// its protocol as the second line; no countries, no ⋮.
XP.screens.TB4 = () => (
  <TabletHome state="connected" open="favourites">
    <TvPaneHead name="Favourites" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>4 servers</span>} />
    <ProviderSearch provider="Favourites" />
    <TvListArea columns={false} auto={TV_FAVOURITES_AUTO}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {TV_FAVOURITES.map((s) => (
          <TvServerRow key={s.name} {...s} />
        ))}
      </div>
    </TvListArea>
  </TabletHome>
);

// TB5 the Auto tile: its one row, the pool across every provider, and nothing under it: the list fits whole.
XP.screens.TB5 = () => (
  <TabletHome state="connected" open="auto">
    <TvPaneHead name="Auto" update="Update all" facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>} />
    <Field type="search" placeholder="Search all servers" />
    <TvListArea columns={false} end>
      <div style={{ flex: 1, minWidth: 0 }}>
        <TvAutoRow />
      </div>
    </TvListArea>
  </TabletHome>
);

// TB6 a long press on Amsterdam 2: the row stays pressed under the finger and its F18 menu opens under it.
function PressedList() {
  const countries = TV_COUNTRIES.map((c) => ({ ...c, rows: c.rows.map((r) => (r.name === 'Amsterdam 2' ? { ...r, state: 'pressed', menu: <ServerMenu favourite /> } : r)) }));
  return <TabletHomeList connected="Amsterdam 1" list={{ countries }} />;
}

XP.screens.TB6 = () => (
  <TabletHome state="connected">
    <PressedList />
  </TabletHome>
);

// TB7 Ping all running: its button is F1's stop, «Stop» with the gauge in the icon's slot at Ping all's width; the
// loader in the ping slot of each server not measured yet (K8, proposal #725).
XP.screens.TB7 = () => (
  <TabletHome state="connected">
    <TabletHomeList connected="Amsterdam 1" head={{ busy: 'ping' }} list={{ pending: ['Amsterdam 3', 'Rotterdam 1', 'Rotterdam 2', 'Frankfurt 1'] }} />
  </TabletHome>
);

// TB8 ten subscriptions, the shelf under a finger: the row has moved two and a half tiles, cut tiles fade at both
// sides, and the thumb shows while it moves. Example VPN, still open, has slid half out at the left.
const TABLET_SWIPE = 2.6 * (152 + 12);

XP.screens.TB8 = () => (
  <TabletHome state="connected" tiles={TV_MANY_TILES} scroll={TABLET_SWIPE} swiping>
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// TB57 three subscriptions near their end, in Russian, whose words are the longest of the six languages: a count that does
// not fit beside the ping takes two lines, and no tile changes its size.
XP.screens.TB57 = () => (
  <TabletHome state="connected" tiles={TV_ENDING_TILES}>
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// TB9 no servers: the mascot at 60 % and not pressable, K3's empty state in the main column, no shelf.
XP.screens.TB9 = () => (
  <TabletHome empty>
    <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
      <EmptyState layout="desktop" />
    </div>
  </TabletHome>
);

// TB10 the provider's ⋮ in the head: K10's F18 menu, right-aligned on it. A long press on the tile opens the same.
XP.screens.TB10 = () => (
  <TabletHome state="connected">
    <TabletHomeList connected="Amsterdam 1" head={{ menu: <TabletProviderMenu /> }} />
  </TabletHome>
);

// TB11 Settings › Interface: the sections in the lead, in the 640 column Advanced settings and the phone's Interface page
// with Language, the theme's swatches at the row's end (K14, K43).
const TabletInterface = ({ theme }) => (
  <Sections>
    <SettingsGroup><AdvancedSettingsRow /></SettingsGroup>
    <PhoneInterfaceStyled theme={theme} language="English" wide />
  </Sections>
);
XP.screens.TB11 = ({ theme }) => (
  <TabletSettings section="interface" more>
    <TabletInterface theme={theme} />
  </TabletSettings>
);
// TB12 Settings › Routing, Standard: the phone's Routing screen as a section, the column scrolling on its own.
XP.screens.TB12 = () => (
  <TabletSettings section="routing" more>
    <StandardRouting form="phone" />
  </TabletSettings>
);

// TB13 Language: the choice opens in the right drawer at touch density — F18 items 48, the current one checked.
XP.screens.TB13 = ({ theme }) => (
  <TabletSettings
    section="interface"
    more
    overlay={
      <RightDrawer touch title="Language">
        <LanguageChoices />
      </RightDrawer>
    }
  >
    <TabletInterface theme={theme} />
  </TabletSettings>
);

// TB14 Info › Logs: the K22 card in the lead; the tabs with the stream's actions, the toolbar on one line, the
// phone's two-line rows across the main column.
const TabletInfoLogs = ({ connection }) => (
  <TabletInfo tab="logs" toolbar={<TabletLogsToolbar />} connection={connection}>
    <PhoneRecordList>
      {[...SAMPLE_LOGS, ...SAMPLE_LOGS].map((r, i) => (
        <PhoneLogRow key={i} {...r} />
      ))}
    </PhoneRecordList>
  </TabletInfo>
);

XP.screens.TB14 = () => <TabletInfoLogs />;

// TB41 (#933) TB14 on a server whose certificate is not checked: K8's mark in the card's Protocol row.
XP.screens.TB41 = () => <TabletInfoLogs connection={CONNECTION_UNVERIFIED} />;

// TB24 Info › Routing Inspector while a recording runs: the recording, Clear and Share at the tabs' line's end, where
// Logs' pause, Clear and Share stand; the outcome tabs and the search on one line under it, as Logs' level and search.
XP.screens.TB24 = () => (
  <TabletInfo tab="inspector" actions={<TabletInspectorActions recording="recording" time="4:12" />} toolbar={<TabletInspectorToolbar />}>
    <PhoneInspectorList rows={SAMPLE_CONNECTIONS} />
  </TabletInfo>
);

// TB25 the same tab at the smallest landscape, 960 × 600, in Russian, the longest line: the recording stopped, so the
// line carries the count and «Начать запись», its widest pair.
XP.screens.TB25 = () => (
  <TabletInfo width={TABLET_COMPACT.width} tab="inspector" lang="ru" actions={<TabletInspectorActions recording="stopped" count={1284} lang="ru" />} toolbar={<TabletInspectorToolbar lang="ru" />}>
    <PhoneInspectorList rows={RECORDING_LAST} />
  </TabletInfo>
);

// TB15 Add configuration with the keyboard up: a link pasted and read (K7 step 2.2) in the drawer, which ends at
// the keyboard's top; the title, the field and Paste stay above it.
XP.screens.TB15 = () => (
  <TabletHome
    state="connected"
    keyboard
    overlay={
      <RightDrawer touch title="Add configuration">
        <AddConfigStepper step="2.2" width="100%" height="100%" />
      </RightDrawer>
    }
  >
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// TB16 portrait: the phone's shell, its content in a centred column of 500.
XP.screens.TB16 = () => <TabletPortraitHome state="connected" />;

// TB17 the smallest landscape the layout takes, 960 × 600: the lead at 240 with the mascot at D 168, the countries
// at 160; the list keeps Auto and about two servers.
XP.screens.TB17 = () => (
  <TabletHome width={TABLET_COMPACT.width} state="connected">
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// Power Comet with Reduce motion (K40, B-0579): the still wordmark in the band and the power button as Connect, the
// large disc where the mascot is D 217, its status 24 under it, in its four states. The mode no longer swaps the
// button in (B-0618): Power Comet is a look of Connect of its own.
XP.screens.TB20 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TabletHome state="disconnected">
        <TabletHomeList />
      </TabletHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TB21 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TabletHome state="connecting">
        <TabletHomeList />
      </TabletHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TB22 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TabletHome state="connected">
        <TabletHomeList connected="Amsterdam 1" />
      </TabletHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

XP.screens.TB23 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TabletHome state="error">
        <TabletHomeList />
      </TabletHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

// Reduce motion with the mascot (K40, B-0618): the still wordmark in the band and the mascot standing still at D 217,
// its status under it, in its four states.
XP.screens.TB26 = () => (
  <ReduceMotionOn>
    <TabletHome state="disconnected">
      <TabletHomeList />
    </TabletHome>
  </ReduceMotionOn>
);

XP.screens.TB27 = () => (
  <ReduceMotionOn>
    <TabletHome state="connecting">
      <TabletHomeList />
    </TabletHome>
  </ReduceMotionOn>
);

XP.screens.TB28 = () => (
  <ReduceMotionOn>
    <TabletHome state="connected">
      <TabletHomeList connected="Amsterdam 1" />
    </TabletHome>
  </ReduceMotionOn>
);

XP.screens.TB29 = () => (
  <ReduceMotionOn>
    <TabletHome state="error">
      <TabletHomeList />
    </TabletHome>
  </ReduceMotionOn>
);

// The link lost under a running session while the core calls it down (K9 Reconnecting, B-0630): Connect takes
// connecting's look, the status under it names the server, the timer runs on in muted-fg and the traffic is gone; a tap
// disconnects. The running mascot (TB30), the still one (TB31), Power Comet (TB32) and with Reduce motion (TB33).
XP.screens.TB30 = () => (
  <TabletHome state="reconnecting">
    <TabletHomeList />
  </TabletHome>
);

XP.screens.TB31 = () => (
  <ReduceMotionOn>
    <TabletHome state="reconnecting">
      <TabletHomeList />
    </TabletHome>
  </ReduceMotionOn>
);

XP.screens.TB32 = () => (
  <ConnectLookOn>
    <TabletHome state="reconnecting">
      <TabletHomeList />
    </TabletHome>
  </ConnectLookOn>
);

XP.screens.TB33 = () => (
  <ReduceMotionOn>
    <ConnectLookOn>
      <TabletHome state="reconnecting">
        <TabletHomeList />
      </TabletHome>
    </ConnectLookOn>
  </ReduceMotionOn>
);

// TB42 (#69) the search inside the open provider, typed: the keyboard is up, the shelf and the head give their room to
// the results, the flat list by ping of K42; the field's placeholder names the provider once it is cleared.
XP.screens.TB42 = () => (
  <TabletHome state="connected" keyboard typing>
    <ProviderSearch query={PROVIDER_RESULTS.query} />
    <SearchResults rows={PROVIDER_RESULTS.rows} selected="Amsterdam 1" />
  </TabletHome>
);

// TB43 (#69) the Auto tile, where every provider is chosen: its field searches every server, and the results, by country
// with the provider in each row, stand in Auto's place.
XP.screens.TB43 = () => (
  <TabletHome state="connected" open="auto">
    <TvPaneHead name="Auto" update="Update all" facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>} />
    <Field type="search" state="filled" value={ALL_RESULTS_QUERY} placeholder="Search all servers" />
    <SearchResults countries={ALL_RESULTS} />
  </TabletHome>
);
