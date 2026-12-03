// Area: notify | K46 · The notification centre's history samples (a proposal, B-0651): the providers' announcements old and
// new, the app's own notices — a new version, a security fix, a subscription about to end, one that has ended, one its
// server refuses —, the corner cases, the providers whose switches the settings list, Android's channels, and the toasts
// a notice arriving in the app raises. Made up; the date is 3 December 2026.

// The kinds of notice the app writes itself, each with its glyph and the tone of the fact it states: the expiry's
// tone is K4's under four days (danger), a refusal's an error's, a security fix's a warning — the one kind whose card
// takes the warning's look; its Update is the ordinary button every other action is. A provider's announcement has no kind and no
// glyph: its title is the provider's name and its text is the provider's own.
const NOTICE_KINDS = {
  version: { icon: 'download', color: 'var(--strong-muted)', title: 'New version', action: 'Update' },
  security: { icon: 'shield_lock', color: 'var(--warning-mark)', title: 'Security update', action: 'Update', tone: 'warning' },
  ending: { icon: 'avg_time', color: 'var(--danger-fg)', action: 'Renew' },
  ended: { icon: 'timer_off', color: 'var(--danger-fg)', action: 'Renew' },
  refused: { icon: 'block', color: 'var(--danger-fg)' },
};

// One history: the newest first, the two unread at the top, the earlier ones read. Every notice is final: a provider's
// superseded texts stay as ordinary earlier items, the ending notices at 3 days and at 1 day are two items, and
// SecureNet's ending notice of November stays after the renewal. `day` is the date head the item stands under: Today,
// This week (the six days before it), then one head per month.
const HISTORY = [
  {
    provider: 'SecureNet VPN',
    unread: true,
    time: '12 min ago',
    day: 'Today',
    body: ['Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ', { link: 'securenet.example/status', live: true }, '.'],
  },
  { kind: 'ending', provider: 'Glitch VPN', unread: true, time: '2 h ago', day: 'Today', body: 'This subscription ends in a day, on 4 December.' },
  { kind: 'version', unread: false, time: 'Yesterday', day: 'This week', body: 'Glitch VPN 1.4.0 is available.' },
  { kind: 'ending', provider: 'Glitch VPN', unread: false, time: '2 days ago', day: 'This week', body: 'This subscription ends in 3 days, on 4 December.' },
  { provider: 'Glitch VPN', unread: false, time: '3 days ago', day: 'This week', body: 'New servers in Istanbul and Warsaw are in the list.' },
  { provider: 'SecureNet VPN', unread: false, time: '28 Nov', day: 'This week', body: 'Maintenance is over. All servers are back.' },
  {
    provider: 'Glitch VPN',
    unread: false,
    time: '24 Nov',
    day: 'November',
    body: ['A year for the price of six months until 1 December: ', { link: 'glitchvpn.net/offer', live: true }],
  },
  { provider: 'SecureNet VPN', unread: false, time: '12 Nov', day: 'November', body: 'Hysteria2 servers in Finland are in the list.' },
  { kind: 'ending', provider: 'SecureNet VPN', unread: false, time: '1 Nov', day: 'November', body: 'This subscription ends in 3 days, on 4 November.' },
];

// The same history read, grouped under each provider (the option not taken): the app's notices under the app.
const HISTORY_BY_PROVIDER = [
  { group: 'SecureNet VPN', items: [HISTORY[0], HISTORY[5], HISTORY[7]] },
  { group: 'Glitch VPN', items: [HISTORY[1], HISTORY[3], HISTORY[4]] },
  { group: 'App', items: [HISTORY[2]] },
];

// A text past 300 characters: cut at the last word before the limit, «…» at the cut.
const OVER_BUDGET_TEXT =
  "From Monday our servers in Germany, the Netherlands and Finland move to a new data centre. Connections may drop for a few minutes while each one moves, and Auto picks another server for you. Servers in Turkey and Kazakhstan stay where they are. Prices do not change, and your subscription runs as…";

