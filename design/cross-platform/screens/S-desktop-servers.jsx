// Area: servers | SS1–SS16, SS19–SS32, SS36–SS41, SP1–SP25, SP28, SP29 · Server selection on the desktop, simple and advanced. Picking opens choose-provider (K10),
// then the same F12 drawer swaps in choose-server (K11) with ←; advanced has no picker of its own — its table is
// the picker. SS5 and SP3 share a server of the user's own (K29): in simple Share replaces My own servers' list
// with ←; in advanced the table's ⋮ opens it in a drawer of its own. Favourites and one server's ping (B-0471,
// B-0472): SS9–SS15, SP7–SP12. Every server row of Home's choice carries its star and its options; Favourites is
// the row after Auto in the provider choice and the group after Auto in the table, and has an Auto like a
// provider's, over its servers (SS14, SP11). A server picked from the favourites keeps Favourites selected, not
// its provider (SS15, SP12). The homes are system/servers-homes.jsx.

// favourites: 'empty' when the last favourite has been unstarred (SS13); selected 'Favourites' is its Auto chosen (SS14)
// or a server picked from them (SS15).
const ProviderDrawer = ({ favourites = 'some', selected = 'Example VPN' }) => (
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
  <RightDrawer title="Example VPN" back>
    <ServerList provider="Example VPN" summary="refill" selected="Auto" home desktop hover={hover} menu={menu} pinging={pinging} />
  </RightDrawer>
);

// Favourites opened from the provider choice: ← and «Favourites», the count head with Ping all, the search, the
// starred servers with their providers. `servers` is the list as it was opened.

const FavouritesDrawer = ({ servers = FAVOURITE_SERVERS, hover = null }) => (
  <RightDrawer title={FAVOURITES_TITLE} back>
    <ServerList provider={FAVOURITES_TITLE} servers={servers} home desktop hover={hover} />
  </RightDrawer>
);

// The table's groups stand in the order they were added (TABLE_GROUPS) in every frame: a pick or a
// connection moves none. SP3 shares a server of the user's own, so My own servers stand at the top.
const hovering = (group, rowName, extra = {}) => ({ ...group, rows: group.rows.map((r) => (r.name === rowName ? { ...r, state: 'hover', ...extra } : r)) });
const pinging = (group, rowName) => ({ ...group, rows: group.rows.map((r) => (r.name === rowName ? { ...r, pinging: true } : r)) });

// The table with no favourites left: every star unset (SP9, SP10).
const UNSTARRED_GROUPS = TABLE_GROUPS.map((g) => ({ ...g, rows: g.rows.map((r) => ({ ...r, favourite: false })) }));

// NordShield picked in the Favourites group (SP12): its line is selected there and not in SecureNet Pro, where it also stands.
const PICKED_IN_FAVOURITES = FAVOURITE_TABLE_ROWS.map((r) => (r.name === 'NordShield' ? { ...r, selected: true } : r));

// SS16: My own servers in the simple drawer, a server's ⋮ open: Send to TV after Share (B-0559). The last row's six
// items do not fit under it before the drawer's end, so they open above it (F18 place).
const OwnServersDrawer = ({ menu = null }) => (
  <RightDrawer title="My own servers" back>
    <ServerList provider="My own servers" mine servers={OWN_SERVERS} home desktop favourites={OWN_FAVOURITES} hover={menu} menu={menu} menuUp />
  </RightDrawer>
);

const ShareDrawer = ({ back = false }) => (
  <RightDrawer title={SHARE_TITLE} back={back}>
    <ShareServer />
  </RightDrawer>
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

});

// Power Comet with Reduce motion (K40, B-0579): Home with the still wordmark in the window header and the power button as
// Connect, in its four states. Connecting names the server it goes to, an error the one it failed on, as K9 does under
// the mascot. The mode no longer swaps the button in (B-0618): Power Comet is a look of Connect of its own.
const REDUCE_MOTION_SELECTION = { disconnected: SELECTION.disconnected, connecting: SELECTION.connected, connected: SELECTION.connected, error: SELECTION.disconnected };
const cometStill = (home) => <ReduceMotionOn><ConnectLookOn>{home}</ConnectLookOn></ReduceMotionOn>;

