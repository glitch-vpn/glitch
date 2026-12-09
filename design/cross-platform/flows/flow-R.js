// Area: settings | Cross-platform app — flow R, the app's own traffic («The app's own traffic», B-0460): the step
// rules, the frame labels and the rows of frames the views draw for it. The views read it from XP.flows;
// the strings are the design's documentation.

const ownTrafficSteps = [
  { n: '1', name: 'The row', rule: 'K50, RM1, RS1, RP1, TV148. «Download updates» became «App\'s own traffic» and stands at both depths: on the phone, last in CONNECTION; on desktop simple, in its own block under the connection mode; in advanced, last in the connection block; on TV, last in Connection. The value is the second line, and on desktop and TV the description is a third.' },
  { n: '2', name: 'Choosing the path', rule: 'K50, RM2, RM3, RS2, RP1, TV149, TV150. Standard and TV offer Direct and Through a server; Advanced adds Through my proxy. The choice applies at once. Under the chosen server, one exception line: the user\'s DNS looks up that server\'s own name. On TV the pools stay in place, with no single servers.' },
  { n: '3', name: 'The path does not answer', rule: 'K50, RM4, RS3, TV151. The app\'s own traffic waits, and does not fall back to Direct; an F8 warning toast with Settings, once per episode, and not when there is no network. On TV the focus is on Settings at once, until OK or Back.' },
  { n: '4', name: 'The row in focus', rule: 'K50, RM5, RS4, TV148. Settings opens the settings on that row and moves the focus to it: the ring the pages draw for keyboard and D-pad focus, F19 focus, on the phone and the desktop as on TV, where the remote\'s focus is on the row. One way to point at a row on every page, and the moved focus reaches a screen reader too (the person, 2026-12-09, q166, B-0186). On the phone the ring shows though the last input was a touch, and leaves with the next touch or scroll. Rejected: F19 found, accent-bg-blue for 2 s and then fading (a second way to point at a row).' },
];

const ownTrafficLabels = {
  RM1: 'Settings, Advanced — App\'s own traffic last in CONNECTION',
  RM2: 'Sheet, Standard — Through a server, the exception under the server',
  RM3: 'Sheet, Advanced — three options, Through a server',
  RM4: 'A toast over Home — the server for the app\'s own traffic does not answer, Settings',
  RM5: 'After Settings in the toast — Settings on CONNECTION, the focus on the row (F19 focus)',
  RS1: 'Settings › Connection, simple — the row in its own block under the mode',
  RS2: 'Drawer, Standard — Through a server, the exception under the server',
  RS3: 'A toast over Home — it does not answer, Settings',
  RS4: 'After Settings in the toast — Settings › Connection, the focus on the row',
  RP1: 'Settings › Connection, advanced — the row last, and its drawer, three options',
  TV148: 'TV — Settings › Connection, the row last, the D-pad on it; Settings in the toast leads here too',
  TV149: 'TV — the choice in place: Direct and Through a server with a pool, the exception under the options',
  TV150: 'TV — OK on Through a server: the pools stay in place, Example VPN Auto in force',
  TV151: 'TV — a toast over Home, the D-pad on Settings at once',
};

// RM5 and RS4 moved from F19 found to the focus ring by the person's q166, recorded on B-0186.
const OWN_TRAFFIC_REDRAWN = ['RM5', 'RS4'];
const ownTrafficFrame = (id) => ({ id, label: ownTrafficLabels[id], status: OWN_TRAFFIC_REDRAWN.includes(id) ? 'approved 2026-12-09 B-0186' : 'approved 2026-12-05 B-0460' });

XP.flows.R = {
  id: 'R',
  name: 'The app\'s own traffic',
  short: 'One path setting for subscriptions, routing profiles, geo files, the release check, and the names of resolvers and servers: a row at both depths, a choice with the one exception open, a toast when the path does not answer, and the row in focus — phone, desktop, TV.',
  note: 'B-0460: the person\'s decisions of 2026-12-05 (q108–q112); the drawing approved 2026-12-05 (q115, q116). The decisions and what was rejected are in the K50 rules. It replaces the K15 «Download updates» frames (NM17–NM22, NP15–NP17).',
  steps: ownTrafficSteps,
  rows: [
    { name: 'Phone', size: '390 × 844', note: 'K50, K15.', w: '390px', h: '844px', r: '24px', frames: ['RM1', 'RM2', 'RM3', 'RM4', 'RM5'].map(ownTrafficFrame) },
    { name: 'Desktop · simple', size: '744 × 730', note: 'K50, K13.', w: '744px', h: '730px', r: '16px', frames: ['RS1', 'RS2', 'RS3', 'RS4'].map(ownTrafficFrame) },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'K50, K15.', w: '1180px', h: '730px', r: '16px', frames: ['RP1'].map(ownTrafficFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K50, K35.', w: '960px', h: '540px', r: '16px', frames: ['TV148', 'TV149', 'TV150', 'TV151'].map(ownTrafficFrame) },
  ],
};
