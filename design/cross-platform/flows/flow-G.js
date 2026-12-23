// Area: settings | Cross-platform app — flow G, Start automatically («Autostart», B-0672): the step rules, the frame labels
// and the rows of frames the views draw for it. The views read it from XP.flows; the strings are the design's
// documentation.

const autostartSteps = [
  { n: '1', name: 'The switch', rule: 'K51, GM1, GB1, TV158. «Start automatically» is its own F19 block in CONNECTION, between the mode block and the connection block, at both depths; off by default. The description is one line, the same on every device — a start by the system: the app starts when the device turns on (on Windows, at sign-in, K49); an update inside the app counts as that start (q127). On TV it is a plain list row, the second after Connect on launch, and OK toggles it in place. Above it, in the same block, is Connect on launch (B-0474), off, with no permissions. Start automatically alone: a start by the system brings the tunnel back if it was up. Connect on launch alone: it connects when the user opened the app. Both: they connect on every start, even if the VPN was off. Exceptions: no server is chosen, or the user disconnected in this session.' },
  { n: '2', name: 'What it needs', rule: 'K51, K45, GM2, GM3, GB1, TV159. Only while it is on: VPN access under it, the one permission with no row elsewhere — every device. On the phone a missing notification permission also appears under the switch (GM8). Battery usage and Xiaomi Autostart lead Connection, joined on the tablet by VPN status (K45, OM18, OB5); while Start automatically is on, a head row whose state keeps the system from starting the tunnel turns warning-fg (B-0151, q160). The states are read from the system every time the app is opened again. Granted is a fact in muted-fg, not a target. Missing, or not readable — warning-fg and ↗: the row leads to where it is granted (for VPN access the disclosure of Connect, unchanged — OM6, OB3, TV129 — then Android\'s dialog, then back to Settings with the row reading Allowed, approved 2026-12-22 #898; for the rest the app\'s battery or notification page, MIUI\'s list «Background autostart»).' },
  { n: '3', name: 'The update window', rule: 'K51, K47, GM4, GM5, TV160, TV161. On the Install step, with the tunnel up, a line above the buttons: on, and everything granted — the K47 line «reconnects by itself»; otherwise «Open the app to reconnect» and a way to the setting: on the phone and the tablet an F1 link with its name, on TV the path as a code-s line. With no tunnel, when both are on and everything is granted — «The VPN connects by itself after the install.» (GM7); otherwise, with no tunnel, there is no line, as in K47.' },
  { n: '4', name: 'The setting found', rule: 'K51, GM6. The link from the window opens Settings on CONNECTION: the switch\'s row is F19 found, accent-bg-blue for 2 s, then it fades (as K50). Leaving the section ends the highlight.' },
];

const autostartLabels = {
  GM1: 'Settings, Standard — its own block under the mode: Connect on launch and Start automatically, both off',
  GM2: 'Both on, all granted — the head of CONNECTION muted, VPN access under Start automatically',
  GM3: 'On, Xiaomi — at the head battery Optimized and MIUI\'s Autostart unreadable: warning-fg and ↗; VPN access under the switch',
  GM4: 'The update window, Install, the tunnel up — on and everything granted: it reconnects by itself (the K47 line)',
  GM5: 'The update window, Install — off, or something missing: Open the app to reconnect, and the Start automatically link',
  GM7: 'The update window, Install, the tunnel not up — both on and everything granted: it connects after the install',
  GM8: 'After the update link with notifications denied — VPN status warns below Start automatically',
  GM6: 'After the link — Settings on CONNECTION, the switch\'s row found (F19 found)',
  GB1: 'Tablet — Settings › Connection on a Xiaomi: the head with battery and Autostart warning-fg, the mode block, Start automatically on with VPN access, the connection block',
  TV158: 'TV — Settings › Connection, the whole section: Connect on launch and Start automatically, both off, Share HWID with providers, TLS fingerprint and the app\'s own traffic; the D-pad on Start automatically',
  TV159: 'TV — both on, another app took the VPN consent: an indented row, the D-pad on it, OK opens the VPN disclosure (TV129), then the Android dialog',
  TV160: 'TV — the update screen, Install, the tunnel up, not ready: the line, and the path to the setting',
  TV161: 'TV — the update screen, Install, the tunnel up, on and everything granted: it reconnects by itself',
};

// Status by frame id (design/cross-platform/README.md, *Status*). GM2, GM3 and
// GB1 carry the head-row approval. Every other frame carries the switch's.
const autostartStatus = {
  GM8: 'approved 2026-12-23 #963',
  GM2: 'approved 2026-12-10 B-0151',
  GM3: 'approved 2026-12-10 B-0151',
  GB1: 'approved 2026-12-10 B-0151',
};

const autostartFrame = (id) => ({
  id,
  label: autostartLabels[id],
  status: autostartStatus[id] || 'approved 2026-12-07 B-0672',
});

XP.flows.G = {
  id: 'G',
  name: 'Autostart',
  short: 'The «Start automatically» switch in Settings › Connection, off by default: when it is on and the system has granted everything it needs, the app starts with the system — when the device turns on, and on Windows at sign-in — and brings the tunnel back; an update inside the app counts as that start. What it needs, and the state, sit under the switch; two lines in the update window — phone, tablet, TV.',
  note: 'B-0672: the person\'s decision of 2026-12-07 (q126) — autostart is a setting, off by default; the update window promises a reconnect only when it is on and the permissions really are granted. The drawing is a proposal. The decisions and what was rejected are in the K51 rules.',
  steps: autostartSteps,
  rows: [
    { name: 'Phone', size: '390 × 844', note: 'K51, K15, K47.', w: '390px', h: '844px', r: '24px', frames: ['GM1', 'GM2', 'GM3', 'GM4', 'GM5', 'GM6', 'GM7', 'GM8'].map(autostartFrame) },
    { name: 'Tablet', size: '1280 × 800', note: 'K51, K36.', w: '1280px', h: '800px', r: '16px', frames: ['GB1'].map(autostartFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K51, K35, K47.', w: '960px', h: '540px', r: '16px', frames: ['TV158', 'TV159', 'TV160', 'TV161'].map(autostartFrame) },
  ],
};
