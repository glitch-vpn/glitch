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
  { n: '7', name: 'Notifications rationale', rule: 'K45, OM10–OM13, OB4. What the app notifies about (approved 2026-12-04, B-0651): the tunnel\'s status and the K46 notices — providers\' announcements, app updates; the title Notifications, the line «Connection status, announcements and app updates.», the thumbnail is the status (Connected, the traffic, Disconnect) and under it a collapsed group of the app\'s notices, two lines. Asked on the first Connected — when a notice would have appeared — on a screen of the same kind as the VPN disclosure (q88). Continue is the Android 13+ system request; Not now closes it. After a refusal, once more, on the first Connected of the next session, with a way out Don\'t ask again; after that the app does not ask on its own, and the VPN status row stays in Settings › Notifications on the phone, opening the app\'s notification settings in Android. Not asked on TV: there is no notification shade. Before Android 13 there is no permission, so there is no rationale.' },
  { n: '8', name: 'VPN consent refused or taken', rule: 'K45, OM14, OM15, TV166 (approved 2026-12-09 B-0151). Cancel in Android\'s dialog (OM9) is a connect that failed: Home says «VPN permission denied» (K9, SM94), and the next Connect shows the disclosure again. Android refusing with no dialog — another app holds Always-on VPN and the system closes the consent before it is drawn, which the plugin reports as its own answer when the consent closes within a second of being asked — is said on Home with VPN settings (OM14), Android\'s page where Always-on is changed. Another VPN app connecting takes the tunnel (onRevoke): Home falls to Disconnected and a warning toast says why once, with no action (OM15; TV166 on the TV) — the user started the other app, and Connect is right there.' },
  { n: '9', name: 'Battery usage', rule: 'K45, K51, OM16–OM18, OB5 (approved 2026-12-09 B-0151). Never asked at the first run or the first Connect. Asked where there is a reason: Start automatically\'s rows (K51), and on the next open after the system stopped a tunnel that was up with no Disconnect, no revoke and no error — a warning toast whose action Battery usage opens Android\'s exemption request while the app is Optimized (OM17), and the app\'s battery page while it is Restricted. Deny changes nothing; the toast comes again only after the next stop. The state stays at the head of Settings › Connection: the value Android holds and ↗ to where it is changed (OM18, OB5).' },
  { n: '10', name: 'Xiaomi', rule: 'K45, K51, OM19, OM20 (approved 2026-12-09 B-0151). MIUI and HyperOS add their own Autostart (app op 10008) and freeze a process off the battery allowlist. The head of Connection adds Autostart; the battery and Autostart read warning-fg while Start automatically needs them (OM19). Autostart\'s ↗ opens MIUI\'s list «Background autostart» (OM20), and App info only where the list does not open (the person, 2026-12-22, #855). The toast on a Xiaomi already Unrestricted opens App info, for its Battery row.' },
  { n: '11', name: 'Android TV', rule: 'K45, TV129, TV166 (approved 2026-12-09 B-0151). The TV asks for the VPN consent alone, as the phone does (TV129, then Android\'s dialog). No notification permission: there is no shade. No battery request: on the Mi TV Stick (Android TV 10) REQUEST_IGNORE_BATTERY_OPTIMIZATIONS and the allowlist page resolve to a stub, and a TV on mains never enters deep Doze. No VPN settings page either (ACTION_VPN_SETTINGS resolves to nothing), so an Always-on held by another app, which only adb or a device policy can set there, has no way to show; the toast takes no action.' },
  { n: '12', name: 'Kill switch, the VPN consent', rule: 'K15, K45, OM21–OM24 (approved 2026-12-22 #892). Android\'s VPN page lists only the apps that hold the VPN consent, so on the phone and the tablet Kill switch\'s row (NM62) asks for it first when it is missing: the VPN disclosure with the row\'s reason (OM21), Android\'s dialog (OM22), and after OK the VPN page with Glitch in its list (OM23). Nothing connects. With the consent held, the row opens the page at once. Not now, Back and Cancel in Android\'s dialog return to Settings › Connection where it stood, with no page and no toast, and the next press asks again. Another app set as always-on VPN: Android closes the consent before drawing it, and OM14\'s toast stands over Settings, its VPN settings opening the page where Always-on is changed (OM24). Another VPN app merely connected: Android\'s dialog appears as usual, and OK ends that app\'s connection, as at Connect. The tablet is the same path, the disclosure in OB3\'s 480 column. The TV has no row.' },
  { n: '13', name: 'Android TV, the first subscription', rule: 'K44, K34, K33, TV176–TV178, TV194 (approved 2026-12-23 #982). The first run ends with the first server, whichever way it came. Done on «Subscription added» (TV84) opens Home with that subscription\'s list open and the D-pad on Connect (TV177); a server of the user\'s own opens Home at once, with the toast (TV178); a second subscription is the shelf\'s +. Until a server is in the band goes back to Add servers (TV176), and a subscription that is in with no servers stands over the step with why, Delete and Update, Update in focus (TV194).' },
];

