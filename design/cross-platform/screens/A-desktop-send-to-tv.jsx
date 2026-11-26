// Area: link | AS21–AS26, AP16 · Send to TV on the desktop (K38, B-0473), a step of the add-config drawer in simple and advanced:
// the address and the code, a wrong or expired code, a TV not reached, the configs to send, sent. The TV's end is
// TV18–TV22 (K34).

// The home under the container has servers: what goes to the TV is a config this device already holds.
const sendSimple = (props) => <SimpleServerHome drawer={<SendToTv {...props} />} />;

Object.assign(XP.screens, {
  AS21: () => sendSimple({ step: 'form', form: { focus: 'code' } }),
  AS22: () => sendSimple({ step: 'form', form: { code: 'K7Q-M2B', codeError: LINK_ERROR.wrongCode } }),
  AS23: () => sendSimple({ step: 'choose', selected: 'glitch', send: 'loading' }),
  AS24: () => sendSimple({ step: 'sent' }),
  AS25: () => sendSimple({ step: 'form', form: { address: '192.168.0.24:41873', addressError: LINK_ERROR.unreached, notes: [LINK_NOTES.network] } }),
  AS26: () => sendSimple({ step: 'form', form: { codeError: LINK_ERROR.expired } }),

  AP16: () => <AdvancedServerHome groups={TABLE_GROUPS} drawer={<SendToTv step="choose" selected="router" />} />,
});
