// Cross-platform app — the Add Config flow's frames around the stepper (K7): the phone's QR scanner,
// a glitchvpn:// link opened from outside, a routing link that adds a rule group of the user's own, and
// a subscription's details — after the stepper's summary and behind Details in the provider's menu.
// Containers as in screens-add-config.jsx: the F12 drawer on the desktop in both modes, the F6 sheet
// without × on the phone, at most 675 (PHONE_SHEET_MAX, screens-server-selection.jsx).

const ADD_TITLE = 'Add configuration';
const ADDED_TITLE = 'Subscription added';
const DETAILS_TITLE = 'Subscription details';
const IMPORT_TITLE = 'Import routing profile';

const CELL_LINE = { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis', minWidth: 0 };

// A subscription's address is a credential: shown as its host and a fixed mask until revealed.
const MASK = '********';
const masked = (host) => host + MASK;

// An address or a resolver as a value of an F19 value row: code-s fg, wrapping where it must, never cut.
const AddressText = ({ children }) => <span style={{ ...T.codeS, color: 'var(--fg)', overflowWrap: 'anywhere' }}>{children}</span>;

// The subscription's address as an F19 value row: masked on one line until revealed, then in full,
// wrapping. visibility_off while masked, visibility once shown (Extension New E1); copy confirms itself
// (F1 «copied»). `controls` false leaves the address masked with neither button: the TV (K33), a screen
// across a room with nothing to paste into.
function SubscriptionAddressRow({ label, address, host, revealed = false, copied = false, controls = true }) {
  const actions = controls && (
    <>
      <IconBtn icon={revealed ? 'visibility' : 'visibility_off'} />
      <IconBtn icon="copy" copied={copied} />
    </>
  );
  return (
    <SettingsGroupValueRow label={label} actions={actions}>
      <span style={{ ...T.codeS, color: 'var(--fg)', ...(revealed ? { overflowWrap: 'anywhere' } : CELL_LINE) }}>{revealed ? address : masked(host)}</span>
    </SettingsGroupValueRow>
  );
}

// A section of the details: its overline, 12, one F19 block.
function DetailsSection({ title, groupStyle, children }) {
  return (
    <Section title={title}>
      <SettingsGroup style={groupStyle}>{children}</SettingsGroup>
    </Section>
  );
}

// ── B-0024: the QR scanner, phone only ──

// The stepper's step 1 with its input swapped: the F20 camera view where the field was, and 16 under it
// «Enter manually», the F1 primary across the row, which brings the field back, with Paste beside it as
// the F1 secondary-icon, gap 12. The row is inset 3 at the left so the primary's aberration stays in the
// column. Nothing to add until a code is read.
function ScannerStep({ camera = 'scanning' }) {
  return (
    <div style={{ width: '100%', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-md)' }}>
      <CameraView state={camera} />
      <div style={{ display: 'flex', alignItems: 'center', gap: 'var(--spacing-sm)', paddingLeft: 3 }}>
        <BtnPrimary label="Enter manually" style={{ flex: '1 0 0', minWidth: 0 }} />
        <BtnSecondaryIcon icon="content_paste" />
      </div>
    </div>
  );
}

// ── B-0114: a link opened from outside ──

const LINKED = {
  subscription: { address: 'https://spellbox.io/sub/8f3ac91e2b7dasdpja', host: 'https://spellbox.io/' },
  server: {
    name: 'Amsterdam 1',
    protocol: { transport: 'vless', network: 'xhttp' },
    settings: [
      ['Address', 'ams1.spellbox.io:443'],
      ['Security', 'reality'],
      ['SNI', 'www.microsoft.com'],
      ['Path', '/xhttp'],
    ],
    fingerprint: 'chrome',
  },
};

// A single server's confirmation: SERVER — its name and K8 protocol, then what the link sets, each a
// value row in code-s (address and port, security, SNI, path); CONNECTION — the TLS fingerprint, the K14
// select at 32, the link's own until another is picked, «From the settings» when the link names none.
function ServerConfirm({ server = LINKED.server }) {
  return (
    <Sections>
      <DetailsSection title="Server">
        <ServerNameRow label="Name" name={server.name} protocol={server.protocol} />
        {server.settings.map(([label, value]) => (
          <SettingsGroupValueRow key={label} label={label}><AddressText>{value}</AddressText></SettingsGroupValueRow>
        ))}
      </DetailsSection>
      <DetailsSection title="Connection">
        <SettingsGroupValueRow label="TLS fingerprint" control>
          <SettingsSelect value={server.fingerprint} options={FINGERPRINTS} height={32} />
        </SettingsGroupValueRow>
      </DetailsSection>
    </Sections>
  );
}

// What the link names: a subscription's address masked past its host as one F19 value row, with show and
// copy; a single server as ServerConfirm. Nothing is stored or fetched before Add, which continues a
// subscription into the stepper's step 3 with the address still masked (AS15, AM17) and adds a server as
// confirmed, its fingerprint with it. The geometry is the stepper's: the content at the top, the
// full-width secondary pinned to the bottom; a server's confirmation grows past the sheet's 308.
//
// insecure: the subscription's address is http or on the user's network. The warning is step 2.3's, placed
// as it places it: the block's ring in accent-yellow and under it, 4 away, «insecure http link» in body-s
// warning-fg. Add stays available.
const INSECURE_MESSAGE = 'insecure http link';

// A block with its tone: the ring over it and, 4 under it, the message in body-s, in the tone's colours
// (F2's tone rule). Step 2.3's insecure address is a warning — the ring accent-yellow, the words
// warning-fg; a refused move is an error, both danger.
const ADDRESS_TONE = {
  warning: { ring: 'var(--warning-mark)', message: 'var(--warning-fg)' },
  error: { ring: 'var(--danger)', message: 'var(--danger)' },
};

function ToneAddress({ tone, message, children }) {
  const colors = ADDRESS_TONE[tone];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-2xs)' }}>
      <div style={{ position: 'relative' }}>
        {children}
        <span aria-hidden="true" style={{ position: 'absolute', zIndex: 3, inset: 0, borderRadius: 12, boxShadow: ring(colors.ring), pointerEvents: 'none' }} />
      </div>
      <span style={{ ...T.bodyS, color: colors.message, ...CELL_LINE }}>{message}</span>
    </div>
  );
}

