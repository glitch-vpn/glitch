// Area: shell | Cross-platform app — flow Q, the quick actions on Android («Quick actions», #35): the step rules, the frame
// labels and the rows of frames the views draw for it. The views read it from XP.flows; the strings are the design's
// documentation.

const quickSteps = [
  { n: '1', name: 'The tile', rule: 'K53, QM1. The person adds «Glitch» from Android’s own tile editor. A tap connects with the server chosen on Home, a tap while connecting or connected stops; the app does not open and the shade stays down. The second line says the state, the server’s name while connected. Android tints the tile: lit only while the tunnel is up.' },
  { n: '2', name: 'The shortcut', rule: 'K53, QM2. A long press on the app’s icon: one entry, Connect, or Disconnect while connecting or connected. It does what the tile does, and the home screen stays.' },
  { n: '3', name: 'When the app opens', rule: 'A first connect needs Android’s VPN consent, which an app asks for from its own screen: the tap opens the app on the VPN disclosure (K45, OM6), then Android’s dialog. The same when another VPN app took the consent. With no server chosen the tile is unavailable and there is no shortcut.' },
];
const quickLabels = {
  QM1: 'The shade, connected — the tile lit, a long server name cut by Android, the tunnel’s notification under it',
  QM2: 'A long press on the app’s icon, not connected — Connect over Android’s App info',
};

XP.flows.Q = {
  id: 'Q',
  name: 'Quick actions',
  short: 'Android: a Quick Settings tile with the state and the server’s name, and Connect or Disconnect on a long press of the app’s icon; neither opens the app.',
  note: 'Phone and tablet (#35). The shade and the launcher are Android’s own chrome, drawn at Android 16’s geometry on the theme’s tokens; the tile’s other states, Android 12 to 15 and the icon’s proposals are on K53. A TV has neither.',
  steps: quickSteps,
  rows: [
    { name: 'Phone', size: '390 × 844', note: 'K53, K46.', w: '390px', h: '844px', r: '24px', frames: ['QM1', 'QM2'].map((id) => ({ id, label: quickLabels[id], status: 'approved 2026-12-17 #35' })) },
  ],
};
