// Area: servers | S-35 · Why there is no VPN, on every Home, in the tray and in Android's shade: flow S's step, and the frames of
// flows S, L, B, T and W that show it. The strings are the design's documentation.

XP.flows.S.steps.push(
  { n: '35', name: 'Home says why there is no VPN', rule: 'K9 «The cause under the state». Where the app knows why there is no VPN, the cause takes the line of the server\'s name, right under the state, on every Home: while a session waits for a network (SM92, SS61, SP40, LM51, TB56, TV200) and after a connect that failed (SM93, SM94, SS62, SS66, SP41, LS26, TV202). Under it stands the one step that works from there, only where another Connect does not help. It stays until the next press; no toast says it. With no network «Reconnecting» gives way to «Waiting for network»; of a server that does not answer nothing is said. The same words stand in the tray (WS10, WS11), and what fails with no window or app on the screen is told by a notice (WS12, SM99). At the sign-in to Windows with Kill switch on and Connect on launch off a notice says why there is no internet, and connects (WS9). Deleting the provider in use says that the VPN will disconnect, and does both (SM96, SS65, TV203).' },
);

const CAUSE_FRAMES = {
  SM92: 'The link is lost and there is no network: nothing to press, the session reconnects by itself',
  SM93: 'Error: the engine refuses the server\'s config. Change server opens the choice (SM3)',
  SM94: 'Error: the VPN permission was declined. No button: Retry asks again',
  SM96: 'Deleting the provider in use: the question says what goes with it, one press does both',
  SM97: 'The shade, no network — the ongoing notification in the words of Home',
  SM99: 'The shade, a connect that failed with the app closed (the tile, a start with the phone) — the cause; a tap opens Home, a swipe takes it away',
  SM100: '360 wide, German: the mascot gives way, and nothing is cut',
  SM101: '360 wide, German, no network',
  SM102: '320 × 640, text size 2.0, German: the mascot goes down to 152 and scrolls up, so the cause and its button are in view',
  SS61: 'The link is lost, no network: the timer in the bar goes on in muted-fg',
  SS62: 'Error: the server is not supported',
  SS65: 'Deleting the provider in use',
  SS66: 'Error in a portable copy beside an installed Glitch: Open shows the installed one or starts it, and this one stays',
  SP40: 'The link is lost, no network: the cause in the place of the session\'s values',
  SP41: 'Error, the app cannot start the VPN and Kill switch holds',
  LM51: 'List, the link is lost, no network',
  LM52: 'List, 360 wide, German: the port is taken',
  LM53: 'List, 320 × 640, text size 2.0, German: the button goes under the cause',
  LS26: 'List on the desktop, error: the servers are on the page, so there is no Change server',
  TB56: 'The tablet, the link is lost, no network',
  TV200: 'The link is lost, no network. D-pad: focus stays on Connect; OK — disconnects',
  TV202: 'Error, the VPN failed to start. D-pad: focus stays on Connect; OK — tries again',
  TV203: 'Deleting the provider in use: Cancel in focus, → Delete. After it the focus is on Auto, as in TV57',
  WS9: 'After the sign-in, Kill switch on, Connect on launch off: why there is no internet. A press on it connects',
  WS10: 'Menu, the port is taken: the cause under the state, its step first; the cursor on Change port',
  WS11: 'No network — the tooltip',
  WS12: 'A connect from the tray failed with the window hidden: the cause. A press on it opens Home',
};
const causeFrame = (id) => ({ id, label: CAUSE_FRAMES[id], status: id === 'SM97' ? 'proposal' : 'approved 2026-12-24 #1068' });
const causeRow = (name, w, h, r, ids) => ({ name, size: `${w} × ${h}`, note: 'K9 «The cause under the state», approved 2026-12-24, #1068: flow S step 35.', w: `${w}px`, h: `${h}px`, r, frames: ids.map(causeFrame) });

XP.flows.S.rows.push(
  causeRow('Mobile — why there is no VPN', 390, 844, '0px', ['SM92', 'SM93', 'SM94', 'SM96', 'SM97', 'SM99']),
  causeRow('Mobile 360 — why there is no VPN', 360, 780, '24px', ['SM100', 'SM101']),
  causeRow('Mobile 320, large text — why there is no VPN', 320, 640, '24px', ['SM102']),
  causeRow('Desktop · simple — why there is no VPN', 744, 730, '16px', ['SS61', 'SS62', 'SS65', 'SS66']),
  causeRow('Desktop · advanced — why there is no VPN', 1180, 730, '16px', ['SP40', 'SP41']),
);
XP.flows.L.rows.push(
  causeRow('Home with Play · phone, why there is no VPN', 390, 844, '24px', ['LM51']),
  causeRow('Home with Play · phone 360, why there is no VPN', 360, 780, '24px', ['LM52']),
  causeRow('Home with Play · phone 320, large text, why there is no VPN', 320, 640, '24px', ['LM53']),
  causeRow('Home with Play · desktop Standard, why there is no VPN', 744, 730, '16px', ['LS26']),
);
XP.flows.B.rows.push(causeRow('Tablet · Home, why there is no VPN', 1280, 800, '16px', ['TB56']));
XP.flows.T.rows.push(causeRow('Android TV · Home, why there is no VPN', 960, 540, '0px', ['TV200', 'TV202', 'TV203']));
XP.flows.W.rows.push(causeRow('Windows · taskbar, why there is no VPN', 560, 280, '8px', ['WS9', 'WS10', 'WS11', 'WS12']));
