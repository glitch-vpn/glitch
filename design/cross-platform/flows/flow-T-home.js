// Area: tv | TV1–TV7, TV87–TV92, TV114–TV118, TV121–TV124, TV126, TV127, TV172, TV184–TV188 · Android TV, the shell and Home, Home in Reduce motion: flow T's rows of frames and
// their labels, drawn by screens/T-tv-home.jsx and, for TV184–TV188, screens/S-geo-files.jsx.
// The strings are the design's documentation.

const labels = {
  1: 'Home, not connected — D-pad: start on the mascot (a strong-muted ring on the visor in the bg band, and the F4 hover: the frame shimmers, the caption glitches as focus arrives); → the shelf; ↑ navigation above the mascot; ↓ the server in effect; OK connects; Back — the Exit dialog',
  2: 'Navigation in the lead — D-pad: ←→ Home / Info / Settings, the caption follows the focus (the active Home is blue, with no word); OK — to the page; ↓ the mascot; → from the last item — the shelf; Back — the mascot',
  3: 'Home, connecting — D-pad: focus on the mascot plays the F4 hover over the loader (the frame shimmers); OK stops the attempt; Back — up a level, from the mascot the Exit dialog (TV127)',
  4: 'Home, connected — D-pad: the mascot (OK — disconnect; the strong-muted ring in the bg band reads on the dog’s white art in the dark theme too, F4); → the shelf; ↓ the Auto row in effect; Amsterdam 1 — «Connected»',
  5: 'Home, error — D-pad: the mascot RETRY (OK — retry); → the shelf',
  6: 'Home, no servers — D-pad: the only button «Add configuration» (the mascot does not take focus); ↑ or ← — navigation in the lead; Back — the Exit dialog',
  7: 'Back on Home — D-pad: ←→ Cancel / Exit, focus on Cancel; Back = Cancel',
  87: 'Power Comet and Reduce motion, Home, not connected — D-pad: start on the power button (an F1 ring of 3 around the circle, 2 off the orbit, nothing moves); → the shelf; ↑ navigation; ↓ the server in effect; OK connects',
  88: 'Power Comet and Reduce motion, Home, connecting — D-pad: focus on the button, the outline and the glyph yellow, nothing moves; OK stops the attempt, Back — up a level (TV127)',
  89: 'Power Comet and Reduce motion, Home, connected — D-pad: the button (OK — disconnect); → the shelf; ↓ the Auto row in effect; Amsterdam 1 — «Connected»',
  90: 'Power Comet and Reduce motion, Home, error — D-pad: the button (OK — retry); → the shelf',
  91: 'Power Comet and Reduce motion, Home, focus on the Example VPN tile — the power button with no ring, at rest',
  92: 'Power Comet and Reduce motion, Home, connected, focus in the list on Amsterdam 2 — the shelf collapsed, the button with no ring; ← from the list — onto the button',
  114: 'Reduce motion, Home, not connected — the mascot is still; D-pad: start on the mascot, a ring on the visor in the bg band, the frame does not shimmer, the caption’s glitch shadow stands; → the shelf; ↑ navigation; OK to connect',
  115: 'Reduce motion, Home, connecting — the mascot is still, four loader bars at full height, the frame gold, the reticle a ring on the visor; OK stops the attempt, Back — up a level (TV127)',
  116: 'Reduce motion, Home, connected — the dog on one frame of its glitch; D-pad: the mascot (OK — disconnect); → the shelf; ↓ the Auto row in effect',
  117: 'Reduce motion, Home, error — the RETRY mascot is still (OK — retry); → the shelf',
  121: 'Reconnecting, Home — the mascot in the connecting look (a yellow dog, the loader), under it «Reconnecting», Amsterdam 1, the timer in muted-fg, no traffic; D-pad: focus on the mascot, OK disconnects and stops the attempts',
  122: 'Reconnecting, Home, Reduce motion — the mascot is still, four loader bars at full height; «Reconnecting» under it; OK disconnects',
  123: 'Reconnecting, Home, Power Comet — a closed yellow outline and glyph, «Reconnecting» under it; OK disconnects',
  124: 'Reconnecting, Home, Power Comet and Reduce motion — the same button, the logo in the lead is still; OK disconnects',
  126: 'Power Comet, Home, connecting — D-pad on the button: the comet runs over the light track inside the F1 ring; OK stops the attempt',
  127: 'Back while connecting — as always, up a level: from the mascot the dialog «Exit Glitch?», focus on Cancel; the body «The VPN stays on.» — the attempt goes on without the app; Back = Cancel',
  118: 'Reduce motion, Home, connected, focus in the list on Amsterdam 2 — the shelf collapsed, the mascot with no ring and still; ← from the list — onto the mascot',
  184: 'Geo files coming, not connected — «Geo files Downloading…» after the traffic in the provider\'s head, the dates giving way; the line takes no focus, and the D-pad stays on the mascot as it comes and goes; OK connects without those rules',
  185: 'Geo files did not come, connected — «Not downloaded yet»; D-pad: ↓ from the mascot to Auto, → to Update, OK fetches them again and the focus stays on Update',
  186: 'Geo files are there, connected without the rules — the dates are back; once the remote has been still for a second the toast «Applies on next connection» takes the focus on Reconnect; OK reconnects, Back closes it, and the focus returns to where it was',
  187: 'Geo files coming, Auto open with one provider, not connected — after the number of servers «Example VPN Geo files Downloading…»; the line takes no focus; D-pad: ↓ from the mascot to Auto, → to Update all',
  188: 'Geo files did not come, a server picked from Favourites, connected — the note led by the provider\'s name; the head has no Update; D-pad: → to the shelf, on to the Example VPN tile, ↓ to Auto, → to Update',
  172: 'Amsterdam 3 is selected and the visor shows the loader. The D-pad stays on the row. Left moves to the mascot and OK disconnects.',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV1: 'approved 2026-11-16 B-0469', TV2: 'approved 2026-11-16 B-0469', TV3: 'approved 2026-12-03 B-0610',
  TV4: 'approved 2026-11-16 B-0469', TV5: 'approved 2026-11-16 B-0469', TV6: 'approved 2026-11-16 B-0469',
  TV7: 'approved 2026-11-16 B-0469',
  TV87: 'approved 2026-11-30 B-0579', TV88: 'approved 2026-12-03 B-0610', TV89: 'approved 2026-11-30 B-0579', TV90: 'approved 2026-11-30 B-0579',
  TV91: 'approved 2026-11-30 B-0579', TV92: 'approved 2026-11-30 B-0579',
  TV114: 'approved 2026-12-02 B-0618', TV115: 'approved 2026-12-03 B-0610', TV116: 'approved 2026-12-02 B-0618', TV117: 'approved 2026-12-02 B-0618', TV118: 'approved 2026-12-02 B-0618',
  TV121: 'approved 2026-12-02 B-0630', TV122: 'approved 2026-12-02 B-0630', TV123: 'approved 2026-12-02 B-0630', TV124: 'approved 2026-12-02 B-0630',
  TV126: 'approved 2026-12-03 B-0610', TV127: 'approved 2026-12-03 B-0610',
  TV172: 'approved 2026-12-17 #840',
  TV184: 'approved 2026-12-23 #1012', TV185: 'approved 2026-12-23 #1012', TV186: 'approved 2026-12-23 #1012',
  TV187: 'approved 2026-12-24 #1012', TV188: 'approved 2026-12-24 #1012',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · shell and Home', size: '960 × 540', note: 'K32, K33.', w: '960px', h: '540px', r: '0px', frames: [1, 2, 3, 4, 5, 6, 7].map(frame) },
  { name: 'Android TV · Home, Power Comet and Reduce motion', size: '960 × 540', note: 'K40: a still logo and Power Comet (its own Connect look; the mode no longer substitutes for it, B-0618), B-0579; approved 2026-11-30 (q32), the button redrawn flat from the person’s note the same day (B-0599).', w: '960px', h: '540px', r: '0px', frames: [87, 88, 89, 90, 91, 92].map(frame) },
  { name: 'Android TV · Home, Reduce motion', size: '960 × 540', note: 'K40: a still logo and a still mascot, F4 still, B-0618; approved 2026-12-02 (q66).', w: '960px', h: '540px', r: '0px', frames: [114, 115, 116, 117, 118].map(frame) },
  { name: 'Android TV · Home, connection lost', size: '960 × 540', note: 'K9 «Reconnecting», B-0630, a proposal: the mascot and Power Comet in the connecting look, moving and still.', w: '960px', h: '540px', r: '0px', frames: [121, 122, 123, 124].map(frame) },
  { name: 'Android TV · Home, Connect while connecting', size: '960 × 540', note: 'K9, K32, B-0610, approved 2026-12-03 (q82): OK on Connect stops the attempt; Back goes up a level, as always. The mascot in focus while connecting is TV3, with Reduce motion TV115, Power Comet with it TV88.', w: '960px', h: '540px', r: '0px', frames: [126, 127].map(frame) },
  { name: 'Android TV · Home, another server under a connection that stays up', size: '960 × 540', note: 'K9 «Switching», K33, #840, approved 2026-12-17: flow S step 32.', w: '960px', h: '540px', r: '0px', frames: [172].map(frame) },
  { name: 'Android TV · Home, a provider\'s geo files still coming', size: '960 × 540', note: 'K4 «Geo files of the provider», K33, K35, #1012: flow S step 33.', w: '960px', h: '540px', r: '0px', frames: [184, 185, 186, 187, 188].map(frame) },
);
