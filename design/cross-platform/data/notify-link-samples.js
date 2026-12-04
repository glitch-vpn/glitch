// Area: notify | K48 · A notice's simple markdown and its links, samples (approved 2026-12-04 B-0651): providers' texts with italic,
// bold and links whose text and address differ, a link in a scheme the app does not open, an http address, a host
// made to pass for another, and the addresses the link warning shows at each length. Made up; the date is 4 December
// 2026.

// A provider's raw text — what the subscription sends, markup included, within the 300 characters — beside the parts
// the card draws from it: { text, bold, italic, href }. Only an https or http address makes a link; any other scheme
// leaves its text as plain text and drops the address.
const MARKDOWN_SAMPLE = {
  raw: 'Servers in Frankfurt restart *tonight* from 02:00 to 03:00 UTC. **Connections drop for a few minutes.** Follow the [status page](https://status.securenet.example/frankfurt) for updates.',
  parts: [
    'Servers in Frankfurt restart ',
    { text: 'tonight', italic: true },
    ' from 02:00 to 03:00 UTC. ',
    { text: 'Connections drop for a few minutes.', bold: true },
    ' Follow the ',
    { text: 'status page', href: 'https://status.securenet.example/frankfurt' },
    ' for updates.',
  ],
};

// A link whose text names one place and whose address goes to another, beside one in a scheme the app does not open
// (tg:, as intent:, javascript:, tel: and file:), which stays its text.
const SCHEME_SAMPLE = {
  raw: '**Renew before 4 December:** [glitch-vpn.github.io](https://glitch-vpn.github.io.example-login.net/account/renew?session=8f2c1d9e4b7a5c3f) or ask [our support](tg://resolve?domain=glitchsupport).',
  parts: [
    { text: 'Renew before 4 December:', bold: true },
    ' ',
    { text: 'glitch-vpn.github.io', href: 'https://glitch-vpn.github.io.example-login.net/account/renew?session=8f2c1d9e4b7a5c3f' },
    ' or ask our support.',
  ],
};

// The addresses the warning and the bubble show: the host, then the whole address; `insecure` an http address.
const LINK_ADDRESSES = {
  status: { host: 'status.securenet.example', address: 'https://status.securenet.example/frankfurt' },
  short: { host: 'glitchvpn.net', address: 'https://glitchvpn.net/offer' },
  twoLines: { host: 'status.securenet.example', address: 'https://status.securenet.example/frankfurt/maintenance/2026-12-04?lang=en' },
  lookalike: {
    host: 'glitch-vpn.github.io.example-login.net',
    address: 'https://glitch-vpn.github.io.example-login.net/account/renew?session=8f2c1d9e4b7a5c3f&plan=year&utm_source=app&utm_medium=notice&utm_campaign=december',
  },
  plain: { host: 'mirror.speedyvpn.example', address: 'http://mirror.speedyvpn.example/download/latest', insecure: true },
};

// A part list with one link put in a state: `state` pressed, hover or focus, and the bubble over it (`peek`).
const withLinkState = (parts, state, peek = true) => parts.map((part) => (part && part.href ? { ...part, state, peek } : part));

// The history items the frames stand on: the markdown announcement on top, unread; the text whose link pretends to be
// another site under it; then the history as K46 draws it. `peek` puts the address bubble over the top item's link.
const linkItem = (body, extra) => ({ provider: 'SecureNet VPN', unread: true, time: '12 min ago', day: 'Today', body, ...extra });
const LINK_HISTORY = (parts = MARKDOWN_SAMPLE.parts, peek) => [
  linkItem(parts, peek ? { peek } : null),
  { provider: 'Glitch VPN', unread: true, time: '1 h ago', day: 'Today', body: SCHEME_SAMPLE.parts },
  ...HISTORY.slice(1, 4),
];

// The shade's announcement with markdown: the text as Android draws it, bold and italic kept as spans, the link as
// its text alone, with no colour and no address.
const SHADE_MARKDOWN = {
  title: 'SecureNet VPN',
  time: '12m',
  parts: [
    'Servers in Frankfurt restart ',
    { text: 'tonight', italic: true },
    ' from 02:00 to 03:00 UTC. ',
    { text: 'Connections drop for a few minutes.', bold: true },
    ' Follow the status page for updates.',
  ],
};

Object.assign(window, { MARKDOWN_SAMPLE, SCHEME_SAMPLE, LINK_ADDRESSES, withLinkState, LINK_HISTORY, SHADE_MARKDOWN });