function LinkConfirm({ kind = 'subscription', height = 308, insecure = false }) {
  const { address, host } = LINKED.subscription;
  const grows = kind === 'server' && typeof height === 'number';
  const subscription = (
    <SettingsGroup>
      <SubscriptionAddressRow label="Subscription" address={address} host={insecure ? host.replace('https:', 'http:') : host} />
    </SettingsGroup>
  );
  return (
    <div style={{ width: '100%', height: grows ? 'auto' : height, minHeight: grows ? height : undefined, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: kind === 'server' ? 'var(--spacing-lg)' : 'var(--spacing-sm)' }}>
      <div style={{ flex: '1 0 auto', display: 'flex', flexDirection: 'column' }}>
        {kind === 'server' ? (
          <ServerConfirm />
        ) : (
          insecure ? <ToneAddress tone="warning" message={INSECURE_MESSAGE}>{subscription}</ToneAddress> : subscription
        )}
      </div>
      <BtnSecondary label="Add" icon="add" block />
    </div>
  );
}

// ── B-0023: a provider moves a subscription to another address ──

// A provider's response names a new address (`new-url`, `new-domain`); nothing changes until the user
// confirms. The container is the link confirmation's: the content at the top, the actions pinned to the
// bottom, full width and stacked (Keep current address is too long for two columns on the phone). PROVIDER
// names who asks; ADDRESS is one F19 block of two value rows, the current address and the new one, each
// masked past its host with show and copy, as the details mask it. Move stores the new address and fetches
// from it; Keep current address leaves everything as it was.
//
// A move that arrived over http — the subscription's stored address or the host that answered is http —
// takes step 2.3's warning as AS17 draws it, whatever the new address's scheme: the ADDRESS block's ring in
// accent-yellow and, 4 under it, MOVE_INSECURE in body-s warning-fg; Move stays available (AS20, AP15,
// AM23). The line is a draft until the person approves it.
//
// A new address on the user's network is refused: the local-address rule keys off the stored address, so
// storing it would unlock local autorouting, geo and fallback addresses for that provider. The block's
// ring and the message under it are danger, there is no Move, and Keep current address is the only action.
const MOVE_TITLE = 'New subscription address';
const MOVE_REFUSAL = "Can't move to a local address";
const MOVE_INSECURE = 'offered over an insecure http link';
const MOVE_FROM = { host: 'https://sub.securenet.io/' };
const MOVE_FROM_HTTP = { host: 'http://sub.securenet.io/' };
const MOVE_TO = { host: 'https://sub.securenet.net/' };
const MOVE_TO_LOCAL = { host: 'http://192.168.1.20/' };

