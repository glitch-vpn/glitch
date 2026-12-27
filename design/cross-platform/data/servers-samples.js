// Area: servers | K10–K12, K29 · The servers' samples several files share: the providers, a provider's servers, the favourites,
// the advanced table's groups, and the user's own servers to share.

const PROVIDERS = [
  { name: 'My own servers', count: '30 servers', ping: 87, mine: true },
  { name: 'Example VPN', count: '30 servers', used: 17, limit: 20, ping: 87 },
  { name: 'SecureNet VPN', count: '50 servers', used: 2.3, limit: 30, ping: 87 },
  { name: 'SpeedyVPN', count: '100 servers', used: 20, limit: 20, ended: true, ping: 87 },
];

const SERVERS = [
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', protocol: { transport: 'vless', network: 'xhttp' }, ping: 87 },
  { flag: 'de', name: 'Sindre Germany', protocol: { transport: 'vless', network: 'xhttp' }, ping: 320 },
  { flag: 'fi', name: 'Ragadas Helsinki 4', protocol: { transport: 'vless', network: 'xhttp' }, ping: 720 },
  { flag: 'gb', name: 'Kestrel London', protocol: { transport: 'socks', unencrypted: true }, ping: 940 },
  { flag: 'us', name: 'Abred New York', protocol: { transport: 'awg' }, ping: null },
];

