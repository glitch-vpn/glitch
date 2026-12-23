// Area: add | K7, A · Flow A's samples: a subscription's link over https and over http, made-up configs for the editor — AmneziaWG,
// WireGuard, mihomo, xray, a provider's long profile —, and what the frames around the stepper show.

const SAMPLE_LINK = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
const SAMPLE_HTTP_LINK = 'http://spellbox.io/sub/8f3ac91e2b7dasdpja';
// Made-up configs for the editor: every key is FAKE padded to base64's 44, every id zeros.
const FAKE_PRIVATE_KEY = 'FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=';
const FAKE_PUBLIC_KEY = 'FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=';
const FAKE_SHARED_KEY = 'FAKEPSK0FAKEPSK0FAKEPSK0FAKEPSK0FAKEPSK0AAA=';
const FAKE_UUID = '00000000-0000-4000-8000-000000000000';
// The AmneziaWG config step 2.1 shows pasted: the field grows to hold it whole.
const SAMPLE_INI = [
  '[Interface]',
  `PrivateKey = ${FAKE_PRIVATE_KEY}`,
  'Address = 10.8.0.2/32',
  'Jc = 4',
  'Jmin = 40',
  'Jmax = 70',
  'S1 = 52',
  'S2 = 16',
  'H1 = 1033759284',
  'H2 = 2047281937',
  'H3 = 3141592653',
  'H4 = 4123456789',
  '[Peer]',
  `PublicKey = ${FAKE_PUBLIC_KEY}`,
  'Endpoint = 203.0.113.7:51820',
  'AllowedIPs = 0.0.0.0/0, ::/0',
].join('\n');
const SAMPLE_WIREGUARD = [
  '# Home server',
  '[Interface]',
  `PrivateKey = ${FAKE_PRIVATE_KEY}`,
  'Address = 10.8.0.2/32, fd00::2/128',
  'DNS = 1.1.1.1',
  '',
  '[Peer]',
  `PublicKey = ${FAKE_PUBLIC_KEY}`,
  `PresharedKey = ${FAKE_SHARED_KEY}`,
  'Endpoint = 203.0.113.7:51820',
  'AllowedIPs = 0.0.0.0/0, ::/0',
].join('\n');
const SAMPLE_MIHOMO = [
  'proxies:',
  '  - name: glitch-ams',
  '    type: vless',
  '    server: 203.0.113.7',
  '    port: 443',
  `    uuid: ${FAKE_UUID}`,
  '    tls: true # reality below',
  'proxy-groups:',
  '  - name: Auto',
  '    type: url-test',
  '    proxies: [glitch-ams]',
  'rules:',
  '  - MATCH,Auto',
].join('\n');
const SAMPLE_XRAY = [
  '{',
  '  "outbounds": [',
  '    {',
  '      "protocol": "vless",',
  '      "settings": {',
  '        "address": "203.0.113.7",',
  '        "port": 443,',
  `        "id": "${FAKE_UUID}"`,
  '      },',
  '      "streamSettings": { "network": "tcp", "security": "reality" }',
  '    }',
  '  ]',
  '}',
].join('\n');
// A provider's mihomo profile of twelve servers, too long for any container: the field reaches the
// container's maximum height and scrolls.
const SAMPLE_LONG = [
  '# Spellbox VPN, 12 servers',
  'mixed-port: 7890',
  'proxies:',
  ...['ams', 'fra', 'waw', 'hel', 'sto', 'lon', 'par', 'mad', 'mil', 'vie', 'prg', 'ist'].flatMap((city, i) => [
    `  - name: spellbox-${city}`,
    '    type: vless',
    `    server: 203.0.113.${10 + i}`,
    '    port: 443',
    `    uuid: ${FAKE_UUID}`,
  ]),
  'rules:',
  '  - MATCH,spellbox-ams',
].join('\n');

// Edit config (approved 2026-12-09 B-0691): an AmneziaWG server of the user's own whose address moved. The editor opens on what
// the server holds (SAMPLE_INI), the Endpoint is typed over, and the three texts a Save refuses: a bare address, which
// is no config; three links, more than one server; the link another server of My own servers already holds.
const SAMPLE_INI_MOVED = SAMPLE_INI.replace('Endpoint = 203.0.113.7:51820', 'Endpoint = 203.0.113.42:51820');
const SAMPLE_BARE_ENDPOINT = '203.0.113.42:51820';
const SAMPLE_THREE_LINKS = [
  `vless://${FAKE_UUID}@ams.example.org:443?security=reality&type=tcp#Amsterdam`,
  `vless://${FAKE_UUID}@fra.example.org:443?security=reality&type=tcp#Frankfurt`,
  `trojan://${FAKE_UUID}@hel.example.org:443?type=ws#Helsinki`,
].join('\n');
const SAMPLE_DUPLICATE_LINK = `vless://${FAKE_UUID}@ams.example.org:443?security=reality&type=xhttp#Amsterdam 1`;

