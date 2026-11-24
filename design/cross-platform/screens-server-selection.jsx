// Cross-platform app — server selection flow screens (SS* simple, SP* advanced, SM* mobile).
// The homes carry a selected server: the mascot (F4), the status under it (K9) and the select-server-btn
// (F5) on simple and mobile, the servers table (K5 + K12) on advanced. Picking opens choose-provider
// (K10), then the same container swaps in choose-server (K11) with ←: the F12 drawer on the desktop,
// the F6 sheet without × on the phone. Advanced has no picker of its own — its table is the picker.
// SS5, SP3 and SM5 share a server of the user's own (K29): in simple and on the phone Share replaces
// My own servers' list with ←; in advanced the table's ⋮ opens it in a drawer of its own.
// Favourites and one server's ping (B-0471, B-0472): SS9–SS15, SP7–SP12 and SM14–SM22. Every server row of Home's
// choice carries its star and its options; Favourites is the row after Auto in the provider choice and the group
// after Auto in the table, and has an Auto like a provider's, over its servers (SS14, SP11, SM19, SM20). A server picked
// from the favourites keeps Favourites selected, not its provider: the choice carries the group it came from (SS15,
// SP12, SM21, SM22).

const FLAG_NL = './assets/images/flags/nl.png';

// SS1 picked a Glitch VPN server through Auto, so choose-provider marks Glitch VPN and choose-server
// marks its Auto row; SS2 runs through Mug VPN.
const SELECTION = {
  collecting: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Glitch VPN', ping: 1200 },
  disconnected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Glitch VPN', ping: 1200 },
  connected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Mug VPN', ping: 87 },
};

// Favourites' Auto is the choice (SS14, SP11, SM19, SM20): the button and K9 read as under a provider's Auto — the
// node the core named, `vpn_lock` before the pool, here «Favourites». The phone's K4 bar is the node's subscription: the
// least ping of the favourites is Home router, a server of the user's own, so there is none.
const FAVOURITES_AUTO = { title: 'Home router', flag: null, auto: true, provider: 'Favourites', ping: 24 };

// One server picked from the favourites (SS15, SM21, SM22): the choice remembers the group it was picked from, so the
// provider choice selects Favourites, not Glitch VPN. The button names the server's own provider: it is one server, not a
// pool, and the phone's K4 bar under it is that provider's subscription.
const FROM_FAVOURITES = { title: 'Amsterdam 1 Amsterdam 2', flag: FLAG_NL, auto: false, provider: 'Glitch VPN', ping: 87 };

// A server of the user's own: no country (the neutral flag slot), no subscription behind it.
const OWN_SERVER = { flag: null, auto: false, provider: 'My own servers' };

const SEARCH_ALL = 'Search by name, protocol or country';

// ── Desktop simple: header 40, rail 56, the body, the bottom-status-bar 48 across the window ──

// The mascot's box (24 of padding around the dog) starts 82 under the body; K9 and the button follow
// at 24, as Figma's 10:6293 stacks them.
const MASCOT_TOP = 82;
const SELECT_BUTTON_WIDTH = 361;

// drawer: the F12 drawer at DRAWER_BOX, above the status bar. The body keeps its width and slides left
// by SIMPLE_SLIDE, as SimpleHome does: the stack stays whole, the select button too, and what the 152
// scrim does not hold lies under the panel. unread: the header's bell carries its dot (K1, K30).
function SimpleServerHome({ state = 'disconnected', drawer, unread = false, mode = 'vpn', selection = SELECTION[state] }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div
          style={{
            marginLeft: 8,
            transform: drawer ? `translateX(-${SIMPLE_SLIDE}px)` : undefined,
            flex: 1,
            minWidth: 0,
            boxSizing: 'border-box',
            padding: `${MASCOT_TOP}px var(--spacing-md) 0`,
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            gap: 'var(--spacing-lg)',
          }}
        >
          <ConnectBtn state={state} />
          <ConnectionStatus state={state} location={selection.title} mode={mode} />
          <SelectServerBtn variant="desktop" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected'} />
    </div>
  );
}

