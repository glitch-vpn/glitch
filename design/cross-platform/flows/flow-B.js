// Area: tablet | Cross-platform app — flow B, the app on an Android tablet («Tablet»): the step rules, the frame labels and the
// frames the views draw for it. The views read it from XP.flows; the strings are the design's
// documentation. Every frame's label says what a finger does on it.

const tabletSteps = [
  { n: '1', name: 'When, and the grid', rule: 'K36. The tablet layout is a window from 840 wide and from 480 high; otherwise (portrait, a phone on its side, a split screen) it is the phone\'s shell. The frame is 1280 × 800, the system bars are 24, and the side margins are 24. The TV grid: a band of 56 (the logo; F5 at the top, Add, QR, the bell), lead 320 and main 888. Under 1024, lead 240, the mascot at D 168, countries 160.' },
  { n: '2', name: 'Home by touch', rule: 'K36, TB1–TB10, TB42, TB43. Home\'s parts from the TV, at touch density: rows of 56, icon-btn 32 with a hit area of 48, no focus rings; a tap where the TV has focus. The shelf is paged by a swipe and then stands; the list and the countries column scroll on their own. ★ and the ping are on every row; a long press opens the row\'s F18 menu; the provider\'s ⋮ is in the head, and also by a long press on the tile. There is no «+» tile: Add and QR are in the band. A search stands under the head (TB42, TB43).' },
  { n: '3', name: 'Settings, Info and containers', rule: 'K36, TB11–TB15, TB24. Settings is the section list in the lead and the section in main, the phone\'s F19 blocks in a column of 640; Routing is a section. Info is the K22 card in the lead, and the Logs and Routing Inspector tabs with the phone\'s stream actions and rows in main; on Routing Inspector, where the pause would be, recording stands (the status, and Start recording or Stop), and the outcome tabs and the search are one line under them (TB24). Every F6 sheet is an F12 drawer on the right, at touch reach; with the keyboard up the drawer ends above it. As they are: the K30 notification centre, the F13 dialog, the F8 toast.' },
  { n: '4', name: 'Portrait and a small screen', rule: 'K36, TB16, TB17, TB25. Portrait is the phone\'s shell, the content in a column of at most 500, centred (the width of the F6 sheet), the header and the navigation full width. Landscape 960 × 600 is the same grid, with lead 240, the mascot at D 168 and the countries column at 160; in main at 648 the Routing Inspector tab row, with recording, Clear and Share, fits in Russian (TB25).' },
];

