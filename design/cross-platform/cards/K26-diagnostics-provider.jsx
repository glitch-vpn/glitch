// Area: link | K26 · Diagnostics, step 1: the provider as K10's choice rows, the check addresses — a section with no card, an
// overline with a disclosure over F2 config fields that wrap — and Run. Its rules: K26-diagnostics-provider.rules.md.

// ── K26: step 1, the provider and the check addresses ──

// K10's providers, My own included, the last of them one with more servers than a run checks and no data limit, so its
// one fact is the count and the count says how many of them the run checks.
const LARGE_PROVIDER = { name: 'Open Nodes', count: '4200 servers, 50 to check' };
const DIAGNOSTICS_PROVIDERS = [...PROVIDERS.slice(0, 3), LARGE_PROVIDER];

// The caption by the provider's size and facts: at the limit of a run, over it, and over it with a data limit.
const PROVIDER_SIZES = [
  { name: 'Northline', count: '50 servers' },
  LARGE_PROVIDER,
  { name: 'Meridian', count: '4200 servers', used: 12, limit: 100 },
];

// One provider is picked: K10's choice rows, LIST_GAP apart — 8 on the phone, none in the drawer.
function DiagnosticsProviderList({ providers = DIAGNOSTICS_PROVIDERS, selected = 'Example VPN' }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
      {providers.map((p) => (
        <ProviderRow key={p.name} {...p} choice selected={p.name === selected} />
      ))}
    </div>
  );
}

// One address: the F2 config field, wrapping at the URL's tokens and growing by 20 lines, with its message
// line, and the icon-btn that removes it on the field's first line (RemovableField). Desktop: delete_forever,
// always. Phone (`compact`): the field takes the sheet's whole 358; only the list's Edit mode (`editing`)
// shows ×, the field narrowing to 318 while it lasts. `removable` false: the TV's row, which has no remove button —
// an address emptied in the typing overlay (K34) leaves the list.
function CheckAddressRow({ url, state = 'default', message, compact = false, editing = false, removable = true }) {
  const remove = !removable ? null : !compact ? 'delete_forever' : editing ? 'close' : null;
  return (
    <RemovableField remove={remove}>
      <Field type="config" state={state} value={url} message={message} />
    </RemovableField>
  );
}

// «Check addresses», a section with no card: a 32 line with the overline and, at its right, the disclosure
// glyph in its 32 slot — ⌄ collapsed (the default), ⌃ expanded. Expanded, 12 under the line, the addresses
// 4 apart (each field's reserved message line keeps them 24 apart) and «Add address», the F1 link with its
// icon. On the phone (`compact`) the expanded line carries the Edit button (ListEditButton) before ⌃, and `editing` draws
// the mode, «Done» on the line and × on every address. `invalid` is an address that does not read, with its
// error in the field's message line.
function CheckAddressesSection({ expanded = false, compact = false, editing = false, removable = true, addresses = CHECK_ADDRESSES, invalid }) {
  return (
    <section data-section="Check addresses" style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8, minWidth: 0 }}>
        <SectionOverline style={{ flex: 1, minWidth: 0 }}>Check addresses</SectionOverline>
        {compact && expanded && <ListEditButton editing={editing} />}
        <SettingsChevron kind={expanded ? 'expanded' : 'collapsed'} />
      </div>
      {expanded && (
        <>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
            {addresses.map((url) => (
              <CheckAddressRow key={url} url={url} compact={compact} editing={editing} removable={removable} />
            ))}
            {invalid && <CheckAddressRow url={invalid.url} state="error" message={invalid.message} compact={compact} editing={editing} removable={removable} />}
          </div>
          <BtnLink label="Add address" icon="add" />
        </>
      )}
    </section>
  );
}

// An address that does not read: its error in the field's own message line (url.schemeUnsupported).
const INVALID_CHECK_ADDRESS = { url: 'htps://example.com/ping', message: 'Only http and https addresses are supported' };

// Edit mode on the phone, a moment after × on Microsoft's address: the row is gone, the toast offers Undo.
const REMOVED_CHECK_ADDRESS = CHECK_ADDRESSES[2];
const CHECK_ADDRESSES_AFTER_REMOVAL = CHECK_ADDRESSES.filter((url) => url !== REMOVED_CHECK_ADDRESS);
const ADDRESS_REMOVED = 'Address removed';

// Step 1: the providers and, 24 under them, the addresses' section; «Run» is the footer. addresses:
// collapsed | expanded | editing (the phone's Edit mode, a row just removed).
function DiagnosticsProviderStep({ selected = 'Example VPN', addresses = 'collapsed', compact = false }) {
  const editing = addresses === 'editing';
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24, minWidth: 0 }}>
      <DiagnosticsProviderList selected={selected} />
      <CheckAddressesSection
        expanded={addresses !== 'collapsed'}
        compact={compact}
        editing={editing}
        addresses={editing ? CHECK_ADDRESSES_AFTER_REMOVAL : CHECK_ADDRESSES}
      />
    </div>
  );
}

XP.specs.K26 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`step 1 · drawer body ${DRAWER_INNER} · Example VPN selected, the addresses collapsed`}>
        {desktopSupportStage(DRAWER_INNER + 32, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <StepSegments step={1} steps={DIAGNOSTICS_STEPS} />
            <DiagnosticsProviderStep />
            <BtnPrimary label="Run" icon="play_arrow" block style={FULL_PRIMARY} />
          </div>
        ))}
      </Specimen>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
        <Specimen caption={`Check addresses · open · drawer ${DRAWER_INNER}`}>
          {desktopSupportStage(DRAWER_INNER + 32, <CheckAddressesSection expanded />)}
        </Specimen>
        <Specimen caption={`Check addresses · collapsed · sheet ${SHEET_INNER}`}>
          {supportStage(SHEET_INNER + 32, <CheckAddressesSection compact />)}
        </Specimen>
      </div>
      <Specimen caption={`the caption · drawer ${DRAWER_INNER} · 50 servers; 4200, no data limit; 4200 with a data limit`}>
        {desktopSupportStage(DRAWER_INNER + 32, <DiagnosticsProviderList providers={PROVIDER_SIZES} selected={LARGE_PROVIDER.name} />)}
      </Specimen>
      <Specimen caption={`Check addresses · open · sheet ${SHEET_INNER} · an address with an error`}>
        {supportStage(SHEET_INNER + 32, <CheckAddressesSection expanded compact invalid={INVALID_CHECK_ADDRESS} />)}
      </Specimen>
      <Specimen caption={`Check addresses · editing · sheet ${SHEET_INNER} · the Microsoft address just removed, a toast`}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'center' }}>
          <UndoToast title={ADDRESS_REMOVED} width={MOBILE_TOAST_WIDTH} />
          {supportStage(SHEET_INNER + 32, <CheckAddressesSection expanded compact editing addresses={CHECK_ADDRESSES_AFTER_REMOVAL} invalid={INVALID_CHECK_ADDRESS} />)}
        </div>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K26-diagnostics-provider.rules.md')} />
  </Spec>
);

Object.assign(window, {
  DIAGNOSTICS_PROVIDERS,
  DiagnosticsProviderList,
  CheckAddressRow,
  CheckAddressesSection,
  INVALID_CHECK_ADDRESS,
  ADDRESS_REMOVED,
  DiagnosticsProviderStep,
});
