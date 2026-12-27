// Area: servers | Cross-platform app — flow L, Home with Play («Home with Play», approved 2026-12-01 B-0605): the step
// rules, the frame labels and the frames the views draw for it. The views read it from XP.flows; the
// strings are the design's documentation.

const playSteps = [
  { n: '1', name: 'Play in the bottom bar', rule: 'K42. A round button of 56 beside the F5 pill, 12 apart, the two centred together, on every tab. The sign is the action: play_arrow connects and retries, stop ends the session (the person, q47); the contour is the state, as Power Comet\'s is in K40, and the sign is always the contour\'s colour: a blue play on a neutral ring at rest, yellow while connecting, disconnecting and reconnecting, green while connected, danger with a break after an error. The look is «Lens»: a fill in the tone of the mascot\'s lens (q52). A tap on Stop while connecting cancels the attempt (q53; the behaviour is B-0610). With no servers, and before the core\'s first status, it is at 0.4 and not pressable. Nothing in the button moves, in any mode. Every state, and the screen reader, are in the Play/Stop section of the K42 card.' },
  { n: '2', name: 'A narrow screen', rule: 'K42, LM9, LM25. If the pill, the 12 and the button do not fit between the margins of 16 (the language and the font scale set the pill\'s width; in English at 100 % the row needs 310, in Turkish 336), the pill stands centred on its own, and Play floats over the page at the right edge: 16 from the screen\'s edge and 16 above the top of the pill.' },
  { n: '3', name: 'The state at the top of the page', rule: 'K42. There is no mascot (and no Power Comet) and no server-choice button; under the header are the K9 status, with the session time and the traffic, and the chosen server: the flag and the name in headline, in every state, and at rest this is what Play will connect. On the phone and the tablet in portrait the block is a band on surface across the page, a line under it (proposal #1241). Not connected or after an error while the kill switch holds (K15, flow S step 29), «Internet blocked by kill switch» stands after the state, in room that is empty whenever nothing is connected (LM36–LM39, LS17, LS18, LB2, LB3); with no servers it is all that is left of the block (LS19).' },
  { n: '4', name: 'Servers on the page — phone', rule: 'K42, LM1–LM8, LM14, LM15. The servers part of TV Home (K33), in the phone\'s column at touch density, with no shelf: the provider is chosen in the head — the name with an arrow, and a tap opens the sheet «Choose a provider» with K10\'s choice rows (q44, C). Under the head, with Update, Ping all and ⋮ as icons, are the search inside the provider, Auto, the countries column turned into a tab strip, and the servers by country with ★; the ping of one server is in the F18 menu of a long press, as in the K11 sheet (q43). What stays over the servers while they scroll follows the room (proposal #1240; K42 «What stays while the servers scroll»): from 660 of free height the state and the provider\'s block — head, search, countries (LM7, LM54); from 524 the block alone (LM55, LM56, LM59); lower, nothing (LM57, LM58). It holds from 300 to 412.' },
  { n: '5', name: 'Desktop Standard and the tablet in portrait', rule: 'K42, LS1, LS2, LS4, LB1. Desktop has no bottom bar — navigation is the rail — and Play stands at the start of the status block. On the left, a column of 176: search over all servers, and a tree of providers, with the open provider\'s countries under it (q45, A); on the right, the head with ⋮, Auto with Update and Ping all, and the servers at the remote\'s density under a mouse; the K4 strip at the bottom, as in Standard. The tablet in portrait is full width, inside the tablet\'s margins of 24 (q57), at K36\'s touch density: the provider in the head and a sheet, every fact, Update and Ping all in words, search inside the provider, Auto full width and under it the countries as a column of 200 beside the servers at 536, as in landscape and on TV (LB1; the phone\'s countries strip over the servers was rejected, q60); the bar with Play is centred.' },
  { n: '6', name: 'Turning it on in Settings', rule: 'K14, K42, LM10, LS3. A switch row in Interface, after Reduce motion: on the phone, on the tablet and in Standard on desktop (in Advanced the list is already the table, so there is no row). The word is a placeholder for the copywriter: «Server list on Home»; there is no description — the title already says what changes (q61).' },
  { n: '7', name: 'Search (q49)', rule: 'K42, LM14, LM15, LM20–LM22, LS4, LS8, LS9. Phone: under the provider\'s head, an F2 search «Search in Example VPN», only inside the open provider, as in K11; while the field has text, Auto and the countries strip give way to the results, a flat list of K11 rows by ping; with no matches, the K3 heading «No servers found». Search over all servers is the K10 search at the top of the providers\' sheet; its results are rows with the provider on the second line, under country headings. Desktop: the search «Search all servers» at the top of the providers\' column, over all servers; Ctrl+F puts the caret in it, Esc clears it; the results take the servers\' place on the right, under country headings, with the provider on the second line; the open provider\'s branch collapses. The words are drafts for the copywriter.' },
  { n: '8', name: 'A tap while connecting, and the sign\'s morph', rule: 'B-0610 and B-0619, approved 2026-12-03 (q80, q81, q83). Connecting and reconnecting take the pointer, a press and the focus, as the other states do: the contour is 1 wider under the pointer and 2 wider under a finger, and focus is the F1 ring outside; a tap stops the attempt (LS12, LM26). The screen reader\'s label while connecting is «Cancel connection», in Russian «Отменить подключение», and while reconnecting it is Disconnect (K9). Outside Reduce motion the sign morphs between play and stop (a triangle and a square, four points each), and the colour of the sign, the contour and the lens follows — 200 ms, GlitchMotion.stateDuration, on stateCurve (ease); the error\'s break comes in and leaves as a crossfade over the same 200 ms. Under Reduce motion nothing in the button moves: the change is immediate. The morph\'s steps are in K42, and the live page is design/explorations/B-0619-play-glyph-morph.html.' },
];

