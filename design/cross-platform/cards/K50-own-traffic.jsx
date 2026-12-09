// Area: settings | K50 · App's own traffic (B-0460, a proposal): the setting that widens Download updates (K15) to all of
// the app's own traffic — its row on the phone, the desktop and the TV, its sheet, drawer and level with the choices and
// the one disclosed exception, the toast when the chosen path does not answer, and the row it leads to, found. Its
// rules: K50-own-traffic.rules.md.

// ── K50: the app's own traffic ──

// Subscriptions, routing profiles, geo files, the daily release check and the names of resolvers and servers all take
// the one path this setting chooses; the first hop's own name is the one lookup that cannot, and the choice says so
// once, under the server. The strings are drafts for the copywriter.
const OWN_TRAFFIC = {
  icon: 'glitch_icon',
  label: "App's own traffic",
  description: 'Subscriptions, geo files and server names',
  firstHop: "The server's own name is looked up through your DNS",
};
const OWN_TRAFFIC_ROUTES = { direct: 'Direct', proxy: 'Through my proxy', server: 'Through a server' };
// Standard offers the two that need no typing; Advanced adds the proxy of the user's own, as Download updates had it.
const ownTrafficRoutes = (advanced) => (advanced ? ['direct', 'proxy', 'server'] : ['direct', 'server']);

// The chosen path does not answer: the app's own traffic waits, never falls back to Direct, and says so once.
const OWN_TRAFFIC_TOAST = { tone: 'warning', title: "The server for the app's own traffic does not answer", action: 'Settings' };

// The phone's row of the CONNECTION group: the label, the route as its second line, ›; a tap raises the sheet.
// `state` focus: the row the toast's Settings moved the focus to (F19 focus, the person's q166).
function OwnTrafficRow({ route = 'server', state }) {
  return <SettingsGroupRow icon={OWN_TRAFFIC.icon} label={OWN_TRAFFIC.label} value={OWN_TRAFFIC_ROUTES[route]} trail="link" state={state} />;
}

// The desktop's and the TV's row: the route as the second line, the description under it, › 12; the whole row opens the
// drawer or the level, which do not repeat the description.
function OwnTrafficDesktopRow({ route = 'server', state }) {
  return <SettingsGroupRow density="desktop" icon={OWN_TRAFFIC.icon} label={OWN_TRAFFIC.label} value={OWN_TRAFFIC_ROUTES[route]} description={OWN_TRAFFIC.description} trail="link" state={state} />;
}

// What Through a server holds, inset to its label as K15's: the server's button and, 8 under it, the one exception in
// body-s muted-fg — a note in the content, with no fill, ring or icon, since nothing is wrong.
function OwnTrafficServer({ server = UPDATES_SERVERS.providerAuto, desktop = false }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <UpdatesServerButton server={server} desktop={desktop} />
      <span style={SET_DESCRIPTION}>{OWN_TRAFFIC.firstHop}</span>
    </div>
  );
}

// The container's body: on the phone the line saying what goes this way, then the routes as K16 choice rows, the chosen
// one carrying its proxy or its server.
function OwnTrafficChoices({ route = 'server', server, advanced = false, desktop = false }) {
  const extra = { proxy: <UpdatesProxyField />, server: <OwnTrafficServer server={server} desktop={desktop} /> }[route];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {!desktop && <span style={SET_DESCRIPTION}>{OWN_TRAFFIC.description}</span>}
      <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {ownTrafficRoutes(advanced).map((id) => (
          <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <ChoiceRow label={OWN_TRAFFIC_ROUTES[id]} selected={id === route} />
            {id === route && extra && <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>{extra}</div>}
          </div>
        ))}
      </div>
    </div>
  );
}

// The phone's F6 sheet without ×; the desktop's F12 drawer. The server's button leads to K10 and K11 in the same
// container, as Download updates' did (NM20, NP17).
const OwnTrafficSheet = (props) => (
  <Sheet title={OWN_TRAFFIC.label} close={false} maxHeight={PHONE_SHEET_MAX}>
    <OwnTrafficChoices {...props} />
  </Sheet>
);

const OwnTrafficDrawer = (props) => (
  <RightDrawer title={OWN_TRAFFIC.label}>
    <OwnTrafficChoices {...props} desktop />
  </RightDrawer>
);

// The desktop's simple Connection tab holds the connection mode alone; the row stands in a block of its own 24 under it,
// since it is not part of the mode.
const OwnTrafficSimpleGroup = ({ route, state }) => (
  <SettingsGroup>
    <OwnTrafficDesktopRow route={route} state={state} />
  </SettingsGroup>
);