function MoveConfirm({ refused = false, insecure = false, height }) {
  const target = refused ? MOVE_TO_LOCAL : MOVE_TO;
  const addresses = (
    <SettingsGroup>
      <SubscriptionAddressRow label="Current" host={(insecure ? MOVE_FROM_HTTP : MOVE_FROM).host} />
      <SubscriptionAddressRow label="New" host={target.host} />
    </SettingsGroup>
  );
  return (
    <div style={{ width: '100%', height, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 'var(--spacing-lg)' }}>
      <Sections style={{ flex: '1 0 auto' }}>
        <DetailsSection title="Provider">
          <SettingsGroupValueRow label="Name"><span style={{ ...T.bodyS, color: 'var(--fg)' }}>SecureNet VPN</span></SettingsGroupValueRow>
        </DetailsSection>
        <Section title="Address">
          {refused ? (
            <ToneAddress tone="error" message={MOVE_REFUSAL}>{addresses}</ToneAddress>
          ) : insecure ? (
            <ToneAddress tone="warning" message={MOVE_INSECURE}>{addresses}</ToneAddress>
          ) : (
            addresses
          )}
        </Section>
      </Sections>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)' }}>
        {refused ? null : <BtnSecondary label="Move" icon="arrow_forward" block />}
        <BtnSecondary label="Keep current address" icon="check" block />
      </div>
    </div>
  );
}

// ── B-0249: a routing link adds a rule group of the user's own ──