const firstRunLabels = {
  OM1: 'Add servers, nothing added — the mascot at rest, as on an empty Home; a tap on a row opens K7 (Paste) or the F20 scanner; the action is Skip',
  OM2: 'Add servers, Example VPN added through K7 — a block of 19 servers with a check, above the rows; the action is Next',
  OM3: 'Home style — Button selected (the picked ring), List beside it; ← back to Add servers; Next',
  OM4: 'Settings mode — Standard selected; Done closes the steps and opens Home',
  OM5: 'Opened by a provider import link — after Done in K7 the steps start at Home style, one of two',
  OM6: 'The VPN disclosure on the first Connect — its own screen, two facts as lines: traffic through the chosen server, no telemetry; Continue is the system dialog, Not now goes back to Home',
  OM9: 'The Android system dialog after Continue — «Connection request», Cancel and OK; this is the system\'s screen, not the app\'s',
  OM10: 'The first Connected — the «Notifications» screen, the same kind as the disclosure: connection status, announcements and updates; the thumbnail is the status and the app\'s notice group; Continue is the Android request, Not now closes it',
  OM11: 'The Android 13+ system request after Continue — Allow and Don\'t allow',
  OM12: 'After a refusal, the first Connected of the next session — the same «Notifications» screen, with a way out Don\'t ask again; the app will not ask on its own again',
  OM25: 'OM12 on a phone of 320 at text size 2.0, in Russian — «Больше не спрашивать» takes two lines and is not cut; what the screen says scrolls above the two answers',
  OM13: 'Settings › Notifications — VPN status under System notifications: Off, and ↗ opens the app\'s notification settings in Android',
  OM14: 'Connect, and Android closes the consent before drawing it: another app is set as always-on VPN — the cause under the state, VPN settings opens Android\'s page',
  OM15: 'Another VPN app connected and took the tunnel — Home at Disconnected, a warning toast once, with no action',
  OM16: 'The next open after the system stopped the VPN in the background — a warning toast, Battery usage',
  OM17: 'Battery usage, while Optimized — Android\'s exemption request over Home, Deny and Allow; the system\'s screen, not the app\'s',
  OM18: 'Settings › Connection — Battery usage Optimized with ↗',
  OM19: 'Xiaomi, Start automatically on — Autostart joins the head, the battery and Autostart read warning-fg; under the switch only VPN access',
  OM20: 'MIUI\'s list «Background autostart», where Autostart\'s ↗ leads — the apps allowed to start, then the ones that are not, Glitch among them; the system\'s screen',
  OM21: 'Kill switch pressed in NM62 with no VPN consent — the disclosure: the line adds why Kill switch leads here, the last line names the VPN settings; Not now goes back to Settings',
  OM22: 'Continue — Android\'s dialog over Settings › Connection; Cancel leaves Settings as it was; the system\'s screen, not the app\'s',
  OM23: 'OK — Android\'s VPN page with Glitch in its list, where Always-on VPN and «Block connections without VPN» are turned on; the system\'s screen',
  OM24: 'Continue, and Android closes the consent before drawing it: another app is set as always-on VPN — a warning toast over Settings, VPN settings opens Android\'s page',
  OB5: 'Tablet, Settings › Connection — what the system holds at its head, as OM18, then the mode and the connection',
  TV166: 'TV — another VPN app took the tunnel: Home at Disconnected, the toast with no action leaves by itself',
  OS1: 'Desktop, Add servers — a window with no rail, a column of 560; with no camera, one row, Paste link or config; Skip on the right',
  OS2: 'Desktop, Home style — Button, List and Table, the pointer over List (surface2); Back on the left, Next on the right',
  OS3: 'Desktop, Settings mode — Standard selected; Done',
  OB1: 'Tablet, Add servers — a column of 480 in the centre of the screen, at touch density',
  OB2: 'Tablet, Home style — List selected; phone thumbnails, as in the tablet\'s Settings (K43)',
  OB3: 'Tablet, the VPN disclosure — the phone screen in a column of 480',
  OB4: 'Tablet, the first Connected — the «Notifications» screen, the phone screen in a column of 480',
  TV128: 'TV, the first launch — one step, Add servers: the K34 link screen is already listening; focus on Other ways (TV18); ↑ is Skip, to an empty Home',
  TV129: 'TV, the VPN disclosure on the first Connect — focus on Continue; Back and Not now go back to Home, with no consent',
  TV176: 'A subscription arrived during the first run (TV154), its band goes back to Add servers. D-pad: focus on Add (OK — the subscription loads); ← «Add servers»; Back or «Add servers» — «Stop adding?», then TV128',
  TV177: 'Done on «Subscription added» (TV84): Home, Spellbox VPN\'s list open, Auto across all providers in force. D-pad: focus on Connect (OK — the VPN disclosure TV129, then the connection); → the shelf on Spellbox VPN, → + adds a second subscription; Back — the Exit dialog (TV7), never the first run',
  TV178: 'Add on a server of the user\'s own (TV152): Home at once, the toast takes no focus and leaves by itself. D-pad: as TV177',
};