// ── The TV ──

// A remote picks, it does not type: Direct and Through a server, no proxy. Through a server names the pool in force as
// its second line and › at its end; OK on it opens the pools in place (TvOwnTrafficServers). The exception stands under the choices, a
// line to read that the D-pad does not stop on.
const TV_OWN_TRAFFIC_POOL = 'Example VPN Auto';

function TvOwnTrafficLevel({ crumb, title, children, note, overlay }) {
  return (
    <TvPage active="settings" lead={<TvSectionList active="connection" />} overlay={overlay}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, flexShrink: 0 }}>
        <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{crumb}</span>
        <span style={{ ...T.display, color: 'var(--fg)' }}>{title}</span>
      </div>
      <div style={{ position: 'relative', flex: 1, minHeight: 0, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden', display: 'flex', flexDirection: 'column', gap: 12 }}>
        {children}
        {note && <span style={{ ...T.bodyS, color: 'var(--muted-fg)', padding: '0 12px' }}>{note}</span>}
        <MoreBelowIfTall />
      </div>
    </TvPage>
  );
}

function TvOwnTrafficChoice({ route = 'server', focus = route }) {
  const options = [
    { id: 'direct', label: OWN_TRAFFIC_ROUTES.direct },
    { id: 'server', label: OWN_TRAFFIC_ROUTES.server, description: TV_OWN_TRAFFIC_POOL, hint: <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" /> },
  ];
  return (
    <TvOwnTrafficLevel crumb="Connection" title={OWN_TRAFFIC.label} note={route === 'server' ? OWN_TRAFFIC.firstHop : null}>
      <TvChoices options={options} selected={route} focus={focus} />
    </TvOwnTrafficLevel>
  );
}

// The pools a TV offers: the shelf's Auto and each provider's Auto, not single servers — a pool outlives a server that
// goes, and a remote does not walk a hundred rows. No glyph leads them: one glyph on every row says nothing.
const TV_OWN_TRAFFIC_POOLS = [
  { id: 'auto', label: 'Auto', description: 'All providers' },
  { id: 'Example VPN', label: 'Example VPN', description: 'Auto' },
  { id: 'SecureNet VPN', label: 'SecureNet VPN', description: 'Auto' },
  { id: 'My own servers', label: 'My own servers', description: 'Auto' },
];

const TvOwnTrafficServers = ({ selected = 'Example VPN', focus = selected }) => (
  <TvOwnTrafficLevel crumb={OWN_TRAFFIC.label} title={OWN_TRAFFIC_ROUTES.server}>
    <TvChoices options={TV_OWN_TRAFFIC_POOLS} selected={selected} focus={focus} />
  </TvOwnTrafficLevel>
);

// ── The card ──

XP.specs.K50 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Row · phone, CONNECTION — value as second line and ›; the focus on it (F19 focus) — after Settings in toast">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <OwnTrafficRow route="direct" />
            <OwnTrafficRow />
            <OwnTrafficRow state="focus" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="Row · desktop and TV — value, description, ›; the focus on it">
        <Stage width={SETTINGS_COLUMN + 32} padding={16} style={{ '--round-card': '8px' }}>
          <div data-platform="desktop">
            <SettingsGroup>
              <OwnTrafficDesktopRow route="direct" />
              <OwnTrafficDesktopRow state="focus" />
            </SettingsGroup>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Sheet · Standard — Direct and Through a server; one exception line under server">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 400, overflow: 'hidden' }}>
          <OwnTrafficSheet />
        </Stage>
      </Specimen>
      <Specimen caption="Sheet · Advanced — own proxy too, as in Download updates">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 470, overflow: 'hidden' }}>
          <OwnTrafficSheet advanced />
        </Stage>
      </Specimen>
      <Specimen caption="Toast F8 with Settings — path does not answer; phone, desktop">
        <Stage width={560} padding={16}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'flex-start' }}>
            <Toast {...OWN_TRAFFIC_TOAST} width={PHONE_COLUMN} />
            <div data-platform="desktop">
              <Toast {...OWN_TRAFFIC_TOAST} />
            </div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K50-own-traffic.rules.md')} />
  </Spec>
);

Object.assign(window, {
  OWN_TRAFFIC,
  OWN_TRAFFIC_ROUTES,
  OWN_TRAFFIC_TOAST,
  OwnTrafficRow,
  OwnTrafficDesktopRow,
  OwnTrafficServer,
  OwnTrafficChoices,
  OwnTrafficSheet,
  OwnTrafficDrawer,
  OwnTrafficSimpleGroup,
  TvOwnTrafficChoice,
  TvOwnTrafficServers,
});