const playLabels = {
  LM32: 'Geo files — the open provider\'s files are coming: «Geo files Downloading…» after the traffic, in the date\'s place',
  LM33: 'Geo files — they did not come: «Not downloaded yet»; Refresh is the provider\'s, beside its name',
  LM34: 'Geo files, a phone of 360 — they did not come: the bar gives way, the traffic\'s figures stay',
  LM35: 'Geo files, a phone of 320 at text size 2.0 — they did not come: the note alone in the head, its state under the name; Refresh is beside the provider\'s name',
  LM40: 'Geo files, Auto open with one provider, not connected — they are coming: after the number of servers the note, led by the provider\'s name; Refresh is Update all',
  LM41: 'Geo files, a server picked from Favourites, connected — they did not come: the note led by the provider\'s name, with a Refresh of its own; the number of servers gives way',
  LM42: 'Geo files, Favourites on a phone of 360 — the note in German, the longest of the six languages: the state with Refresh goes under the name',
  LM43: 'Geo files, Auto on a phone of 320 at text size 2.0 — the number of servers gives way, the state goes under the name',
  LS20: 'Geo files, Auto open with one provider, not connected — they are coming: the head says it, led by the provider\'s name; the bar names the provider already, and does not say it again',
  LS21: 'Geo files, a server picked from Favourites, connected — they did not come: the head says it with a Refresh of its own, the bar does not repeat it',
  LS15: 'Geo files — the open provider\'s files are coming: «Geo files Downloading…» after the traffic, the dates giving way',
  LS16: 'Geo files — they did not come: «Not downloaded yet»; Refresh is the provider\'s, beside Auto',
  LM1: 'Not connected — a tap on Play connects to Amsterdam 1 (selected, surface3); a tap on the provider\'s name in the head opens the providers\' sheet; a tap on a row selects the server; a tap on a country in the strip scrolls the list',
  LM2: 'Connecting — the contour and the stop sign are yellow; a tap cancels the attempt (q53, B-0610); nothing moves',
  LM3: 'Connected — the status «Connected», with the time and the traffic at the top; the contour and stop are green, and a tap disconnects; Amsterdam 1 shows «Connected» in place of the protocol',
  LM4: 'Error — the status «Error» in danger, a red contour with a break at the top right, the play sign, and a tap retries',
  LM5: 'The start, before the core\'s first status — «Collecting information», and the saved choice is named; Play is at 0.4 and not pressable',
  LM6: 'No servers — no status block, the K3 empty state with «Add configuration» in the centre; Play at 0.4',
  LM7: 'The list scrolled to Germany (proposal #1240) — the state and the provider\'s block stay, a line under the countries; Auto has gone up with the list',
  LM54: '360 × 780, scrolled — 732 of free height: four servers fit under both, so the state and the provider\'s block stay',
  LM55: '360 × 640, at rest — the state is a band under the header, apart from the provider; the same page as on a taller phone: nothing tells the cases apart until the list scrolls',
  LM56: '360 × 640, scrolled — 592 of free height: the state has gone up under the header, the provider\'s block stays with three servers or more under it; Play keeps the state\'s colour',
  LM57: 'A phone on its side, 780 × 360, at rest — 312 of free height',
  LM58: 'A phone on its side, scrolled — nothing stays but the header and the bar: fewer than three servers would fit',
  LM59: '360 × 780 at text size 1.5, scrolled — the rows and the blocks have grown, so the state gives up its place first',
  LM60: '360 × 640, the search with the keyboard up — the keyboard does not count, so the field stays where it is; the bar is away',
  LM8: 'A long press on Amsterdam 2 — the row is pressed, and under it the F18 menu: Remove from favourites, Check ping',
  LM9: 'A narrow screen, 300 (a 360 phone at the largest screen size) — Play over the bar, at the right edge; the rows keep ★',
  LM10: 'Settings › Interface — the row «Server list on Home» is on (the words are placeholders); on the Settings tab, Play stands in the bar the same way',
  LM11: 'Reduce motion, connecting — the logo in the header stands still; Play is the same as without the mode, because nothing in it moves',
  LM14: '360 — the provider\'s name in the head, with an arrow, opens the sheet; under the head, search inside this provider',
  LM15: '360 — the sheet «Choose a provider»: the K10 search over all servers at the top, and under it K10\'s choice rows with a radio and the meta under the name; a tap shows the provider and closes the sheet',
  LM20: 'Search inside the provider — «Amst»: Auto and the countries strip have given way to the results, K11 rows by ping; Amsterdam 1 is selected (surface3); the keyboard is down (Done)',
  LM21: 'Search inside the provider, nothing found — «Tokyo»: the K3 heading «No servers found» in the middle of the results\' place',
  LM22: 'The providers\' sheet, the K10 search over all servers — «United»: the providers have given way to results under country headings, with the provider and the protocol on the second line; a tap selects the server, shows its provider and closes the sheet',
  LM23: 'Disconnecting — a yellow contour and the play sign: it already says what comes next; a tap connects once the stop is done; the status «Disconnecting»',
  LM24: 'Reconnecting after a drop — a yellow contour and stop, and a tap stops the attempts; the status «Reconnecting», the session time in muted-fg',
  LM25: 'A narrow screen at 300, connected — Stop floats over the bar at the right edge: a green contour, a green square',
  LS1: 'Desktop Standard, not connected — Play at the start of the status block; on the left the search and the providers\' tree, with Example VPN\'s countries under it; a click on Play connects to Amsterdam 1',
  LS2: 'Desktop Standard, connected — the pointer over Amsterdam 3: the row is surface2, and this server\'s ★ and ping are visible; the K4 strip with the session time is at the bottom',
  LS3: 'Desktop Standard, Settings › General — the row «Server list on Home» is on, after Reduce motion',
  LS4: 'Desktop Standard, connected — the pointer over SecureNet VPN in the tree (surface2); a click opens its servers on the right and its countries under it',
  LS8: 'Search over all servers — Ctrl+F has put the caret in, «United»: the results stand where the servers were, under country headings, with the provider and the protocol on the second line; the Example VPN branch is collapsed; the pointer over London 4 shows ★ and the ping',
  LS9: 'Nothing found — «Tokyo»: the K3 heading «No servers found» in the middle of the servers\' place; Esc clears the search',
  LS10: 'Desktop Standard, connecting — Play in the head: a yellow contour and stop; a click cancels the attempt',
  LS11: 'Desktop Standard, error — keyboard focus on Play: the F1 ring outside, the contour\'s break at the top right; Enter retries',
  LS12: 'Desktop Standard, connecting — the pointer on Play: the contour is 1 wider, a divider ring of 2; a click stops the attempt, the hint «Cancel connection» (B-0610)',
  LM26: 'Connecting — a finger on Play: the contour is 2 wider, a divider ring of 3; let go, and the attempt has stopped, the sign morphing into play (B-0610, B-0619)',
  LM27: 'Proxy mode, not connected — «Proxy not running» at the top',
  LM30: 'Proxy mode, connected — the mode, the address for apps as a link and the time; the server\'s row says «Proxy» in «Connected»\'s place; the traffic is in Info',
  LM31: 'A phone of 320 at text size 2.0, Proxy mode, connected — the time goes under the mode and its address, at the left edge; nothing in the line is cut',
  LS13: 'Desktop Standard, Proxy mode, not connected — «Proxy not running» beside Play',
  LM29: 'The new selection has a hollow dot and the last confirmed server keeps its filled dot. The stop square disconnects.',
  LS14: 'Desktop Standard, Proxy mode, connected — the address for apps as a link beside Play; a click opens the K22 drawer; the server\'s row says «Proxy»',
  LM36: 'Not connected, the kill switch holds — «Internet blocked by kill switch» after the state; the server and the list stand where they do without it (LM1)',
  LM37: 'Error, the kill switch holds — the line after «Error», strong-muted beside the state\'s danger-fg',
  LM38: 'A phone of 360, error, the kill switch holds and the provider\'s geo files did not come — the block says why there is no internet, the provider\'s head what its rules wait for',
  LM39: 'A phone of 320 at text size 2.0, not connected, the kill switch holds, the geo files did not come — the line goes under the state and wraps; nothing is cut',
  LS17: 'Desktop Standard, not connected, the kill switch holds — the line after the state, beside Play',
  LS18: 'Desktop Standard, error, the kill switch holds and the provider\'s geo files did not come',
  LS19: 'Desktop Standard, no servers, the kill switch holds — the state and the line alone at the top of the page, over the K3 empty state',
  LB2: 'Tablet, portrait, not connected, the kill switch holds — the line after the state',
  LB3: 'Tablet, portrait, error, the kill switch holds and the provider\'s geo files did not come',
  LB1: 'Tablet, portrait 800 × 1280, connected — full width inside the margins of 24: the provider in the head, Update and Ping all in words, the search, Auto; the countries as a column of 200 beside the servers, and the column and the list each scroll on their own; the bar with Play is centred. Approved (q60): a row is wide enough for the name, the ping, ★ and pulse, with no empty middle',
};

