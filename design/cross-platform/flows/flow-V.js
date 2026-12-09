// Area: settings | Cross-platform app — flow V, app updates (B-0149): the step rules, the frame
// labels and the rows of frames the views draw for it. The views read it from XP.flows; the strings are
// the design's documentation.

const updateSteps = [
  { n: '1', name: 'The “new version” window', rule: 'K47, VM1, VM2, VS1, VB1, TV140. The daily check (the release’s release.json, no more than once a day, the person’s decision 2026-12-03) found a newer version — the window is shown once per version, when the app is on screen; the K46 centre item is created read and holds Update. Dialog F13, the “news with a link out” look: the title is the version, Installed, the release notes in the app’s language, a line for where Update leads; Later and Update — both F1 secondary. An install from Play — Update opens the page in Play and learns only of the version Play is already serving; the Windows installer — the release page on GitHub; a GitHub build on Android downloads the release itself (step 7).' },
  { n: '2', name: 'A security fix', rule: 'K47, VM3, VS2, TV142. The warning tone of F13: shield_lock in warning-mark on accent-bg-yellow and, first under the title, an F5 warning «This version fixes a security issue.», like the yellow ground with a ring on the K46 item. The button is the same — secondary, no primary (B-0654). One showing, as for an ordinary version; after that the K46 item holds, with a yellow ground, the channel’s sound in the shade and the About row in warning-fg.' },
  { n: '3', name: 'The About row', rule: 'K47, VM4–VM9, VS3, VS4, VB2, TV143. The first About block: «App updates», the state on the second line, Check now on the right. Up to date; Checking… — the button disabled; newer — «1.4.0 is available», the window opens at once (VM6), after Later the What\'s new button opens it again (VM7); a fix — the row in warning-fg (VS4); a refusal — «Couldn\'t reach GitHub» in danger-fg (VM8); checks off — «Automatic checks off» (VM9). On TV — the row «Check for updates», OK checks, with › when a newer one was found.' },
  { n: '4', name: 'The switch', rule: 'K47, K46. One: Settings › Notifications › App updates (K46: UM9, US9, TV131), on by default; it decides both the check and the notification. About has no switch of its own; off — the About row says so (VM9), Check now always works.' },
  { n: '5', name: 'Notes: edge cases', rule: 'K47, VM10–VM12. Empty — a window with no paragraphs (VM10). A budget of 400 characters per language: the dialog grows with the content, no scroll; at the budget, German — a window of about 500 of the 800 available on the phone (VM11); longer — the app cuts on a word with «…». No notes in the app’s language — English, with no mark (VM12, a Russian app).' },
  { n: '6', name: 'TV', rule: 'K47, TV140, TV142, TV143. A screen of its own level over Home, like the K45 expansion: Back is Later, the D-pad on Update. From Play — Play is there on Android TV.' },
  { n: '7', name: 'A GitHub build updates itself', rule: 'K47, VM1, VM13–VM19, TV141, TV144–TV147. The person’s decision 2026-12-04 (q104): on any Android a GitHub build, on Update, downloads the release APK, checks the SHA-256 from release.json and hands it to the system installer; a Play build opens Play (VM2). The window stays in place, only the line above the buttons changes: «Downloads 31 MB, then Android asks to install it.» (VM1) → a K17 bar with the megabytes, Later becomes Cancel, Update disabled (VM15) → downloaded and checked: the Android installer over the window, the window has Install, to open it again, and while connected — «The VPN pauses during the install and reconnects by itself.» (VM16): the VPN was on — after the install the app connects again on its own (q105). The first time, before the download, the window becomes the step «Allow installs from Glitch» with Open settings (VM13), which opens the Android Install unknown apps page for the app (VM14); back with permission — the download goes on its own. Failures — a line in danger-fg: no network and a broken file — Try again (VM17, VM18); Android refused (a different key) — Open release (VM19). On TV the same path as a screen (TV141, TV146), the permission step with a path in settings in case the page does not open (TV144), the Android TV Unknown sources panel (TV145), a refusal — a QR of the release for the phone (TV147).' },
];

