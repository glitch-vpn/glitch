// Area: settings | N · Settings: flow N's head, the frame labels and the rows of frames the views draw for it. Its
// steps are in flow-N-steps-1-12.js, -13-43.js, -44-75.js, -76-77.js, -78.js, -79.js, -80-81.js, -82.js, -83.js and -84-86.js, which load after this file and add to `steps`.
// The views read it from XP.flows; the strings are the design's documentation.

const settingsLabels = {
  44: 'Language',
  1: 'General', 2: 'Connection', 3: 'Routing, Standard', 4: 'Add rule, type', 5: 'Add rule, country', 6: 'Add rule, site', 7: 'Routing, Standard, DNS server', 8: 'About',
  9: 'Routing, provider group', 10: 'Routing, text', 11: 'Routing, split tunneling', 12: 'Routing, My rules, DNS',
  13: 'Interface', 14: 'Connection', 15: 'Routing, Standard', 16: 'Add rule, type', 17: 'Add rule, app', 18: 'Routing, Standard, DNS server', 19: 'Routing, Advanced, text', 20: 'Routing, Geo files', 21: 'Routing, Advanced, selection',
  22: 'Routing, ⋮ of your own group', 23: 'Routing, deleting a group', 24: 'Routing, New group', 25: 'Routing, What applies',
  26: 'Routing, provider group', 27: 'Routing, My rules, DNS', 28: 'Routing, What applies', 29: 'Routing, http profile waits for Apply', 30: 'Routing, entries left out',
  31: 'Download updates, replaced by K50 (B-0460)', 32: 'Download updates, own proxy, replaced by K50 (B-0460)', 33: 'Download updates, server, replaced by K50 (B-0460)', 34: 'Download updates, choosing a server, replaced by K50 (B-0460)', 35: 'Download updates, reset to Auto, replaced by K50 (B-0460)', 36: 'Download updates, reset to Direct, replaced by K50 (B-0460)',
  37: 'Connection, Download updates, own proxy, replaced by K50 (B-0460)', 38: 'Connection, Download updates, server, replaced by K50 (B-0460)', 39: 'Connection, Download updates, choosing a server, replaced by K50 (B-0460)',
  40: 'Routing, rules', 41: 'Routing, Add rule', 42: 'Routing, Add rule, filled', 43: 'Routing, Edit rule',
  45: 'TLS fingerprint', 46: 'Routing, outcome — a server', 47: 'Routing, Route to', 48: 'Routing, Route to, the provider’s servers', 49: 'Routing, Route to, a chain', 50: 'Routing, Add rule, server', 51: 'Connection, Advanced', 52: 'Mode', 53: 'Disguise as app, changing the look',
  54: 'Routing, split tunneling, a typed name', 55: 'Routing, split tunneling, running', 56: 'Engine',
  65: 'Open-source licences', 66: 'Open-source licences, Mihomo', 67: 'Open-source licences, Flutter packages',
  68: 'Connection mode, Proxy', 69: 'Connection mode, System proxy, panel', 70: 'Turning Auth off', 71: 'Proxy panel', 72: 'Android: block without VPN', 73: 'Wi-Fi hotspot', 74: 'Wi-Fi hotspot unavailable', 75: 'About, the Telegram group',
  57: 'Ping address', 58: 'Ping address, a custom address', 59: 'Ping address, the address cannot be read', 60: 'Balancer strategy', 61: 'Routing, Add rule', 62: 'Routing, Edit rule', 63: 'Routing, Applies to', 64: 'Routing, the provider group’s DNS',
};
// The proxy modes (K15), approved 2026-12-17 (#34); the mode's line, the kill switch's row and Disable IPv6's line, 2026-12-22.
const PROXY_APPROVED = { NS12: 22, NS13: 17, NP35: 22, NM48: 17, NM49: 17, NM50: 17, NM64: 22 };
const settingsFrames = (prefix, pairs) => pairs.map(([frame, step]) => ({ id: prefix + frame, label: settingsLabels[step], status: prefix + frame in PROXY_APPROVED ? `approved 2026-12-${PROXY_APPROVED[prefix + frame]} #34` : undefined }));
// The Interface settings with Reduce motion's switch (K40, K14), on, beside the Interface frames.
const reduceMotionFrame = (id) => ({ id, label: 'Interface, Reduce motion on (Reduce motion, K40)', status: 'approved 2026-11-30 B-0579' });
// Interface per K43 (Home style and Connect button by thumbnails, Advanced settings' switch first and alone). The desktop's tiles
// stand inline and its Interface scale is a select (B-0628).
const styledFrame = (id, label) => ({ id, label: 'Interface per K43 — ' + label, status: 'approved 2026-12-02 B-0628' });
// The phone's page with its choices in place (K14, #1239).
const pageFrame = (id, label) => ({ id, label: 'Interface — ' + label, status: 'approved 2026-12-27 #1239' });
// About with the Telegram group's row (K20), approved 2026-12-09.
const communityFrame = (id) => ({ id, label: settingsLabels[75], status: 'approved 2026-12-09 B-0687' });
// The kill switch (K15, B-0186), approved 2026-12-09 (q159): Windows' row, the dialog that turns it on, and the phone's row not connected.
// The phone's row was approved again with the consent its press asks for (K45, #892).
const killSwitchFrame = (id, label, status = 'approved 2026-12-09 B-0186') => ({ id, label: 'Kill switch — ' + label, status });
// The keep (K15, B-0701): turning the kill switch on in two steps, the second a 15 s keep in the same dialog, and the revert.
const keepFrame = (id, label) => ({ id, label: 'Kill switch, the keep — ' + label, status: 'approved 2026-12-10 B-0701' });
// The proxy modes (K15, #34), approved 2026-12-17, or on the later day given.
const proxyFrame = (id, label, day = 17) => ({ id, label, status: `approved 2026-12-${day} #34` });
// A login or a password that left a character out of what was typed (K15, #828).
const leftOutFrame = (id, field) => ({ id, label: `Proxy panel, the ${field} left out what it cannot hold — the message line says what it takes`, status: 'approved 2026-12-22 #828' });
// A rule whose geo file is still coming (K16, #1001).
const GEO_WAIT_LABEL = {
  coming: 'Routing, Standard, the geo file is coming — Ads and trackers just turned on, «Downloading…» with the bar and the size under it, and under Russia, which waits for the same file; no toast yet',
  there: 'Routing, Standard, the geo file is there — the lines are gone, and both rules take hold by themselves',
  failed: 'Routing, Standard, the geo file did not come — the reason in danger under each rule, Refresh before the toggle and the ×; no toast',
  comingAdvanced: 'Routing, Advanced, the geo file is coming — «Downloading…» under each rule that waits and as the Geo files row’s value',
  failedAdvanced: 'Routing, Advanced, the geo file did not come — the reason in danger under each rule; Refresh is in Geo files',
};
const geoWaitFrame = (id, state) => ({ id, label: GEO_WAIT_LABEL[state], status: 'approved 2026-12-23 #1001' });
// The HWID in Connection (K15, #1179).
const hwidFrame = (id, label) => ({ id, label: 'HWID — ' + label, status: 'approved 2026-12-25 #1179' });
function groupFrames(phone) {
  const frame = (mobile, desktop, label, card = 1368) => ({ id: phone ? mobile : desktop, label, status: 'proposal #' + card });
  return [
    frame('NM90', 'NP55', 'Export — four rules would stay out of the file', 1232),
    frame('NM91', 'NP56', 'Export — only rules to named targets, no file', 1232),
    frame('NM92', 'NP57', 'Export — empty group, no file', 1232),
    phone ? { id: 'NM13', label: settingsLabels[24] + ' (proposal #1368)' } : { id: 'NP11', label: settingsLabels[24], status: 'proposal #1368' },
    frame('NM97', 'NP61', 'Import from file — zero rules, one custom DNS record, ready to create'),
    frame('NM88', 'NP53', 'Import from file — name, scope, priority and settings before Create'),
    ...(phone ? [{ id: 'NM96', label: 'Import from file — full addresses, including DNS that can bypass the VPN', status: 'proposal #1368' }] : []),
    frame('NM89', 'NP54', 'Import from file — off, the records and rules, Create still in reach'),
    frame('NM94', 'NP59', 'Import from file — some settings refused, name already taken'),
    frame('NM95', 'NP60', 'Import from file — unreadable profile, the previous choice stays'),
    frame('NM93', 'NP58', 'Work — a custom record in the DNS panel of a group of your own', 1232),
  ];
}

