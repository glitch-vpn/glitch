// Area: tablet | K36 · The app on an Android tablet, its pages: Home from the TV's parts at `touch` density (TvDensity) with the
// head and the provider's menu, a page and its lead and scroll, Settings and Info as a list and its detail, the
// Logs' toolbar, and the portrait home in the phone's shell.

// ── K36: Home ──

// Home is the TV's one page at touch density: the hero (TvHero, no logo — the band holds it) in the lead, the shelf
// and the open tile's head and servers in the main. Nothing scrolls away: the shelf and the head stand, and the
// list and the countries column each scroll on their own under the head — about six rows of 56 at 1280 × 800.
// `typing` is the search typed in over the keyboard: no shelf.
// `scroll`, `swiping` and `press` are the shelf's (TvShelf); `empty` is K3's no-servers home; `waiting` keeps the shelf over a mascot
// at rest, a subscription being in with no servers.
function TabletHome({ width = TABLET.width, state = 'disconnected', tiles = TV_TILES, open = 'Example VPN', selected = 'Example VPN', scroll = null, swiping = false, press = null, empty = false, unread = false, overlay, keyboard = false, typing = false, mode = 'vpn', choice, waiting = false, cause, children }) {
  return (
    <TabletStage width={width} overlay={overlay} keyboard={keyboard}>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
        <TabletBand active="home" unread={unread} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TABLET_GUTTER }}>
          <TvHero state={state} empty={empty || waiting} head={false} mode={mode} choice={choice} cause={cause} />
          <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
            {!empty && !typing && <TvShelf tiles={tiles} open={open} selected={selected} add={false} scroll={scroll} swiping={swiping} press={press} />}
            <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <LiveRowMode.Provider value={mode}>{children}</LiveRowMode.Provider>
            </div>
          </div>
        </div>
      </div>
    </TabletStage>
  );
}

// The open tile's head on a tablet: the TV's, with the provider's ⋮ after Update and Ping all.
function TabletHead(props) {
  return <TvPaneHead options {...props} />;
}

// The F18 menu of the open provider, under the head's ⋮ and right-aligned on it (the column's right edge).
function TabletProviderMenu() {
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, top: 'calc(var(--control) + 4px)', right: 0 }}>
      {MENUS.provider.map((item) => (
        <MenuItem key={item.label} {...item} />
      ))}
    </MenuPanel>
  );
}

// ── K36: the pages ──

// The settings' column on the tablet.
const TABLET_SETTINGS_COLUMN = 640;

// A page with the band: the lead and the main column under it. `main` is the main column's content; `column` holds
// it to 640 at the main column's start, so a row's toggler stays near its label.
function TabletPage({ width = TABLET.width, active, lead, column = false, overlay, keyboard = false, unread = false, children }) {
  return (
    <TabletStage width={width} overlay={overlay} keyboard={keyboard}>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
        <TabletBand active={active} unread={unread} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TABLET_GUTTER }}>
          <TabletLead>{lead}</TabletLead>
          <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
            {column ? <div style={{ width: TABLET_SETTINGS_COLUMN, maxWidth: '100%', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div> : children}
          </div>
        </div>
      </div>
    </TabletStage>
  );
}

function TabletLead({ children }) {
  const d = useTabletGeometry();
  return <div style={{ width: d.lead, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div>;
}

// A column that scrolls on its own, ending in a fade where it goes on.
function TabletScroll({ children, more = false }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>{children}</div>
      {more && <MoreBelow />}
    </div>
  );
}

// Settings: the phone's sections, one list in the lead (TvSectionList at touch density), the one tapped in the main
// as the phone draws it — its F19 blocks in the 640 column. Routing, a screen of its own on the phone, is a section
// here: a list and its detail have no level to push.
const TABLET_SECTIONS = [
  { id: 'interface', icon: 'palette', label: 'Interface' },
  { id: 'connection', icon: 'lan', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'notifications', icon: 'notifications', label: 'Announcements' },
  { id: 'about', icon: 'info', label: 'About' },
];

function TabletSettings({ width, section = 'interface', overlay, more = false, children }) {
  return (
    <TabletPage width={width} active="settings" column overlay={overlay} lead={<TvSectionList sections={TABLET_SECTIONS} active={section} />}>
      <TabletScroll more={more}>{children}</TabletScroll>
    </TabletPage>
  );
}

// Info: the K22 card in the lead, beside the hero's place on Home; in the main the K13 tabs Logs and Routing
// Inspector with the stream's actions at the line's end (the phone's header actions, PhoneStreamActions), the
// toolbar on one line, the phone's two-line rows (K23, K24) under it. A record opens its details in the drawer.
// `actions` the line's end: Logs' pause, Clear and Share, or the Inspector's recording, Clear and Share
// (TabletInspectorActions). `lang` the tabs' words (INSPECTOR_WORDS).
function TabletInfo({ width, tab = 'logs', toolbar, actions = <PhoneStreamActions />, lang = 'en', overlay, connection, children }) {
  const words = INSPECTOR_WORDS[lang];
  return (
    <TabletPage width={width} active="info" overlay={overlay} lead={<ConnectionSummaryCard state="connected" connection={connection} />}>
      <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP, flexShrink: 0 }}>
        <Segmented tabs options={INFO_TABS.map((t) => ({ id: t.id, label: words[t.id], icon: t.icon }))} selected={tab} />
        <span style={{ flex: 1 }} />
        {actions}
      </div>
      {toolbar}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        {children}
        <MoreBelow />
      </div>
    </TabletPage>
  );
}

