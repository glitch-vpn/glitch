// Area: servers | S · Server selection («Server selection»): flow S's head, the frame labels and the rows of frames the views draw
// for it. Its steps are in flow-S-steps-choice.js, flow-S-steps-favourites.js, flow-S-steps-reduce-motion.js, flow-S-steps-reconnecting.js, flow-S-steps-comet-motion.js, flow-S-steps-connect-stops.js, flow-S-steps-edit-config.js, flow-S-steps-kill-switch.js, flow-S-steps-geo-files.js and flow-S-steps-proxy.js, which load after this file and
// add to `steps`. The views read it from XP.flows; the strings are the design's documentation.

const serverLabels = { 16: 'Favourites', 17: 'Server options', 18: 'Ping of one server', 19: 'The last star removed', 20: 'After leaving Favourites', 21: 'Favourites\' Auto', 22: 'A server from Favourites', 12: 'Home, Proxy mode', 15: 'Home, Proxy mode, address open', 13: 'Mode chip', 14: 'Mode chip, menu', 9: 'Home, launch', 10: 'Own servers, measuring ping', 11: 'Own server, rename', 1: 'Home, not connected', 2: 'Home, connected', 6: 'Home, own server, not connected', 7: 'Home, own server, connected', 3: 'Provider choice', 4: 'Server choice', 5: 'Share an own server' };
const frames = (prefix, stepNumbers, names) => stepNumbers.map((n) => ({ id: prefix + n, label: names[n] }));
// Reduce motion's Home (K40, flow S step 24), in its four states, beside the Home frames: Power Comet with the still
// wordmark, which the person approved with the mode (q32; the button redrawn flat at their note the same day, B-0599),
// and the mascot standing still, which the mode draws now that it swaps nothing (B-0618).
const REDUCE_MOTION_STATES = ['not connected', 'connecting', 'connected', 'error'];
const reduceMotionFrames = (prefix, first) => REDUCE_MOTION_STATES.map((state, i) => ({ id: prefix + (first + i), label: 'Power Comet and Reduce motion, Home, ' + state, status: 'approved 2026-11-30 B-0579' }));
const stillMascotFrames = (prefix, first) => REDUCE_MOTION_STATES.map((state, i) => ({ id: prefix + (first + i), label: 'Reduce motion, Home, ' + state + ' — the mascot stands still', status: 'approved 2026-12-02 B-0618' }));
// The link lost under a running session (K9 Reconnecting, flow S step 25, B-0630): the running mascot, the still one,
// Power Comet, and Power Comet with Reduce motion.
const RECONNECTING_LOOKS = ['mascot', 'mascot still (Reduce motion)', 'Power Comet', 'Power Comet and Reduce motion'];
const reconnectingFrames = (prefix, first) => RECONNECTING_LOOKS.map((look, i) => ({ id: prefix + (first + i), label: 'Reconnecting, Home — ' + look + ': connecting\'s look, K9 «Reconnecting»', status: 'approved 2026-12-02 B-0630' }));
// Connect taking the pointer (desktop) or a finger (phone) while it connects (flow S step 27, B-0610): the mascot, Power Comet.
const CONNECT_STOPS_LOOKS = ['mascot: F4 hover over the loader, the frame cycles', 'Power Comet: the track lightens under the running comet'];
const connectStopsFrames = (prefix, first) => CONNECT_STOPS_LOOKS.map((look, i) => ({ id: prefix + (first + i), label: 'Connecting, ' + (prefix === 'SM' ? 'finger' : 'pointer') + ' on Connect — ' + look + '; a press stops the attempt', status: 'approved 2026-12-03 B-0610' }));
// Power Comet's comet outside Reduce motion (K40, flow S step 26, B-0620): the moments of a lap and of each outcome.
const COMET_MOMENTS = ['connecting, 300 ms: the lap starts at 12 o\'clock, the tail grows out', 'connecting, the lap runs: the head at 250°, the tail 120°', 'Connected arrives at 250°: the comet runs on to 12 and speeds up, K9 is already Connected', 'Connected, Impulse: the head at 12, the green contour and the sign come in over 100 ms, a ring of 2 px goes outward', 'Error mid-lap: the comet fades where it stands, the broken contour comes in', 'Disconnect mid-lap: the comet fades where it stands, the sign turns blue'];
const cometMotionFrames = (prefix, first) => COMET_MOMENTS.map((moment, i) => ({ id: prefix + (first + i), label: 'Power Comet in motion, Home — ' + moment, status: 'approved 2026-12-02 B-0620' }));
// Edit config of an own server (flow S step 28, B-0691), a proposal: the editor opened, a change, what a Save refuses,
// the toast while connected, the dialog on closing.
const EDIT_CONFIG_FRAMES = {
  SS: [[33, 'Edit config from an own server\'s options: K7\'s editor in the drawer with ←, the Endpoint typed over, Save on'], [34, 'Edit config: a bare address saved — unsupported format under the field'], [35, 'Edit config saved on the connected server: the drawer closed, toast «Applies on next connection» with Reconnect']],
  SP: [[26, 'Edit config from an own server\'s ⋮ in the table: K7\'s editor in a drawer of its own, Save on'], [27, 'Edit config saved on the connected server: toast «Applies on next connection» with Reconnect']],
  SM: [[47, 'Edit config from an own server\'s options: K7\'s editor filled with its config in the sheet with ←, Save off'], [48, 'Edit config: the Endpoint typed over, Save on'], [49, 'Edit config: a bare address saved — unsupported format under the field'], [50, 'Edit config: three links saved — 3 servers found, keep one'], [51, 'Edit config: another own server\'s link saved — Already in My own servers'], [52, 'Edit config saved on the connected server: the sheet closed, toast «Applies on next connection» with Reconnect'], [53, 'Edit config closed with a change not saved: F13 «Discard changes?»']],
};
const editConfigFrames = (prefix) => EDIT_CONFIG_FRAMES[prefix].map(([n, label]) => ({ id: prefix + n, label, status: 'approved 2026-12-09 B-0691' }));
// The kill switch holding traffic (flow S step 29, K15, B-0186), approved 2026-12-09 (q159).
const KILL_SWITCH_FRAMES = {
  SS: [[36, 'Home, not connected, the kill switch holds: «Internet blocked by kill switch» in the empty name line'], [37, 'Home, error, the kill switch holds: the line under the server'], [38, 'Update all with one subscription: «Download blocked by Kill switch» with Allow (K3)']],
  SP: [[28, 'Home, not connected, the kill switch holds: the line 16 after the state in the details']],
  SM: [[54, 'Home, not connected after a session that saw Android’s lockdown: the line in the empty name line']],
};
const killSwitchFrames = (prefix) => KILL_SWITCH_FRAMES[prefix].map(([n, label]) => ({ id: prefix + n, label, status: 'approved 2026-12-09 B-0186' }));
// Home in a proxy mode (flow S steps 30 and 31, K9, K15, #34), approved 2026-12-17.
const PROXY_FRAMES = {
  SS: [[39, 'Home, Proxy mode, not connected: «Proxy not running»'], [40, 'Home, Proxy mode, Connect refused: the port in use — the error and its toast'], [41, 'Home, Proxy mode, Connect refused: the kill switch blocks the proxy — not running, the kill switch’s line and the toast'], [42, 'Home, System proxy mode, Connect refused by Windows — not running and the toast']],
  SP: [[29, 'Home, Proxy mode, not connected: «Proxy not running» in the details, the mode chip with no address'], [31, 'Home, System proxy mode, connected: the session\'s facts whole, the address beside the mode chip', 'approved 2026-12-22 #828'], [33, 'Home, System proxy mode, not connected, the kill switch holds: its line wraps under the state, and the values are whole', 'approved 2026-12-22 #828']],
  SM: [[55, 'Home, Proxy mode, not connected: «Proxy not running»'], [56, 'Home, Proxy mode, Connect refused: the port in use — the error and its toast']],
};
const proxyHomeFrames = (prefix) => PROXY_FRAMES[prefix].map(([n, label, status = 'approved 2026-12-17 #34']) => ({ id: prefix + n, label, status }));
// The server changed under a connection that stays up (K9 Switching, flow S step 32, #840): the frames the person approved on
// 2026-12-17, and the ones drawn after it — the refused switch, Power Comet's look and the new server up — which are proposals.
const SWITCH_LABELS = {
  SS43: 'The visor shows the loader while the tunnel stays up. A press disconnects.',
  SS48: 'Connected to the selected server. The timer starts over in the bar below.',
  SS45: 'The previous server is active again. The toast confirms its name.',
  SS46: 'Power Comet: the contour and the sign stay green, the comet of connecting runs on the contour in green, «Switching» under it',
  SS47: 'Power Comet and Reduce motion: the closed green contour stands, «Switching» under it',
  SP30: 'The selected row and «Switching to Drexel» in the details identify the requested server.',
  SM57: 'The status reads «Switching» and the green dog shows the loader. A tap disconnects.',
  SM59: 'The same with Reduce motion: the dog on one frame, the loader\'s bars at full height',
  SM60: 'The previous server is active again. The toast confirms its name.',
  SM61: 'Power Comet: the contour and the sign stay green, the comet of connecting runs on the contour in green, «Switching» under it',
  SM62: 'Power Comet and Reduce motion: the closed green contour stands, «Switching» under it',
  SM63: 'The new session starts its own timer and traffic totals.',
};
const SWITCH_NEW = ['SS45', 'SS46', 'SS47', 'SS48', 'SM60', 'SM61', 'SM62', 'SM63'];
const switchFrames = (prefix) => Object.keys(SWITCH_LABELS).filter((id) => id.startsWith(prefix)).map((id) => ({ id, label: SWITCH_LABELS[id], status: SWITCH_NEW.includes(id) ? 'proposal #840' : 'approved 2026-12-17 #840' }));

