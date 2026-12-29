// Area: shell | Cross-platform app — flow W, the window and the tray on Windows («Window and tray», B-0147, approved 2026-12-05, q113): the step
// rules, the frame labels and the rows of frames the views draw for it. The views read it from XP.flows;
// the strings are the design's documentation.

const traySteps = [
  { n: '1', name: 'Toggles in Settings', rule: 'K49, K51. In both Windows modes, General groups three switches after the appearance settings (NS22). Minimize to tray on close starts on. Launch at sign-in and Connect on launch start off. Launch at sign-in opens Glitch in the tray. Connect on launch connects on a fresh start, including at sign-in. Installed and portable copies show the same rows.' },
  { n: '2', name: 'Closing the window', rule: 'The toggle on — × hides the window, the VPN keeps running, the icon stays in the tray. The first time, Windows shows one notification «Still running in the tray» with «Quit from the tray icon’s menu.» (WS4) — once per install: × hides by default, and Windows 11 puts a new icon in the overflow behind ^. Off — × quits, the same as Quit.' },
  { n: '3', name: 'Icon', rule: 'The app’s mask at 16 (#797): not connected — an outline with the visor, the bar showing through (WS2); connecting — amber with three dots (WS3); connected — the logo’s four colours (WS1); an error — pink with two crosses. A left click opens the window and brings it forward. Under the cursor — the tooltip «Glitch» and the status line (WS3).' },
  { n: '4', name: 'Menu', rule: 'A right click — the Windows menu at the cursor: the status in grey («Connected to <server>», «Not connected», «Connecting to <server>…», «Connection failed»), a divider, Disconnect or Connect, Show window, a divider, «Quit Glitch» (WS1 — connected, WS2 — not). Disconnect while connecting cancels the attempt; with no servers, Connect is grey. In a proxy mode (#34) the first grey line names the mode and the address while it runs, and the second the server, in the menu (WS7) and the tooltip (WS8), with no «Connected» (approved 2026-12-22); not connected reads «Proxy not running» (WS6, approved 2026-12-17). An item runs and the menu closes; a click outside and Esc close it with no action.' },
  { n: '5', name: 'Quit', rule: '«Quit Glitch» (and × with the toggle off) closes the app and always stops the Connection: on Windows the VPN does not run without the app; a process that dies without quitting leaves no Connection either — the service closes the session when the app’s channel drops (B-0147).' },
  { n: '6', name: 'The tunnel is gone, Kill switch off', rule: 'WS13, WS14. The tooltip and menu use the same line as Home (SS69, SP42). Keep the amber mask with three dots while Glitch tries again. Windows draws the text in its own colours. The error mask would suggest the attempts have stopped.' },
];
const trayLabels = { 1: 'Menu, connected — the cursor on Disconnect', 2: 'Menu, not connected — the cursor on Connect', 3: 'Connecting — the tooltip under the cursor', 4: 'The first close — a Windows notification', 6: 'Proxy mode, not connected — the tooltip under the cursor', 7: 'Menu, a proxy running — the mode and the address, the server under them; the cursor on Disconnect', 8: 'A proxy running — the tooltip with the same lines' };
const tray = {
  id: 'W',
  name: 'Window and tray',
  short: 'Windows: × hides the window in the tray or quits, launch at sign-in; the tray icon in four states, a tooltip, a right-click menu, the first-close notification.',
  note: 'Windows only (B-0147, B-0042, B-0148). While the app is running, its icon sits in the tray; a left click opens the window, a right click — the Windows menu with the status, Connect or Disconnect, Show window and Quit. Quitting always stops the Connection. The frames are the right end of the Windows 11 taskbar with the clock; other apps’ icons are neutral tiles; Windows draws the menu, the tooltip and the notification, drawn to its geometry on the theme’s tokens. The toggles are in flow N: NS22.',
  steps: traySteps,
  rows: [
    { name: 'Windows · taskbar', size: '560 × 280', note: 'A corner of the desktop: wallpaper (bg), the taskbar 48 (surface), ^ on the right, two other icons, the Glitch icon, the clock.', w: '560px', h: '280px', r: '8px', frames: [1, 2, 3, 4, 6, 7, 8].map((n) => ({ id: 'WS' + n, label: trayLabels[n], status: n > 6 ? 'approved 2026-12-22 #34' : n > 4 ? 'approved 2026-12-17 #34' : 'approved 2026-12-05 B-0147' })) },
  ],
};

tray.rows[0].frames.push(
  { id: 'WS13', label: 'Tunnel gone, Kill switch off. Hover for the status while the app connects again.', status: 'approved 2026-12-29 B-0762' },
  { id: 'WS14', label: 'The same status in the menu. Disconnect stops the attempts.', status: 'approved 2026-12-29 B-0762' },
);

XP.flows.W = tray;
