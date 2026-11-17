// Cross-platform app — the tablet's frames (TB1–TB18), built from kit-tablet.jsx (K36) and Home's parts of
// kit-tv.jsx at touch density. As on the TV, the choice in force is Glitch VPN's Auto; connected, the tunnel runs
// through its node Amsterdam 1.

// Home's main column: the open tile's head with the provider's ⋮, and its servers beside the countries column.
function TabletHomeList({ connected = null, head = {}, list = {}, area = {} }) {
  return (
    <>
      <TabletHead name="Glitch VPN" facts={<SubscriptionFacts updating={head.busy === 'update'} />} {...head} />
      <TvListArea {...area}>
        <TvServerList connected={connected} {...list} />
      </TvListArea>
    </>
  );
}

// TB1 not connected: the mascot is the one main action; Glitch VPN, the provider in force, is open under the shelf.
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

// TB3 a tap on Germany in the countries column: the list has scrolled to it, the column stays where it was.
XP.screens.TB3 = () => (
  <TabletHome state="connected">
    <TabletHomeList list={{ countries: TV_COUNTRIES.slice(1), connected: 'Amsterdam 1' }} area={{ inView: 'Germany' }} />
  </TabletHome>
);

// TB4 the Favourites tile: its Auto pinned under the head, as a provider's, then every starred server, its provider as
// the second line; no countries, no ⋮.
XP.screens.TB4 = () => (
  <TabletHome state="connected" open="favourites">
    <TvPaneHead name="Favourites" update={null} facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>4 servers</span>} />
    <TvListArea columns={false} auto={TV_FAVOURITES_AUTO}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        {TV_FAVOURITES.map((s) => (
          <TvServerRow key={s.name} {...s} />
        ))}
      </div>
    </TvListArea>
  </TabletHome>
);

// TB5 the Auto tile: the pool across every provider, and what that pool leaves out, opened.
XP.screens.TB5 = () => (
  <TabletHome state="connected" open="auto">
    <TvPaneHead name="Auto" update="Update all" facts={<span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>Balancing across 142 servers</span>} />
    <TvListArea columns={false}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 8 }}>
        <TvAutoRow caption={autoAcross('all providers')} />
        <LeftOut expanded />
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

// TB7 Ping all running: the loader in its button, and in the ping slot of each server not measured yet.
XP.screens.TB7 = () => (
  <TabletHome state="connected">
    <TabletHomeList connected="Amsterdam 1" head={{ busy: 'ping' }} list={{ pending: ['Amsterdam 3', 'Rotterdam 1', 'Rotterdam 2', 'Frankfurt 1'] }} />
  </TabletHome>
);

// TB8 ten subscriptions, the shelf under a finger: the row has moved two and a half tiles, cut tiles fade at both
// sides, and the thumb shows while it moves. Glitch VPN, still open, has slid half out at the left.
const TABLET_SWIPE = 2.6 * (152 + 12);

XP.screens.TB8 = () => (
  <TabletHome state="connected" tiles={TV_MANY_TILES} scroll={TABLET_SWIPE} swiping>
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

// TB11 Settings › Interface: the sections in the lead, the phone's INTERFACE block in the 640 column.
XP.screens.TB11 = () => (
  <TabletSettings section="interface">
    <InterfaceGroup column={SETTINGS_COLUMN} />
  </TabletSettings>
);

// TB19 Settings › Connection in Proxy (K15, B-0030): the phone's CONNECTION — the mode's block with the Proxy row,
// then 24 under it the connection's group — in the 640 column; the Proxy row has opened the proxy's panel in the
// right drawer at touch density, Standard's words, the login just copied.
XP.screens.TB19 = () => (
  <TabletSettings
    section="connection"
    more
    overlay={
      <RightDrawer touch title={PROXY.row.label}>
        <ProxySettings simple copied="login" />
      </RightDrawer>
    }
  >
    <ConnectionModeGroup mode="proxy" wide />
    <ConnectionGroup />
  </TabletSettings>
);

// TB12 Settings › Routing, Standard: the phone's Routing screen as a section, the column scrolling on its own.
XP.screens.TB12 = () => (
  <TabletSettings section="routing" more>
    <StandardRouting form="phone" />
  </TabletSettings>
);

// TB13 Language: the choice opens in the right drawer at touch density — F18 items 48, the current one checked.
XP.screens.TB13 = () => (
  <TabletSettings
    section="interface"
    overlay={
      <RightDrawer touch title="Language">
        <LanguageChoices />
      </RightDrawer>
    }
  >
    <InterfaceGroup column={SETTINGS_COLUMN} />
  </TabletSettings>
);

// TB14 Info › Logs: the K22 card in the lead; the tabs with the stream's actions, the toolbar on one line, the
// phone's two-line rows across the main column.
XP.screens.TB14 = () => (
  <TabletInfo tab="logs" toolbar={<TabletLogsToolbar />}>
    <PhoneRecordList>
      {[...SAMPLE_LOGS, ...SAMPLE_LOGS].map((r, i) => (
        <PhoneLogRow key={i} {...r} />
      ))}
    </PhoneRecordList>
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
// at 160; the list keeps Auto and about four servers.
XP.screens.TB17 = () => (
  <TabletHome width={TABLET_COMPACT.width} state="connected">
    <TabletHomeList connected="Amsterdam 1" />
  </TabletHome>
);

// TB18 Settings › About, the open-source licences (K20): About's blocks in the 640 column, the licences' list in
// the right drawer at touch density — rows 56, the overlines over F19 blocks, Wintun absent on Android.
XP.screens.TB18 = () => (
  <TabletSettings section="about" overlay={<LicencesDrawer touch platform="android" />}>
    <AboutPhone />
  </TabletSettings>
);

Object.assign(window, { TabletHomeList });