// The group's name is the one thing asked: the F2 app-input under its label, as Add rule's text step
// (K16) has it, prefilled with the profile's own name when the link carries one. Under it, read-only, what
// the group will hold, in K22's rows of 24 on a card (a surface2 fill, a step above the drawer, no ring,
// radius 12, padding 12): the label in label-s muted-fg at the left, the value in code-s at the right
// edge — the rule count, each geo file and resolver by its host only, the domain strategy. Nothing is
// written before Add.
const IMPORTED_RULES = [
  { type: 'domain', value: 'spellbox.io', outcome: 'proxy' },
  { type: 'app', value: 'com.example.browser', outcome: 'direct' },
  { type: 'geosite', value: 'netflix', outcome: 'proxy' },
  { type: 'ip/cidr', value: '0.0.0.0/0', outcome: 'direct' },
  { type: 'geosite', value: 'category-ads', outcome: 'reject' },
  { type: 'geoip', value: 'nl', outcome: 'proxy' },
  { type: 'keyword', value: 'stream', outcome: 'proxy' },
  { type: 'process', value: 'steam.exe', outcome: 'direct' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct' },
];

const IMPORTED_PROFILE = {
  name: 'Spellbox routing',
  rules: IMPORTED_RULES,
  facts: [
    ['Geoip.dat', 'cdn.jsdelivr.net'],
    ['Geosite.dat', 'cdn.jsdelivr.net'],
    ['DNS through VPN', 'dns.google'],
    ['DNS bypassing VPN', '77.88.8.8'],
    ['Domain Strategy', 'IpIfNonMatch'],
  ],
};

// A rule that sends traffic outside the VPN: outcome direct, an app or a process, or a CIDR as wide as the
// whole address space. The user reads these before Add, so they carry the F5 warning's colour.
const WIDE_CIDRS = ['0.0.0.0/0', '::/0'];
const bypassesVpn = (rule) => rule.outcome === 'direct' || rule.type === 'app' || rule.type === 'process' || WIDE_CIDRS.includes(rule.value);

// One rule of the profile, read-only: K16's rule row at the width of a sheet — 32, padding 0 12, radius 12,
// surface2; the K16 kind chip, the value in code-s fg on one line with an ellipsis, the outcome in its
// outbound's accent. A rule that bypasses the VPN has an accent-yellow ring and the `warning` 12 before
// its outcome; the slot stays on every row so the outcomes share one edge.
function ImportRuleRow({ rule }) {
  const marked = bypassesVpn(rule);
  return (
    <div
      style={{
        height: 32,
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 12,
        background: 'var(--surface2)',
        boxShadow: marked ? ring('var(--warning-mark)') : 'none',
        display: 'flex',
        alignItems: 'center',
        gap: 'var(--spacing-xs)',
        minWidth: 0,
        flexShrink: 0,
      }}
    >
      <span style={{ width: IMPORT_RULE_TYPE, flexShrink: 0, display: 'flex' }}>
        <KindChip kind={rule.type} />
      </span>
      <span style={{ ...T.codeS, color: 'var(--fg)', flex: 1, ...CELL_LINE }}>{rule.value}</span>
      <span style={{ width: 12, height: 12, flexShrink: 0, display: 'flex' }}>{marked && <Icon name="warning" size={12} color="var(--warning-mark)" />}</span>
      <span style={{ ...T.codeS, color: OUTBOUND[rule.outcome].accent, width: 48, flexShrink: 0 }}>{rule.outcome}</span>
    </div>
  );
}

// The kind chip's column, 72 as MOBILE_RULE_TYPE in kit-settings-phone.jsx (the phone's rule row).
const IMPORT_RULE_TYPE = 72;

const outsideCount = (n) => `${n} ${n === 1 ? 'rule sends' : 'rules send'} traffic outside the VPN`;

function RoutingImport({ profile = IMPORTED_PROFILE }) {
  const outside = profile.rules.filter(bypassesVpn).length;
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-sm)', minWidth: 0 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', minWidth: 0 }}>
        <span style={{ ...T.label, color: 'var(--fg)' }}>Name</span>
        <Field type="app-input" state="filled" value={profile.name} message="" />
      </div>
      <div
        style={{
          boxSizing: 'border-box',
          padding: 'var(--spacing-sm)',
          borderRadius: 'var(--round-card)',
          background: 'var(--surface2)',
          display: 'flex',
          flexDirection: 'column',
          minWidth: 0,
        }}
      >
        {[['Rules', String(profile.rules.length)], ...profile.facts].map(([label, value]) => (
          <SummaryRow key={label} label={label}>
            <span style={{ ...T.codeS, color: 'var(--fg)', ...CELL_LINE }}>{value}</span>
          </SummaryRow>
        ))}
      </div>
      {outside > 0 && <ContentWarning text={outsideCount(outside)} />}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 'var(--spacing-xs)', minWidth: 0 }}>
        {profile.rules.map((rule, i) => (
          <ImportRuleRow key={i} rule={rule} />
        ))}
      </div>
    </div>
  );
}

const ImportAction = () => <BtnSecondary label="Add" icon="add" block />;

// ── B-0200: a subscription's details ──

