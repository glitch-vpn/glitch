// Area: add | A · What flow A's frames share on the desktop and the phone: the containers' titles, a subscription's address as a
// value row, masked until revealed, a section of the details, the confirmation of a link opened from outside, the
// move of a subscription to another address, the routing profile a link adds, and a subscription's details. The
// frames hold them in the F12 drawer on the desktop in both modes and the F6 sheet without × on the phone, at most
// 675 (PHONE_SHEET_MAX, system/servers-homes.jsx).

const ADD_TITLE = 'Add configuration';
const ADDED_TITLE = 'Subscription added';
const DETAILS_TITLE = 'Subscription details';
const IMPORT_TITLE = 'Import routing profile';

const titleFor = (step) => (step === '4' ? ADDED_TITLE : ADD_TITLE);
const exitWorkFor = (step) => (step === '3.1' ? 'failed' : 'checked');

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

// ── B-0114: a link opened from outside ──

// A single server's confirmation: SERVER — its name and K8 protocol, then what the link sets, each a
// value row in code-s (address and port, security, SNI, path); CONNECTION — the TLS fingerprint, the K14
// select at 32, the link's own until another is picked, «From the settings» when the link names none.
// `fingerprint` false leaves CONNECTION out on the TV (TV86): TLS fingerprint is the general setting alone
// there (K33, K35).
function ServerConfirm({ server = LINKED.server, fingerprint = true, groupStyle }) {
  return (
    <Sections>
      <DetailsSection title="Server" groupStyle={groupStyle}>
        <ServerNameRow label="Name" name={server.name} protocol={server.protocol} />
        {server.settings.map(([label, value]) => (
          <SettingsGroupValueRow key={label} label={label}><AddressText>{value}</AddressText></SettingsGroupValueRow>
        ))}
      </DetailsSection>
      {fingerprint && (
        <DetailsSection title="Connection">
          <SettingsGroupValueRow label="TLS fingerprint" control>
            <SettingsSelect value={server.fingerprint} options={FINGERPRINTS} height={32} />
          </SettingsGroupValueRow>
        </DetailsSection>
      )}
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

function LinkConfirm({ kind = 'subscription', server, height = 308, insecure = false, focusAction = false, controls = true, fingerprint = true, action = true, serverGroupStyle }) {
  const { address, host } = LINKED.subscription;
  const grows = kind === 'server' && typeof height === 'number';
  const subscription = (
    <SettingsGroup>
      <SubscriptionAddressRow label="Subscription" address={address} host={insecure ? host.replace('https:', 'http:') : host} controls={controls} />
    </SettingsGroup>
  );
  return (
    <div style={{ width: '100%', height: grows ? 'auto' : height, minHeight: grows ? height : undefined, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: kind === 'server' ? 'var(--spacing-lg)' : 'var(--spacing-sm)' }}>
      <div style={{ flex: '1 0 auto', display: 'flex', flexDirection: 'column' }}>
        {kind === 'server' ? (
          <ServerConfirm server={server} fingerprint={fingerprint} groupStyle={serverGroupStyle} />
        ) : (
          insecure ? <ToneAddress tone="warning" message={INSECURE_MESSAGE}>{subscription}</ToneAddress> : subscription
        )}
      </div>
      {action && <BtnSecondary label="Add" icon="add" block state={focusAction ? 'focus' : 'calm'} />}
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

// The kind chip's column, 72 as MOBILE_RULE_TYPE in cards/K21-phone-routing.jsx (the phone's rule row).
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

// Step 3 reached from a link opened from outside: the field holds the masked address, never the link.
const LINKED_FIELD = masked(LINKED.subscription.host);

Object.assign(window, {
  titleFor,
  exitWorkFor,
  ADD_TITLE,
  ADDED_TITLE,
  DETAILS_TITLE,
  IMPORT_TITLE,
  AddressText,
  SubscriptionAddressRow,
  DetailsSection,
  LinkConfirm,
  MOVE_TITLE,
  MoveConfirm,
  RoutingImport,
  ImportAction,
  REFRESH_INTERVALS,
  SubscriptionDetails,
  LINKED_FIELD,
});
