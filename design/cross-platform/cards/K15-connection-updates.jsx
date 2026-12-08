// Area: settings | K15 · Connection, how the phone downloads updates: Download updates' row, the route's choices with the proxy
// field and the server, its sheet and drawer.

// ── K15: how the phone downloads updates ──

// On Android the app's own traffic stays outside the tunnel, so subscriptions, routing profiles and geo
// files download directly unless this setting routes them (B-0315); Windows has it too, for a proxy of the
// user's own. Advanced only — the desktop's Connection tab, the phone's CONNECTION in Advanced: in Standard
// they always try Auto across all of the user's servers, and the row is not shown. The strings are drafts.
const UPDATES_ROUTE = { icon: 'download', label: 'Download updates', description: 'Subscriptions and geo files' };
const UPDATES_ROUTES = { direct: 'Direct', proxy: 'Through my proxy', server: 'Through a server' };
const UPDATES_PROXY = { value: 'socks5://me:pw@10.0.0.2:1080', placeholder: 'socks5://host:port', formats: 'http://, https://, socks5://' };
const UPDATES_SERVERS = {
  picked: { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', provider: 'Example VPN', ping: 87 },
  providerAuto: { title: 'Auto', balancing: true, provider: 'Example VPN', ping: 87 },
};
// The notice when the chosen server goes, over Settings once the sheet is closed or on the next refresh:
// a provider's server gone on a refresh falls back to that provider's Auto, a server of the user's own the
// user deleted to Direct.
const UPDATES_RESET = { provider: 'Updates now go through Example VPN Auto', own: 'Updates now go directly' };

// The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the
// setting's sheet.
function UpdatesRouteRow({ route = 'direct', state }) {
  return <SettingsGroupRow icon={UPDATES_ROUTE.icon} label={UPDATES_ROUTE.label} value={UPDATES_ROUTES[route]} trail="link" state={state} />;
}

// Desktop: a row of the Connection tab's group — the label, the current route as its second line, «Subscriptions
// and geo files» under it, › 12; the whole row opens the drawer, so the drawer does not repeat the description.
function UpdatesDesktopRow({ route = 'direct', state }) {
  return <SettingsGroupRow density="desktop" icon={UPDATES_ROUTE.icon} label={UPDATES_ROUTE.label} value={UPDATES_ROUTES[route]} description={UPDATES_ROUTE.description} trail="link" state={state} />;
}

// What the chosen route holds, under its choice row and inset to its label (the row's 12, the radio 16 and
// the gap 12): the proxy's F2 field in code, credentials inside the address, with the schemes 4 under it in
// body-s muted-fg as the field's message line (danger on an error); or the chosen server as the home's
// select-server-btn on a surface2 plate, as the What applies sheet shows one — a tap opens the picker in
// the same sheet.
const CHOICE_INSET = 40;

function UpdatesProxyField({ value = UPDATES_PROXY.value, error }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <Field type="config" state={error ? 'error' : 'default'} value={value} placeholder={UPDATES_PROXY.placeholder} messageLine={false} />
      <span style={error ? SET_DANGER : SET_DESCRIPTION}>{error || UPDATES_PROXY.formats}</span>
    </div>
  );
}

// The desktop's button ends in «Change» (32), the phone's in ›.
const UpdatesServerButton = ({ server = UPDATES_SERVERS.picked, desktop = false }) => (
  <SelectServerBtn variant={desktop ? 'desktop' : 'mobile'} title={server.title} flag={server.flag} balancing={server.balancing} provider={server.provider} ping={server.ping} style={{ background: 'var(--surface2)' }} />
);

// The container's body: on the phone the line saying what downloads, then the three routes as K16 choice
// rows, the chosen one carrying its proxy or its server.
function UpdatesChoices({ route = 'direct', server, error, desktop = false }) {
  const extra = { proxy: <UpdatesProxyField error={error} />, server: <UpdatesServerButton server={server} desktop={desktop} /> }[route];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {!desktop && <span style={SET_DESCRIPTION}>{UPDATES_ROUTE.description}</span>}
      <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {Object.entries(UPDATES_ROUTES).map(([id, label]) => (
          <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <ChoiceRow label={label} selected={id === route} />
            {id === route && extra && <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>{extra}</div>}
          </div>
        ))}
      </div>
    </div>
  );
}

// The setting's F6 sheet, without × on the phone. `picker`: the server button replaced the content with the
// home's choose-provider (K10) under ←; a provider leads on to its servers (K11) the same way.
function UpdatesSheet({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <Sheet title="Choose a provider" back close={false} maxHeight={PHONE_SHEET_MAX}>
        <ProviderList selected="Example VPN" />
      </Sheet>
    );
  }
  return (
    <Sheet title={UPDATES_ROUTE.label} close={false} maxHeight={PHONE_SHEET_MAX}>
      <UpdatesChoices route={route} server={server} />
    </Sheet>
  );
}

// The setting's F12 drawer on the desktop; `picker` as the sheet's.
function UpdatesDrawer({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <RightDrawer title="Choose a provider" back>
        <ProviderList selected="Example VPN" />
      </RightDrawer>
    );
  }
  return (
    <RightDrawer title={UPDATES_ROUTE.label}>
      <UpdatesChoices route={route} server={server} desktop />
    </RightDrawer>
  );
}

Object.assign(window, {
  UPDATES_SERVERS,
  UPDATES_RESET,
  UpdatesRouteRow,
  UpdatesDesktopRow,
  CHOICE_INSET,
  UpdatesProxyField,
  UpdatesServerButton,
  UpdatesChoices,
  UpdatesSheet,
  UpdatesDrawer,
});