// favourites: 'empty' when the last favourite has been unstarred (SS13); selected 'Favourites' is its Auto chosen (SS14)
// or a server picked from them (SS15).
const ProviderDrawer = ({ favourites = 'some', selected = 'Glitch VPN' }) => (
  <RightDrawer title="Choose a provider" actions={<ListHeadActions gap={8} />}>
    <ProviderList selected={selected} favourites={favourites} />
  </RightDrawer>
);

// SS6, SM8: Auto across all providers is the selection and its engine leaves out links it cannot carry;
// the Auto row's line under it lists them (opened here).
const LeftOutDrawer = () => (
  <RightDrawer title="Choose a provider" actions={<ListHeadActions gap={8} />}>
    <ProviderList selected="Auto" leftOut="open" favourites="some" />
  </RightDrawer>
);

// A provider's servers in Home's choice: each row's star and ⋮ show under the pointer (`hover`); `menu` opens a row's
// ⋮ (SS10), `pinging` runs one row's ping (SS11).
const ServerDrawer = ({ hover = null, menu = null, pinging = null }) => (
  <RightDrawer title="Glitch VPN" back>
    <ServerList provider="Glitch VPN" summary="refill" selected="Auto" home desktop hover={hover} menu={menu} pinging={pinging} />
  </RightDrawer>
);

// The server whose options, ping and star the frames show: a Glitch VPN server that is not a favourite.
const PICKED_SERVER = 'Sindre Germany';

// Favourites opened from the provider choice: ← and «Favourites», the count head with Ping all, the search, the
// starred servers with their providers. `servers` is the list as it was opened.
const FAVOURITES_TITLE = 'Favourites';
const FavouritesDrawer = ({ servers = FAVOURITE_SERVERS, hover = null }) => (
  <RightDrawer title={FAVOURITES_TITLE} back>
    <ServerList provider={FAVOURITES_TITLE} servers={servers} home desktop hover={hover} />
  </RightDrawer>
);

// The last favourite, just unstarred in the list: it keeps its place with the outline star until the list is left.
const LAST_UNMARKED = [{ ...FAVOURITE_SERVERS[1], unmarked: true }];

// ── Desktop advanced: AdvancedHome's geometry with the servers in the table ──

// The table's groups stand in the order they were added (TABLE_GROUPS) in every frame: a pick or a
// connection moves none. SP3 shares a server of the user's own, so My own servers stand at the top.
const hovering = (group, rowName, extra = {}) => ({ ...group, rows: group.rows.map((r) => (r.name === rowName ? { ...r, state: 'hover', ...extra } : r)) });
const pinging = (group, rowName) => ({ ...group, rows: group.rows.map((r) => (r.name === rowName ? { ...r, pinging: true } : r)) });

// The table with no favourites left: every star unset (SP9, SP10).
const UNSTARRED_GROUPS = TABLE_GROUPS.map((g) => ({ ...g, rows: g.rows.map((r) => ({ ...r, favourite: false })) }));

// NordShield picked in the Favourites group (SP12): its line is selected there and not in SecureNet Pro, where it also stands.
const PICKED_IN_FAVOURITES = FAVOURITE_TABLE_ROWS.map((r) => (r.name === 'NordShield' ? { ...r, selected: true } : r));