const tabletLabels = {
  1: 'Home, not connected — a tap on the mascot connects; a tap on a tile opens its servers; a tap on a row selects the server; a swipe on the shelf pages it',
  2: 'Home, connected — Auto is selected (surface3), Amsterdam 1 is the tunnel\'s node («Connected»); the bell has an unread dot',
  3: 'A tap on Germany in the countries column — the list has moved to Germany, the column stays; the country in view is surface3',
  4: 'The Favourites tile — Favourites\' Auto is pinned under the head, as a provider\'s, with no strategy caption (a tap selects it); below, the favourites of every provider, the provider and the protocol on the second line; a tap on ★ removes it; no countries column and no ⋮',
  5: 'The Auto tile — the row for Auto across all providers, with Update all and Ping all to its right, and nothing under it',
  6: 'A long press on Amsterdam 2 — the row is pressed, and under it the F18 menu: Remove from favourites, Check ping; an own server also has Rename, Edit config, Share, Send to TV and Delete',
  7: 'Ping all is running (#725, a proposal) — the button reads «Stop» with the ring gauge of the share measured in the icon\'s slot, named «Stop ping, 1,800 of 4,241», and holds Ping all\'s width; a tap ends the run; a loader in the ping slot of the ones not measured yet, each giving way to its number or n/a as it lands; the row order does not change; a stopped run leaves the ones not reached as they were',
  8: 'Ten subscriptions, the shelf under a finger — the row has moved by two and a half tiles, cut tiles on both sides, the thumb visible while the row moves; Example VPN (open) is halfway off to the left',
  57: 'Three subscriptions near their end, the shelf in Russian — the count in two lines beside a ping, in one where there is none; every tile 152 × 72; a tap opens the tile\'s servers',
  9: 'No servers — the mascot at 60 % and not pressable, the K3 empty state with «Add configuration» in main, no shelf',
  10: 'The provider\'s ⋮ in the head — the K10 F18 menu: Account, Support, Details, Send to TV, Delete; the same menu by a long press on the tile',
  11: 'Settings › Interface — the sections in the lead (a tap selects), in a column of 640 Advanced settings and the phone\'s page with its choices in place, Language among them, the theme swatches at the row\'s end',
  12: 'Settings › Routing, Standard — the phone\'s Routing screen as a section; the column scrolls on its own',
  13: 'Language — the choice in a drawer on the right, F18 items at 48, the current one with check; ×, the scrim or back closes it',
  14: 'Info › Logs — the K22 card in the lead; the tabs, and at the right pause, Clear, Share; the level and the search on one line; the phone\'s rows full width, and a tap opens the details in a drawer',
  15: 'Add configuration with the keyboard — the link is pasted and read (K7, step 2.2), and the drawer ends above the keyboard: the title, the field and Paste are in view',
  16: 'Portrait 800 × 1280 — the phone\'s shell: the header, the mascot and K9, a column of 500 with the server button and the subscription status, F5 at the bottom',
  17: 'Landscape 960 × 600 — lead 240, the mascot at D 168, countries 160; the list shows Auto and about four servers',
  24: 'Info › Routing Inspector, recording — at the end of the tab row, where Logs has pause, Clear and Share: «4:12 left» and Stop, then Clear and Share; under them the outcome tabs and the search on one line; the phone\'s rows full width, and a tap opens the details in a drawer',
  25: 'Routing Inspector, 960 × 600, in Russian — the longest line: recording stopped, «1 284 маршрута» and «Начать запись», Clear and Share; the tab row fits with about 16 to spare (in German, about 30); in Russian, only the tab row and the toolbar, as in IP12',
  20: 'Power Comet and Reduce motion, Home, not connected — a tap on the power button connects; the logo in the band stands still',
  21: 'Power Comet and Reduce motion, Home, connecting — the contour and the sign are yellow, nothing moves; the tap is blocked',
  22: 'Power Comet and Reduce motion, Home, connected — a tap on the button disconnects',
  23: 'Power Comet and Reduce motion, Home, error — a tap on the button retries',
  26: 'Reduce motion, Home, not connected — the mascot stands still; a tap on the mascot connects; the logo in the band stands still',
  27: 'Reduce motion, Home, connecting — four loader bars at full height, nothing moves; the tap is blocked',
  28: 'Reduce motion, Home, connected — the dog on one frame of its own glitch; a tap disconnects',
  29: 'Reduce motion, Home, error — the RETRY mascot stands still; a tap retries',
  30: 'Reconnecting, Home — the mascot in connecting\'s look (a yellow dog, the loader), under it «Reconnecting», Amsterdam 1, the timer in muted-fg, no traffic; a tap disconnects and stops the attempts',
  31: 'Reconnecting, Home, Reduce motion — the mascot stands still, four loader bars at full height; a tap disconnects',
  32: 'Reconnecting, Home, Power Comet — a closed yellow contour and the sign; a tap disconnects',
  33: 'Reconnecting, Home, Power Comet and Reduce motion — the same button, the logo in the band stands still; a tap disconnects',
  34: 'My own servers open, a long press on Proxy at work — the row is pressed, and over it the F18 menu (seven items fit only above the last row): Add to favourites, Check ping, Rename, Edit config, Share, Send to TV, Delete',
  35: 'Edit config — K7\'s editor filled with the server\'s config in the touch drawer on the right, the Endpoint typed over, Save on; × or the scrim with a change not saved asks «Discard changes?»',
  37: 'Home, Proxy mode, not connected — «Proxy not running» under the mascot; a tap on the mascot starts it',
  38: 'Home, Proxy mode, connected — the address for apps is a link in the state\'s place; a tap opens what an app needs (TB39); the server\'s row says «Proxy»',
  39: 'Home, Proxy mode, the address open — Address, Login, Password with copy and Copy as URL in the touch drawer on the right; ×, the scrim or back closes it',
  41: 'Info on a server whose certificate is not checked — TB14, K8’s mark after the protocol in the K22 card',
  42: 'Search inside the open provider, the keyboard up — the shelf and the head give way to the results',
  43: 'Search across every server from the Auto tile — results by country, each naming its provider',
  47: 'Geo files coming, not connected — «Geo files Downloading…» after the traffic in the provider\'s head, the dates giving way; a tap on the mascot connects without those rules',
  48: 'Geo files did not come, connected — «Not downloaded yet»; a tap on Update fetches them again',
  49: 'Geo files are there and taken up — the dates are back, nothing is said',
  50: 'Geo files coming, Auto open with one provider, not connected — after the number of servers «Example VPN Geo files Downloading…»; a tap on Update all fetches again',
  51: 'Geo files did not come, a server picked from Favourites, connected — the note led by the provider\'s name; a tap on it, Refresh in it, fetches them again',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TB1: 'approved 2026-12-01 B-0477', TB2: 'approved 2026-12-01 B-0477', TB3: 'approved 2026-12-01 B-0477', TB4: 'approved 2026-12-03 B-0646',
  TB5: 'approved 2026-12-15 #735', TB6: 'approved 2026-12-01 B-0477', TB7: 'approved 2026-12-15 #725', TB8: 'approved 2026-12-27 #1237',
  TB9: 'approved 2026-12-01 B-0477', TB10: 'approved 2026-12-01 B-0477', TB12: 'approved 2026-12-01 B-0477',
  TB14: 'approved 2026-12-01 B-0477', TB15: 'approved 2026-12-01 B-0477', TB16: 'approved 2026-12-01 B-0477',
  TB17: 'approved 2026-12-01 B-0477',
  TB24: 'approved 2026-12-01 B-0477', TB25: 'approved 2026-12-01 B-0477',
  TB20: 'approved 2026-11-30 B-0579', TB21: 'approved 2026-11-30 B-0579', TB22: 'approved 2026-11-30 B-0579', TB23: 'approved 2026-11-30 B-0579',
  TB26: 'approved 2026-12-02 B-0618', TB27: 'approved 2026-12-02 B-0618', TB28: 'approved 2026-12-02 B-0618', TB29: 'approved 2026-12-02 B-0618',
  TB30: 'approved 2026-12-02 B-0630', TB31: 'approved 2026-12-02 B-0630', TB32: 'approved 2026-12-02 B-0630', TB33: 'approved 2026-12-02 B-0630',
  TB34: 'approved 2026-12-09 B-0691', TB35: 'approved 2026-12-09 B-0691',
  TB41: 'approved 2026-12-23 #933',
  TB57: 'approved 2026-12-27 #1237',
  TB42: 'approved 2026-12-23 #69', TB43: 'approved 2026-12-23 #69',
  TB47: 'approved 2026-12-23 #1012', TB48: 'approved 2026-12-23 #1012', TB49: 'approved 2026-12-23 #1012',
  TB50: 'approved 2026-12-24 #1012', TB51: 'approved 2026-12-24 #1012',
  TB37: 'approved 2026-12-17 #34', TB38: 'approved 2026-12-22 #34', TB39: 'approved 2026-12-22 #34',
};

