// Cross-platform app — server selection flow screens (SS* simple, SP* advanced, SM* mobile).
// The homes carry a selected server: the mascot (F4), the status under it (K9) and the select-server-btn
// (F5) on simple and mobile, the servers table (K5 + K12) on advanced. Picking opens choose-provider
// (K10), then the same container swaps in choose-server (K11) with ←: the F12 drawer on the desktop,
// the F6 sheet without × on the phone. Advanced has no picker of its own — its table is the picker.
// SS5, SP3 and SM5 share a server of the user's own (K29): in simple and on the phone Share replaces
// My own servers' list with ←; in advanced the table's ⋮ opens it in a drawer of its own.

const FLAG_NL = './assets/images/flags/nl.png';

// SS1 picked a Glitch VPN server through Auto, so choose-provider marks Glitch VPN and choose-server
// marks its Auto row; SS2 runs through Mug VPN.
const SELECTION = {
  collecting: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Glitch VPN', ping: 1200 },
  disconnected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Glitch VPN', ping: 1200 },
  connected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Mug VPN', ping: 87 },
};

// A server of the user's own: no country (the neutral flag slot), no subscription behind it.
const OWN_SERVER = { flag: null, auto: false, provider: 'My own servers' };

const SEARCH_ALL = 'Search by name, protocol or country';

// ── Desktop simple: header 40, rail 56, the body, the bottom-status-bar 48 across the window ──

// The mascot's box (24 of padding around the dog) starts 82 under the body; K9 and the button follow
// at 24, as Figma's 10:6293 stacks them.
const MASCOT_TOP = 82;
const SELECT_BUTTON_WIDTH = 361;

