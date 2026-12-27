// Area: tv | K32–K36 · Android TV sample data: the providers on the shelf, their countries and servers, the user's own
// servers, a subscription, the device link's address and code, the apps. Made up; no key here is real.

// The providers on Home's shelf (K33): Auto, Favourites, then the providers by last use.
// `oneCountry`: its servers stand in one country, so the desktop's tree has no countries to fold under it (K42).
const TV_TILES = [
  { id: 'auto', icon: 'vpn_lock', name: 'Auto', appNamed: true, count: 'All providers', ping: 87 },
  { id: 'favourites', icon: 'star', name: 'Favourites', appNamed: true, count: '4 servers', ping: 87 },
  { id: 'Example VPN', name: 'Example VPN', used: 12.5, limit: 20, ping: 87 },
  { id: 'SecureNet VPN', name: 'SecureNet VPN', used: 2.3, limit: 30, ping: 112 },
  { id: 'SpeedyVPN', name: 'SpeedyVPN', ended: true, ping: 87, oneCountry: true },
  { id: 'My own servers', name: 'My own servers', appNamed: true, count: '5 servers', ping: 61 },
];

// Ten subscriptions and more: seven providers by last use, My own servers among them, with Auto, Favourites and
// Add around them — eleven tiles, four screens of shelf. The choice in force is Example VPN's Auto, so Example VPN is
// the third tile; the provider used longest ago, with a long name, is the last before Add.
const TV_MANY_TILES = [
  TV_TILES[0],
  TV_TILES[1],
  { id: 'Example VPN', name: 'Example VPN', used: 12.5, limit: 20, ping: 87 },
  { id: 'SecureNet VPN', name: 'SecureNet VPN', used: 2.3, limit: 30, ping: 112 },
  TV_TILES[5],
  { id: 'Mug VPN', name: 'Mug VPN', used: 41, limit: 50, ping: 94 },
  { id: 'StreamGuard VPN', name: 'StreamGuard VPN', expiresIn: 5, ping: 131 },
  { id: 'SpeedyVPN', name: 'SpeedyVPN', ended: true, ping: 87 },
  { id: 'NotAVPN', name: 'NotAVPN', count: '12 servers', ping: 220 },
  { id: 'Northern Lights Secure Network', name: 'Northern Lights Secure Network', used: 8.1, limit: 50, ping: 148 },
];

// The shelf in Russian with three subscriptions near their end (#1237): the longest count beside a ping and an ordinary
// one, and one whose servers were never measured.
const ruEnd = (count, tone = 'danger') => ({ text: `Истекает через ${count}`, tone, wraps: true });
const TV_ENDING_TILES = [
  { ...TV_TILES[0], name: 'Авто', count: 'Все провайдеры' },
  { ...TV_TILES[2], fact: { text: '12.5 из 20 ГБ', tone: 'muted' } },
  { id: 'SecureNet VPN', name: 'SecureNet VPN', fact: ruEnd('22\u00a0минуты'), ping: 112 },
  { id: 'StreamGuard VPN', name: 'StreamGuard VPN', fact: ruEnd('3\u00a0дня'), ping: 131 },
  { id: 'Mug VPN', name: 'Mug VPN', fact: ruEnd('5\u00a0дней', 'warning'), waiting: true },
  { ...TV_TILES[5], name: 'Мои серверы', count: '5 серверов' },
];