const dnsLeakFrame = (id) => ({
  id, status: 'proposal',
  label: 'Advanced Routing, Catch All direct and FakeIp off. Keep the description. A separate yellow warning with its own sign names the DNS leak. A muted line reads like help and a toast disappears while the setting still applies.',
});
const chainBack = (id) => ({ id, label: 'Back from Route to before Done — Cancel keeps both servers in the editor, Discard returns to the unchanged rule', status: 'proposal #1292' });

const settings = {
  id: 'N',
  name: 'Settings',
  short: 'Tabs General, Connection, Routing, About; Routing at two depths — Standard on simple and Advanced; DNS is part of Routing; rule groups say where they apply; the Add rule wizard, New group; on the phone Routing is its own screen.',
  note: 'Both depths edit the same data: an ordered list of rule groups (My rules is the default group, the user’s own groups and each provider’s group), each with rules, Split tunneling, Geo files and DNS; outside the groups, Catch All and FakeIp. A provider group applies only on its provider’s servers, a user’s own group on every server or on the marked server groups (in Advanced); the first group that applies wins, DNS is the first applying group that sets it; «What applies» shows what is in effect for a server. Standard is a projection: what it cannot show is not deleted, it is counted as the link «N more rules in Advanced mode». Layout: no more than one level of containers inside a page, a section is an overline and rows; the main sections do not collapse; controls in a row are one height on one axis; spacing only 24, 12 and 8, card padding 16 (12 on the phone), page side inset 24 on desktop and 16 on the phone; a frame shows the initial scroll, except scrolled steps, where the crop falls between rows. Adding in Standard is the «Add rule» wizard: drawer F12 on desktop, sheet F6 with no × on the phone. Edits take hold by themselves: while connected the app reconnects a moment after the last one (K16). A selected control (segment, chip) is green, a selected row is a neutral surface3 fill with no ring; an outcome choice takes the outcome’s colour. The group rows, Applies to, the reset rows, Delete and the view are drafts for the copywriter.',
  steps: [],
  rows: [
    { name: 'Desktop · simple', size: '744 × 730', note: 'Rail 56 of two items, home and settings, settings active; a tab bar of General, Connection (connection mode only), Routing, About, and a status bar the full window width at the bottom. Each tab is a column of 656 at the left inset, Routing lists are F19 blocks; Routing is Standard: no Catch All, Geo files or table, DNS SERVER as the last section. The Add rule wizard is drawer F12.', w: '744px', h: '730px', r: '16px', frames: [...settingsFrames('NS', [[1, 1]]), reduceMotionFrame('NS16'), styledFrame('NS17', 'Advanced settings off in its own block, Home style thumbnails in place (Button selected, the pointer over Table) and Connect button (Glitch Dog), Interface scale is a select'), styledFrame('NS18', 'Home style: List — no Connect button row'), styledFrame('NS21', 'pressing the Interface scale select — four scales, 1 marked; the choice closes the list, the scale changes afterwards'), { id: 'NS22', label: 'Window and tray (K49, flow W) — «Minimize to tray on close» on, «Launch at sign-in» and «Connect on launch» off, in their own block after the app’s look; the page scrolled to the last blocks, the pointer over the second', status: 'approved 2026-12-05 B-0147' }, ...settingsFrames('NS', [[8, 44], [9, 52], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [10, 65], [11, 66], [12, 68], [13, 71]]), proxyFrame('NS31', 'Proxy panel, the port in use — the field’s ring and the row’s second line in danger'), leftOutFrame('NS36', 'password'), proxyFrame('NS30', 'Connection mode, Proxy with the kill switch on — «Kill switch blocks the proxy» as the mode row’s second line'), proxyFrame('NS35', 'Connection mode, System proxy — the same line under it', 22), ...settingsFrames('NS', [[14, 73], [15, 74]]), killSwitchFrame('NS24', 'the connection block under the mode’s holds it alone, off, the pointer on the row'), keepFrame('NS25', 'turning it on, step 1 of 2: the neutral dialog over Connection, the step bars over the icon, Cancel and Turn on'), keepFrame('NS28', 'step 2 in the same dialog: the block on, «Keep kill switch on?» counting 15 s down, Turn off and Keep'), keepFrame('NS29', 'no answer in 15 s: the switch back off, toast «Kill switch is off. It was not kept.»'), killSwitchFrame('NS26', 'Launch at sign-in turned off while it is on: toast «Kill switch stays on after a restart» with Show over General'), killSwitchFrame('NS27', 'after Show: Connection, the focus on the switch’s row (F19 focus)'), communityFrame('NS23'), geoWaitFrame('NS37', 'coming'), geoWaitFrame('NS38', 'there'), geoWaitFrame('NS39', 'failed')] },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'Four tabs, no status bar. Routing is Advanced: a groups column of 256 between insets of 24 (Catch All and FakeIp on top) and a content column with an inset of 24, each scrolls on its own and is shown from the start.', w: '1180px', h: '730px', r: '16px', frames: [styledFrame('NP37', 'Advanced settings on, Engine and the strategies under it, Home style thumbnails in place (Table) and Connect button (Power Comet), Interface scale is a select'), ...settingsFrames('NP', [[1, 1], [18, 44], [24, 52], [30, 60], [2, 2], [19, 45], [27, 57], [28, 58], [29, 59], [15, 37], [16, 38], [17, 39], [35, 69]]), proxyFrame('NP43', 'Connection mode, System proxy with the kill switch on — the same warning; the kill switch is the connection block’s first row; Disable IPv6 has no line', 22), proxyFrame('NP44', 'Connection mode, System proxy — no line in Advanced, no kill switch row while the switch is off, and Disable IPv6 with no line', 22), ...settingsFrames('NP', [[36, 74], [3, 9], [6, 12], [8, 20], [33, 63], [34, 64], [4, 10], [5, 11], [25, 54], [26, 55], [9, 22], [10, 23]]), ...groupFrames(false), ...settingsFrames('NP', [[12, 25], [13, 29], [14, 30], [20, 46], [21, 47], [22, 48], [23, 49]]), chainBack('NP62'), ...settingsFrames('NP', [[31, 61], [32, 62], [7, 8]]), killSwitchFrame('NP39', 'on, the connection block’s first row, no line under the label'), killSwitchFrame('NP40', 'Launch at sign-in turned off while it is on: the toast with Show over General'), killSwitchFrame('NP41', 'after Show: Connection, the focus on the switch’s row'), keepFrame('NP42', 'no answer in 15 s: the switch back off, the toast over Connection'), communityFrame('NP38'), geoWaitFrame('NP45', 'comingAdvanced'), geoWaitFrame('NP46', 'failedAdvanced'),
      hwidFrame('NP47', 'the number under the switch, change and copy at the end of its line; the pointer on copy'),
      hwidFrame('NP48', 'just copied: the button confirms it'),
      hwidFrame('NP49', 'changing it asks first'),
      hwidFrame('NP50', 'just changed: the new number, the button confirms it'),
      hwidFrame('NP51', 'switching off asks first'),
      hwidFrame('NP52', 'not shared: the number stays, muted'), dnsLeakFrame('NP63')] },
    { name: 'Mobile', size: '390 × 844', note: 'General, four links and About. Each link opens a screen under the back header. The bottom bar stays on Settings. The two modes share Interface and Notifications (UM9).', w: '390px', h: '844px', r: '0px', frames: [{ id: 'NM1', label: 'Settings, Standard' }, { id: 'NM69', label: 'Settings, Advanced' },
      pageFrame('NM52', 'every choice but the scale stands on the page, in three blocks: Home style and Connect button; App theme, Interface scale and Reduce motion; Disguise as app'),
      pageFrame('NM53', 'List picked: the Connect button row has left'),
      pageFrame('NM54', 'a finger on List: the tile is surface3, the ring still on Button'),
      pageFrame('NM55', 'Power Comet picked: the ring moved, nothing opened or closed'),
      pageFrame('NM56', 'Light Rose picked: the page repainted where it stood, the name under the label with it'),
      pageFrame('NM51', 'Reduce motion on (K40)'),
      pageFrame('NM57', 'pressing Interface scale — sheet F6 with no ×, four scales, 1 in effect; the page’s one sheet'),
      pageFrame('NM58', '1.25 picked — the sheet closed, the app under the system status bar at scale 1.25'),
      pageFrame('NM59', 'the page at its end: Disguise as app, its line and three tiles, Glitch in effect'),
      { id: 'NM60', label: 'Disguise as app, no session — only the window closes (proposal #1261)' },
      { id: 'NM87', label: 'Disguise as app, VPN connected — the VPN stays on', status: 'proposal #1261' },
      { id: 'NM86', label: 'Disguise as app, proxy running — the proxy stays on', status: 'proposal #1261' },
      ...settingsFrames('NM', [[27, 44], [34, 52], [35, 53], [2, 14], [33, 51], [36, 56], [40, 60], [28, 45], [37, 57], [38, 58], [39, 59], [3, 15], [4, 16], [5, 17], [6, 18], [7, 19], [23, 40], [8, 21], [24, 41], [25, 42], [26, 43], [29, 46], [30, 50], [31, 47], [32, 49]]), chainBack('NM98'), ...settingsFrames('NM', [[9, 26], [10, 27], [41, 63], [42, 64], [43, 20], [11, 22], [12, 23]]), ...groupFrames(true), ...settingsFrames('NM', [[14, 28], [15, 29], [16, 30], [17, 31], [18, 32], [19, 33], [20, 34], [21, 35], [22, 36], [44, 65], [45, 67], [46, 66], [64, 68], [49, 71]]), proxyFrame('NM63', 'Proxy panel, the port in use'), leftOutFrame('NM65', 'password'), ...settingsFrames('NM', [[48, 70], [50, 72]]), killSwitchFrame('NM62', 'not connected: the row has no value, ↗ still opens Android’s VPN settings, after the VPN consent where it is missing (OM21)', 'approved 2026-12-22 #892'), communityFrame('NM61'), geoWaitFrame('NM70', 'coming'), geoWaitFrame('NM71', 'there'), geoWaitFrame('NM72', 'failed'), geoWaitFrame('NM73', 'comingAdvanced'), geoWaitFrame('NM74', 'failedAdvanced'), dnsLeakFrame('NM106'),
      hwidFrame('NM75', 'Advanced: the number under the switch, change and copy at the end of its line'),
      hwidFrame('NM76', 'changing it asks first'),
      hwidFrame('NM77', 'just changed: the new number, the button confirms it'),
      hwidFrame('NM78', 'switching off asks first'),
      hwidFrame('NM79', 'not shared: the number stays, muted')] },
    { name: 'Mobile · Interface at 360 × 780', size: '360 × 780', note: 'K14, #1239: a row of 304 holds three tiles 8 apart.', w: '360px', h: '780px', r: '0px', frames: [pageFrame('NM83', 'the page from its start')] },
    { name: 'Mobile · Interface at 360 × 640', size: '360 × 640', note: 'K14, #1239.', w: '360px', h: '640px', r: '0px', frames: [pageFrame('NM84', 'the first screen ends in App theme'), pageFrame('NM85', 'scrolled: the last two blocks clear of the bottom bar')] },
    { name: 'Mobile · small phone, large text', size: '320 × 480', note: 'Text size 2.0, #909.', w: '320px', h: '480px', r: '24px', frames: [
      pageFrame('NM66', 'Disguise as app, the confirmation — «Cancel» does not fit half the card, so the answers stand one above the other, Switch on top'),
      pageFrame('NM67', 'the page at its end — «Fast Weather» does not fit its tile, so the tiles are a column, the name beside the icon; Home style and Connect button do the same'),
      { id: 'NM68', label: 'Routing, Standard — the bar and the size under «Downloading…», the tag under a value it does not fit beside', status: 'approved 2026-12-22 #909' },
      hwidFrame('NM81', 'the row at its end, a number of 36 characters wrapping at its dashes'),
      hwidFrame('NM82', 'changing it: the answers one above the other, what the card says scrolls'),
    ] },
    { name: 'Android TV', size: '960 × 540', note: 'K32, K35; screens under Settings with a back button in the bar. Licences come from About (TV27).', w: '960px', h: '540px', r: '0px', frames: [
      { ...chainBack('TV211'), label: 'Route to, proposed remote layout only. Back opens the question on Cancel. OK or Back keeps editing. Right, then OK discards. Standard TV Settings has no chain editor.' },
      { id: 'TV40', label: 'Open-source licences, a screen under Settings — D-pad: ↑↓ the rows (OK opens the text, TV41); ↑ from the first row — «Settings» in the bar; Back — About, the licences row' },
      { id: 'TV41', label: 'The Mihomo licence, a screen under the list — D-pad: on the text, ↑↓ scroll; ↑ at the start of the text — «Licences» in the bar; Back — the list on Mihomo' },
      { id: 'TV165', label: 'About, the Telegram group — its address written out after the versions, to read, with no focus (a TV has no browser to hand it to); the D-pad on Collect diagnostics, ↑↓ the rows as in TV27', status: 'approved 2026-12-09 B-0687' },
    ] },
    { name: 'Tablet', size: '1280 × 800', note: 'K36: drawer F12 at touch reach, instead of a sheet.', w: '1280px', h: '800px', r: '16px', frames: [
      { id: 'TB19', label: 'Settings › Connection, Proxy — the Proxy row opened the proxy panel in the touch drawer on the right; copying the login was confirmed by the button itself; ×, a tap on the scrim or the system back close it', status: 'approved 2026-12-17 #34' },
      leftOutFrame('TB40', 'login'),
      { id: 'TB18', label: 'Settings › About, Open-source licences — the list in the drawer on the right, rows of 56; a tap on a row opens the text in the same drawer with ←' },
      communityFrame('TB36'),
      geoWaitFrame('TB44', 'coming'),
      geoWaitFrame('TB45', 'there'),
      geoWaitFrame('TB46', 'failed'),
    ] },
  ],
};

XP.flows.N = settings;

// #61, disguise. The launcher and the two surfaces Android draws.
settings.rows.push({
  name: 'Mobile · Disguise as app', size: '390 × 844', w: '390px', h: '844px', r: '0px',
  note: 'Proposal #61, disguise. K14 narrows the claim to the Home screen. The system examples show which words the app supplies. Android controls the surrounding labels and layout.',
  frames: [
    { id: 'NM99', label: 'The Home screen name and icon, Glitch selected' },
    { id: 'NM100', label: 'Fast Weather, no session. The warning comes before Switch' },
    { id: 'NM101', label: 'The VPN stays on. Android still identifies Glitch' },
    { id: 'NM102', label: 'A running proxy keeps its own status' },
    { id: 'NM103', label: 'Only the ongoing notification. Android names Glitch above the live state, traffic and Disconnect' },
    { id: 'NM104', label: 'The installed app in Android VPN settings is still Glitch. A press opens session details' },
    { id: 'NM105', label: 'Android session details. The session is called VPN' },
  ].map((frame) => ({ ...frame, status: 'proposal #61' })),
});