// The VPN disclosure with the words as built, approved again with Kill switch's.
const consentStatus = 'approved 2026-12-22 #892';
const disclosureIds = ['OM6', 'OB3', 'TV129'];
const firstRunFrame = (id) => ({ id, label: firstRunLabels[id], status: disclosureIds.includes(id) ? consentStatus : 'approved 2026-12-03 B-0611' });
// The notifications' rationale, redrawn for the notices B-0651 adds and approved again.
const rationaleStatus = { OM10: 'approved 2026-12-04 B-0651', OM12: 'approved 2026-12-04 B-0651', OB4: 'approved 2026-12-04 B-0651' };
// Android's other paths — the VPN refused or taken, Battery usage, Xiaomi's own — drawn for B-0151.
const backgroundStatus = 'approved 2026-12-09 B-0151';
// OM20, MIUI's list, waits for the person's look on #855.
const backgroundFrame = (id) => ({ id, label: firstRunLabels[id], status: id === 'OM20' ? 'proposal #855' : backgroundStatus });
// Kill switch's row asking for the VPN consent.
const killSwitchConsentFrame = (id) => ({ id, label: firstRunLabels[id], status: consentStatus });
// The TV once the first subscription is in.
const firstSubscriptionFrame = (id) => ({ id, label: firstRunLabels[id], status: 'approved 2026-12-23 #982' });
const onboardingFrame = (id) => id === 'OM13' ? { id, label: firstRunLabels[id], status: 'proposal #963' } : (rationaleStatus[id] ? { id, label: firstRunLabels[id], status: rationaleStatus[id] } : firstRunFrame(id));