// Favourites (B-0471): the servers a user starred, from every provider and from My own servers, by ping like any
// server list; `provider` names where each comes from, before its protocol, `own` marks a server of the user's own.
const FAVOURITE_SERVERS = [
  { flag: null, name: 'Home router', provider: 'My own servers', protocol: { transport: 'awg' }, own: true, ping: 24 },
  { flag: 'nl', name: 'Amsterdam 1 Amsterdam 2', provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' }, ping: 87 },
  { flag: 'tr', name: 'Mira Istanbul', provider: 'SecureNet VPN', protocol: { transport: 'hysteria2' }, ping: 410 },
  { flag: 'fi', name: 'Ragadas Helsinki 4', provider: 'Example VPN', protocol: { transport: 'vless', network: 'xhttp' }, ping: 720 },
];

// The providers' groups in the order their subscriptions were added. A pick never moves a group: the one
// the connection runs through keeps its place.
const TABLE_GROUPS = [
  {
    name: 'SecureNet Pro',
    count: '30 servers',
    rows: [
      { name: 'Drexel', ping: 1400, protocol: { transport: 'vless', network: 'ws' }, updated: '01.11.2026' },
      { name: 'NordShield', ping: 1600, protocol: { transport: 'vmess', network: 'h2' }, updated: '05.12.2026', favourite: true },
      { name: 'QuantumGuard', ping: 2000, protocol: { transport: 'trojan', network: 'ws' }, updated: '12.01.2027' },
    ],
  },
  {
    name: 'StreamGuard VPN',
    count: '50 servers',
    rows: [
      { name: 'BrightWave', ping: 1800, protocol: { transport: 'vmess', network: 'ws' }, updated: '15.03.2026' },
      { name: 'SecureWeb', ping: 1700, protocol: { transport: 'trojan', network: 'h2' }, updated: '20.06.2026', favourite: true },
      { name: 'DataShield', ping: 2100, protocol: { transport: 'vless', network: 'ws' }, updated: '10.09.2027' },
    ],
  },
  {
    name: 'PrivacyLink',
    count: '35 servers',
    rows: [
      { name: 'CyberGuard', ping: 1500, protocol: { transport: 'vmess', network: 'tcp' }, updated: '22.04.2026', favourite: true },
      { flag: 'gb', name: 'Kestrel', ping: 1900, protocol: { transport: 'socks', unencrypted: true }, updated: '22.04.2026' },
    ],
  },
];

// The table scrolled deep: StreamGuard VPN's fifty servers, the stretch of them a frame shows, and the groups after it.
const DEEP_ROWS = [
  ['nl', 'BrightWave', 1800, 'vmess', 'ws', '15.03.2026'], ['nl', 'SecureWeb', 1700, 'trojan', 'h2', '20.06.2026', true], ['nl', 'DataShield', 2100, 'vless', 'ws', '10.09.2027'],
  ['de', 'Frankfurt 1', 112, 'vless', 'xhttp', '02.12.2026'], ['de', 'Frankfurt 2', 130, 'vless', 'xhttp', '02.12.2026', true], ['de', 'Berlin 1', 341, 'vless', 'xhttp', '02.12.2026'],
  ['fi', 'Helsinki 1', 220, 'vless', 'xhttp', '02.12.2026'], ['fi', 'Helsinki 2', 245, 'vless', 'xhttp', '02.12.2026'], ['gb', 'London 1', 231, 'trojan', 'ws', '28.11.2026'],
  ['gb', 'London 4', 238, 'trojan', 'ws', '28.11.2026', true], ['gb', 'Manchester 1', 252, 'vmess', 'ws', '28.11.2026'], ['us', 'New York 1', 301, 'vless', 'xhttp', '28.11.2026'],
  ['us', 'New York 2', 309, 'vless', 'xhttp', '28.11.2026'], ['us', 'Seattle 1', 344, 'trojan', 'ws', '28.11.2026'], ['tr', 'Istanbul 4', 251, 'vless', 'xhttp', '28.11.2026'],
  ['tr', 'Izmir 1', 281, 'trojan', 'ws', '28.11.2026'], ['tr', 'Ankara 1', 296, 'vless', 'xhttp', '28.11.2026'],
].map(([flag, name, ping, transport, network, updated, favourite]) => ({ flag, name, ping, protocol: { transport, network }, updated, favourite }));
const DEEP_TABLE_GROUPS = [
  TABLE_GROUPS[0],
  { ...TABLE_GROUPS[1], rows: DEEP_ROWS },
  { ...TABLE_GROUPS[2], rows: [...TABLE_GROUPS[2].rows, ...DEEP_ROWS.slice(3, 9)] },
  { name: 'SpeedyVPN', count: '18 servers', rows: DEEP_ROWS.slice(6, 14) },
];

// My own servers in the table, at the top: the user added a server to them, and that lifts their group
// over the providers'. Updated is the day each server was added.
const OWN_TABLE_GROUP = {
  name: 'My own servers',
  count: '2 servers',
  mine: true,
  rows: [
    { flag: 'de', name: 'Sindre Germany', ping: 320, protocol: { transport: 'vless', network: 'xhttp' }, updated: '13.11.2026' },
    { flag: null, name: 'Home router', ping: 24, protocol: { transport: 'awg' }, updated: '14.11.2026' },
  ],
};

// The starred lines of TABLE_GROUPS, gathered in Favourites with their providers, by ping.
const FAVOURITE_TABLE_ROWS = TABLE_GROUPS.flatMap((g) => g.rows.filter((r) => r.favourite).map((r) => ({ ...r, provider: g.name }))).sort((a, b) => a.ping - b.ping);

// A server of the user's own, as its share link names it. Made up: no live key.
const SHARED_SERVER = {
  name: 'Amsterdam 1',
  protocol: { transport: 'vless', network: 'xhttp' },
  link: 'vless://5f2c1e9a-7b3d-4c8e-9a61-2d4f8b0c3e75@ams1.example.net:443?security=reality&type=xhttp&sni=www.microsoft.com&fp=chrome#Amsterdam%201',
};

// A server of the user's own that was added from a config, not a link: an AmneziaWG one. Its stored text
// is the config, so the row that holds it is «Config». Made up: the keys are not real.
const SHARED_CONFIG_SERVER = {
  name: 'Home router',
  protocol: { transport: 'awg' },
  config: '[Interface]\nPrivateKey = yJ3kQm7vR2pX9wLc4tB8nF1hZ6sD0aGe5uKqWiYoTlE=\nAddress = 10.8.0.2/32\nJc = 4\nJmin = 40\nJmax = 70\n[Peer]\nPublicKey = Hq8mN2rT5vX0bC7kL1pZ9wD4sF6gJ3yAeUiOoRtYuIc=\nEndpoint = 203.0.113.24:51820\nAllowedIPs = 0.0.0.0/0, ::/0',
};

// The frames' choices: what Home shows as picked, the server whose options, ping and star the frames show, the
// user's own servers in the frames.

const FLAG_NL = './assets/images/flags/nl.png';
const FLAG_DE = './assets/images/flags/de.png';

// SS1 picked a Example VPN server through Auto, so choose-provider marks Example VPN and choose-server
// marks its Auto row; SS2 runs through Mug VPN.
const SELECTION = {
  collecting: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Example VPN', ping: 1200 },
  disconnected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Example VPN', ping: 1200 },
  connected: { title: 'Amsterdam 1', flag: FLAG_NL, auto: true, provider: 'Mug VPN', ping: 87 },
};

// Favourites' Auto is the choice (SS14, SP11, SM19, SM20): the button and K9 read as under a provider's Auto — the
// node the core named, `vpn_lock` before the pool, here «Favourites». The phone's K4 bar is the node's subscription: the
// least ping of the favourites is Home router, a server of the user's own, so there is none.
const FAVOURITES_AUTO = { title: 'Home router', flag: null, auto: true, provider: 'Favourites', ping: 24 };

const SWITCH_FROM = { title: 'Amsterdam 1', flag: FLAG_NL, provider: 'Example VPN', ping: 87 };
const SWITCH_TO = { title: 'Frankfurt 1', flag: FLAG_DE, provider: 'Example VPN', ping: 112 };
const SWITCH_REFUSED = { tone: 'error', title: `Couldn't switch. Still on ${SWITCH_FROM.title}.` };

// One server picked from the favourites (SS15, SM21, SM22): the choice remembers the group it was picked from, so the
// provider choice selects Favourites, not Example VPN. The button names the server's own provider: it is one server, not a
// pool, and the phone's K4 bar under it is that provider's subscription.
const FROM_FAVOURITES = { title: 'Amsterdam 1 Amsterdam 2', flag: FLAG_NL, auto: false, provider: 'Example VPN', ping: 87 };

// A server of the user's own: no country (the neutral flag slot), no subscription behind it.
const OWN_SERVER = { flag: null, auto: false, provider: 'My own servers' };

// The server whose options, ping and star the frames show: a Example VPN server that is not a favourite.
const PICKED_SERVER = 'Sindre Germany';

const FAVOURITES_TITLE = 'Favourites';

// The last favourite, just unstarred in the list: it keeps its place with the outline star until the list is left.
const LAST_UNMARKED = [{ ...FAVOURITE_SERVERS[1], unmarked: true }];

// My own servers with Home router among them, the one of them that is a favourite.
const OWN_SERVERS = SERVERS.map((server, i) => (i === 3 ? { ...server, flag: null, name: 'Home router' } : server));
const OWN_FAVOURITES = ['Home router'];
// The server of the user's own whose options open Send to TV (SM23, SS16, then SM24, SM25 — K38's CHOSEN_OWN).
const OWN_SENT = 'Abred New York';

const SHARE_TITLE = 'Share';

Object.assign(window, {
  PROVIDERS,
  SERVERS,
  FAVOURITE_SERVERS,
  TABLE_GROUPS,
  OWN_TABLE_GROUP,
  DEEP_TABLE_GROUPS,
  FAVOURITE_TABLE_ROWS,
  SHARED_SERVER,
  SHARED_CONFIG_SERVER,
  SELECTION,
  SWITCH_FROM,
  SWITCH_TO,
  SWITCH_REFUSED,
  FAVOURITES_AUTO,
  FROM_FAVOURITES,
  OWN_SERVER,
  PICKED_SERVER,
  FAVOURITES_TITLE,
  LAST_UNMARKED,
  OWN_SERVERS,
  OWN_FAVOURITES,
  OWN_SENT,
  SHARE_TITLE,
});
