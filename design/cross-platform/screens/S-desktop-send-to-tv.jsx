// Area: servers | SS17, SS18 · Send to TV from a config's options on the desktop (K38, B-0559), in flow S. «Send to TV» in a
// subscription's options (AS11) or a server's of the user's own (SS16) opens Send to TV a step deeper in the same
// drawer, with ← back to the list it was opened from, as Share does (SS5); in advanced the table's ⋮ opens it in a
// drawer without ←, as SP3. The config stands at the top, chosen: the form, then «To <TV>» with Send enabled, then
// sent as AS24. The device link's other frames are in screens/A-*-send-to-tv.jsx and screens/D-*-receive-from-tv.jsx.

const fromOptionsSimple = (props) => <SimpleServerHome drawer={<SendToTv chosen={CHOSEN_SUBSCRIPTION} {...props} />} />;

Object.assign(XP.screens, {
  SS17: () => fromOptionsSimple({ step: 'form', form: { focus: 'code' } }),
  SS18: () => fromOptionsSimple({ step: 'choose' }),
});