XP.flows.O = {
  id: 'O',
  name: 'First run and permissions',
  short: 'Short first-run steps — servers, the Home style, the settings mode — and the screens before the system requests: the VPN disclosure before the first Connect, and the notifications rationale; the VPN refused or taken, Battery usage after a stop by the system, and Xiaomi\'s own Autostart.',
  note: 'B-0611, approved 2026-12-03 (q85–q88): phone, desktop, tablet and TV. The decisions and the rejected options are in the K44 and K45 rules; what was rejected live is design/explorations/B-0611-first-run.html. Steps 8–11 and their frames are B-0151\'s proposal; step 12 and its frames are #892\'s, approved 2026-12-22; step 13 and its frames are #982\'s, approved 2026-12-23.',
  steps: onboardingSteps,
  rows: [
    { name: 'First run · phone', size: '390 × 844', note: 'K44.', w: '390px', h: '844px', r: '24px', frames: ['OM1', 'OM2', 'OM3', 'OM4', 'OM5'].map(firstRunFrame) },
    { name: 'VPN disclosure · phone', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM6', 'OM9'].map(firstRunFrame) },
    { name: 'Notifications · phone', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM10', 'OM11', 'OM12', 'OM13'].map(onboardingFrame) },
    { name: 'Notifications · small phone, large text', size: '320 × 480', note: 'K45, F1; text size 2.0, #909.', w: '320px', h: '480px', r: '24px', frames: [{ id: 'OM25', label: firstRunLabels.OM25, status: 'approved 2026-12-22 #909' }] },
    { name: 'VPN refused or taken · phone', size: '390 × 844', note: 'K45, F8.', w: '390px', h: '844px', r: '24px', frames: ['OM14', 'OM15'].map(backgroundFrame) },
    { name: 'Battery usage and Xiaomi · phone', size: '390 × 844', note: 'K45, K51.', w: '390px', h: '844px', r: '24px', frames: ['OM16', 'OM17', 'OM18', 'OM19', 'OM20'].map(backgroundFrame) },
    { name: 'Kill switch, the VPN consent · phone', size: '390 × 844', note: 'K15, K45, F8; from NM62.', w: '390px', h: '844px', r: '24px', frames: ['OM21', 'OM22', 'OM23', 'OM24'].map(killSwitchConsentFrame) },
    { name: 'First run · desktop', size: '744 × 730', note: 'K44; no rail.', w: '744px', h: '730px', r: '16px', frames: ['OS1', 'OS2', 'OS3'].map(firstRunFrame) },
    { name: 'First run and permissions · Tablet', size: '1280 × 800', note: 'K44, K45, K36.', w: '1280px', h: '800px', r: '16px', frames: [...['OB1', 'OB2', 'OB3', 'OB4'].map(onboardingFrame), backgroundFrame('OB5')] },
    { name: 'First run and VPN disclosure · Android TV', size: '960 × 540', note: 'K44, K45, K34.', w: '960px', h: '540px', r: '16px', frames: [...['TV128', 'TV129'].map(firstRunFrame), backgroundFrame('TV166')] },
    { name: 'The first subscription is in · Android TV', size: '960 × 540', note: 'K44, K33; before TV177 — TV84.', w: '960px', h: '540px', r: '16px', frames: ['TV176', 'TV177', 'TV178'].map(firstSubscriptionFrame) },
  ],
};

// #61, lost-key. The opening check precedes both Home and the first run.
XP.flows.O.steps.push(
  { n: '14', name: 'Opening saved data', rule: 'K3. A silent keychain offers Try again (OM27, OS5). A missing key on the phone offers Start over (OM28). If the Windows account cannot open the key (OS6), signing in again may restore access. Show the password reset hint and focus Try again, with Start over to its right. For a damaged file, use OS6 without the hint or Try again. Start over opens F13 (OM29, OS7). Cancel keeps the data, Delete data starts first run.' },
);

function savedDataRow(desktop) {
  return {
    name: desktop ? 'Saved data · Windows' : 'Saved data · phone',
    size: desktop ? '744 × 730' : '390 × 844', w: desktop ? '744px' : '390px', h: desktop ? '730px' : '844px', r: desktop ? '16px' : '0px',
    note: '#1384, lost-key. The first two frames are different causes. No number of retries leads from one to the other.',
    frames: [
      { id: desktop ? 'OS5' : 'OM27', label: 'No answer from the system. Try again reopens the same data', status: 'approved 2026-12-29 #1384' },
      { id: desktop ? 'OS6' : 'OM28', label: desktop ? 'Try again has focus. Signing in again may restore access' : 'Saved data cannot be opened here. Start over asks first', status: 'approved 2026-12-29 #1384' },
      { id: desktop ? 'OS7' : 'OM29', label: 'Only Delete data clears this device. Cancel leaves the original files untouched', status: 'approved 2026-12-29 #1384' },
    ],
  };
}

XP.flows.O.rows.push(savedDataRow(false), savedDataRow(true));
