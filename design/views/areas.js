// Each area's name, description and rows in the design views. The index supplies its cards and scripts; the UI-kit's
// area (kit) takes its cards and scripts from ui-kit/registry.json, in the groups its view names by id prefix.
// Row selectors can match with or without words in a flow row's name, then add a title or prefix.

window.DESIGN_AREAS = [
  {
    id: 'shell',
    name: 'Home and shell',
    line: 'The window and header, the rail, the empty state, the subscription status strip, the advanced table header and the status under the mascot; the window and the tray on Windows, the quick actions on Android. Home with a server choice is in the Servers area.',
    rows: [{ flow: 'W' }, { flow: 'Q', prefix: 'Quick actions · ' }],
    view: {
      cardsLine: 'Shell components, with specimens and rules under each: the window and header, the rail, the empty state, the subscription status strip, the advanced table header and the status under the mascot, the window and the tray on Windows, the quick actions on Android.',
      stepsLine: 'What happens on each step of flows W and Q, and which cards and frames show it.',
    },
  },
  {
    id: 'add',
    name: 'Add configuration',
    line: 'The empty Home, the seven steps of adding a subscription or a config, the QR scanner, links from outside, a subscription’s details and moving it to another address.',
    rows: [{ flow: 'A', without: 'Send to TV' }],
    view: {
      cardsLine: 'Adding’s components, with specimens and rules under each: the list of supported formats and the seven steps of the stepper.',
      stepsLine: 'What happens on each step of flow A, and which cards and frames show it. The Send to TV rows are in Diagnostics and the device link.',
    },
  },
  {
    id: 'servers',
    name: 'Servers',
    line: 'Home disconnected and connected, ping and protocol, choosing a provider and a server, the advanced server table, Favourites and Share of a server of your own; Home with Play.',
    rows: [{ flow: 'S' }, { flow: 'L' }],
    view: {
      cardsLine: 'Server-choice components, with specimens and rules under each: ping and protocol, choosing a provider and a server, the advanced table, Share of a server of your own.',
      stepsLine: 'What happens on each step of flow S, and which cards and frames show it.',
    },
  },
  {
    id: 'settings',
    name: 'Settings',
    line: 'The General, Connection, Routing and About tabs; routing at both depths, DNS, geo files, split tunneling; on the phone Routing is its own screen.',
    rows: [{ flow: 'N', without: ['Android TV', 'Tablet'] }, { flow: 'V', prefix: 'Updates · ' }, { flow: 'R', without: 'Android TV', prefix: 'Own traffic · ' }, { flow: 'G', without: ['Android TV', 'Tablet'], prefix: 'Autostart · ' }],
    view: {
      cardsLine: 'Settings components, with specimens and rules under each: the page and the tabs, interface, connection, routing, geo files, split tunneling, DNS, About and the Routing screen on the phone.',
      stepsLine: 'What happens on each step of flow N, and which cards and frames show it. The Android TV and tablet rows are in their own areas.',
    },
  },
  {
    id: 'info',
    name: 'Info and Routing Inspector',
    line: 'The connection strip and card, logs with a record open, the Routing Inspector with outcome tabs, record details and Share of logs and routes.',
    rows: [{ flow: 'I' }],
    view: {
      cardsLine: 'Info components, with specimens and rules under each: the connection strip and card, logs, the Routing Inspector and its recording, record details, Share.',
      stepsLine: 'What happens on each step of flow I, and which cards and frames show it.',
    },
  },
  {
    id: 'link',
    name: 'Diagnostics and the device link',
    line: 'Diagnostics for a provider’s support — the choice, the run, the result with Save and Share; Send to TV and Receive from TV on the phone and the computer.',
    rows: [{ flow: 'D' }, { flow: 'A', with: 'Send to TV' }],
    view: {
      cardsLine: 'Diagnostics and link components, with specimens and rules under each: the three steps of the Diagnostics wizard, Send to TV and Receive from TV.',
      stepsLine: 'What happens on each step of flow D, and which cards and frames show it. The Send to TV row is from flow A.',
    },
  },
  {
    id: 'notify',
    name: 'Notifications and hotspot',
    line: 'A provider’s announcement and the notification centre behind the bell; the Wi-Fi hotspot on Windows — the switch, the screen, the network and the devices.',
    rows: [{ flow: 'U', prefix: 'Notifications · ' }, { flow: 'H', prefix: 'Hotspot · ' }],
    view: {
      cardsLine: 'Notification and hotspot components, with specimens and rules under each: the notification centre and the Wi-Fi hotspot on Windows.',
      stepsLine: 'What happens on each step of flow U and flow H, and which cards and frames show them.',
    },
  },
  {
    id: 'tv',
    name: 'Android TV',
    line: 'The app for a remote: the shell and the focus language, Home with provider tiles and their servers, the link with a phone and a computer, Settings, diagnostics and Info.',
    rows: [{ flow: 'T' }, { flow: 'N', with: 'Android TV', title: 'Screens under Settings, from flow N' }, { flow: 'U', with: 'Android TV', title: 'Toasts, from flow U' }, { flow: 'R', with: 'Android TV', title: 'The app’s own traffic, from flow R' }, { flow: 'G', with: 'Android TV', title: 'Autostart, from flow G' }],
    view: {
      cardsLine: 'TV components, with specimens and rules under each: the canvas and focus, Home, the device link, Settings and Info.',
      stepsLine: 'What happens on each step of flow T, and which cards and frames show it.',
    },
  },
  {
    id: 'tablet',
    name: 'Tablet',
    line: 'The landscape layout: TV Home for a finger, a row with ★ and ping, Settings and Info as a list and a detail, a drawer instead of a sheet; in portrait, the phone’s shell.',
    rows: [{ flow: 'B' }, { flow: 'N', with: 'Tablet', title: 'Settings panels, from flow N' }, { flow: 'G', with: 'Tablet', title: 'Autostart, from flow G' }],
    view: {
      cardsLine: 'Tablet components, with specimens and rules: when the layout applies, the TV Home grid for a finger, pages as a list and a detail, portrait.',
      stepsLine: 'What happens on each step of flow B, and which cards and frames show it. The Settings row from flow N is below.',
    },
  },
  {
    id: 'onboarding',
    name: 'First run and permissions',
    line: 'The short first-run steps — servers, home style, settings mode — and the screens before the system asks: the VPN disclosure before the first Connect, the notification explanation; the VPN refused or taken, Battery usage after a stop by the system, and Xiaomi’s Autostart.',
    rows: [{ flow: 'O' }],
    view: {
      cardsLine: 'First-run and permission components, with specimens and rules: the steps on each shell, the VPN disclosure, the notification explanation, the VPN refused or taken, Battery usage, and Android’s and MIUI’s own screens.',
      stepsLine: 'What happens on each step of flow O, and which cards and frames show it.',
    },
  },
  {
    id: 'kit',
    name: 'UI-kit',
    line: 'The app’s system: tokens in four themes, type, geometry, icons and cards F1–F20.',
    kit: true,
    rows: [],
    view: {
      groups: [
        { prefix: 'S', title: 'Design system — tokens, type, geometry', line: 'Tokens are the GlitchTheme set from Figma, four themes; the names in code match Figma. Roles and layout stay the same in every theme; only the values change. brand-* (the logo, the mascot visor rim, the mascot loader) ignore the theme; accent-* (button aberration, the visor hairline, statuses) follow it.' },
        { prefix: 'F', title: 'UI-kit — components, states, behaviour', line: 'Each component shows every kind and state from Figma (calm, hover, pressed, loading, disabled) plus focus for the keyboard. The behaviour rules sit under the tables.' },
      ],
    },
  },
  {
    id: 'cards',
    name: 'All K cards',
    line: 'The app’s components, with their states and rules. Shared components are in the UI-kit.',
    rows: [],
    view: {
      cardsLine: 'The K cards in order, with specimens and rules under each.',
    },
  },
];

// The other pages, listed on the start view.
window.DESIGN_PAGES = [
  { href: 'logo-stills.html', name: 'Still logo', line: 'Picking a still of the glitch for Reduce motion (K40): a grid of readable frames and a scrubber over every step.' },
  { href: 'explorations/index.html', name: 'Explorations', line: 'Live options the person chose from: the chosen one is marked, and the rest can be played for a later card.' },
];