// The table runs to the window's bottom edge and scrolls under it. drawer: the F12 drawer at
// DRAWER_BOX, its scrim over the table, as AdvancedHome places it.
// favourites: the Favourites group's lines, after Auto, or 'empty' for its head alone.
function AdvancedServerHome({ connected = false, groups, inUse = null, drawer, leftOut = null, autoSelected = false, unread = false, mode = 'vpn', modeMenu = false, favourites = FAVOURITE_TABLE_ROWS }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" />
        <div style={{ marginLeft: 8, flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: 'var(--spacing-sm) var(--spacing-sm) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <ServersToolbar placeholder={SEARCH_ALL} />
            <ServersTableHead />
            <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
              <ServersTableBody groups={groups} inUse={inUse} leftOut={leftOut} autoSelected={autoSelected} favourites={favourites} />
            </div>
          </div>
          <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
            <div style={{ flex: 1, minHeight: 0, padding: 'var(--spacing-md)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)' }}>
              <ConnectBtn state={connected ? 'connected' : 'disconnected'} width={151.9} />
              <AdvancedDetails connected={connected} />
            </div>
            <div style={{ flexShrink: 0, padding: 'var(--spacing-md)', borderTop: '1px solid var(--border)' }}>
              <StatusBar variant="advanced-mode" />
            </div>
            <ModeLine mode={mode} state={modeMenu ? 'open' : 'default'} />
          </div>
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
    </div>
  );
}

// ── Mobile: header 100, the body, the bottom nav in its 120 ──

// The select column hangs from the bottom of the body, MOBILE_COLUMN_BOTTOM above the navigation's
// container: the button (F5, 56) and, when the selection's provider has a subscription, the K4 status
// 32 under it, 8 below. Without a subscription the bar is not drawn and nothing is reserved for it, so
// the button's bottom stands at frame y 714 and it spans 658-714; with one the bar's bottom does: the
// bar spans 682-714 and the button 618-674. The mascot and K9 centre in the body above the column.
const MOBILE_COLUMN_BOTTOM = 10;
const MOBILE_COLUMN = { width: 370 };

// subscription: false is a server of the user's own, which has no subscription and no status bar. statusBar: false
// leaves the bar out where the choice is a pool whose node is a server of the user's own (SM19, SM20).
// sheet: the F6 sheet at MOBILE_OVERLAY_BOX, at most 675 (80 % of the 844 screen). state `collecting` is
// the start before the core's first status: the layout the saved servers set, the mascot at rest at 60 %
// and not pressable, K9 «Collecting information».
function MobileServerHome({ state = 'disconnected', subscription = true, sheet, unread = false, mode = 'vpn', choice = SELECTION[state], statusBar = subscription }) {
  const selection = subscription ? choice : { ...choice, ...OWN_SERVER };
  const collecting = state === 'collecting';
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', paddingBottom: MOBILE_COLUMN_BOTTOM, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
          <ConnectBtn state={collecting ? 'disconnected' : state} dimmed={collecting} />
          <ConnectionStatus layout="mobile" state={state} location={selection.title} mode={mode} />
        </div>
        <div style={{ ...MOBILE_COLUMN, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <SelectServerBtn variant="mobile" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
          {statusBar && <StatusBar variant="mobile-refill" />}
        </div>
      </div>
      <MobileNav active="home" />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
    </div>
  );
}

const PHONE_SHEET_MAX = 675;

const ProviderSheet = ({ favourites = 'some', selected = 'Glitch VPN' }) => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX} actions={<ListHeadActions />}>
    <ProviderList selected={selected} favourites={favourites} />
  </Sheet>
);

const LeftOutSheet = () => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX} actions={<ListHeadActions />}>
    <ProviderList selected="Auto" leftOut="open" favourites="some" />
  </Sheet>
);

// longPress: the row held, its options under it (SM15); pinging: its ping runs (SM16).
const ServerSheet = ({ longPress = null, pinging = null }) => (
  <Sheet title="Glitch VPN" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="Glitch VPN" summary="refill" selected="Auto" home longPress={longPress} pinging={pinging} />
  </Sheet>
);

// selected 'Auto': Favourites' own Auto is the choice (SM20); a server's name: that server was picked here (SM22).
const FavouritesSheet = ({ servers = FAVOURITE_SERVERS, selected = null }) => (
  <Sheet title={FAVOURITES_TITLE} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider={FAVOURITES_TITLE} servers={servers} home selected={selected} />
  </Sheet>
);

// My own servers with Home router among them, the one of them that is a favourite.
const OWN_SERVERS = SERVERS.map((server, i) => (i === 3 ? { ...server, flag: null, name: 'Home router' } : server));
const OWN_FAVOURITES = ['Home router'];
// The server of the user's own whose options open Send to TV (SM23, SS16, then SM24, SM25 — K38's CHOSEN_OWN).
const OWN_SENT = 'Abred New York';

