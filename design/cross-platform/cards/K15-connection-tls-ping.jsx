// Area: settings | K15 · Connection, the TLS fingerprint and the ping address: their rows on the desktop and the phone, their
// choices, sheet and drawer.

// ── K15: TLS fingerprint ──

// The uTLS fingerprints each engine lists (the core plugin's fingerprintsFor); AmneziaWG has none. Under
// Engine Auto the select offers the names both engines list, so a choice holds whichever engine connects.
// The subscription details and a server's link confirmation offer the same names after «From the settings»
// (system/add-shared.jsx).
const TLS_FINGERPRINTS = {
  xray: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'randomizednoalpn', 'unsafe'],
  mihomo: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'chrome120', 'firefox120', 'safari16'],
};
const tlsFingerprintsFor = (engine) => {
  if (engine === 'awg') return [];
  if (engine === 'xray' || engine === 'mihomo') return TLS_FINGERPRINTS[engine];
  return TLS_FINGERPRINTS.xray.filter((name) => TLS_FINGERPRINTS.mihomo.includes(name));
};
// The default: every server keeps the fingerprint its own link sets. Strings are drafts.
const FROM_SERVER = 'From the server';
const TLS_FINGERPRINT = { icon: 'shield_lock', label: 'TLS fingerprint', description: 'Replaces the one each server sets', awg: 'Not used by AmneziaWG' };
const fingerprintOptions = (engine) => [FROM_SERVER, ...tlsFingerprintsFor(engine)];

// Desktop: a row of the Connection tab's group (F19, density desktop) ending in the K14 select, 200 wide at the
// control's 32, 12 from the block's edge.
// Opened, the F18 panel hangs under it at its width, the current item checked. With AmneziaWG pinned the
// select is disabled and the description says why.
const FINGERPRINT_SELECT_WIDTH = 200;

function FingerprintDesktopRow({ value = FROM_SERVER, state = 'calm', engine = 'auto' }) {
  const awg = engine === 'awg';
  return (
    <SettingsGroupRow
      density="desktop"
      icon={TLS_FINGERPRINT.icon}
      label={TLS_FINGERPRINT.label}
      description={awg ? TLS_FINGERPRINT.awg : TLS_FINGERPRINT.description}
      control={<SettingsSelect value={value} options={fingerprintOptions(engine)} state={awg ? 'disabled' : state} width={FINGERPRINT_SELECT_WIDTH} />}
    />
  );
}

// The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet
// of the names, as Language does — the list is too long to open in place. The TV draws the same row at its
// `density` and opens the names as a screen (K35).
function FingerprintRow({ value = FROM_SERVER, state, density }) {
  return <SettingsGroupRow icon={TLS_FINGERPRINT.icon} label={TLS_FINGERPRINT.label} value={value} trail="link" state={state} density={density} />;
}

function FingerprintChoices({ value = FROM_SERVER, engine = 'auto' }) {
  return (
    <div role="menu" aria-label={TLS_FINGERPRINT.label} style={{ display: 'flex', flexDirection: 'column' }}>
      {fingerprintOptions(engine).map((label) => <MenuItem key={label} label={label} checked={label === value} />)}
    </div>
  );
}

function FingerprintSheet({ value = FROM_SERVER }) {
  return <Sheet title={TLS_FINGERPRINT.label} icon={TLS_FINGERPRINT.icon} close={false} maxHeight={PHONE_SHEET_MAX}><FingerprintChoices value={value} /></Sheet>;
}

// ── K15: the ping address ──

// The address the core probes through the tunnel: every ping, and with it the connection's liveness check
// and a balancer's health check (B-0391, B-0421). Advanced only, as the other connection settings: Standard
// draws no row and the stored address stays in force. The row reads the address in force — the default,
// the diagnostics' first check address (CHECK_ADDRESSES[0], K26), when none is stored — and opens the
// setting's panel, as Download updates does: the F6 sheet without × on the phone, the F12 drawer on the
// desktop. The pages mark no default in a row's value (K17: the placeholder's tone is the only mark, and a
// row's value is muted-fg already), so the row shows the address alone; the panel's Default says which is in
// force. The panel takes Download updates' shape: K16 choice rows, the chosen one carrying what it holds.
// Default carries the default address as the row's second line, in code-s as an address is drawn everywhere
// (ProbeAddressValue), so the line wraps at its tokens and is never cut; Custom carries
// the F2 address field, inset to the label. An address is typed, not picked, so the panel ends in Save, an F1
// secondary across the footer, disabled while Custom holds no address that reads; closing without Save keeps
// the address in force. The strings are drafts.
const PROBE_ADDRESS = {
  icon: 'pulse',
  label: 'Ping address',
  description: 'Also used to check the connection',
  choices: { default: 'Default', custom: 'Custom' },
  placeholder: 'https://',
  invalid: 'Only http and https addresses are supported',
  save: 'Save',
};
const PROBE_SAMPLES = { own: 'https://cp.cloudflare.com/generate_204', unreadable: 'htps://cp.cloudflare.com/generate_204' };