// LM22 and LS8 carry B-0646's provider and protocol line into the search results across every server.
const SEARCH_RESULT_FRAMES = ['LM22', 'LS8'];
const playFrame = (id) => ({ id, label: playLabels[id], status: SEARCH_RESULT_FRAMES.includes(id) ? 'approved 2026-12-03 B-0646' : 'approved 2026-12-01 B-0605' });
// The state's band (#1241) and what stays while the servers scroll (#1240). The band and LM7's scrolled page are drawn on
// every frame of this flow; a frame with a golden keeps the approval of what it was drawn for, and these carry the proposals.
const bandFrame = (id) => ({ id, label: playLabels[id], status: 'proposal #1241' });
const stickFrame = (id) => ({ id, label: playLabels[id], status: 'proposal #1240' });
const connectStopsFrame = (id) => ({ id, label: playLabels[id], status: 'approved 2026-12-03 B-0610' });
// Home with Play in a proxy mode (K9, K15, flow S step 30, #34), approved 2026-12-17; the running ones, with the mode's word on
// the server's row, 2026-12-22.
const proxyFrame = (id, day = 17) => ({ id, label: playLabels[id], status: `approved 2026-12-${day} #34` });
// The server changed under a connection that stays up (K9 Switching, flow S step 32, #840).
const switchFrame = (id) => ({ id, label: playLabels[id], status: 'approved 2026-12-17 #840' });
// The open provider's geo files still coming (K4 «Geo files of the provider», flow S step 33, #1012).
const GEO_FILES_POOL = ['LM40', 'LM41', 'LM42', 'LM43', 'LS20', 'LS21'];
const geoFilesFrame = (id) => ({ id, label: playLabels[id], status: GEO_FILES_POOL.includes(id) ? 'approved 2026-12-24 #1012' : 'approved 2026-12-23 #1012' });
// The kill switch holds traffic (K15, flow S step 29, #1021).
const killSwitchFrame = (id) => ({ id, label: playLabels[id], status: 'approved 2026-12-23 #1021' });

