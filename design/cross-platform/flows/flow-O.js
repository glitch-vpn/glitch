// Area: onboarding | Cross-platform app — flow O, the first run and the permission screens («First run and
// permissions», B-0611): the step rules, the frame labels and the frames the views draw for it. The views
// read it from XP.flows; the strings are the design's documentation.

const onboardingSteps = [
  { n: '1', name: 'When, and how often', rule: 'K44. On the first launch, before Home. No more than three steps, and each can be skipped; shown once — when the last step is finished or skipped; if the app is closed in the middle, the next launch starts the steps again from the first. The theme (follows the system) and the permissions are not steps: each permission is asked where it is needed (K45).' },
  { n: '2', name: 'Add servers', rule: 'K44, OM1, OM2, OS1, OB1, TV128. F19 rows open K7: Paste link or config is step 1 with the clipboard already read; Scan QR code is the F20 sheet, and it reads both a provider\'s code and another device\'s Share code (K29), so «from another device» is the same row. On desktop there is no camera — one row. What was added stands above the rows as its own block with a green check; Skip becomes Next. On TV it is the K34 link screen, already listening for a code: a phone or a computer sends the config by Send to TV; Other ways opens the ways in TV18; Skip goes to an empty Home.' },
  { n: '3', name: 'A provider import link', rule: 'K44, OM5. If the app is opened by a provider\'s glitch:// link, that link is confirmed first (AM10), with the K7 steps, and the first-run steps begin after Done, at Home style — one of the two: the import is already going, so Add servers is not needed.' },
  { n: '4', name: 'Home style', rule: 'K44, K43, OM3, OS2, OB2. The K43 thumbnails are larger (×2, on desktop ×1.75) in big choice tiles, across the whole column; under the name, a line of what a newcomer cannot see in the picture. Phone and tablet get Button and List, desktop also gets Table. Button is selected by default; Next saves the choice. There is no step on TV: the TV has one Home.' },
  { n: '5', name: 'Settings mode', rule: 'K44, K43, OM4. Standard or Advanced — the Advanced settings switch from K43, as two choices with a radio in one F19 block; Standard by default. Done closes the steps and opens Home in the chosen style. There is no step on TV: TV has no Advanced settings (K43) — a question for the person.' },
  { n: '6', name: 'VPN disclosure', rule: 'K45, OM6, OM9, OB3, TV129. Google Play\'s rule for VpnService: its own screen, not together with other disclosures, of why the app needs the VPN service and how it uses it, with consent by an explicit action. The words speak only for the app: it is a client, not a provider (q87) — traffic goes through the chosen server by the Routing rules, the app reports nothing about the user, and what the server sees is the provider\'s concern. Shown on the first press of Connect, before the VpnService.prepare system dialog; phone, tablet, TV (desktop has no such consent). Continue is the only consent, and it leads into the system dialog; Not now, Back and Home are not consent: back to Home, nothing asked, and the next Connect shows the disclosure again. After «OK» in the system dialog the disclosure is not shown again; if the user revoked the VPN in Android settings, it is shown again before the next dialog.' },
  { n: '7', name: 'Notifications rationale', rule: 'K45, OM10–OM13, OB4. What the app notifies about (approved 2026-12-04, B-0651): the tunnel\'s status and the K46 notices — providers\' announcements, a subscription ending, app updates; the title Notifications, the line «Connection status, announcements, subscription endings and app updates.», the thumbnail is the status (Connected, the traffic, Disconnect) and under it a collapsed group of the app\'s notices, three lines. Asked on the first Connected — when a notice would have appeared — on a screen of the same kind as the VPN disclosure (q88). Continue is the Android 13+ system request; Not now closes it. After a refusal, once more, on the first Connected of the next session, with a way out Don\'t ask again; after that the app does not ask on its own, and the Status notification row stays in Settings › Connection, opening the app\'s notification settings in Android. Not asked on TV: there is no notification shade. Before Android 13 there is no permission, so there is no rationale.' },
];