// A provider's addresses, as the subscription and its routing profile name them.
const SUBSCRIPTIONS = {
  spellbox: {
    address: 'https://spellbox.io/sub/8f3ac91e2b7dasdpja',
    host: 'https://spellbox.io/',
    routing: 'https://spellbox.io/routing/default.json',
    geoip: 'https://cdn.spellbox.io/geo/geoip.dat',
    geosite: 'https://cdn.spellbox.io/geo/geosite.dat',
    dns: 'https://dns.spellbox.io/dns-query',
    directDns: '77.88.8.8',
    updated: '13:04 26.08.2026',
    servers: 15,
  },
  securenet: {
    address: 'https://sub.securenet.io/api/v1/client/subscribe?token=c41d0e77b9',
    host: 'https://sub.securenet.io/',
    routing: 'https://sub.securenet.io/routing/profile.json',
    geoip: 'https://sub.securenet.io/geo/geoip.dat',
    geosite: 'https://sub.securenet.io/geo/geosite.dat',
    dns: 'tls://dns.securenet.io',
    directDns: '1.1.1.1',
    updated: '09:12 26.08.2026',
    servers: 30,
  },
};

// The setting's names (K15, TLS_FINGERPRINTS) after the default, which defers to Settings › Connection.
const FINGERPRINTS = ['From the settings', ...tlsFingerprintsFor('auto')];

// How often the subscription is fetched again. Auto is the interval the provider sets.
const REFRESH_INTERVALS = [
  { id: 'auto', label: 'Auto' },
  { id: '1h', label: '1 h' },
  { id: '4h', label: '4 h' },
  { id: '12h', label: '12 h' },
  { id: '24h', label: '24 h' },
];

// Five sections, each an overline over one F19 block of value rows, so a label never runs into the value
// under the one before: the subscription's own address and the number of its servers (left out under
// step 4, whose facts above already give it); its updates — when it was last fetched, with the
// F1 icon-btn reset that fetches it now, and Interval, K14's Segmented across the row on its surface2
// plate (the block is a fill, so the control takes no ring), Auto until another interval is picked; the
// routing profile the last response named, with its geo files; that profile's resolvers; and the
// provider's TLS fingerprint, the K14 select at 32, «From the settings» until one is picked. select: calm
// | open (the F18 panel above the select, the current one checked; the block lets it out).
function SubscriptionDetails({ subscription = 'spellbox', revealed = false, copied = false, select = 'calm', servers = true }) {
  const s = SUBSCRIPTIONS[subscription];
  return (
    <Sections>
      <DetailsSection title="Subscription">
        <SubscriptionAddressRow label="Address" address={s.address} host={s.host} revealed={revealed} copied={copied} />
        {servers && (
          <SettingsGroupValueRow label="Servers">
            <span style={{ ...T.codeS, color: 'var(--fg)' }}>{s.servers}</span>
          </SettingsGroupValueRow>
        )}
      </DetailsSection>
      <DetailsSection title="Updates">
        <SettingsGroupValueRow label="Updated" actions={<IconBtn icon="reset" />}>
          <span style={{ ...T.codeS, color: 'var(--fg)' }}>{s.updated}</span>
        </SettingsGroupValueRow>
        <SettingsGroupValueRow label="Interval" control>
          <Segmented options={REFRESH_INTERVALS} selected="auto" fill plate itemWidth={0} />
        </SettingsGroupValueRow>
      </DetailsSection>
      <DetailsSection title="Routing profile">
        <SettingsGroupValueRow label="Address"><AddressText>{s.routing}</AddressText></SettingsGroupValueRow>
        <SettingsGroupValueRow label="Geoip.dat"><AddressText>{s.geoip}</AddressText></SettingsGroupValueRow>
        <SettingsGroupValueRow label="Geosite.dat"><AddressText>{s.geosite}</AddressText></SettingsGroupValueRow>
      </DetailsSection>
      <DetailsSection title="DNS">
        <SettingsGroupValueRow label="Through VPN"><AddressText>{s.dns}</AddressText></SettingsGroupValueRow>
        <SettingsGroupValueRow label="Bypass VPN"><AddressText>{s.directDns}</AddressText></SettingsGroupValueRow>
      </DetailsSection>
      <DetailsSection title="Connection" groupStyle={select === 'open' ? { overflow: 'visible' } : undefined}>
        <SettingsGroupValueRow label="TLS fingerprint" control>
          <SettingsSelect value={FINGERPRINTS[0]} options={FINGERPRINTS} state={select} height={32} up />
        </SettingsGroupValueRow>
      </DetailsSection>
    </Sections>
  );
}