// The corner cases: a one-word text, a name longer than its line, a security fix, an ended subscription whose
// provider gives no site, so it has no Renew, and a text cut past 300.
const CORNER_CASES = [
  { provider: 'SpeedyVPN', unread: true, time: 'Just now', day: 'Today', body: 'Thanks!' },
  { provider: 'Northern Lights Secure Network Premium', unread: false, time: '1 h ago', day: 'Today', body: 'New servers in Oslo.' },
  { kind: 'security', unread: true, time: '3 h ago', day: 'Today', body: 'Glitch VPN 1.4.1 fixes a security issue.' },
  { kind: 'ended', provider: 'VPN Cloud', unread: false, time: 'Yesterday', day: 'This week', body: 'This subscription has ended.', noSite: true },
  { provider: 'SecureNet VPN', unread: false, time: '2 days ago', day: 'This week', body: OVER_BUDGET_TEXT },
];

// A refusal's answer past the 200 characters the card keeps: whitespace folded to single spaces, cut at the last word
// before the limit, «…» at the cut.
const REFUSAL_TEXT =
  'Access denied. This subscription key was revoked by the administrator because it was used on more devices than the plan allows. Contact support at support@vpncloud.example to get a new key for…';

// A subscription's server refusing for good, and the payment it asks for: a 403 with a long answer, a 410 with none,
// and a 402, which reads as the subscription's end.
const REFUSALS = [
  { kind: 'refused', provider: 'VPN Cloud', unread: true, time: '5 min ago', day: 'Today', body: "Couldn't update the subscription.", status: 403, answer: REFUSAL_TEXT },
  { kind: 'refused', provider: 'SpeedyVPN', unread: true, time: '1 h ago', day: 'Today', body: "Couldn't update the subscription.", status: 410 },
  { kind: 'ended', provider: 'Northwind', unread: false, time: 'Yesterday', day: 'This week', body: 'This subscription has ended.' },
];

// A security fix beside the ordinary update before it, both read: the contrast the security fix's look makes.
const UPDATE_PAIR = [
  { kind: 'security', unread: false, time: '4 h ago', day: 'Today', body: 'Glitch VPN 1.4.1 fixes a security issue.' },
  { kind: 'version', unread: false, time: '20 Nov', day: 'November', body: 'Glitch VPN 1.4.0 is available.' },
];

// The switches: the app's notices; then the row of the providers' announcements, which opens their own list.
const NOTICE_SWITCHES = [
  { id: 'updates', icon: 'download', label: 'App updates', on: true },
  { id: 'ending', icon: 'avg_time', label: 'Subscription ending', on: true },
];

// The providers whose announcements the list switches, fifteen of them, two off; the row says how many are on.
const ANNOUNCEMENT_PROVIDERS = [
  'Glitch VPN',
  'SecureNet VPN',
  'SpeedyVPN',
  'VPN Cloud',
  'Northwind',
  'Northern Lights Secure Network Premium',
  'Aurora Proxy',
  'Blue Harbor',
  'Kestrel',
  'Lantern Net',
  'Mosaic VPN',
  'Orbit Link',
  'Quiet Route',
  'Tundra',
  'Zephyr VPN',
].map((name) => ({ name, on: name !== 'SpeedyVPN' && name !== 'Orbit Link' }));
const ANNOUNCEMENTS_IN_FORCE = `${ANNOUNCEMENT_PROVIDERS.filter((p) => p.on).length} of ${ANNOUNCEMENT_PROVIDERS.length}`;

// A long history, as twenty providers at twenty announcements each make it, with the app's notices among them: the
// stretch of November the frames scroll to, newest first, every item read. Made up from a few kinds of text, so the
// providers repeat what providers say.
const LONG_TEXTS = [
  'Maintenance tonight from 01:00 to 03:00 UTC. Connections may drop for a few minutes.',
  'New servers in Warsaw and Vilnius are in the list.',
  'Maintenance is over. All servers are back.',
  'Servers in Amsterdam move to a new data centre this week.',
  'Hysteria2 servers in Finland are in the list.',
  'The Frankfurt servers are slow tonight. Auto picks another one.',
];
const LONG_DAYS = ['23 Nov', '23 Nov', '22 Nov', '22 Nov', '21 Nov', '21 Nov', '20 Nov', '19 Nov', '19 Nov', '18 Nov', '17 Nov', '17 Nov', '16 Nov', '15 Nov', '14 Nov', '14 Nov', '13 Nov', '12 Nov'];
const LONG_NOTICES = {
  6: { kind: 'version', body: 'Glitch VPN 1.3.2 is available.' },
  10: { kind: 'ending', provider: 'Kestrel', body: 'This subscription ends in 3 days, on 20 November.' },
  15: { kind: 'refused', provider: 'Orbit Link', body: "Couldn't update the subscription.", status: 403 },
};
const LONG_HISTORY = LONG_DAYS.map((time, i) => ({
  provider: ANNOUNCEMENT_PROVIDERS[(i * 7) % ANNOUNCEMENT_PROVIDERS.length].name,
  body: LONG_TEXTS[(i * 5) % LONG_TEXTS.length],
  ...LONG_NOTICES[i],
  unread: false,
  time,
  day: 'November',
}));

