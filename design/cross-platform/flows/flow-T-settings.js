// Area: tv | TV23–TV28, TV93, TV31, TV32, TV36–TV39, TV45–TV48, TV60, TV61, TV66–TV68, TV106, TV107, TV119, TV120, TV174, TV175, TV181–TV183, TV204–TV207 · Android TV, Settings, the
// diagnostics and Info: flow T's row of frames and their labels, drawn by screens/T-tv-settings.jsx.
// The strings are the design's documentation.

const labels = {
  23: 'Settings, Interface — a plain list with no blocks: Language and App theme with a value and ›, Reduce motion — a switch. D-pad: ↑↓ the rows; OK (or →) on Language — the choice in place (TV24), on App theme — the same (TV106); OK on Reduce motion toggles; ← the sections; ↑ from the first row — navigation in the lead',
  93: 'Settings, Interface, Reduce motion on — D-pad on the Reduce motion row (Reduce motion, K40): OK toggles, Home is in the new look at once; ↑ App theme',
  119: 'Settings, Interface per K43 — no Home style (TV Home is one), a Connect button row with the value Power Comet (the default on TV); D-pad on it, OK opens the choice',
  120: 'Connect button — the looks in place with thumbnails, Power Comet in effect, D-pad on Glitch Dog: moving changes nothing, OK applies',
  24: 'OK on Language — the choice opened in place, in main: above it «Interface» (where Back and ← lead) and a title; the sections in the lead, Interface marked. D-pad: ↑↓ the six languages (the one in effect is marked with a radio and in focus on entry); OK applies and returns to the Language row; Back and ← — to the row with no change; ↑ from the first — nowhere',
  25: 'Settings, Routing — a plain list with no blocks and no overlines. D-pad: ↑↓ Routing mode › (the choice in place, TV107), Ads and trackers (OK toggles), Split tunneling › (screen TV60), DNS server › (the choice in place, TV39); ← the sections',
  26: 'Settings, Announcements — a plain list of switches. D-pad: ↑↓ the providers, OK toggles; ← the sections',
  27: 'Settings, About — a plain list: versions to read, with no focus, then the Telegram group\'s address, also with no focus; Collect diagnostics and Open-source licences — rows with ›. D-pad: on Collect diagnostics, OK — diagnostics (TV37); ↓ — Open-source licences, OK — their screen (TV40, flow N); ← the sections',
  28: 'Diagnostics, step 3, the result — D-pad: «Send» in focus, OK — the «Send to another device» link (TV29); ← «Settings» in the bar; ↓ the list (scroll); Back or «Settings» — «Discard the report?»',
  31: 'Info — D-pad: the rows Logs and Routing Inspector — in the lead under the navigation, like the Settings sections; ↑↓ through them, OK opens; ↑ from Logs — navigation; card K22 in main does not take focus',
  174: '#933 — TV31 on a server whose certificate is not checked: K8’s mark after the protocol in the K22 card, which takes no focus. D-pad: as TV31',
  175: '#934 — Settings › Connection, the D-pad on Share HWID with providers: K15’s switch, on by default, between Start automatically and Change HWID. D-pad: OK — on, it asks first (TV206); off, it turns on in place, no toast; ↑ — Start automatically; ↓ — Change HWID (TV204); ← and Back — the sections',
  204: '#1179 — ↓ from TV175: Change HWID, the number in force as its second line, to read off the screen; no copy, a TV has nothing to paste it into. D-pad: OK — asks first (TV205); ↑ — Share HWID with providers; ↓ — TLS fingerprint',
  205: '#1179 — OK on Change HWID: the dialog. D-pad: on Cancel; → Change. OK on Change — back on the row, the new number in its second line; Cancel and Back — the row, unchanged',
  206: '#1179 — OK on the switch while it is on: the dialog. D-pad: on Cancel; → Turn off. OK on Turn off — back on the switch, off (TV207); Cancel and Back — the switch, on',
  207: '#1179 — not shared: the switch is off, Change HWID keeps the number. D-pad: on the switch, OK turns it on, with no question',
  32: 'Logs, the D-pad has moved up into the bar — D-pad: focus on «Info» (OK = Back — to Info, focus on the Logs row); → Send (the device link, TV33); ↓ the level (←→ Off / Errors / Info / Debug), then the rows, scrolling. The screen opens with focus on the level',
  36: 'Routing Inspector — D-pad: the screen opens on the outcome tab in effect (All); ←→ the tabs, the list follows at once; ↓ the rows, scrolling; ↑ — the bar: «Info», → Send (the device link, with «Hide app names», as TV33); Back — Info',
  37: 'Diagnostics, step 1 — D-pad: ↑↓ the providers (OK sets the radio and moves focus to Run), Check addresses (OK expands), Run; ↑ from the first row — «Settings» in the bar; Back — About',
  38: 'Diagnostics, step 2, the run — D-pad: Stop in focus (OK — stop and go to the result); ← «Settings»: that also stops and leads to the result; Back — the same',
  39: 'OK on DNS server — the K19 choice in place, under «Routing» and a title; Custom last, its own address on the second line. D-pad: ↑↓ the servers and Custom; OK on a ready one applies and returns to the DNS server row; OK on Custom — the typing overlay (TV46); Back and ← — to the row with no change',
  181: 'Ads and trackers just turned on, its geo file is coming — «Downloading…», the bar and the size as the row’s second line. No toast yet. D-pad: stays on the row; ↑↓ and ← as in TV25; OK turns the preset off and the line goes',
  182: 'The geo file is there — the line is gone, the rule takes hold by itself and the D-pad stays on the row',
  183: 'The geo file did not come — the reason in danger as the row’s second line; no toast, the preset stays on. D-pad: stays on the row; OK turns the preset off, OK again turns it on and fetches the file',
  45: 'Diagnostics, step 1, OK on a check address — the K34 typing overlay over TV37: the screen under a scrim, a «Check addresses» panel with the field in focus sits on the system keyboard. D-pad: on the keyboard; ← → move the caret, where the D-pad is on the field; ↑ ↓ nowhere. Done writes and closes, focus — on that address’s row; the first Back hides the keyboard (TV48)',
  46: 'DNS server in place, OK on Custom, no address of its own yet — the typing overlay over the page: «DNS server», an empty field with a placeholder, under it the K19 format line. D-pad: on the keyboard. Done (or Save with no keyboard) with an address that can be read selects Custom and returns to the DNS server row in Routing; on an empty one — as Cancel: to the Custom row, the choice does not change; the first Back hides the keyboard, the second — as Cancel',
  47: 'DNS server, Done or Save with an address that cannot be read — the overlay stays: a danger ring and «Not a DNS server address» in the message line, the keyboard in place (after Save it comes back on its own); typing clears the error. The first Back hides the keyboard, the second or Cancel close: Custom is not selected, the saved address is the previous one',
  48: 'The first Back over TV45 — the system hid the keyboard, the panel stays with what was typed and in the same place, under the field Cancel and Save, focus on Save. D-pad: ← → Cancel / Save; ↑ — the field, OK on it brings the keyboard back (TV45); OK on Save writes, as Done; Cancel and a second Back close without writing — the address stays the previous one; focus — on that address’s row',
  60: 'Split tunneling, a screen under Settings — from the Split tunneling row in Routing. In the lead «Hide system apps» (checkbox F3, on by default, not remembered) and under it the rule type — the choice rows «Bypass VPN» and «Through VPN», like the Standard lists; Routing mode is All through VPN, so the screen opened on Bypass VPN. In main the apps by name in one F19 block under the overline «Choose apps», checked ones do not rise; the ones in the Bypass VPN list are checked. Twitch is in Through VPN: «Moves from Through VPN», checking it moves it. D-pad: the screen opens on the first row, here it is on Spotify; ↑↓ through the rows (one per press, holding — key repeat), OK sets or clears the check, the row does not leave; ← — the lead row the D-pad left (the first time — the type in effect); ↑ from the first row — «Settings» in the bar; Back and «Settings» — to the Split tunneling row; the ticks take hold together',
  61: '«Hide system apps» is off — D-pad on it: the list is every package by name, system ones among the apps (Chromecast built-in — what a cast from the phone goes through; it has nothing you can launch). The list starts again from the top. D-pad: OK — hide again; ↓ — the rule type; → — the first row of the list; ↑ — «Settings» in the bar; Back — to the Split tunneling row',
  66: 'OK on TLS fingerprint in Connection (TV158) — the choice in place, as for the language (TV24): under «Connection» and a title, «From the server» and the K15 names at Engine Auto, K16 choice rows, the one in effect marked with a radio. The list is longer than the column and runs under its bottom into a fade. A shared setting, with no per-provider choice (the person’s decision 2026-11-23). D-pad: the level opens on the one in effect; ↑↓ through the names, the list scrolls with the focus; OK applies and returns to the TLS fingerprint row; Back and ← — to the row with no change',
  106: 'OK on App theme — four themes in place, under «Interface» and a title, each with a swatch of its colour at the start (K14). D-pad: it moved down onto Light Rose — moving changes nothing, Dark is in effect; OK applies the theme at once and returns to the App theme row; Back and ← — with no change',
  107: 'OK on Routing mode — two modes in place, under «Routing» and a title; All through VPN is in effect, D-pad on Selected only. OK applies and returns to the Routing mode row; Back and ← — with no change',
  67: '↓ from «Bypass VPN» onto «Through VPN» — moving changes nothing: the ring and the hover fill are on «Through VPN», the radio and the list stay on Bypass VPN. Rejected: segments — arrows on them change the choice, and → to the list would switch the type on the way. D-pad: OK — select (TV68); ↑ — «Bypass VPN», another ↑ — «Hide system apps»; → — the first row of the list; Back — to the Split tunneling row',
  68: 'OK on «Through VPN» — the radio moved, the list was read again: the same rows in the same order, Twitch is checked, and Kodi, Plex and VLC are in Bypass VPN: «Moves from Bypass VPN», checking one moves it. Focus stayed on the pressed row. D-pad: ↑ «Bypass VPN» (OK — switch back); → — the first row of the list; Back — to the Split tunneling row',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV28: 'approved 2026-11-16 B-0469', TV31: 'approved 2026-11-16 B-0469', TV45: 'approved 2026-11-19 B-0469',
  TV48: 'approved 2026-11-19 B-0469',
  TV23: 'approved 2026-12-01 B-0593', TV93: 'approved 2026-12-01 B-0593', TV119: 'approved 2026-12-02 B-0618', TV120: 'approved 2026-12-02 B-0618', TV24: 'approved 2026-12-01 B-0593',
  TV106: 'approved 2026-12-01 B-0593', TV66: 'approved 2026-12-01 B-0593', TV39: 'approved 2026-12-01 B-0593',
  TV46: 'approved 2026-12-01 B-0593', TV47: 'approved 2026-12-01 B-0593', TV25: 'approved 2026-12-01 B-0593',
  TV107: 'approved 2026-12-01 B-0593', 
  TV174: 'approved 2026-12-23 #933',
  TV204: 'approved 2026-12-25 #1179', TV205: 'approved 2026-12-25 #1179', TV206: 'approved 2026-12-25 #1179', TV207: 'approved 2026-12-25 #1179',
  TV181: 'approved 2026-12-23 #1001', TV182: 'approved 2026-12-23 #1001', TV183: 'approved 2026-12-23 #1001',
  TV26: 'approved 2026-12-01 B-0593', TV27: 'approved 2026-12-01 B-0593',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · Settings, diagnostics and Info', size: '960 × 540', note: 'K35: a section is a plain list, the choice opens in place; the bar with the back button on the screens — K32.', w: '960px', h: '540px', r: '0px', frames: [23, 93, 119, 120, 24, 106, 175, 204, 205, 206, 207, 66, 25, 107, 39, 46, 47, 60, 61, 67, 68, 181, 182, 183, 26, 27, 37, 45, 48, 38, 28, 31, 174, 32, 36].map(frame) },
);