// The frames around the stepper: a link opened from outside, a subscription moved to another address, a routing
// profile a link adds, two providers' subscriptions in full, more providers for a longer list.

const LINKED = {
  subscription: { address: 'https://spellbox.io/sub/8f3ac91e2b7dasdpja', host: 'https://spellbox.io/' },
  server: {
    name: 'Amsterdam 1',
    protocol: { transport: 'vless', network: 'xhttp' },
    settings: [
      ['Address', 'ams1.spellbox.io:443'],
      ['Security', 'reality'],
      ['SNI', 'www.microsoft.com'],
      ['Path', '/xhttp'],
    ],
    fingerprint: 'chrome',
  },
};

// A link of the user's own server with a certificate of its own making: it turns the certificate check off (K8, #933).
const LINKED_UNVERIFIED = {
  name: 'Helsinki 2',
  protocol: { transport: 'hysteria2', unverified: true },
  settings: [
    ['Address', '203.0.113.60:8443'],
    ['SNI', 'www.example.com'],
  ],
  fingerprint: 'From the settings',
};

const MOVE_FROM = { host: 'https://sub.securenet.io/' };
const MOVE_FROM_HTTP = { host: 'http://sub.securenet.io/' };
const MOVE_TO = { host: 'https://sub.securenet.net/' };
const MOVE_TO_LOCAL = { host: 'http://192.168.1.20/' };

const IMPORTED_RULES = [
  { type: 'domain', value: 'spellbox.io', outcome: 'proxy' },
  { type: 'app', value: 'com.example.browser', outcome: 'direct' },
  { type: 'geosite', value: 'netflix', outcome: 'proxy' },
  { type: 'ip/cidr', value: '0.0.0.0/0', outcome: 'direct' },
  { type: 'geosite', value: 'category-ads', outcome: 'reject' },
  { type: 'geoip', value: 'nl', outcome: 'proxy' },
  { type: 'keyword', value: 'stream', outcome: 'proxy' },
  { type: 'process', value: 'steam.exe', outcome: 'direct' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct' },
];

const IMPORTED_PROFILE = {
  name: 'Spellbox routing',
  rules: IMPORTED_RULES,
  facts: [
    ['Geoip.dat', 'cdn.jsdelivr.net'],
    ['Geosite.dat', 'cdn.jsdelivr.net'],
    ['DNS through VPN', 'dns.google'],
    ['DNS bypassing VPN', '77.88.8.8'],
    ['Domain Strategy', 'IpIfNonMatch'],
  ],
};

// A provider's addresses, as the subscription and its routing profile name them.
const SUBSCRIPTIONS = {
  spellbox: {
    address: 'https://spellbox.io/sub/8f3ac91e2b7dasdpja',
    host: 'https://spellbox.io/',
    routing: 'https://spellbox.io/routing/default.json',
    geoip: 'https://cdn.spellbox.io/geo/geoip.dat',
    geosite: 'https://cdn.spellbox.io/geo/geosite.dat',
    dns: 'https://dns.spellbox.io/dns-query',
    directDns: '77.88.8.8',
    updated: '13:04 26.08.2026',
    servers: 15,
  },
  securenet: {
    address: 'https://sub.securenet.io/api/v1/client/subscribe?token=c41d0e77b9',
    host: 'https://sub.securenet.io/',
    routing: 'https://sub.securenet.io/routing/profile.json',
    geoip: 'https://sub.securenet.io/geo/geoip.dat',
    geosite: 'https://sub.securenet.io/geo/geosite.dat',
    dns: 'tls://dns.securenet.io',
    directDns: '1.1.1.1',
    updated: '09:12 26.08.2026',
    servers: 30,
  },
};

// The provider list with SecureNet VPN's ⋮ open. On the phone the list runs longer than K10's sample, so
// the open menu stays inside the sheet's body.
const MORE_PROVIDERS = [
  { name: 'StreamGuard VPN', count: '50 servers', used: 4, limit: 50, ping: 120 },
  { name: 'PrivacyLink', count: '12 servers', used: 1, limit: 100, ping: 240 },
  { name: 'Mug VPN', count: '18 servers', used: 6, limit: 100, ping: 87 },
  { name: 'Spellbox VPN', count: '15 servers', used: 2, limit: 100, ping: 320 },
];

Object.assign(window, {
  SAMPLE_LINK,
  SAMPLE_HTTP_LINK,
  SAMPLE_INI,
  SAMPLE_WIREGUARD,
  SAMPLE_MIHOMO,
  SAMPLE_XRAY,
  SAMPLE_LONG,
  SAMPLE_INI_MOVED,
  SAMPLE_BARE_ENDPOINT,
  SAMPLE_THREE_LINKS,
  SAMPLE_DUPLICATE_LINK,
  LINKED,
  LINKED_UNVERIFIED,
  MOVE_FROM,
  MOVE_FROM_HTTP,
  MOVE_TO,
  MOVE_TO_LOCAL,
  IMPORTED_PROFILE,
  SUBSCRIPTIONS,
  MORE_PROVIDERS,
});