// The address in force: the stored one, or the default when none is stored ('').
const probeInForce = (stored) => stored || CHECK_ADDRESSES[0];

// An address as a row's value: code-s muted-fg, wrapping at its tokens and never cut (F2, «Width and wrap»).
const ProbeAddressValue = ({ stored = '' }) => <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...TOKEN_WRAP }}>{breakAtTokens(probeInForce(stored))}</span>;

// The desktop: the phone's row in the Connection tab's group — the address in force as its second line, the
// description under it, › 12; the whole row opens the drawer. `stored`: '' for the default.
function ProbeAddressDesktopRow({ stored = '', state }) {
  return <SettingsGroupRow density="desktop" icon={PROBE_ADDRESS.icon} label={PROBE_ADDRESS.label} value={<ProbeAddressValue stored={stored} />} description={PROBE_ADDRESS.description} trail="link" state={state} />;
}

// The phone: a row of the CONNECTION group, the address in force as its second line and the description
// under it, › 12; a tap raises the sheet.
function ProbeAddressRow({ stored = '', state }) {
  return <SettingsGroupRow icon={PROBE_ADDRESS.icon} label={PROBE_ADDRESS.label} value={<ProbeAddressValue stored={stored} />} description={PROBE_ADDRESS.description} trail="link" state={state} />;
}

// The panel's body: Default with the default address as its second line, Custom with the address field under it when
// chosen. `custom`: the field's value, '' while Default is chosen; `error`: it does not read — the danger ring,
// and the diagnostics' message (url.schemeUnsupported) in the field's message line, empty otherwise.
function ProbeAddressChoices({ custom = '', error = false }) {
  const chosen = custom ? 'custom' : 'default';
  const description = { default: <ProbeAddressValue /> };
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {Object.entries(PROBE_ADDRESS.choices).map(([id, label]) => (
        <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <ChoiceRow label={label} description={description[id]} selected={id === chosen} />
          {id === chosen && id === 'custom' && (
            <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>
              <Field type="config" state={error ? 'error' : 'filled'} value={custom} placeholder={PROBE_ADDRESS.placeholder} message={error ? PROBE_ADDRESS.invalid : ''} />
            </div>
          )}
        </div>
      ))}
    </div>
  );
}

const ProbeAddressFooter = ({ error = false }) => <BtnSecondary label={PROBE_ADDRESS.save} state={error ? 'disabled' : 'calm'} block />;

// The setting's F6 sheet, without × on the phone.
function ProbeAddressSheet(props) {
  return (
    <Sheet title={PROBE_ADDRESS.label} icon={PROBE_ADDRESS.icon} close={false} maxHeight={PHONE_SHEET_MAX} footer={<ProbeAddressFooter {...props} />}>
      <ProbeAddressChoices {...props} />
    </Sheet>
  );
}

// The setting's F12 drawer on the desktop.
function ProbeAddressDrawer(props) {
  return (
    <RightDrawer title={PROBE_ADDRESS.label} footer={<ProbeAddressFooter {...props} />}>
      <ProbeAddressChoices {...props} />
    </RightDrawer>
  );
}

Object.assign(window, {
  TLS_FINGERPRINTS,
  tlsFingerprintsFor,
  FROM_SERVER,
  FingerprintDesktopRow,
  FingerprintRow,
  FingerprintChoices,
  FingerprintSheet,
  PROBE_ADDRESS,
  PROBE_SAMPLES,
  ProbeAddressDesktopRow,
  ProbeAddressRow,
  ProbeAddressChoices,
  ProbeAddressSheet,
  ProbeAddressDrawer,
});