XP.flows.L = {
  id: 'L',
  name: 'Home with Play',
  short: 'Another Home, turned on in Settings, for people who came from Happ and INCY: Play in the bottom bar, the state at the top, the servers on the page — a part of TV Home.',
  note: 'B-0605, approved 2026-12-01 (q54): way 1 — the provider in the head, through a sheet on the phone, a tree of providers on desktop, the search, and the «Lens» button. Phone, desktop Standard, and the tablet in portrait. The decisions and the rejected options are in the K42 rules.',
  steps: playSteps,
  rows: [
    { name: 'Home with Play · phone', size: '390 × 844', note: 'K42; the list is K33 at phone density.', w: '390px', h: '844px', r: '24px', frames: [...['LM1', 'LM2', 'LM3', 'LM4', 'LM23', 'LM24', 'LM5', 'LM6', 'LM7', 'LM8', 'LM10', 'LM11'].map(playFrame), connectStopsFrame('LM26'), proxyFrame('LM27'), proxyFrame('LM30', 22), switchFrame('LM29'), geoFilesFrame('LM32'), geoFilesFrame('LM33'), geoFilesFrame('LM40'), geoFilesFrame('LM41'), killSwitchFrame('LM36'), killSwitchFrame('LM37')] },
    { name: 'Home with Play · phone 360 — provider and search', size: '360 × 780', note: 'K42; the providers\' sheet and the search.', w: '360px', h: '780px', r: '24px', frames: ['LM14', 'LM15', 'LM20', 'LM21', 'LM22'].map(playFrame) },
    { name: 'Home with Play · phone 360 × 780 — what stays while the servers scroll', size: '360 × 780', note: 'K42, #1240; LM59 at text size 1.5.', w: '360px', h: '780px', r: '24px', frames: ['LM54', 'LM59'].map(stickFrame) },
    { name: 'Home with Play · phone 360 × 640 — what stays while the servers scroll', size: '360 × 640', note: 'K42, #1240.', w: '360px', h: '640px', r: '24px', frames: [bandFrame('LM55'), stickFrame('LM56'), stickFrame('LM60')] },
    { name: 'Home with Play · phone on its side — what stays while the servers scroll', size: '780 × 360', note: 'K42, #1240.', w: '780px', h: '360px', r: '24px', frames: ['LM57', 'LM58'].map(stickFrame) },
    { name: 'Home with Play · narrow phone', size: '300 × 640', note: 'K42; Play over the bar.', w: '300px', h: '640px', r: '24px', frames: ['LM9', 'LM25'].map(playFrame) },
    { name: 'Home with Play · small phone, large text', size: '320 × 480', note: 'K42; text size 2.0, #909.', w: '320px', h: '480px', r: '24px', frames: [{ id: 'LM31', label: playLabels.LM31, status: 'approved 2026-12-22 #909' }] },
    { name: 'Home with Play · phone 360, geo files and the kill switch', size: '360 × 780', note: 'K42, K4 «Geo files of the provider», #1012; K15, #1021.', w: '360px', h: '780px', r: '24px', frames: [geoFilesFrame('LM34'), geoFilesFrame('LM42'), killSwitchFrame('LM38')] },
    { name: 'Home with Play · phone 320, large text, geo files and the kill switch', size: '320 × 640', note: 'K42, K4 «Geo files of the provider», #1012; K15, #1021; text size 2.0.', w: '320px', h: '640px', r: '24px', frames: [geoFilesFrame('LM35'), geoFilesFrame('LM43'), killSwitchFrame('LM39')] },
    { name: 'Home with Play · desktop Standard', size: '744 × 730', note: 'K42; the list is K33 at pointer density, the providers as a tree.', w: '744px', h: '730px', r: '16px', frames: [...['LS1', 'LS10', 'LS2', 'LS11', 'LS4', 'LS8', 'LS9', 'LS3'].map(playFrame), connectStopsFrame('LS12'), proxyFrame('LS13'), proxyFrame('LS14', 22), geoFilesFrame('LS15'), geoFilesFrame('LS16'), geoFilesFrame('LS20'), geoFilesFrame('LS21'), killSwitchFrame('LS17'), killSwitchFrame('LS18'), killSwitchFrame('LS19')] },
    { name: 'Home with Play · Tablet, portrait', size: '800 × 1280', note: 'K42, K36; full width, at touch density.', w: '800px', h: '1280px', r: '16px', frames: [playFrame('LB1'), killSwitchFrame('LB2'), killSwitchFrame('LB3')] },
  ],
};