Object.assign(XP.screens, {
  SS19: () => cometStill(<SimpleServerHome selection={REDUCE_MOTION_SELECTION.disconnected} />),
  SS20: () => cometStill(<SimpleServerHome state="connecting" selection={REDUCE_MOTION_SELECTION.connecting} />),
  SS21: () => cometStill(<SimpleServerHome state="connected" selection={REDUCE_MOTION_SELECTION.connected} />),
  SS22: () => cometStill(<SimpleServerHome state="error" selection={REDUCE_MOTION_SELECTION.error} />),
  SP14: () => cometStill(<AdvancedServerHome />),
  SP15: () => cometStill(<AdvancedServerHome state="connecting" />),
  SP16: () => cometStill(<AdvancedServerHome connected inUse="StreamGuard VPN" />),
  SP17: () => cometStill(<AdvancedServerHome state="error" />),
  // Reduce motion with the mascot (K40, B-0618): the still wordmark and the mascot standing still (F4 `still`) — the
  // connected dog on one frame of its glitch, the loader's four bars at full height; the layout is Home's as it is.
  SS23: () => <ReduceMotionOn><SimpleServerHome selection={REDUCE_MOTION_SELECTION.disconnected} /></ReduceMotionOn>,
  SS24: () => <ReduceMotionOn><SimpleServerHome state="connecting" selection={REDUCE_MOTION_SELECTION.connecting} /></ReduceMotionOn>,
  SS25: () => <ReduceMotionOn><SimpleServerHome state="connected" selection={REDUCE_MOTION_SELECTION.connected} /></ReduceMotionOn>,
  SS26: () => <ReduceMotionOn><SimpleServerHome state="error" selection={REDUCE_MOTION_SELECTION.error} /></ReduceMotionOn>,
  SP18: () => <ReduceMotionOn><AdvancedServerHome /></ReduceMotionOn>,
  SP19: () => <ReduceMotionOn><AdvancedServerHome state="connecting" /></ReduceMotionOn>,
  SP20: () => <ReduceMotionOn><AdvancedServerHome connected inUse="StreamGuard VPN" /></ReduceMotionOn>,
  SP21: () => <ReduceMotionOn><AdvancedServerHome state="error" /></ReduceMotionOn>,
  // The link lost under a running session while the core calls it down (K9 Reconnecting, B-0630): Connect takes
  // connecting's look; in simple K9 names the server and the K4 bar's timer runs on in muted-fg, in advanced K5's details
  // read Reconnecting with the session's values held in muted-fg. The running mascot, the still one, Power Comet, and
  // Power Comet with Reduce motion.
  SS27: () => <SimpleServerHome state="reconnecting" selection={SELECTION.connected} />,
  SS28: () => <ReduceMotionOn><SimpleServerHome state="reconnecting" selection={SELECTION.connected} /></ReduceMotionOn>,
  SS29: () => <ConnectLookOn><SimpleServerHome state="reconnecting" selection={SELECTION.connected} /></ConnectLookOn>,
  SS30: () => cometStill(<SimpleServerHome state="reconnecting" selection={SELECTION.connected} />),
  SP22: () => <AdvancedServerHome state="reconnecting" inUse="StreamGuard VPN" />,
  SP23: () => <ReduceMotionOn><AdvancedServerHome state="reconnecting" inUse="StreamGuard VPN" /></ReduceMotionOn>,
  SP24: () => <ConnectLookOn><AdvancedServerHome state="reconnecting" inUse="StreamGuard VPN" /></ConnectLookOn>,
  SP25: () => cometStill(<AdvancedServerHome state="reconnecting" inUse="StreamGuard VPN" />),
  // Connect taking the pointer while it connects (K9): a click stops the attempt. SS31 the mascot, F4's hover over its
  // loader, the frame cycling; SS32 Power Comet, the track lifted under the running comet.
  SS31: () => <SimpleServerHome state="connecting" selection={REDUCE_MOTION_SELECTION.connecting} connectHover />,
  SS32: () => <ConnectLookOn><SimpleServerHome state="connecting" selection={REDUCE_MOTION_SELECTION.connecting} connectHover /></ConnectLookOn>,
});

Object.assign(window, {
  REDUCE_MOTION_SELECTION,
  cometStill,
});

// The kill switch holds traffic (K15, B-0186, a proposal): Windows' block stands with no tunnel up, so Home says why nothing
// reaches the internet — K9's line not connected and after an error, the K5 details' in advanced — and a refresh the user
// asks for while not connected answers with a toast.
const WithHeldToast = ({ children }) => (
  <div style={FILL}>
    {children}
    <div style={DESKTOP_TOAST_BOX}>
      <Toast tone={KILL_SWITCH_TOASTS.held.tone} title={KILL_SWITCH_TOASTS.held.title} />
    </div>
  </div>
);

Object.assign(XP.screens, {
  SS36: () => <SimpleServerHome killSwitch />,
  SS37: () => <SimpleServerHome state="error" selection={SELECTION.disconnected} killSwitch />,
  SS38: () => (
    <WithHeldToast>
      <SimpleServerHome killSwitch />
    </WithHeldToast>
  ),
  SP28: () => <AdvancedServerHome killSwitch />,
});

// Wi-Fi sign-in's window (K15, the person's q158; B-0186, a proposal): Home's line while it is open, in both options —
// simple and advanced; and option B, Home carrying the window's start and its end as a link after the line.
Object.assign(XP.screens, {
  SS39: () => <SimpleServerHome killSwitch={{ signIn: '1:42' }} />,
  SP29: () => <AdvancedServerHome killSwitch={{ signIn: '1:42' }} />,
  SS40: () => <SimpleServerHome killSwitch={{ action: WIFI_SIGN_IN.label }} />,
  SS41: () => <SimpleServerHome killSwitch={{ signIn: '1:42', action: WIFI_SIGN_IN.end }} />,
});