// The Logs toolbar on one line: «Log level» and the level, then the search across the rest — every control 32.
function TabletLogsToolbar({ level = 'info' }) {
  return (
    <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <span style={{ ...T.label, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Log level</span>
      <LogLevelSegmented selected={level} />
      <Field type="search" size="compact" placeholder="Search logs" style={{ flex: '1 1 0', minWidth: 200 }} />
    </div>
  );
}

// The Inspector's end of the tabs' line, in the places Logs' actions hold: the recording where pause stands — its
// status, 12, the F1 secondary compact (32, the line's control height), as the phone's recording line pairs them —
// then Clear and Share, icon-btns 32, 16 apart. The toolbar under it keeps the Logs' shape: the outcome tabs where
// the level stands, then the search. Before the first recording Clear and Share are disabled (K24).
function TabletInspectorActions({ recording = 'stopped', time, count, lang = 'en' }) {
  return (
    <>
      <div style={{ display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
        {recording !== 'idle' && <RecordingStatus state={recording} time={time} count={count} lang={lang} />}
        <RecordingButton state={recording} size="compact" lang={lang} />
      </div>
      <PhoneInspectorActions disabled={recording === 'idle'} />
    </>
  );
}

// The Inspector's toolbar on one line: the outcome tabs (4 × 72) in the level's place, then the search across the
// rest — every control 32.
function TabletInspectorToolbar({ filter = 'all', recording = 'stopped', lang = 'en' }) {
  const idle = recording === 'idle';
  return (
    <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <OutcomeFilter selected={filter} disabled={idle} lang={lang} />
      <ToolbarSearch placeholder={INSPECTOR_WORDS[lang].search} disabled={idle} />
    </div>
  );
}

// ── K36: portrait ──

// Portrait keeps the phone's shell: the header, the mascot and K9, the select column, the F5 pill at the bottom.
// The content stands in one column of at most 500 — the F6 sheet's widest — centred, so a sheet rising over it lines
// up with it; the header and the navigation keep the screen's width.
const PORTRAIT_COLUMN = 500;

// The phone's top-bar across the portrait screen: the logo, then Add, QR and the bell at the right.
function TabletPortraitBand() {
  return (
    <div style={{ height: TABLET_BAND, boxSizing: 'border-box', padding: `0 ${TABLET_SIDE}px`, background: 'var(--surface)', display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP, flexShrink: 0 }}>
      <LogoText />
      <span style={{ flex: 1 }} />
      <IconBtn icon="add" />
      <IconBtn icon="qr_scan" />
      <HeaderBell />
    </div>
  );
}

function TabletPortraitHome({ state = 'connected' }) {
  return (
    <TabletPortraitStage>
      <TabletPortraitBand />
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', paddingBottom: 10 }}>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
          <ConnectBtn state={state} />
          <ConnectionStatus layout="mobile" state={state} location="Amsterdam 1" />
        </div>
        <div style={{ width: PORTRAIT_COLUMN, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <SelectServerBtn variant="mobile" title="Amsterdam 1" flag="./assets/images/flags/nl.png" auto provider="Example VPN" ping={87} style={{ width: PORTRAIT_COLUMN }} />
          <StatusBar variant="mobile-refill" />
        </div>
      </div>
      <MobileNav active="home" />
    </TabletPortraitStage>
  );
}

function TabletPortraitStage({ children }) {
  return (
    <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur, overflow: 'hidden', display: 'flex', flexDirection: 'column', paddingBottom: TABLET_GESTURE, boxSizing: 'border-box' }}>
      <TabletStatusBar plate="var(--surface)" />
      {children}
      <TabletGestureBar />
    </div>
  );
}

Object.assign(window, {
  TabletHome,
  TabletHead,
  TabletProviderMenu,
  TabletPage,
  TabletScroll,
  TABLET_SECTIONS,
  TabletSettings,
  TabletInfo,
  TabletLogsToolbar,
  TABLET_SETTINGS_COLUMN,
  TabletInspectorActions,
  TabletInspectorToolbar,
  TabletPortraitHome,
  TabletPortraitStage,
  TabletPortraitBand,
  PORTRAIT_COLUMN,
});