const firstRunLabels = {
  OM1: 'Add servers, nothing added — the mascot at rest, as on an empty Home; a tap on a row opens K7 (Paste) or the F20 scanner; the action is Skip',
  OM2: 'Add servers, Example VPN added through K7 — a block of 19 servers with a check, above the rows; the action is Next',
  OM3: 'Home style — Button selected (the picked ring), List beside it; ← back to Add servers; Next',
  OM4: 'Settings mode — Standard selected; Done closes the steps and opens Home',
  OM5: 'Opened by a provider import link — after Done in K7 the steps start at Home style, one of two',
  OM6: 'The VPN disclosure on the first Connect — its own screen, two facts as lines: traffic through the chosen server, no telemetry; Continue is the system dialog, Not now goes back to Home',
  OM9: 'The Android system dialog after Continue — «Connection request», Cancel and OK; this is the system\'s screen, not the app\'s',
  OM10: 'The first Connected — the «Notifications» screen, the same kind as the disclosure: connection status, announcements, a subscription ending and updates; the thumbnail is the status and the app\'s notice group; Continue is the Android request, Not now closes it',
  OM11: 'The Android 13+ system request after Continue — Allow and Don\'t allow',
  OM12: 'After a refusal, the first Connected of the next session — the same «Notifications» screen, with a way out Don\'t ask again; the app will not ask on its own again',
  OM13: 'Settings › Connection — Status notification as the first row: Off, and ↗ opens the app\'s notification settings in Android',
  OS1: 'Desktop, Add servers — a window with no rail, a column of 560; with no camera, one row, Paste link or config; Skip on the right',
  OS2: 'Desktop, Home style — Button, List and Table, the pointer over List (surface2); Back on the left, Next on the right',
  OS3: 'Desktop, Settings mode — Standard selected; Done',
  OB1: 'Tablet, Add servers — a column of 480 in the centre of the screen, at touch density',
  OB2: 'Tablet, Home style — List selected; phone thumbnails, as in the tablet\'s Settings (K43)',
  OB3: 'Tablet, the VPN disclosure — the phone screen in a column of 480',
  OB4: 'Tablet, the first Connected — the «Notifications» screen, the phone screen in a column of 480',
  TV128: 'TV, the first launch — one step, Add servers: the K34 link screen is already listening; focus on Other ways (TV18); ↑ is Skip, to an empty Home',
  TV129: 'TV, the VPN disclosure on the first Connect — focus on Continue; Back and Not now go back to Home, with no consent',
};

const firstRunFrame = (id) => ({ id, label: firstRunLabels[id], status: 'approved 2026-12-03 B-0611' });
// The notifications' rationale, redrawn for the notices B-0651 adds and approved again.
const rationaleStatus = { OM10: 'approved 2026-12-04 B-0651', OM12: 'approved 2026-12-04 B-0651', OB4: 'approved 2026-12-04 B-0651' };
const onboardingFrame = (id) => (rationaleStatus[id] ? { id, label: firstRunLabels[id], status: rationaleStatus[id] } : firstRunFrame(id));

XP.flows.O = {
  id: 'O',
  name: 'First run and permissions',
  short: 'Short first-run steps — servers, the Home style, the settings mode — and the screens before the system requests: the VPN disclosure before the first Connect, and the notifications rationale.',
  note: 'B-0611, approved 2026-12-03 (q85–q88): phone, desktop, tablet and TV. The decisions and the rejected options are in the K44 and K45 rules; what was rejected live is design/explorations/B-0611-first-run.html.',
  steps: onboardingSteps,
  rows: [
    { name: 'First run · phone', size: '390 × 844', note: 'K44.', w: '390px', h: '844px', r: '24px', frames: ['OM1', 'OM2', 'OM3', 'OM4', 'OM5'].map(firstRunFrame) },
    { name: 'VPN disclosure · phone', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM6', 'OM9'].map(firstRunFrame) },
    { name: 'Notifications · phone', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM10', 'OM11', 'OM12', 'OM13'].map(onboardingFrame) },
    { name: 'First run · desktop', size: '744 × 730', note: 'K44; no rail.', w: '744px', h: '730px', r: '16px', frames: ['OS1', 'OS2', 'OS3'].map(firstRunFrame) },
    { name: 'First run and permissions · Tablet', size: '1280 × 800', note: 'K44, K45, K36.', w: '1280px', h: '800px', r: '16px', frames: ['OB1', 'OB2', 'OB3', 'OB4'].map(onboardingFrame) },
    { name: 'First run and VPN disclosure · Android TV', size: '960 × 540', note: 'K44, K45, K34.', w: '960px', h: '540px', r: '16px', frames: ['TV128', 'TV129'].map(firstRunFrame) },
  ],
};