const TV_COUNTRIES = [
  { code: 'nl', name: 'Netherlands', count: 38, rows: [
    { name: 'Amsterdam 1', ping: 87, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Amsterdam 2', ping: 94, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { name: 'Amsterdam 3', ping: 112, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Rotterdam 1', ping: 131, protocol: { transport: 'hysteria2' } },
    { name: 'Rotterdam 2', ping: 148, protocol: { transport: 'hysteria2' } },
  ] },
  { code: 'de', name: 'Germany', count: 44, rows: [
    { name: 'Frankfurt 1', ping: 112, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { name: 'Frankfurt 2', ping: 130, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Berlin 1', ping: 341, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Munich 1', ping: 402, protocol: { transport: 'wg' } },
    { name: 'Munich 2', ping: 455, protocol: { transport: 'wg' } },
  ] },
  { code: 'fi', name: 'Finland', count: 17, rows: [
    { name: 'Helsinki 1', ping: 220, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Helsinki 2', ping: 245, protocol: { transport: 'vless', network: 'xhttp' } },
  ] },
];

// A TV on its first day (#982): the subscription TV84 has just added is the only provider, nothing is a favourite yet,
// and Auto across all providers is the choice in force. Its 15 servers are in three countries.
const TV_FIRST_SUBSCRIPTION = 'Spellbox VPN';
const TV_FIRST_DAY_TILES = [
  { id: 'auto', icon: 'vpn_lock', name: 'Auto', appNamed: true, count: 'All providers', ping: 87 },
  { id: TV_FIRST_SUBSCRIPTION, name: TV_FIRST_SUBSCRIPTION, used: 0, limit: 100, ping: 87 },
];
const TV_FIRST_COUNTRIES = TV_COUNTRIES.map((country, i) => ({
  ...country,
  count: [6, 5, 4][i],
  rows: country.rows.map((row) => ({ ...row, favourite: false })),
}));

// The same day with one AmneziaWG server of the user's own (TV152) in place of the subscription.
const TV_FIRST_OWN = { flag: null, name: 'Home router', protocol: { transport: 'awg' }, ping: 61 };
const TV_FIRST_OWN_TILES = [
  { id: 'auto', icon: 'vpn_lock', name: 'Auto', appNamed: true, count: 'All providers', ping: 61 },
  { id: 'My own servers', name: 'My own servers', appNamed: true, count: '1 server', ping: 61 },
];

const TV_MORE_COUNTRIES = [
  { code: 'gb', name: 'United Kingdom', count: 31 },
  { code: 'us', name: 'United States', count: 64 },
  { code: 'tr', name: 'Türkiye', count: 12 },
];

// The last country of Example VPN's list, its last rows: the list scrolled to its end (TV75).
const TV_LAST_COUNTRY = { code: 'tr', name: 'Türkiye', count: 12, rows: [
  { name: 'Istanbul 4', ping: 251, protocol: { transport: 'vless', network: 'xhttp' } },
  { name: 'Istanbul 5', ping: 268, protocol: { transport: 'vless', network: 'xhttp' } },
  { name: 'Izmir 1', ping: 281, protocol: { transport: 'trojan', network: 'ws' } },
  { name: 'Ankara 1', ping: 296, protocol: { transport: 'hysteria2' }, favourite: true },
  { name: 'Ankara 2', ping: 312, protocol: { transport: 'hysteria2' } },
] };

// Example VPN's list from Germany down, as a list scrolled deep shows it (K42 «Back to top»).
const DEEP_COUNTRIES = [
  { ...TV_COUNTRIES[1], rows: [...TV_COUNTRIES[1].rows, { name: 'Dusseldorf 2 for streaming in 4K', ping: 470, protocol: { transport: 'trojan', network: 'ws' } }] },
  TV_COUNTRIES[2],
  { ...TV_MORE_COUNTRIES[0], rows: [
    { name: 'London 1', ping: 231, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'London 4', ping: 238, protocol: { transport: 'vless', network: 'xhttp' }, favourite: true },
    { name: 'Manchester 1', ping: 252, protocol: { transport: 'hysteria2' } },
    { name: 'Manchester 2', ping: 266, protocol: { transport: 'hysteria2' } },
  ] },
  { ...TV_MORE_COUNTRIES[1], rows: [
    { name: 'New York 1', ping: 301, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'New York 2', ping: 309, protocol: { transport: 'vless', network: 'xhttp' } },
    { name: 'Seattle 1', ping: 344, protocol: { transport: 'trojan', network: 'ws' } },
    { name: 'Dallas 1', ping: 352, protocol: { transport: 'hysteria2' } },
  ] },
];

// My own servers on the TV: a config each, two with no country, one list with no countries column (K33: a provider
// in one country has none, and a user's own servers are not split by country).
const TV_OWN_SERVERS = [
  { flag: null, name: 'Home router', protocol: { transport: 'awg' }, ping: 61, favourite: true },
  { flag: 'de', name: 'Office', protocol: { transport: 'vless', network: 'tcp' }, ping: 84 },
  { flag: 'fi', name: 'Helsinki VPS', protocol: { transport: 'vless', network: 'xhttp' }, ping: 132 },
  { flag: 'us', name: 'Old VPS', protocol: { transport: 'trojan', network: 'ws' }, ping: 240 },
  { flag: null, name: 'Proxy at work', protocol: { transport: 'socks', unencrypted: true }, ping: 310 },
];

// A server of the user's own with a name longer than its row: the marquee's specimen (K32) and TV59.
const TV_LONG_OWN = { flag: 'de', name: 'Office in Frankfurt behind the second router', protocol: { transport: 'vless', network: 'tcp' }, ping: 84 };

// The own server Share shows on the TV (TV58); made up, the key is not real.
const TV_SHARED_OWN = {
  name: 'Office',
  protocol: { transport: 'vless', network: 'tcp' },
  link: 'vless://0c9e4b7a-2f61-4d3e-8b15-6a7c9d2e4f10@office.example.org:443?security=reality&type=tcp&sni=www.example.com&fp=chrome&pbk=Zx4mQ8vT2kLr9WcN6pYh3sJd7fGb1aEu5oKi0nVq-Rw#Office',
};

// The subscription Details shows on the TV (TV63–TV65): SpeedyVPN's.
const TV_SPEEDY_SUBSCRIPTION = {
  name: 'SpeedyVPN',
  host: 'https://speedyvpn.net/',
  servers: 3,
  updated: '08:40 26.08.2026',
  routing: 'https://speedyvpn.net/api/v2/routing/profile-default.json',
  geoip: 'https://github.com/speedyvpn/geo/releases/latest/download/geoip.dat',
  geosite: 'https://github.com/speedyvpn/geo/releases/latest/download/geosite.dat',
  dns: 'https://dns.speedyvpn.net/dns-query',
  directDns: '77.88.8.8',
};

// The TV's address and code on the device link (K34); K38's LINKED_TV repeats them.
const TV_LINK = { address: '192.168.1.24:41873', code: 'K7Q-M2X' };

// The servers of the user's own a phone sends by Send to TV (K38's LINK_OWN), as the TV's confirmation reads them
// (TV152, TV153): an AmneziaWG config has no link, so only its name, protocol and endpoint; a vless link its
// address, security and SNI. The keys, the UUID and the password stay out of the sample as they stay off the screen.
const TV_RECEIVED_AWG = {
  name: 'Home router',
  protocol: { transport: 'awg' },
  settings: [['Address', '198.51.100.24:51820']],
};
const TV_RECEIVED_LINK = {
  name: 'Office Frankfurt',
  protocol: { transport: 'vless', network: 'tcp' },
  settings: [
    ['Address', '203.0.113.40:443'],
    ['Security', 'tls'],
    ['SNI', 'office.example.net'],
  ],
};

// One config's text holding several server links, as the TV's confirmation reads them (TV155, TV156): each by its name,
// its K8 protocol and its address, nothing more; a socks proxy carries the unencrypted mark wherever its protocol shows.
const TV_RECEIVED_SERVERS = [
  { name: 'Frankfurt 1', protocol: { transport: 'vless', network: 'tcp' }, address: 'de1.example.net:443' },
  { name: 'Frankfurt 2', protocol: { transport: 'vless', network: 'xhttp' }, address: 'de2.example.net:443' },
  { name: 'Amsterdam', protocol: { transport: 'trojan', network: 'ws' }, address: 'nl.example.net:443' },
  { name: 'Home proxy', protocol: { transport: 'socks', unencrypted: true }, address: '192.168.1.20:1080' },
  { name: 'Helsinki', protocol: { transport: 'hysteria2' }, address: 'fi.example.net:8443' },
  { name: 'Warsaw', protocol: { transport: 'vmess', network: 'grpc' }, address: 'pl.example.net:443' },
  { name: 'Tokyo', protocol: { transport: 'ss' }, address: '198.51.100.7:8388' },
];

// TV157 (approved 2026-12-07, B-0675): the same config's servers with the link's security on the K8 line — reality or tls where the
// link chooses it, nothing where the protocol fixes it — at the longest real cases: «vless reality xhttp», «trojan tls
// httpupgrade», a long name, and a plain VLESS link (no TLS, no VLESS encryption) with the unencrypted mark, as the
// socks proxy has.
const TV_RECEIVED_SERVERS_SECURITY = [
  { name: 'Frankfurt Premium Reality 1', protocol: { transport: 'vless', security: 'reality', network: 'xhttp' }, address: 'de1.example.net:443' },
  { name: 'Frankfurt 2', protocol: { transport: 'trojan', security: 'tls', network: 'httpupgrade' }, address: 'de2.example.net:443' },
  { name: 'Office', protocol: { transport: 'vless', network: 'tcp', unencrypted: true }, address: '203.0.113.40:8080' },
  { name: 'Amsterdam', protocol: { transport: 'vless', security: 'tls', network: 'ws' }, address: 'nl.example.net:443' },
  { name: 'Home proxy', protocol: { transport: 'socks', unencrypted: true }, address: '192.168.1.20:1080' },
  { name: 'Helsinki', protocol: { transport: 'hysteria2' }, address: 'fi.example.net:8443' },
  { name: 'Warsaw', protocol: { transport: 'vmess', security: 'tls', network: 'grpc' }, address: 'pl.example.net:443' },
  { name: 'Tokyo', protocol: { transport: 'ss' }, address: '198.51.100.7:8388' },
];

// The apps by name; `list` is the list that holds the app, if any.
const TV_APPS = [
  { name: 'Kodi', id: 'org.xbmc.kodi', list: 'direct' },
  { name: 'Plex', id: 'com.plexapp.android', list: 'direct' },
  { name: 'Spotify', id: 'com.spotify.tv.android' },
  { name: 'TV Bro', id: 'com.phlox.tvwebbrowser' },
  { name: 'Twitch', id: 'tv.twitch.android.app', list: 'proxy' },
  { name: 'VLC', id: 'org.videolan.vlc', list: 'direct' },
  { name: 'YouTube', id: 'com.google.android.youtube.tv' },
];

// Every package, with Hide system apps off: the system's own among the apps, by name. Casting to the TV runs in
// Chromecast built-in, a system package with no launcher entry: routing what a phone casts takes this list.
const TV_ALL_PACKAGES = [
  { name: 'Android TV Home', id: 'com.google.android.tvlauncher' },
  { name: 'Chromecast built-in', id: 'com.google.android.apps.mediashell' },
  { name: 'Google Play services', id: 'com.google.android.gms' },
  { name: 'Google Play Store', id: 'com.android.vending' },
  ...TV_APPS.slice(0, 2),
  { name: 'Live Channels', id: 'com.google.android.tv' },
  ...TV_APPS.slice(2),
];

Object.assign(window, {
  TV_TILES,
  TV_MANY_TILES,
  TV_ENDING_TILES,
  TV_SPEEDY_SUBSCRIPTION,
  TV_OWN_SERVERS,
  TV_LONG_OWN,
  TV_SHARED_OWN,
  TV_COUNTRIES,
  TV_FIRST_SUBSCRIPTION,
  TV_FIRST_DAY_TILES,
  TV_FIRST_COUNTRIES,
  TV_FIRST_OWN,
  TV_FIRST_OWN_TILES,
  TV_MORE_COUNTRIES,
  DEEP_COUNTRIES,
  TV_LAST_COUNTRY,
  TV_LINK,
  TV_RECEIVED_AWG,
  TV_RECEIVED_LINK,
  TV_RECEIVED_SERVERS,
  TV_RECEIVED_SERVERS_SECURITY,
  TV_APPS,
  TV_ALL_PACKAGES,
});
