// Cross-platform app — the phone's and the desktop's end of the device link (K38, B-0473). Send to TV is a step of
// the add-config container (flow A: AS21–AS26, AP16, AM24–AM29); Receive from TV opens from Settings › About (flow D:
// DS6–DS8, DP4, DM6–DM9). The TV's end is TV18–TV22, TV29, TV30, TV33 (K34). A TV's QR is read in the one «Scan QR
// code» sheet (F20): its connecting and its failures are here too (AM33, AM27, AM28), the sheet itself with flow A's
// scanner (AM8).

// ── Send to TV ──

// The home under the container has servers: what goes to the TV is a config this device already holds.
const sendSimple = (props) => <SimpleServerHome drawer={<SendToTv {...props} />} />;
const sendPhone = (props, state = 'disconnected') => <MobileServerHome state={state} sheet={<SendToTv container="sheet" {...props} />} />;
// The «Scan QR code» sheet after it read a TV's code, over the home it was opened from by the top bar's QR.
const scanPhone = (inCamera) => <MobileServerHome sheet={<QrScanSheet>{inCamera}</QrScanSheet>} />;
// Nothing typed yet: the focus in Address, Connect disabled until both fields hold a value.
const EMPTY_FORM = { address: '', code: '', focus: 'address' };

Object.assign(XP.screens, {
  AS21: () => sendSimple({ step: 'form', form: { focus: 'code' } }),
  AS22: () => sendSimple({ step: 'form', form: { code: 'K7Q-M2B', codeError: LINK_ERROR.wrongCode } }),
  AS23: () => sendSimple({ step: 'choose', selected: 'glitch', send: 'loading' }),
  AS24: () => sendSimple({ step: 'sent' }),
  AS25: () => sendSimple({ step: 'form', form: { address: '192.168.0.24:41873', addressError: LINK_ERROR.unreached, notes: [LINK_NOTES.network] } }),
  AS26: () => sendSimple({ step: 'form', form: { codeError: LINK_ERROR.expired } }),

  AP16: () => <AdvancedServerHome groups={TABLE_GROUPS} drawer={<SendToTv step="choose" selected="router" />} />,

  AM24: () => sendPhone({ step: 'form', form: EMPTY_FORM, connect: 'disabled' }),
  // «Scan QR code» on AM24 opened the sheet a step deeper; with the camera off, ← goes back to the fields.
  AM34: () => <MobileServerHome sheet={<QrScanSheet back camera="denied" />} />,
  AM25: () => sendPhone({ step: 'choose', selected: 'router' }),
  AM31: () => sendPhone({ step: 'choose', selected: 'router', tv: NAMELESS_TV }),
  AM26: () => sendPhone({ step: 'sent', what: 'Home router' }),
  AM33: () => scanPhone(<LinkConnecting />),
  AM27: () => scanPhone(<LinkFailure kind="expired" />),
  AM28: () => scanPhone(<LinkFailure kind="unreached" />),
  AM29: () => sendPhone({ step: 'form', form: { code: 'K7Q-M2B', codeError: LINK_ERROR.wrongCode } }),
});

// ── Send to TV from a config's options (B-0559) ──

// «Send to TV» in a subscription's options (AS11, AP9, AM13) or a server's of the user's own (SS16, SP13, SM23) opens
// Send to TV a step deeper in the same container, with ← back to the list it was opened from, as Share does (SS5,
// SM5); in advanced the table's ⋮ opens it in a drawer without ←, as SP3. The config stands at the top, chosen: the
// form, then «To <TV>» with Send enabled, then sent as AS24, AM26.
const fromOptionsSimple = (props) => <SimpleServerHome drawer={<SendToTv chosen={CHOSEN_SUBSCRIPTION} {...props} />} />;
const fromOptionsPhone = (props, home = {}) => <MobileServerHome {...home} sheet={<SendToTv container="sheet" {...props} />} />;
const OWN_HOME = { subscription: false };

Object.assign(XP.screens, {
  SS17: () => fromOptionsSimple({ step: 'form', form: { focus: 'code' } }),
  SS18: () => fromOptionsSimple({ step: 'choose' }),

  SM24: () => fromOptionsPhone({ step: 'form', chosen: CHOSEN_OWN, form: EMPTY_FORM, connect: 'disabled' }, OWN_HOME),
  SM25: () => fromOptionsPhone({ step: 'choose', chosen: CHOSEN_OWN }, OWN_HOME),
  SM26: () => fromOptionsPhone({ step: 'form', chosen: CHOSEN_SUBSCRIPTION, form: EMPTY_FORM, connect: 'disabled' }),
});

// ── Receive from TV ──

function DesktopReceive({ advanced = false, ...receive }) {
  return (
    <SettingsWindow advanced={advanced} tab="about" drawer={<ReceiveFromTv {...receive} />}>
      <AboutPage />
    </SettingsWindow>
  );
}

const PhoneReceive = (receive) => <MobileSettings {...ABOUT_CUT} sheet={<ReceiveFromTv container="sheet" {...receive} />} />;

Object.assign(XP.screens, {
  DS6: () => <DesktopReceive step="form" form={{ focus: 'code' }} />,
  DS7: () => <DesktopReceive step="report" />,
  DS8: () => <DesktopReceive step="connections" />,

  DP4: () => <DesktopReceive advanced step="logs" />,

  DM6: () => <PhoneReceive step="form" form={EMPTY_FORM} connect="disabled" />,
  DM7: () => <PhoneReceive step="receiving" />,
  DM11: () => <PhoneReceive step="receiving" tv={NAMELESS_TV} />,
  DM8: () => <PhoneReceive step="report" />,
  DM9: () => <PhoneReceive step="logs" />,
});
