// SS17, SS18, SM24–SM26 · Send to TV from a config's options (K38, B-0559), in flow S. The device link's other
// frames are in screens/A-*-send-to-tv.jsx and screens/D-*-receive-from-tv.jsx.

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