// SM10: My own servers: the head in the summary's place, with pulse.
// longPress: the row held, its options (SM23); menuUp: they open above it, where the sheet ends sooner (F18 place).
const OwnServersSheet = ({ longPress = null, menuUp = false }) => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine servers={OWN_SERVERS} home favourites={OWN_FAVOURITES} longPress={longPress} menuUp={menuUp} />
  </Sheet>
);

// SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row.
const RenameSheet = () => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine touch renaming="Sindre Germany" home favourites={OWN_FAVOURITES} />
  </Sheet>
);

// SS16: My own servers in the simple drawer, a server's ⋮ open: Send to TV after Share (B-0559). The last row's six
// items do not fit under it before the drawer's end, so they open above it (F18 place).
const OwnServersDrawer = ({ menu = null }) => (
  <RightDrawer title="My own servers" back>
    <ServerList provider="My own servers" mine servers={OWN_SERVERS} home desktop favourites={OWN_FAVOURITES} hover={menu} menu={menu} menuUp />
  </RightDrawer>
);

const SHARE_TITLE = 'Share';

const ShareDrawer = ({ back = false }) => (
  <RightDrawer title={SHARE_TITLE} back={back}>
    <ShareServer />
  </RightDrawer>
);

const ShareSheet = () => (
  <Sheet title={SHARE_TITLE} back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ShareServer copied />
  </Sheet>
);