const updateLabels = {
  VM1: 'The window over Home — a GitHub build: Update downloads 31 MB, then the Android installer',
  VM2: 'The window over Home — an install from Play: Update opens Play',
  VM3: 'A security fix — the warning tone and the F5 warning',
  VM4: 'About — App updates as the first row: Up to date',
  VM5: 'About — Checking…, Check now disabled',
  VM6: 'About — Check now found 1.4.0: the window over it at once',
  VM7: 'About — after Later: 1.4.0 is available, What\'s new',
  VM8: 'About — Couldn\'t reach GitHub, Check now tries again',
  VM9: 'About — checks off in Notifications: Automatic checks off',
  VM10: 'No notes — a window with no paragraphs',
  VM11: 'Notes at the budget of 400 — German, five paragraphs',
  VM12: 'No notes in the app’s language — the window is in Russian, the notes in English',
  VS1: 'Desktop — the window over Home, the Windows installer',
  VS2: 'Desktop — a security fix',
  VS3: 'Desktop — About, App updates as the first row: Up to date',
  VS4: 'Desktop — About, 1.4.1 fixes a security issue',
  VB1: 'Tablet — a window of 358 centred over Home, from Play',
  VB2: 'Tablet — Settings › About, 1.4.0 is available',
  TV140: 'TV — the window’s screen, from Play, D-pad on Update',
  TV141: 'TV — a GitHub build: Update downloads, then the Android installer',
  TV142: 'TV — a security fix',
  TV143: 'TV — About, Check for updates as the first row, 1.4.0 was found',
  VM13: 'The first update — the window’s step: allow installs from Glitch, Open settings',
  VM14: 'Android — Install unknown apps for Glitch, Allow from this source on',
  VM15: 'Downloading — a K17 bar 12 / 31 MB, Cancel, Update disabled',
  VM16: 'Downloaded and checked — the Android installer over the window; the window has Install, the VPN pauses and connects on its own',
  VM17: 'A failure — no connection, Try again',
  VM18: 'A failure — the file is damaged, deleted, Try again',
  VM19: 'A failure — Android did not install, Open release',
  TV144: 'TV — allow the install: the steps and a path in settings, D-pad on Open settings',
  TV145: 'TV — the Android TV Unknown sources panel, Glitch on',
  TV146: 'TV — downloading, D-pad on Cancel',
  TV147: 'TV — Android did not install: a QR of the release for the phone, Close',
};


const updateFrame = (id) => ({ id, label: updateLabels[id], status: 'approved 2026-12-04 B-0149' });

XP.flows.V = {
  id: 'V',
  name: 'App updates',
  short: 'The “new version” window after the daily check and its variant for a security fix, the About row with Check now, one switch in Notifications, the edge cases of the notes, a GitHub build updating itself — phone, desktop, tablet and TV.',
  note: 'B-0149: approved 2026-12-04 (q104, the self-update — q105). The decisions and what was rejected are in the rules of K47; the “news with a link out” look was added to F13 in the UI kit. Live — design/explorations/B-0149-app-update.html.',
  steps: updateSteps,
  rows: [
    { name: 'Window · phone', size: '390 × 844', note: 'K47.', w: '390px', h: '844px', r: '24px', frames: ['VM1', 'VM2', 'VM3'].map(updateFrame) },
    { name: 'Self-update · phone', size: '390 × 844', note: 'K47, a GitHub build.', w: '390px', h: '844px', r: '24px', frames: ['VM13', 'VM14', 'VM15', 'VM16', 'VM17', 'VM18', 'VM19'].map(updateFrame) },
    { name: 'About · phone', size: '390 × 844', note: 'K47, K20.', w: '390px', h: '844px', r: '24px', frames: ['VM4', 'VM5', 'VM6', 'VM7', 'VM8', 'VM9'].map(updateFrame) },
    { name: 'Notes · phone', size: '390 × 844', note: 'K47.', w: '390px', h: '844px', r: '24px', frames: ['VM10', 'VM11', 'VM12'].map(updateFrame) },
    { name: 'Desktop · simple', size: '744 × 730', note: 'K47, K20.', w: '744px', h: '730px', r: '16px', frames: ['VS1', 'VS2', 'VS3', 'VS4'].map(updateFrame) },
    { name: 'Tablet', size: '1280 × 800', note: 'K47, K36.', w: '1280px', h: '800px', r: '16px', frames: ['VB1', 'VB2'].map(updateFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K47, K32, K35.', w: '960px', h: '540px', r: '16px', frames: ['TV140', 'TV141', 'TV142', 'TV143'].map(updateFrame) },
    { name: 'Self-update · Android TV', size: '960 × 540', note: 'K47, K32, a GitHub build.', w: '960px', h: '540px', r: '16px', frames: ['TV144', 'TV145', 'TV146', 'TV147'].map(updateFrame) },
  ],
};
