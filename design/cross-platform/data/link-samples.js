// Area: link | K38 · The device link's samples: the TV at the other end, named or not, and the form before anything is typed.

// The TV of the samples: the address and the code are K34's TV_LINK, the name is the one the TV gives itself.
const LINKED_TV = { name: 'Mi TV Stick', host: '192.168.1.24', address: '192.168.1.24:41873', code: 'K7Q-M2X' };
// A TV that sends no name, or one that is empty once cleaned: every line that names the TV says «TV» in the name's
// place — «To TV», «From TV», «Receiving from TV», «Sent to TV» — and the host stands under it as for any TV, so the
// address reads once, in its own role, and is never cut.
const NAMELESS_TV = { ...LINKED_TV, name: '' };

// Nothing typed yet: the focus in Address, Connect disabled until both fields hold a value.
const EMPTY_FORM = { address: '', code: '', focus: 'address' };

Object.assign(window, {
  LINKED_TV,
  NAMELESS_TV,
  EMPTY_FORM,
});
