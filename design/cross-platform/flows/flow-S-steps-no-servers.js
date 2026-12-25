// Area: servers | S-34 · Every Home while a subscription is in and has no servers, as proposed: flow S's step, and the frames of flows S, L, B, T
// and O that show it. The strings are the design's documentation.

XP.flows.S.steps.push(
  { n: '34', name: 'Home, a subscription with no servers', rule: 'K3 «A subscription with no servers». What was added is never hidden behind «Add your VPN subscription»: Home says why there are no servers and the one step, and shows the subscription itself, when it was last tried and when the app tries next, with Details and Delete behind its ⋮. Button: the subscription stands where the select-server button will (SM79, SS57); List, the tablet and the TV: its head, with the state in the list\'s place (LM44, LS22, TB52, TV191); the table: its group (SP37). The app tries by itself when the network comes back, when it returns to the screen, and on the schedule; it looks the same as a press on Update (SM80, LM45, TV192), and once the servers are in, Home is the usual one with one toast (SM81). The provider\'s own words stand in the line\'s place (SM82, SS59, TV193). The kill switch: Allow lets this one download past it (SS58, LS23, SP38), and any other Update it holds offers the same in a toast (SP39). With other providers in, Home is as usual and the state stands where this one is opened (SM86). SM85 is the other answer, everything in one card.' },
);

const HOME_NO_SERVERS = {
  SM79: 'No internet — why, and Update; the subscription stands in the select-server button\'s place, its last try and ⋮',
  SM80: 'The app tries by itself — the network is back, or the app is on the screen again; the same as a press on Update, and nothing moves',
  SM81: 'The servers are in: Home with a server to connect, and one toast',
  SM82: 'Too many devices — the provider\'s words, Account and Update; the mascot gives the room the words need',
  SM83: 'The subscription\'s ⋮ — Details and Delete',
  SM84: 'Text size 2.0, German — the mascot leaves, the words and Update come first, the subscription under them on a scroll',
  SM85: 'The other answer — one card with the name, why, Delete and Update; not recommended',
  SM86: 'One of several providers: Home is as usual, and the provider opened in the choice says why in its list\'s place',
  SS57: 'The provider\'s address does not open — the host and why under the title',
  SS58: 'The kill switch holds the download — Allow lets this one out, to the host named; its line under the status is not said twice',
  SS59: 'Too many devices — the provider\'s words, Account and Update',
  SP37: 'The table — the subscription\'s group with its last try, Refresh and ⋮, and why under it',
  SP38: 'The table, one of several — the group\'s line says that the kill switch holds the download, Allow at its end',
  SP39: 'Update of a subscription that has servers, the kill switch on — the same words and Allow in a toast',
  LM44: 'List: the head names the subscription, the last try where the facts stand; Play at 0.4',
  LM45: 'List, the app tries by itself',
  LM46: 'List, text size 2.0, German — the last try goes from the head, and Play leaves: it would float over Update with nothing to connect',
  LS22: 'List on the desktop — the head and the state, with no tree of one branch',
  LS23: 'List on the desktop, the kill switch holds the download — the same words and Allow',
  TB52: 'The address does not open — the shelf with its one tile, the head with ⋮, the state in the list\'s place',
  TV191: 'A subscription with no servers — D-pad: focus on Update (OK — TV192); ← Delete (OK — F13, Cancel in focus); ↑ the shelf: its tile, and + adds another; ← from Delete — the navigation; Back — the Exit dialog',
  TV192: 'The app tries by itself, or Update was pressed — focus stays on the button; the servers in, the list takes the place and focus goes to Connect',
  TV193: 'Too many devices — the provider\'s words and its support address in text. D-pad: as TV191',
  OM26: 'First run, the subscription is in with no servers — why in its row, and Update; Next goes on, and Home says the same',
  OS4: 'First run on the desktop, the same',
  TV194: 'First run: the row says why, with Delete and Update. D-pad: focus on Update (OK — fetches again; servers in, on to TV84); ← Delete; ↓ Other ways; ↑ Skip, to Home (TV191); another sent from the phone — TV176; Back leaves Glitch, and the next launch opens here',
};
const KILL_SWITCH_HOMES = ['SS58', 'LS23', 'SP38', 'SP39'];
const homeFrame = (id) => ({ id, label: HOME_NO_SERVERS[id], status: id === 'SM85' ? 'proposal' : `approved 2026-12-24 #${KILL_SWITCH_HOMES.includes(id) ? 1059 : 1060}` });
const row = (name, w, h, r, ids) => ({ name, size: `${w} × ${h}`, note: 'K3 «A subscription with no servers», approved 2026-12-24, #1060: flow S step 34.', w: `${w}px`, h: `${h}px`, r, frames: ids.map(homeFrame) });

XP.flows.S.rows.push(
  row('Mobile — a subscription with no servers', 390, 844, '0px', ['SM79', 'SM80', 'SM81', 'SM82', 'SM83', 'SM86', 'SM85']),
  row('Mobile 320, large text — a subscription with no servers', 320, 640, '24px', ['SM84']),
  row('Desktop · simple — a subscription with no servers', 744, 730, '16px', ['SS57', 'SS58', 'SS59']),
  row('Desktop · advanced — a subscription with no servers', 1180, 730, '16px', ['SP37', 'SP38', 'SP39']),
);
XP.flows.L.rows.push(
  row('Home with Play · phone, a subscription with no servers', 390, 844, '24px', ['LM44', 'LM45']),
  row('Home with Play · phone 320, large text, a subscription with no servers', 320, 640, '24px', ['LM46']),
  row('Home with Play · desktop Standard, a subscription with no servers', 744, 730, '16px', ['LS22', 'LS23']),
);
XP.flows.B.rows.push(row('Tablet · Home, a subscription with no servers', 1280, 800, '16px', ['TB52']));
XP.flows.T.rows.push(row('Android TV · Home, a subscription with no servers', 960, 540, '0px', ['TV191', 'TV192', 'TV193']));
XP.flows.O.rows.push(
  row('First run · phone, a subscription with no servers', 390, 844, '24px', ['OM26']),
  row('First run · desktop, a subscription with no servers', 744, 730, '16px', ['OS4']),
  row('First run · Android TV, a subscription with no servers', 960, 540, '16px', ['TV194']),
);