// drawer: the F12 drawer at DRAWER_BOX, above the status bar. The body narrows to the 308 the scrim
// leaves (SIMPLE_SCRIM: 900 − rail 56 − panel 536), as SimpleHome does, and drops the select button,
// which that column cannot hold; the stack hangs from the top, so nothing above it moves. unread: the
// header's bell carries its dot (K1, K30).
function SimpleServerHome({ state = 'disconnected', drawer, unread = false }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" mode="simple" />
        <div
          style={{
            marginLeft: drawer ? 0 : 8,
            width: drawer ? SIMPLE_SCRIM : undefined,
            flex: drawer ? 'none' : 1,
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
          <ConnectionStatus state={state} location={SELECTION[state].title} />
          {!drawer && <SelectServerBtn variant="desktop" {...SELECTION[state]} style={{ width: SELECT_BUTTON_WIDTH }} />}
        </div>
        {drawer && <div style={DRAWER_BOX}>{drawer}</div>}
      </div>
      <StatusBar variant="desktop-collapsed" connected={state === 'connected'} />
    </div>
  );
}

const ProviderDrawer = () => (
  <RightDrawer title="Choose a provider">
    <ProviderList selected="Glitch VPN" />
  </RightDrawer>
);

// SS6, SM8: Auto across all providers is the selection and its engine leaves out links it cannot carry;
// the Auto row's line under it lists them (opened here).
const LeftOutDrawer = () => (
  <RightDrawer title="Choose a provider">
    <ProviderList selected="Auto" leftOut="open" />
  </RightDrawer>
);

const ServerDrawer = () => (
  <RightDrawer title="Glitch VPN" back>
    <ServerList provider="Glitch VPN" summary="refill" selected="Auto" />
  </RightDrawer>
);

// ── Desktop advanced: AdvancedHome's geometry with the servers in the table ──

const groupNamed = (name) => TABLE_GROUPS.find((g) => g.name === name);
const hovering = (group, rowName) => ({ ...group, rows: group.rows.map((r) => (r.name === rowName ? { ...r, state: 'hover' } : r)) });

// The table runs to the window's bottom edge and scrolls under it. drawer: the F12 drawer at
// DRAWER_BOX, its scrim over the table, as AdvancedHome places it.
function AdvancedServerHome({ connected = false, groups, inUse = null, drawer, leftOut = null, autoSelected = false, unread = false }) {
  return (
    <div style={FILL}>
      <WinHeader unread={unread} />
      <div style={{ position: 'relative', flex: 1, minHeight: 0, display: 'flex' }}>
        <Rail active="home" />
        <div style={{ marginLeft: 8, flex: 1, minWidth: 0, display: 'flex' }}>
          <div style={{ width: SERVERS_TABLE, flexShrink: 0, boxSizing: 'border-box', padding: 'var(--spacing-sm) var(--spacing-sm) 0', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)', boxShadow: TABLE_RULE }}>
            <Field type="search" placeholder={SEARCH_ALL} />
            <ServersTableHead />
            <div style={{ flex: 1, minHeight: 0, overflowX: 'hidden', overflowY: 'auto', scrollbarWidth: 'none' }}>
              <ServersTableBody groups={groups} inUse={inUse} leftOut={leftOut} autoSelected={autoSelected} />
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

// subscription: false is a server of the user's own, which has no subscription and no status bar.
// sheet: the F6 sheet at MOBILE_OVERLAY_BOX, at most 675 (80 % of the 844 screen). state `collecting` is
// the start before the core's first status: the layout the saved servers set, the mascot at rest at 60 %
// and not pressable, K9 «Collecting information».
function MobileServerHome({ state = 'disconnected', subscription = true, sheet, unread = false }) {
  const selection = subscription ? SELECTION[state] : { ...SELECTION[state], ...OWN_SERVER };
  const collecting = state === 'collecting';
  return (
    <div style={FILL}>
      <MobileHeader unread={unread} />
      <div style={{ flex: 1, minHeight: 0, boxSizing: 'border-box', paddingBottom: MOBILE_COLUMN_BOTTOM, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
        <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
          <ConnectBtn state={collecting ? 'disconnected' : state} dimmed={collecting} />
          <ConnectionStatus layout="mobile" state={state} location={selection.title} />
        </div>
        <div style={{ ...MOBILE_COLUMN, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <SelectServerBtn variant="mobile" {...selection} style={{ width: SELECT_BUTTON_WIDTH }} />
          {subscription && <StatusBar variant="mobile-refill" />}
        </div>
      </div>
      <MobileNav active="home" />
      {sheet && <div style={MOBILE_OVERLAY_BOX}>{sheet}</div>}
    </div>
  );
}

const PHONE_SHEET_MAX = 675;

const ProviderSheet = () => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX}>
    <ProviderList selected="Glitch VPN" />
  </Sheet>
);

const LeftOutSheet = () => (
  <Sheet title="Choose a provider" close={false} maxHeight={PHONE_SHEET_MAX}>
    <ProviderList selected="Auto" leftOut="open" />
  </Sheet>
);

const ServerSheet = () => (
  <Sheet title="Glitch VPN" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="Glitch VPN" summary="refill" selected="Auto" />
  </Sheet>
);

// SM10: My own servers: the head in the summary's place, with pulse.
const OwnServersSheet = () => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine servers={SERVERS.map((server, i) => (i === 3 ? { ...server, flag: null, name: 'Home router' } : server))} />
  </Sheet>
);

// SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row.
const RenameSheet = () => (
  <Sheet title="My own servers" back close={false} maxHeight={PHONE_SHEET_MAX}>
    <ServerList provider="My own servers" mine touch renaming="Sindre Germany" />
  </Sheet>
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

  SP1: () => <AdvancedServerHome groups={[hovering(groupNamed('SecureNet Pro'), 'Drexel'), groupNamed('StreamGuard VPN'), groupNamed('PrivacyLink')]} />,
  SP2: () => <AdvancedServerHome connected inUse="StreamGuard VPN" groups={[groupNamed('StreamGuard VPN'), groupNamed('SecureNet Pro'), groupNamed('PrivacyLink')]} />,
  SP3: () => <AdvancedServerHome groups={[groupNamed('SecureNet Pro'), groupNamed('StreamGuard VPN'), groupNamed('PrivacyLink')]} drawer={<ShareDrawer />} />,

  SP4: () => <AdvancedServerHome autoSelected leftOut="open" groups={[groupNamed('SecureNet Pro'), groupNamed('StreamGuard VPN'), groupNamed('PrivacyLink')]} />,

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
});

Object.assign(window, {
  SimpleServerHome,
  AdvancedServerHome,
  MobileServerHome,
  PHONE_SHEET_MAX,
  ProviderSheet,
});
