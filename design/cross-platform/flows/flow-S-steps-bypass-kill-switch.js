// Area: servers | S-36 · The question before an update goes round the kill switch: flow S's step, and the frames of flows S, L and
// A that show it. The strings are the design's documentation.

XP.flows.S.steps.push(
  { n: '36', name: 'Update while the kill switch holds: one question', rule: 'K3 «The question before an update goes round the kill switch», #1355. Windows, the kill switch on, no VPN. A press on Update (SP54, LS33), on Update all (SP55, LS34) or on Add (AS37, over http AS38) asks in the F13 dialog whether to do it round the kill switch; the verb is the press\'s own word, Cancel leaves everything as it was, and where there is a server to connect to the body says so. Home, with a subscription that has no servers, keeps the reason and its one button, Update, which asks the same (SS67, LS35, SP56).' },
);

const BYPASS_FRAMES = {
  SP54: 'Update of one, the group\'s Refresh pressed — the question names it and the host. Cancel in focus',
  SP55: 'Update all — one question for all of them',
  SP56: 'One of several with no servers — the reason and Update, which asks SP54\'s question',
  SS67: 'A subscription with no servers — the reason and Update, which asks',
  LS33: 'List, Update of the open provider',
  LS34: 'List, Update all under Auto',
  LS35: 'List, a subscription with no servers — the reason and Update',
  AS37: 'Add pressed — the question over the drawer, which keeps the link; Add goes on to step 3 (AS5), Cancel back to step 2.2 (AS3)',
  AS38: 'An http link — without the VPN or encryption',
};
const bypassRow = (name, w, h, ids) => ({ name: `${name}, round the kill switch`, size: `${w} × ${h}`, note: 'K3 «The question before an update goes round the kill switch», #1355: flow S step 36.', w: `${w}px`, h: `${h}px`, r: '16px', frames: ids.map((id) => ({ id, label: BYPASS_FRAMES[id] })) });

XP.flows.S.rows.push(
  bypassRow('Desktop · advanced — Update', 1180, 730, ['SP54', 'SP55', 'SP56']),
  bypassRow('Desktop · simple — Update', 744, 730, ['SS67']),
);
XP.flows.L.rows.push(bypassRow('Home with Play · desktop Standard, Update', 744, 730, ['LS33', 'LS34', 'LS35']));
XP.flows.A.rows.push(bypassRow('Desktop · simple — Add', 744, 730, ['AS37', 'AS38']));