const tabletFrame = (n) => ({ id: 'TB' + n, label: tabletLabels[n], status: status['TB' + n] });

const tabletRange = (from, to) => Array.from({ length: to - from + 1 }, (_, i) => from + i);

XP.flows.B = {
  id: 'B',
  name: 'Tablet',
  short: 'The app on an Android tablet: in landscape, the TV Home for a finger, Settings and Info as a list and a detail, a drawer instead of a sheet; in portrait, the phone\'s shell.',
  note: 'The tablet (B-0477, the code is B-0478). Landscape — from 840 wide and 480 high — takes the TV Home grid (K32, K33) at touch density: the phone\'s tokens, targets of 48, no focus rings, a tap instead of focus, a swipe along the shelf. Portrait is the phone\'s shell. The decisions and the rejected options are in the K36 rules.',
  steps: tabletSteps,
  rows: [
    { name: 'Tablet · Home, landscape', size: '1280 × 800', note: 'K36; Home\'s parts are K33 at touch density.', w: '1280px', h: '800px', r: '16px', frames: tabletRange(1, 10).map(tabletFrame) },
    { name: 'Tablet · Home, subscriptions near their end', size: '1280 × 800', note: 'K33 «Near a subscription\'s end», #1237.', w: '1280px', h: '800px', r: '16px', frames: [tabletFrame(57)] },
    { name: 'Tablet · Home, search', size: '1280 × 800', note: 'K36, K42’s search on the tablet, #69.', w: '1280px', h: '800px', r: '16px', frames: [42, 43].map(tabletFrame) },
    { name: 'Tablet · Home, Power Comet and Reduce motion', size: '1280 × 800', note: 'K40: the still logo and Power Comet at 160 (Connect\'s own look; the mode no longer puts it in place of the mascot, B-0618), B-0579; approved 2026-11-30 (q32), the button redrawn flat at the person\'s note the same day (B-0599).', w: '1280px', h: '800px', r: '16px', frames: tabletRange(20, 23).map(tabletFrame) },
    { name: 'Tablet · Home, Reduce motion', size: '1280 × 800', note: 'K40: the still logo and the still mascot, F4 still at D 217, B-0618; approved 2026-12-02 (q66).', w: '1280px', h: '800px', r: '16px', frames: tabletRange(26, 29).map(tabletFrame) },
    { name: 'Tablet · Home, the link lost', size: '1280 × 800', note: 'K9 «Reconnecting», B-0630, a proposal: the mascot at D 217 and Power Comet at 160 in connecting\'s look, in motion and still.', w: '1280px', h: '800px', r: '16px', frames: tabletRange(30, 33).map(tabletFrame) },
    { name: 'Tablet · Home, Proxy mode', size: '1280 × 800', note: 'K9, K15, K22, K42, #34, approved 2026-12-17, the server’s row 2026-12-22: flow S step 30.', w: '1280px', h: '800px', r: '16px', frames: tabletRange(37, 39).map(tabletFrame) },
    { name: 'Tablet · Home, a provider\'s geo files still coming', size: '1280 × 800', note: 'K4 «Geo files of the provider», #1012: flow S step 33.', w: '1280px', h: '800px', r: '16px', frames: [47, 48, 49, 50, 51].map(tabletFrame) },
    { name: 'Tablet · Edit config', size: '1280 × 800', note: 'B-0691, a proposal: an own server\'s options and K7\'s editor in the touch drawer (flow S step 28, the K7 rules).', w: '1280px', h: '800px', r: '16px', frames: [34, 35].map(tabletFrame) },
    { name: 'Tablet · Settings, Info and containers', size: '1280 × 800', note: 'K36; the blocks are the phone\'s (K13–K21, K22, K23), the drawer is F12 touch.', w: '1280px', h: '800px', r: '16px', frames: [...tabletRange(11, 14), 41, 15, 24].map(tabletFrame) },
    { name: 'Tablet · portrait', size: '800 × 1280', note: 'K36: the phone\'s shell.', w: '800px', h: '1280px', r: '16px', frames: [tabletFrame(16)] },
    { name: 'Tablet · small landscape', size: '960 × 600', note: 'K36: lead 240, the mascot at D 168.', w: '960px', h: '600px', r: '16px', frames: [tabletFrame(17), tabletFrame(25)] },
  ],
};