// Home while a provider's geo files are still coming (K4, flow S step 33, #1012).
const GEO_FILES_LABELS = {
  SM64: 'Geo files coming, not connected: «Geo files Downloading…» in the date\'s place',
  SM65: 'Geo files coming, connected without the rules',
  SM66: 'Geo files did not come: «Not downloaded yet» and Refresh',
  SM67: 'Geo files coming, a provider with neither traffic nor a date: the note over the server\'s button, nothing moves',
  SM73: 'Geo files are there, connected without the rules: the date is back, the toast «Applies on next connection» with Reconnect',
  SM74: 'Geo files did not come, a phone of 360: the bar gives way, the figures stay',
  SM75: 'Geo files did not come, text size 2.0: the note on a line of its own under the traffic, its state with Refresh under the name; the mascot and its status scroll',
  SM76: 'Geo files coming, Auto with one provider, not connected: the note over the server\'s button, led by the provider\'s name',
  SM77: 'Geo files did not come, Auto with one provider, a phone of 360: the note in German, the longest of the six languages, on one line with Refresh',
  SM78: 'Geo files did not come, Auto with one provider, text size 2.0: the note a line of the column, its state with Refresh under the name; the mascot and its status scroll',
  SS49: 'Geo files coming, not connected: «Geo files Downloading…» in the date\'s place',
  SS50: 'Geo files did not come, connected: «Not downloaded yet» and Refresh',
  SS55: 'Geo files are there, connected without the rules: the date is back, the toast «Applies on next connection» with Reconnect',
  SS56: 'Geo files coming, Auto with one provider, not connected: the bar already names the provider, whose servers are the whole pool, and says it there',
  SP35: 'Geo files coming, the table: in the group\'s header, in the count\'s place',
  SP36: 'Geo files did not come, the table: «Not downloaded yet» in the header, whose Refresh fetches them again',
};
const GEO_FILES_NARROW = ['SM74', 'SM75', 'SM77', 'SM78'];
const GEO_FILES_POOL = ['SM76', 'SM77', 'SM78', 'SS56'];
const geoFilesFrame = (id) => ({ id, label: GEO_FILES_LABELS[id], status: GEO_FILES_POOL.includes(id) ? 'approved 2026-12-24 #1012' : 'approved 2026-12-23 #1012' });
const geoFilesFrames = (prefix) => Object.keys(GEO_FILES_LABELS).filter((id) => id.startsWith(prefix) && !GEO_FILES_NARROW.includes(id)).map(geoFilesFrame);