// Where the long list stands in the frames: about the middle of four hundred and twelve items — twenty providers at
// twenty announcements and the app's own notices — which the drawn scroll thumb marks.
const LONG_HISTORY_TOTAL = 412;
const LONG_HISTORY_AT = 0.46;

// The filter at the centre's head: All providers, then every provider with an item in the history, by name. The app's
// version notices belong to no provider and show under All providers only.
const FILTER_ALL = 'All providers';
const FILTER_PROVIDERS = [FILTER_ALL, ...ANNOUNCEMENT_PROVIDERS.map((p) => p.name).sort((a, b) => a.localeCompare(b))];

// One provider's own history, as the filter shows it: its announcements and the app's notices about its subscription.
const SECURENET_HISTORY = [
  HISTORY[0],
  HISTORY[5],
  { provider: 'SecureNet VPN', unread: false, time: '23 Nov', day: 'November', body: 'Maintenance tonight from 01:00 to 03:00 UTC. Connections may drop for a few minutes.' },
  { provider: 'SecureNet VPN', unread: false, time: '17 Nov', day: 'November', body: 'New servers in Warsaw and Vilnius are in the list.' },
  HISTORY[7],
  HISTORY[8],
  { provider: 'SecureNet VPN', unread: false, time: '29 Oct', day: 'October', body: 'Servers in Amsterdam move to a new data centre this week.' },
];

// Android's notification channels, as Settings › Apps › Glitch VPN › Notifications lists them and as the app's System
// notifications rows mirror them, each with the system's verdict: Off where the channel is off, else Sound or Silent by
// its importance. The app makes the announcements' and the ending's channels silent and the updates' with sound; here
// the user has switched the announcements off in Android.
const ANDROID_CHANNELS = [
  { name: 'VPN status', on: true, verdict: 'Silent' },
  { name: 'Announcements', on: false, verdict: 'Off' },
  { name: 'Subscription ending', on: true, verdict: 'Silent' },
  { name: 'App updates', on: true, verdict: 'Sound' },
];

// What a notice that arrives while the app is on screen raises: the push toast with the centre card's title and text,
// the kind's glyph and the notice's own action; several at once are one toast that names their providers.
const ARRIVING_TOASTS = {
  announcement: { title: 'SecureNet VPN', body: 'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status.' },
  security: { title: 'Security update', icon: 'shield_lock', iconColor: 'var(--warning-mark)', body: 'Glitch VPN 1.4.1 fixes a security issue.', action: 'Update' },
  ending: { title: 'Glitch VPN', icon: 'avg_time', iconColor: 'var(--danger-fg)', body: 'This subscription ends in a day, on 4 December.', action: 'Renew' },
  refused: { title: 'VPN Cloud', icon: 'block', iconColor: 'var(--danger-fg)', body: "Couldn't update the subscription." },
  several: { title: '3 new notifications', body: 'SecureNet VPN, Glitch VPN and VPN Cloud' },
};

Object.assign(window, {
  NOTICE_KINDS,
  HISTORY,
  HISTORY_BY_PROVIDER,
  OVER_BUDGET_TEXT,
  CORNER_CASES,
  REFUSAL_TEXT,
  REFUSALS,
  UPDATE_PAIR,
  NOTICE_SWITCHES,
  ANNOUNCEMENT_PROVIDERS,
  ANNOUNCEMENTS_IN_FORCE,
  ANDROID_CHANNELS,
  ARRIVING_TOASTS,
  LONG_HISTORY,
  LONG_HISTORY_TOTAL,
  LONG_HISTORY_AT,
  FILTER_ALL,
  FILTER_PROVIDERS,
  SECURENET_HISTORY,
});