// ── Containers ──

const sheetOn = (sheetProps, body) => (
  <Sheet close={false} maxHeight={PHONE_SHEET_MAX} {...sheetProps}>
    {body}
  </Sheet>
);

const AddSheet = ({ children }) => sheetOn({ title: ADD_TITLE, icon: 'vpn_lock' }, children);

const StepFourDrawer = () => (
  <RightDrawer title={ADDED_TITLE}>
    <AddConfigStepper step="4" qr={false} width="100%" height="100%" details={<SubscriptionDetails servers={false} />} />
  </RightDrawer>
);

const StepFourSheet = () =>
  sheetOn({ title: ADDED_TITLE, icon: 'vpn_lock' }, <AddConfigStepper step="4" width="100%" details={<SubscriptionDetails servers={false} />} />);

// Step 3 reached from a link opened from outside: the field holds the masked address, never the link.
const LINKED_FIELD = masked(LINKED.subscription.host);

const LinkedStepThreeDrawer = () => (
  <RightDrawer title={ADD_TITLE}>
    <AddConfigStepper step="3" qr={false} width="100%" height="100%" value={LINKED_FIELD} />
  </RightDrawer>
);

const LinkedStepThreeSheet = () => sheetOn({ title: ADD_TITLE, icon: 'vpn_lock' }, <AddConfigStepper step="3" width="100%" value={LINKED_FIELD} />);

const ImportDrawer = () => (
  <RightDrawer title={IMPORT_TITLE} footer={<ImportAction />}>
    <RoutingImport />
  </RightDrawer>
);

const ImportSheet = () => sheetOn({ title: IMPORT_TITLE, icon: 'route', footer: <ImportAction /> }, <RoutingImport />);

const ConfirmDrawer = ({ kind, insecure }) => (
  <RightDrawer title={ADD_TITLE}>
    <LinkConfirm kind={kind} insecure={insecure} height="100%" />
  </RightDrawer>
);

const MoveDrawer = ({ refused, insecure }) => (
  <RightDrawer title={MOVE_TITLE}>
    <MoveConfirm refused={refused} insecure={insecure} height="100%" />
  </RightDrawer>
);

const MoveSheet = ({ refused, insecure }) =>
  sheetOn({ title: MOVE_TITLE, icon: 'vpn_lock' }, <MoveConfirm refused={refused} insecure={insecure} height="auto" />);

// The provider list with SecureNet VPN's ⋮ open. On the phone the list runs longer than K10's sample, so
// the open menu stays inside the sheet's body.
const MORE_PROVIDERS = [
  { name: 'StreamGuard VPN', count: '50 servers', used: 4, limit: 50, ping: 120 },
  { name: 'PrivacyLink', count: '12 servers', used: 1, limit: 100, ping: 240 },
  { name: 'Mug VPN', count: '18 servers', used: 6, limit: 100, ping: 87 },
  { name: 'Spellbox VPN', count: '15 servers', used: 2, limit: 100, ping: 320 },
];

const ProviderMenuDrawer = () => (
  <RightDrawer title="Choose a provider" actions={<ListHeadActions gap={8} />}>
    <ProviderList selected="Glitch VPN" menu="SecureNet VPN" favourites="some" />
  </RightDrawer>
);

const ProviderMenuSheet = () =>
  sheetOn({ title: 'Choose a provider', actions: <ListHeadActions /> }, <ProviderList providers={[...PROVIDERS, ...MORE_PROVIDERS]} selected="Glitch VPN" menu="SecureNet VPN" favourites="some" />);