Object.assign(XP.screens, {
  SS1: () => <SimpleServerHome />,
  SS2: () => <SimpleServerHome state="connected" />,
  SS3: () => <SimpleServerHome drawer={<ProviderDrawer />} />,
  SS4: () => <SimpleServerHome drawer={<ServerDrawer />} />,
  SS5: () => <SimpleServerHome drawer={<ShareDrawer back />} />,

  SS6: () => <SimpleServerHome drawer={<LeftOutDrawer />} />,
  SS7: () => <SimpleServerHome state="connected" mode="proxy" />,
  // The status's address, a link, has opened K22's drawer with the address and the credentials; the URL just copied.
  SS8: () => <SimpleServerHome state="connected" mode="proxy" drawer={<ProxyAccessDrawer copied="url" />} />,
  SS9: () => <SimpleServerHome drawer={<FavouritesDrawer hover="Amsterdam 1 Amsterdam 2" />} />,
  SS10: () => <SimpleServerHome drawer={<ServerDrawer hover={PICKED_SERVER} menu={PICKED_SERVER} />} />,
  SS11: () => <SimpleServerHome drawer={<ServerDrawer pinging={PICKED_SERVER} />} />,
  SS12: () => <SimpleServerHome drawer={<FavouritesDrawer servers={LAST_UNMARKED} hover={LAST_UNMARKED[0].name} />} />,
  SS13: () => <SimpleServerHome drawer={<ProviderDrawer favourites="empty" />} />,
  SS14: () => <SimpleServerHome state="connected" selection={FAVOURITES_AUTO} drawer={<ProviderDrawer selected={FAVOURITES_TITLE} />} />,
  SS15: () => <SimpleServerHome state="connected" selection={FROM_FAVOURITES} drawer={<ProviderDrawer selected={FAVOURITES_TITLE} />} />,
  SS16: () => <SimpleServerHome drawer={<OwnServersDrawer menu={OWN_SENT} />} />,

  SP1: () => <AdvancedServerHome groups={TABLE_GROUPS.map((g) => hovering(g, 'Drexel'))} />,
  SP2: () => <AdvancedServerHome connected inUse="StreamGuard VPN" />,
  SP3: () => <AdvancedServerHome groups={[OWN_TABLE_GROUP, ...TABLE_GROUPS]} drawer={<ShareDrawer />} />,

  SP4: () => <AdvancedServerHome autoSelected leftOut="open" />,
  SP5: () => <AdvancedServerHome connected inUse="StreamGuard VPN" mode="proxy" />,
  SP6: () => <AdvancedServerHome connected inUse="StreamGuard VPN" mode="proxy" modeMenu />,
  SP7: () => <AdvancedServerHome groups={TABLE_GROUPS.map((g) => hovering(g, 'Drexel', { menuOpen: true }))} />,
  SP8: () => <AdvancedServerHome groups={TABLE_GROUPS.map((g) => pinging(g, 'Drexel'))} />,
  SP9: () => <AdvancedServerHome groups={UNSTARRED_GROUPS} favourites={[{ ...FAVOURITE_TABLE_ROWS[0], unmarked: true, state: 'hover' }]} />,
  SP10: () => <AdvancedServerHome groups={UNSTARRED_GROUPS} favourites="empty" />,
  SP11: () => <AdvancedServerHome connected inUse={FAVOURITES_TITLE} />,
  SP12: () => <AdvancedServerHome favourites={PICKED_IN_FAVOURITES} />,
  // SP13: My own servers at the table's top, Home router's ⋮ open: Send to TV after Share (B-0559).
  SP13: () => <AdvancedServerHome groups={[hovering(OWN_TABLE_GROUP, 'Home router', { menuOpen: true }), ...TABLE_GROUPS]} />,

  SM1: () => <MobileServerHome />,
  SM2: () => <MobileServerHome state="connected" />,
  SM3: () => <MobileServerHome sheet={<ProviderSheet />} />,
  SM4: () => <MobileServerHome sheet={<ServerSheet />} />,
  SM5: () => <MobileServerHome sheet={<ShareSheet />} />,
  SM6: () => <MobileServerHome subscription={false} />,
  SM7: () => <MobileServerHome state="connected" subscription={false} />,
  SM8: () => <MobileServerHome sheet={<LeftOutSheet />} />,
  SM9: () => <MobileServerHome state="collecting" />,
  SM10: () => <MobileServerHome subscription={false} sheet={<OwnServersSheet />} />,
  SM11: () => <MobileServerHome subscription={false} sheet={<RenameSheet />} />,
  SM12: () => <MobileServerHome state="connected" mode="proxy" />,
  // The same on the phone: K22's sheet without ×; the password just copied.
  SM13: () => <MobileServerHome state="connected" mode="proxy" sheet={<ProxyAccessSheet copied="password" />} />,
  SM14: () => <MobileServerHome sheet={<FavouritesSheet />} />,
  SM15: () => <MobileServerHome sheet={<ServerSheet longPress={PICKED_SERVER} />} />,
  SM16: () => <MobileServerHome sheet={<ServerSheet pinging={PICKED_SERVER} />} />,
  SM17: () => <MobileServerHome sheet={<FavouritesSheet servers={LAST_UNMARKED} />} />,
  SM18: () => <MobileServerHome sheet={<ProviderSheet favourites="empty" />} />,
  SM19: () => <MobileServerHome state="connected" choice={FAVOURITES_AUTO} statusBar={false} />,
  SM20: () => <MobileServerHome state="connected" choice={FAVOURITES_AUTO} statusBar={false} sheet={<FavouritesSheet selected="Auto" />} />,
  SM21: () => <MobileServerHome state="connected" choice={FROM_FAVOURITES} sheet={<ProviderSheet selected={FAVOURITES_TITLE} />} />,
  // SM23: a long press on a server of the user's own: Send to TV after Share, the options end in Delete, danger-fg
  // (F18, K11). Six items do not fit under the row before the sheet's end, so they open above it (F18 place).
  SM23: () => <MobileServerHome subscription={false} sheet={<OwnServersSheet longPress={OWN_SENT} menuUp />} />,
  SM22: () => <MobileServerHome state="connected" choice={FROM_FAVOURITES} sheet={<FavouritesSheet selected={FROM_FAVOURITES.title} />} />,
});

Object.assign(window, {
  SimpleServerHome,
  AdvancedServerHome,
  MobileServerHome,
  PHONE_SHEET_MAX,
  ProviderSheet,
});
