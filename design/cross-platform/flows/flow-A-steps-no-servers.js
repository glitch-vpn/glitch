// Area: add | A-3.1 · A subscription that brings no servers, as proposed: flow A's step and its frames. The strings are the design's documentation.

XP.flows.A.steps.push(
  { n: '3.1 · why', name: 'No servers came: why, and one step', rule: 'K7 «Step 3.1», K3 «A subscription with no servers». The title is what happened, the line under it one more fact, and the button the one step that works: Try again with no network, a closed address or the provider\'s server down (AM37, AM38, AS28, AP17, TV189); Account or Support where only the provider can help, its own words in the line\'s place (AM39, AS30; on the TV its support address in text, TV190); Paste link where the link was refused for good (AM40); Support where the app cannot read the servers (AM41). Later closes with the subscription kept, and Home shows it. An answer with nothing in it comes here too: «Subscription added» never stands over 0 servers. The link stays in the field, live, so it can be corrected there. The kill switch holding the request is the same step, not a toast over a closed drawer: Allow lets one download past it (AS29, AS31–AS34), and where it cannot, Kill switch opens its row in Settings (AS35).' },
  { n: '2.4', name: 'A text step 1 cannot take', rule: 'K7. A link for another app says whose it is and what to ask for (AM42). A whole message with one address in it («Your subscription: https://…») needs nothing from the person: the field takes the address and it is step 2.2. Two addresses: «2 links found, keep one» (AM43).' },
);

const ADD_NO_SERVERS = {
  AM37: 'No internet — Try again; the servers will also load by themselves when the network is back; Later closes, the subscription is on Home (SM79)',
  AM38: 'The provider\'s address does not open on this network — the host and why under it, muted',
  AM39: 'Too many devices, the provider\'s words in the line\'s place — Account opens its page, and the app tries again when the person comes back',
  AM40: 'The link refused for good — Paste link takes the place of Paste over it; the subscription stays the same one, with a new address',
  AM41: 'Servers came, none the app can read — Support',
  AM42: 'A link for Happ — whose it is and what to ask the provider for, on as many lines as it needs',
  AM43: 'Two subscription links in the text — keep one',
  AM44: 'Text size 2.0, German — the sheet opens on what happened, the field a scroll up; the technical reason goes, the two buttons stand one over the other',
  AS28: 'The address does not open — the words stand right under the link, not at the drawer\'s far end',
  AS29: 'The kill switch holds the download: nothing is asked or stored yet. Allow lets this one out, to the host named; the kill switch stays on',
  AS30: 'Too many devices, the provider\'s words — Account',
  AS31: 'An http link: the line says it goes without encryption too',
  AS32: 'An http link redirected to another http host: Allow again, for that one. Over https nothing is asked. The subscription is stored, so Later stands beside it',
  AS33: 'The service did not let it through — Try again asks to allow anew',
  AS34: 'The download was cut — Try again asks to allow anew',
  AS35: 'The download cannot be let through (the local network, a core without passes): Kill switch opens its row in Settings, and the next Add holds the link',
  AS36: 'The service does not start — Try again goes on with what was allowed',
  AP17: 'Advanced: the same drawer over the table',
  TV189: 'The address does not open. D-pad: focus on Try again (OK — step 3); ← Later (OK — Home, TV191); ↑ or Back — Home, the subscription kept, no question',
  TV190: 'Too many devices: no browser on a TV, so the support address is text and the step is Try again. D-pad: as TV189',
};
const KILL_SWITCH_FRAMES = ['AS29', 'AS31', 'AS32', 'AS33', 'AS34', 'AS35', 'AS36'];
const addFrame = (id) => ({ id, label: ADD_NO_SERVERS[id], status: `approved 2026-12-24 #${KILL_SWITCH_FRAMES.includes(id) ? 1059 : 1060}` });
const NOTE = 'K7 «Step 3.1», approved 2026-12-24, #1060.';

XP.flows.A.rows.push(
  { name: 'Mobile — no servers came', size: '390 × 844', note: NOTE, w: '390px', h: '844px', r: '0px', frames: ['AM37', 'AM38', 'AM39', 'AM40', 'AM41', 'AM42', 'AM43'].map(addFrame) },
  { name: 'Mobile — no servers came, small phone, large text', size: '320 × 480', note: NOTE, w: '320px', h: '480px', r: '24px', frames: ['AM44'].map(addFrame) },
  { name: 'Desktop · simple — no servers came', size: '744 × 730', note: NOTE, w: '744px', h: '730px', r: '16px', frames: ['AS28', 'AS29', 'AS30', 'AS31', 'AS32', 'AS33', 'AS34', 'AS35', 'AS36'].map(addFrame) },
  { name: 'Desktop · advanced — no servers came', size: '1180 × 730', note: NOTE, w: '1180px', h: '730px', r: '16px', frames: ['AP17'].map(addFrame) },
  { name: 'Android TV — no servers came', size: '960 × 540', note: NOTE, w: '960px', h: '540px', r: '0px', frames: ['TV189', 'TV190'].map(addFrame) },
);
