// Area: info | K22–K25 · Connection info's samples: the session the strip and the card show, the log lines at Info and the
// connections the Routing Inspector lists.

const CONNECTION_SAMPLE = {
  provider: 'Example VPN',
  server: 'Amsterdam 1',
  country: 'Netherlands',
  flag: 'nl',
  transport: 'vless',
  network: 'xhttp',
  duration: '23m 58s',
  ipv4: '198.51.100.43',
  ipv6: '2001:db8:381:76cb::',
  downloaded: '4.2 MB',
  uploaded: '429.1 KB',
};

// The session on a server whose link turns the certificate check off (K8, #933).
const CONNECTION_UNVERIFIED = { ...CONNECTION_SAMPLE, server: 'Helsinki 2', country: 'Finland', flag: 'fi', transport: 'hysteria2', network: undefined, unverified: true };

// At Info: info, warnings and errors.
const SAMPLE_LOGS = [
  { time: '12:47:04.349', level: 'info', component: 'proxy', message: 'XtlsPadding 59 1254 2' },
  { time: '12:47:04.448', level: 'info', component: 'proxy', message: 'Xtls Unpadding new block, content 2848 padding 53 command 0' },
  { time: '12:47:04.448', level: 'info', component: 'proxy', message: 'XtlsFilterTls found tls 1.3! 1163 TLS_AES_128_GCM_SHA256' },
  { time: '12:47:04.607', level: 'info', component: 'proxy', message: 'CopyRawConn (maybe) readv' },
  { time: '12:47:04.865', level: 'info', component: 'app/stats', message: 'Stats: rx=12764685032, tx=473809554, durationMs=19930836' },
  { time: '12:47:05.949', level: 'info', component: 'app/dns', message: 'FakeDNS got answer: api2.cursor.sh [198.19.185.29]' },
  { time: '12:47:05.956', level: 'info', component: 'proxy/socks', message: 'TCP Connect request to tcp:198.19.185.29:443' },
  { time: '12:47:05.956', level: 'warning', component: 'app/dispatcher', message: 'sniffed domain: api2.cursor.sh' },
  { time: '12:47:05.956', level: 'info', component: 'app/dispatcher', message: 'taking detour [proxy] for [tcp:api2.cursor.sh:443]' },
  { time: '12:47:05.956', level: 'info', component: 'transport/internet/tcp', message: 'dialing TCP to tcp:198.51.100.61:443' },
  { time: '12:47:06.188', level: 'error', component: 'proxy/vless/outbound', message: 'failed to process outbound traffic: tunneling request to tcp:api2.cursor.sh:443 via 198.51.100.61:443 timed out' },
  { time: '12:47:06.204', level: 'info', component: 'app/dispatcher', message: 'taking detour [direct] for [udp:ya.ru:443]' },
  { time: '12:47:06.311', level: 'info', component: 'proxy/freedom', message: 'connection opened to udp:ya.ru:443, local endpoint 10.0.14.23:51402' },
  { time: '12:47:06.540', level: 'info', component: 'app/stats', message: 'Stats: rx=12764701280, tx=473812006, durationMs=19931511' },
];

const SAMPLE_CONNECTIONS = [
  { time: '12:47:04.448', network: 'udp', host: 'api.telegram.org:443', source: '10.0.14.23:51314', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite telegram' },
  { time: '12:47:04.733', network: 'udp', host: '[2a00:1450:4001:82a::200e]:443', source: '[fd12::1]:39201', inbound: 'tun', outbound: 'block', rule: 'GeoSite ads' },
  { time: '12:47:04.766', network: 'tcp', host: 'netflix.com:443', source: '10.0.14.23:50097', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.server, rule: 'Domain netflix.com' },
  { time: '12:47:04.810', network: 'tcp', host: 'api.openai.com:443', source: '10.0.14.23:50112', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite openai' },
  { time: '12:47:04.892', network: 'tcp', host: '192.168.1.1:80', source: '192.168.1.42:61003', inbound: 'tun', outbound: 'direct', rule: 'GeoIP private' },
  { time: '12:47:04.955', network: 'tcp', host: 'www.twitch.tv:443', source: '10.0.14.23:50140', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.group, rule: 'GeoSite twitch' },
  { time: '12:47:05.018', network: 'tcp', host: 'twitter.com:443', source: '192.168.1.42:59330', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite twitter' },
  { time: '12:47:05.131', network: 'tcp', host: 'bank.example.com:443', source: '10.0.14.23:50201', inbound: 'tun', outbound: 'route', target: ROUTE_TARGETS.chain, rule: 'Domain bank.example.com' },
  { time: '12:47:05.187', network: 'tcp', host: 'mail.example.org:993', source: '10.0.14.23:50233', inbound: 'tun', outbound: 'route', target: { kind: 'chain', hops: [...ROUTE_TARGETS.chain.hops, { flag: 'fi', name: 'Ragadas Helsinki 4' }] }, rule: 'Domain example.org' },
  { time: '12:47:05.244', network: 'tcp', host: 'registry.npmjs.org:443', source: '192.168.1.42:60477', inbound: 'tun', outbound: 'direct', rule: 'Domain npmjs.org' },
  { time: '12:47:05.390', network: 'tcp', host: 'youtube.com:443', source: '10.0.14.23:50318', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite youtube' },
  { time: '12:47:05.512', network: 'udp', host: 'ya.ru:443', source: '10.0.14.23:51402', inbound: 'tun', outbound: 'direct', rule: 'GeoSite category-ru' },
  { time: '12:47:05.640', network: 'tcp', host: 'doubleclick.net:443', source: '10.0.14.23:50421', inbound: 'tun', outbound: 'block', rule: 'GeoSite ads' },
  { time: '12:47:05.771', network: 'tcp', host: 'github.com:443', source: '192.168.1.42:60511', inbound: 'tun', outbound: 'proxy', rule: 'Match' },
  { time: '12:47:05.903', network: 'tcp', host: 'cdn.discordapp.com:443', source: '10.0.14.23:50533', inbound: 'tun', outbound: 'proxy', rule: 'GeoSite discord' },
  { time: '12:47:06.087', network: 'tcp', host: 'sberbank.ru:443', source: '10.0.14.23:50604', inbound: 'tun', outbound: 'direct', rule: 'GeoSite category-ru' },
  { time: '12:47:06.215', network: 'udp', host: 'api.telegram.org:443', source: '10.0.14.23:51320', inbound: 'tun', outbound: 'proxy-2', rule: 'GeoSite telegram' },
  { time: '12:47:06.402', network: 'tcp', host: '1.1.1.1:443', source: '10.0.14.23:50688', inbound: 'tun', outbound: 'proxy', rule: 'IPCIDR 1.1.1.1/32' },
];

// The rows the frames select: the Stats line among the logs, and a connection that took a named server.
const STATS_ROW = 4;
const ROUTED_ROW = 2;

Object.assign(window, {
  CONNECTION_SAMPLE,
  CONNECTION_UNVERIFIED,
  SAMPLE_LOGS,
  SAMPLE_CONNECTIONS,
  STATS_ROW,
  ROUTED_ROW,
});