const serverSelection = {
  id: 'S',
  name: 'Server selection',
  short: 'Home disconnected and connected, the provider choice and its server, Share of an own server — simple, advanced, mobile.',
  note: 'Home with a selected server, and the choice in two steps: the provider, then its server. On desktop simple both steps run in one F12 drawer (536) on the right — the servers replace the providers, and ← goes back; on the phone one F6 sheet without × does the same. Home stays under the flat overlay scrim, no blur. In advanced there is no separate choice: the K12 server table stands on Home. A selected row is a neutral fill one step above hover (surface3), no ring and no colour; only the controls stay green — the Automatic chip, the segments. The user\'s location is nowhere: K9 names the server, and with no connection the line is empty. Each engine has its own balancer strategy, set in Settings (NP1, NM33); Auto rows have no menu, and the caption names the pool engine\'s strategy (Least ping for xray, URL test for mihomo).',
  steps: [],
  rows: [
    { name: 'Desktop · simple', size: '744 × 730', note: 'A rail of 56 on the left, two items — home and settings; at the bottom the bottom-status-bar (K4) across the window. Mascot F4 217 — the top of its box is 82 from the body, then 24 to the K9 status, then 24 to select-server-btn F5 desktop 361 with Change. The choice is an F12 drawer over the status bar; the body does not narrow and slides left with the drawer (SIMPLE_SLIDE), scrim 152 (744 − rail 56 − drawer 536); what does not fit lies under the panel.', w: '744px', h: '730px', r: '16px', frames: [...frames('SS', [1, 2], serverLabels), ...reduceMotionFrames('SS', 19), ...stillMascotFrames('SS', 23), ...reconnectingFrames('SS', 27), ...connectStopsFrames('SS', 31), ...frames('SS', [3, 4, 5], serverLabels), { id: 'SS7', label: serverLabels[12] }, { id: 'SS8', label: serverLabels[15] }, ...frames('SS', [9, 10, 11, 12, 13], { 9: serverLabels[16], 10: serverLabels[17], 11: serverLabels[18], 12: serverLabels[19], 13: serverLabels[20] }), { id: 'SS14', label: serverLabels[21] }, { id: 'SS15', label: serverLabels[22] }, { id: 'SS16', label: 'An own server\'s options: Send to TV after Share' }, { id: 'SS17', label: 'Send to TV from a subscription\'s options: the subscription chosen, Address and Code' }, { id: 'SS18', label: 'Send to TV from the options: To <TV>, Send active' }, ...editConfigFrames('SS'), ...killSwitchFrames('SS'), ...proxyHomeFrames('SS'), ...switchFrames('SS'), ...geoFilesFrames('SS')] },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'The server table, 680 (K5 + K12), runs past the bottom of the window and scrolls; on the right the mascot F4 152, the K5 details and SUBSCRIPTIONS (K4). The choice is made in the table, so there are no steps 3 and 4; Share of an own server is an F12 drawer over the table (SP3).', w: '1180px', h: '730px', r: '16px', frames: [...frames('SP', [1, 2], serverLabels), { id: 'SP32', label: 'Home, connected, an IPv6 address written out in full: two lines, never cut', status: 'approved 2026-12-22 #828' }, { id: 'SP34', label: 'Home, connected to a server whose certificate is not checked: K8’s mark in the details, none in the table', status: 'approved 2026-12-23 #933' }, ...reduceMotionFrames('SP', 14), ...stillMascotFrames('SP', 18), ...reconnectingFrames('SP', 22), { id: 'SP3', label: serverLabels[5] }, { id: 'SP5', label: serverLabels[13] }, { id: 'SP6', label: serverLabels[14] }, ...frames('SP', [7, 8, 9, 10], { 7: serverLabels[17], 8: serverLabels[18], 9: serverLabels[19], 10: serverLabels[20] }), { id: 'SP11', label: serverLabels[21] }, { id: 'SP12', label: serverLabels[22] }, { id: 'SP13', label: 'An own server\'s options: Send to TV after Share' }, ...editConfigFrames('SP'), ...killSwitchFrames('SP'), ...proxyHomeFrames('SP'), ...switchFrames('SP'), ...geoFilesFrames('SP')] },
    { name: 'Mobile', size: '390 × 844', note: 'The choice column is pinned to the bottom of the body, 10 above the navigation container: select-server-btn F5 mobile 361 and, only when the selected server\'s provider has a subscription, the K4 status 8 under it (mobile-refill, 370, 32). With the status the button is at y 618–674 and the line at 682–714; an own server (SM6, SM7) has no subscription and no line, nothing is reserved for it, and the button is at y 658–714. The mascot and K9 are centred in the body above the column; navigation is three items. The choice is an F6 sheet without ×, by content up to 80 % (675), and then the body scrolls.', w: '390px', h: '844px', r: '0px', frames: [...frames('SM', [9, 1, 2], serverLabels), ...reduceMotionFrames('SM', 27), ...stillMascotFrames('SM', 31), ...reconnectingFrames('SM', 35), ...connectStopsFrames('SM', 45), ...cometMotionFrames('SM', 39), ...frames('SM', [6, 7, 3, 4, 10, 11, 5, 12], serverLabels), { id: 'SM13', label: serverLabels[15] }, ...frames('SM', [14, 15, 16, 17, 18], { 14: serverLabels[16], 15: serverLabels[17], 16: serverLabels[18], 17: serverLabels[19], 18: serverLabels[20] }), { id: 'SM19', label: 'Home, Favourites\' Auto' }, { id: 'SM20', label: 'Favourites, Auto selected' }, { id: 'SM21', label: 'A server from Favourites, the provider choice' }, { id: 'SM22', label: 'A server from Favourites, favourites open' }, { id: 'SM23', label: 'An own server\'s options: Rename, Share, Send to TV, Delete' }, { id: 'SM24', label: 'Send to TV from an own server\'s options: the server chosen, Address and Code' }, { id: 'SM25', label: 'Send to TV from the options: To <TV>, Send active' }, { id: 'SM26', label: 'Send to TV from a subscription\'s options: the subscription chosen, Address and Code' }, ...editConfigFrames('SM'), ...killSwitchFrames('SM'), ...proxyHomeFrames('SM'), ...switchFrames('SM'), ...geoFilesFrames('SM')] },
    { name: 'Mobile 360, and large text', size: '360 × 780', note: 'K4 «Geo files of the provider», #1012: the longest note where the line is short; SM75 and SM78 at text size 2.0.', w: '360px', h: '780px', r: '24px', frames: GEO_FILES_NARROW.map(geoFilesFrame) },
  ],
};