// From the menu: in simple and on the phone the details replace the provider list, with ←; in advanced
// the table's ⋮ opens them in a drawer of their own.
const DetailsDrawer = ({ back = false, ...details }) => (
  <RightDrawer title={DETAILS_TITLE} back={back}>
    <SubscriptionDetails subscription="securenet" {...details} />
  </RightDrawer>
);

// The details scrolled to their end (ScrolledToEnd), so the open select at their bottom is in view.
const DetailsSheet = (details) =>
  sheetOn(
    { title: DETAILS_TITLE, back: true },
    <ScrolledToEnd>
      <SubscriptionDetails subscription="securenet" {...details} />
    </ScrolledToEnd>,
  );

const advancedGroups = (menuOpen) => TABLE_GROUPS.map((g) => (menuOpen && g.name === 'SecureNet Pro' ? { ...g, menuOpen: true } : g));

Object.assign(XP.screens, {
  AS8: () => <SimpleHome drawer={<ConfirmDrawer kind="subscription" />} />,
  AS9: () => <SimpleHome drawer={<ImportDrawer />} />,
  AS10: () => <SimpleHome drawer={<StepFourDrawer />} />,
  AS11: () => <SimpleServerHome drawer={<ProviderMenuDrawer />} />,
  AS12: () => <SimpleServerHome drawer={<DetailsDrawer back revealed copied />} />,
  AS14: () => <SimpleHome drawer={<ConfirmDrawer kind="server" />} />,
  AS17: () => <SimpleHome drawer={<ConfirmDrawer kind="subscription" insecure />} />,
  AS18: () => <SimpleServerHome drawer={<MoveDrawer />} />,
  AS19: () => <SimpleServerHome drawer={<MoveDrawer refused />} />,
  AS20: () => <SimpleServerHome drawer={<MoveDrawer insecure />} />,
  AS15: () => <SimpleHome drawer={<LinkedStepThreeDrawer />} />,

  AP7: () => <AdvancedHome drawer={<ConfirmDrawer kind="subscription" />} />,
  AP12: () => <AdvancedHome drawer={<ConfirmDrawer kind="subscription" insecure />} />,
  AP13: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer />} />,
  AP14: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer refused />} />,
  AP15: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<MoveDrawer insecure />} />,
  AP8: () => <AdvancedHome drawer={<ImportDrawer />} />,
  AP9: () => <AdvancedServerHome groups={advancedGroups(true)} />,
  AP10: () => <AdvancedServerHome groups={advancedGroups(false)} drawer={<DetailsDrawer />} />,

  AM8: () => <MobileHome sheet={<AddSheet><ScannerStep /></AddSheet>} />,
  AM9: () => <MobileHome sheet={<AddSheet><ScannerStep camera="denied" /></AddSheet>} />,
  AM19: () => <MobileHome sheet={<AddSheet><ScannerStep camera="unavailable" /></AddSheet>} />,
  AM10: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="subscription" /></AddSheet>} />,
  AM11: () => <MobileHome sheet={<ImportSheet />} />,
  AM12: () => <MobileHome sheet={<StepFourSheet />} />,
  AM13: () => <MobileServerHome sheet={<ProviderMenuSheet />} />,
  AM14: () => <MobileServerHome sheet={<DetailsSheet select="open" />} />,
  AM20: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="subscription" insecure /></AddSheet>} />,
  AM16: () => <MobileHome sheet={<AddSheet><LinkConfirm kind="server" /></AddSheet>} />,
  AM21: () => <MobileServerHome sheet={<MoveSheet />} />,
  AM22: () => <MobileServerHome sheet={<MoveSheet refused />} />,
  AM23: () => <MobileServerHome sheet={<MoveSheet insecure />} />,
  AM17: () => <MobileHome sheet={<LinkedStepThreeSheet />} />,
});

Object.assign(window, { SubscriptionAddressRow, DetailsSection, AddressText, REFRESH_INTERVALS, DETAILS_TITLE });
