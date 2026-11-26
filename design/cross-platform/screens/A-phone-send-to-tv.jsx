// Area: link | AM24–AM34 · Send to TV on the phone (K38, B-0473), a step of the add-config sheet: the address and the code, the
// camera turned down, the configs to send, a TV with no name, sent; and a TV's QR read in the one «Scan QR code»
// sheet (F20) — connecting and its failures (AM33, AM27, AM28), the sheet itself with flow A's scanner (AM8). The
// TV's end is TV18–TV22 (K34).

const sendPhone = (props, state = 'disconnected') => <MobileServerHome state={state} sheet={<SendToTv container="sheet" {...props} />} />;
// The «Scan QR code» sheet after it read a TV's code, over the home it was opened from by the top bar's QR.
const scanPhone = (inCamera) => <MobileServerHome sheet={<QrScanSheet>{inCamera}</QrScanSheet>} />;

Object.assign(XP.screens, {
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
