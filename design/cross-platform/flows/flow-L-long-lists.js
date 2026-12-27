// Area: servers | L-9, S-36 · A long list scrolled: Back to top in the List and the Table styles, the table's provider holding at the
// top, the tree's open provider folded: the steps, and the frames of flows L and S that show them. The strings are the
// design's documentation.

const LONG_LIST_FRAMES = {
  LM70: 'A — Back to top over the bar, centred: the list has gone up by more than its height; a tap takes it to the provider\'s head',
  LM71: 'B — the same action at the end of the countries strip, which stands over the list; nothing is covered',
  LM72: 'A on 360 × 640 — the same place over the bar',
  LM73: 'A at 300 — Play floats at the right, Back to top is in the centre; neither covers the other',
  LM74: 'A on a phone on its side — nothing holds over the list, the button is over the bar as upright',
  LM75: 'A at 320, text size 1.5 — the button does not grow with the text',
  LB10: 'A on the tablet in portrait — centred on the servers\' column, 24 over the bar',
  LS30: 'A — Back to top at the foot of the servers, in the empty room between the names and the pings; Germany is in view and marked in the tree',
  LS31: 'B — the arrow left of the provider\'s ⋮, in the head that stands over the list',
  LS32: 'The open provider folded by a press on it, the pointer still there: its countries are gone from the tree, its servers stand at the right as they stood; one more press brings them back',
  SP50: 'StreamGuard VPN\'s servers scrolled: its header holds under the columns\' names and folds, updates and pings from there. A — Back to top over the foot of the table',
  SP51: 'B — Back to top in the columns\' heads, over the rows\' actions',
  SP52: 'The next provider\'s header pushes the held one out',
  SP53: 'Folded from the held header: StreamGuard VPN stays on its line under the pointer, and PrivacyLink comes up under it',
};
const LONG_LIST_STATUS = { LM71: 'proposal #1234', LS31: 'proposal #1234', SP51: 'proposal #1234', LS32: 'approved 2026-12-27 #1236', SP52: 'approved 2026-12-27 #1235', SP53: 'approved 2026-12-27 #1235' };
const longListRow = (name, w, h, r, ids) => ({
  name,
  size: `${w} × ${h}`,
  note: 'K42 «Back to top», K12 «The head holds while its servers scroll».',
  w: `${w}px`,
  h: `${h}px`,
  r,
  frames: ids.map((id) => ({ id, label: LONG_LIST_FRAMES[id], status: LONG_LIST_STATUS[id] || 'approved 2026-12-27 #1234' })),
});

XP.flows.L.steps.push(
  { n: '9', name: 'A long list', rule: 'K42 «Back to top», A approved 2026-12-27, #1234. Once the list has gone up by more than its own visible height, a round button takes it back to its top: A over the list\'s foot, centred, 16 over the bar or the panel\'s edge (LM70, LM72–LM75, LB10, LS30), or B in the head that stands over the list (LM71, LS31). In the desktop\'s tree a press on the open provider folds its countries, and the next brings them back (LS32).' },
);
XP.flows.S.steps.push(
  { n: '36', name: 'Advanced: a long table', rule: 'K12 «The head holds while its servers scroll», approved 2026-12-27, #1235. The header of the provider whose servers are in view holds under the columns\' names (SP50), is pushed out by the next (SP52) and folds in place (SP53). Back to top is K42\'s: A over the foot of the table (SP50), or B in the columns\' heads (SP51).' },
);

XP.flows.L.rows.push(
  longListRow('Home with Play · phone 360, a long list', 360, 780, '24px', ['LM70', 'LM71']),
  longListRow('Home with Play · small phones, a long list', 360, 640, '24px', ['LM72', 'LM75']),
  longListRow('Home with Play · narrow phone, a long list', 300, 640, '24px', ['LM73']),
  longListRow('Home with Play · phone on its side, a long list', 780, 360, '24px', ['LM74']),
  longListRow('Home with Play · desktop Standard, a long list', 744, 730, '16px', ['LS30', 'LS31', 'LS32']),
  longListRow('Home with Play · Tablet, portrait, a long list', 800, 1280, '16px', ['LB10']),
);
XP.flows.S.rows.push(longListRow('Desktop · advanced — a long table', 1180, 730, '16px', ['SP50', 'SP51', 'SP52', 'SP53']));
