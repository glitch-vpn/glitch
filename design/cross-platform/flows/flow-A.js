// Area: add | A · Add Config («Add Config»): flow A's head, the frame labels and the rows of frames the views draw for
// it. Its steps are in flow-A-steps-add.js, -links.js and -tv.js, which load after this file and add to `steps`.
// The views read it from XP.flows; the strings are the design's documentation.

const labels = {
  0: 'No servers', 1: 'Step 1 · an empty field', 2: 'Step 2.1 · a config pasted', 3: 'Step 2.2 · a subscription pasted',
  4: 'Step 2.3 · a warning', 5: 'Step 3 · fetching', 6: 'Step 4 · the subscription added', 7: 'Step 2.2 → close · the dialog',
};
const frames = (prefix, stepNumbers, names = labels) => stepNumbers.map((n) => ({ id: prefix + n, label: names[n] }));
const addConfig = {
  id: 'A',
  name: 'Add Config',
  short: 'An empty Home, seven steps of adding a subscription or a config, and closing without adding — simple, advanced, mobile; the QR scanner, links from outside, a subscription’s details, moving a subscription to another address, and Send to TV.',
  note: 'The flow opens from an empty Home. The containers come from the UI kit: on desktop, in simple and in advanced, adding slides in from the right in the same drawer F12 (536) over the body, and on the phone it rises as a sheet F6 from the bottom, with no ×. Home stays under a flat overlay scrim, with no blur. The content is the same everywhere — add-config-stepper (K7) — and only the container changes. Closing after a subscription that was checked but not added is stopped by an F13 dialog (AS7, AM7).',
  steps: [],
  rows: [
    { name: 'Desktop · simple', size: '744 × 730', note: 'A rail of 56 on the left, two items — home and settings; no status bar, because there is no subscription yet and the body takes the height. Adding is a drawer F12 (UI kit), 536, a scrim of 152; the dialog sits over everything except the window’s header.', w: '744px', h: '730px', r: '16px', frames: [...frames('AS', [0, 1, 2, 3, 4, 5]), { id: 'AS13', label: 'Step 3.1 · the fetch failed' }, { id: 'AS16', label: 'Step 3.1 → close · the dialog' }, ...frames('AS', [6, 7])] },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'The servers table on the left, the mascot and the details on the right; adding is the same drawer F12 (UI kit) over the body, a scrim over the table. Step 2.3 and the close are not drawn in advanced — they match simple.', w: '1180px', h: '730px', r: '16px', frames: [...frames('AP', [0, 1, 2, 3, 5]), { id: 'AP11', label: 'Step 3.1 · the fetch failed' }, ...frames('AP', [6])] },
    { name: 'Mobile', size: '390 × 844', note: 'Bottom navigation of three items; adding is a sheet F6 (UI kit) over Home, with no ×: a swipe, back and the scrim close it.', w: '390px', h: '844px', r: '0px', frames: [...frames('AM', [0, 1, 2, 3, 4, 5]), { id: 'AM15', label: 'Step 3.1 · the fetch failed' }, { id: 'AM18', label: 'Step 3.1 → close · the dialog' }, ...frames('AM', [6, 7])] },
    { name: 'Mobile · small phone, large text', size: '320 × 480', note: 'Text size 2.0, the keyboard up, #909.', w: '320px', h: '480px', r: '24px', frames: [
      { id: 'AM35', label: 'Step 2.2, the caret in the field — the sheet’s header has scrolled away, the handle stays, and the field and Paste stand above the keyboard', status: 'approved 2026-12-22 #909' },
    ] },
    { name: 'Desktop · simple — links and details', size: '744 × 730', note: 'A link from outside, a Routing link, the details in step 4 and from the provider’s menu. Details from the menu are on Home with servers (SS1): the provider list is in the drawer, and Details replaces it with ←.', w: '744px', h: '730px', r: '16px', frames: [
      { id: 'AS8', label: 'A link from outside · a subscription' }, { id: 'AS14', label: 'A link from outside · one server' }, { id: 'AS27', label: 'A link from outside · a server whose certificate is not checked', status: 'approved 2026-12-23 #933' }, { id: 'AS17', label: 'A link from outside · a subscription over http' }, { id: 'AS15', label: 'A link from outside · step 3, the address hidden' },
      { id: 'AS9', label: 'A Routing link · the group’s name' }, { id: 'AS10', label: 'Step 4 · the subscription’s details' },
      { id: 'AS11', label: 'The provider’s menu · Details' }, { id: 'AS12', label: 'Details from the menu · the address revealed, copied' }, { id: 'AS18', label: 'Moving the subscription · confirmation' }, { id: 'AS19', label: 'Moving the subscription · a local address, refused' }, { id: 'AS20', label: 'Moving the subscription · it arrived over http' },
    ] },
    { name: 'Desktop · advanced — links and details', size: '1180 × 730', note: 'The same drawer over the body. A group’s ⋮ in the table has the same provider options; Details opens the drawer with no ←. Step 4 with the details, the link to one server and step 3 from a link are not drawn — they are as in simple.', w: '1180px', h: '730px', r: '16px', frames: [
      { id: 'AP7', label: 'A link from outside · a subscription' }, { id: 'AP12', label: 'A link from outside · a subscription over http' }, { id: 'AP8', label: 'A Routing link · the group’s name' },
      { id: 'AP9', label: 'The group’s menu · Details' }, { id: 'AP10', label: 'Details from the menu' }, { id: 'AP13', label: 'Moving the subscription · confirmation' }, { id: 'AP14', label: 'Moving the subscription · a local address, refused' }, { id: 'AP15', label: 'Moving the subscription · it arrived over http' },
    ] },
    { name: 'Desktop · simple — Send to TV', size: '744 × 730', note: 'A step deeper than the add drawer (← back to step 1), over Home with servers (SS1). Address and Code are typed: a computer has no camera, and the TV cannot read its code.', w: '744px', h: '730px', r: '16px', frames: [
      { id: 'AS21', label: 'Send to TV · address and code', status: 'approved 2026-11-18 B-0473' }, { id: 'AS22', label: 'Send to TV · a wrong code', status: 'approved 2026-11-18 B-0473' }, { id: 'AS26', label: 'Send to TV · the code expired', status: 'approved 2026-11-18 B-0473' }, { id: 'AS25', label: 'Send to TV · the TV did not answer', status: 'approved 2026-11-18 B-0473' },
      { id: 'AS23', label: 'Send to TV · a config chosen, sending', status: 'approved 2026-11-18 B-0473' }, { id: 'AS24', label: 'Send to TV · sent', status: 'approved 2026-11-18 B-0473' },
    ] },
    { name: 'Desktop · advanced — Send to TV', size: '1180 × 730', note: 'The same drawer over the servers table; the other steps are as in simple.', w: '1180px', h: '730px', r: '16px', frames: [
      { id: 'AP16', label: 'Send to TV · what to send', status: 'approved 2026-11-18 B-0473' },
    ] },
    { name: 'Mobile — Send to TV', size: '390 × 844', note: 'A step deeper than the add sheet (← back to step 1), over Home with servers. The same fields as on desktop, and a «Scan QR code» link into the scanner sheet; the link after a scan, and its failures, are in the «QR» row.', w: '390px', h: '844px', r: '0px', frames: [
      { id: 'AM24', label: 'Send to TV · address and code, a «Scan QR code» link', status: 'approved 2026-11-24 B-0473' }, { id: 'AM34', label: '«Scan QR code» from the form · ← back to the fields, the camera denied', status: 'approved 2026-11-24 B-0473' }, { id: 'AM25', label: 'Send to TV · what to send', status: 'approved 2026-11-18 B-0473' }, { id: 'AM31', label: 'Send to TV · a TV with no name' }, { id: 'AM26', label: 'Send to TV · sent', status: 'approved 2026-11-18 B-0473' },
      { id: 'AM29', label: 'Send to TV · a wrong code typed', status: 'approved 2026-11-18 B-0473' },
    ] },
    { name: 'Mobile — QR', size: '390 × 844', note: 'The «Scan QR code» sheet is on the phone only, opened by the top bar’s QR over Home with servers. What it read is handed to the destination container (the step «QR · where»): AM10, AM16, AM11, AM25, DM7.', w: '390px', h: '844px', r: '0px', frames: [
      { id: 'AM8', label: 'QR · the camera is reading', status: 'approved 2026-11-24 B-0473' }, { id: 'AM32', label: 'QR · not a Glitch code', status: 'approved 2026-11-24 B-0473' }, { id: 'AM33', label: 'QR · a TV code, the link is opening', status: 'approved 2026-11-24 B-0473' }, { id: 'AM27', label: 'QR · the TV’s code expired', status: 'approved 2026-11-24 B-0473' }, { id: 'AM28', label: 'QR · the TV did not answer', status: 'approved 2026-11-24 B-0473' },
      { id: 'AM9', label: 'QR · no access to the camera', status: 'approved 2026-11-24 B-0473' }, { id: 'AM19', label: 'QR · the camera is unavailable', status: 'approved 2026-11-24 B-0473' },
    ] },
    { name: 'Mobile — links and details', size: '390 × 844', note: 'Everything is in a sheet F6 with no ×, up to 675; long content scrolls under a fade.', w: '390px', h: '844px', r: '0px', frames: [
      { id: 'AM10', label: 'A link from outside · a subscription' },
      { id: 'AM16', label: 'A link from outside · one server' }, { id: 'AM36', label: 'A link from outside · a server whose certificate is not checked', status: 'approved 2026-12-23 #933' }, { id: 'AM20', label: 'A link from outside · a subscription over http' }, { id: 'AM17', label: 'A link from outside · step 3, the address hidden' },
      { id: 'AM11', label: 'A Routing link · the group’s name' }, { id: 'AM12', label: 'Step 4 · the subscription’s details' },
      { id: 'AM13', label: 'The provider’s menu · Details' }, { id: 'AM14', label: 'Details from the menu · choosing a TLS fingerprint' }, { id: 'AM21', label: 'Moving the subscription · confirmation' }, { id: 'AM22', label: 'Moving the subscription · a local address, refused' }, { id: 'AM23', label: 'Moving the subscription · it arrived over http' },
    ] },
  ],
};

XP.flows.A = addConfig;