// The frames that draw Favourites' rows, their second line the provider and then the protocol (B-0646).
const FAVOURITES_ROW_FRAMES = ['SS9', 'SS12', 'SM14', 'SM17', 'SM20', 'SM22'];
// Ping all while it runs is a stop (#725, a proposal; K8 «Ping all runs»).
const PING_ALL_STOP_FRAMES = {
  SM10: 'Own servers, Ping all running — pulse is the stop, its ring gauge at 2 of 5 measured (accessibility name «Stop ping, 2 of 5»), a tap ends the run; the three rows not measured yet keep the loader in their ping slot, the two measured show their new number, and the order holds',
};
// The proxy modes' first drawing (steps 12 and 15), approved 2026-12-17 (#34), and the advanced mode chip (step 13), which is
// not yet.
const PROXY_MODE_STATUS = { SS7: 'approved 2026-12-17 #34', SS8: 'approved 2026-12-17 #34', SM12: 'approved 2026-12-17 #34', SM13: 'approved 2026-12-17 #34', SP5: 'approved 2026-12-17 #34', SP6: 'approved 2026-12-17 #34' };
serverSelection.rows.forEach((row) => row.frames.forEach((frame) => {
  if (FAVOURITES_ROW_FRAMES.includes(frame.id)) frame.status = 'approved 2026-12-03 B-0646';
  if (frame.id in PROXY_MODE_STATUS) frame.status = PROXY_MODE_STATUS[frame.id];
  if (frame.id in PING_ALL_STOP_FRAMES) Object.assign(frame, { label: PING_ALL_STOP_FRAMES[frame.id], status: 'approved 2026-12-15 #725' });
}));

XP.flows.S = serverSelection;
