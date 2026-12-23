// Area: settings | K15–K21 · The settings' samples several files share: the proxy's port and credentials, Standard's entries and
// providers, the countries, the servers the preview opens for, the rules of the tables and the text view, the
// apps and processes, a DNS server and records that do not read, the versions, the phone's rules. Plain data.

// ── K15 · Connection ──

// A sample of the proxy's settings: the port, and credentials made unpredictable on the first run.
const PROXY_SAMPLE = { port: '10808', login: 'u5k2m9qd', password: 'Xr7pQ2vLm9KdT4wz' };

// ── K16 · Routing ──

const STANDARD_ENTRIES = [
  { kind: 'site', value: 'sberbank.ru' },
  { kind: 'app', value: 'Telegram' },
  { kind: 'country', value: 'Russia', code: 'RU', status: 'downloading' },
  { kind: 'site', value: 'youtube.com', status: 'overrides' },
  { kind: 'ip', value: '10.0.0.0/8' },
];

// The geo file the ads preset waits for (K16, EntryStatus), on its way and after it did not come.
const ADS_FILE = {
  downloading: { status: 'downloading', done: 1, total: 2 },
  failed: { status: 'failed' },
};

const BLOCK_ENTRIES = [{ kind: 'site', value: 'doubleclick.net' }];

// Two rules that wait for one geo file: in Standard the preset and Russia, in Advanced two geosite rules. `file` is
// the state both show; left out, the file is there.
const waitingEntries = (file) => STANDARD_ENTRIES.map((entry) => (entry.kind === 'country' ? { kind: 'country', value: entry.value, code: entry.code, ...file } : entry));
const waitingRules = (file) => [
  { type: 'geosite', value: 'category-ads-all', outcome: 'reject', file },
  { type: 'geosite', value: 'category-ru', outcome: 'direct', file },
  { type: 'domain', value: 'youtube.com', outcome: 'proxy' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct' },
];

const STANDARD_PROVIDERS = [
  {
    id: 'glitch',
    name: 'Example VPN',
    on: true,
    rules: [
      { kind: 'site', value: 'youtube.com', outcome: 'proxy' },
      { kind: 'app', value: 'YouTube', outcome: 'proxy' },
      { kind: 'country', value: 'Russia', code: 'RU', outcome: 'direct' },
      { kind: 'ip', value: '192.168.0.0/16', outcome: 'direct' },
    ],
  },
  { id: 'mug', name: 'Mug VPN', on: false, rules: [] },
];

// The device's region first, then the countries that block most.
const COUNTRIES = [
  { name: 'Germany', flag: 'de' },
  { name: 'Russia', code: 'RU' },
  { name: 'China', code: 'CN' },
  { name: 'Iran', code: 'IR' },
  { name: 'Turkey', flag: 'tr' },
  { name: 'Belarus', code: 'BY' },
  { name: 'Kazakhstan', code: 'KZ' },
  { name: 'Uzbekistan', code: 'UZ' },
  { name: 'Turkmenistan', code: 'TM' },
  { name: 'UAE', code: 'AE' },
  { name: 'Saudi Arabia', code: 'SA' },
  { name: 'Pakistan', code: 'PK' },
  { name: 'Egypt', code: 'EG' },
  { name: 'Vietnam', code: 'VN' },
  { name: 'Myanmar', code: 'MM' },
];

// The servers the preview is opened for: the one selected on Home by default, picked again the way Home
// picks one (provider, then server), or Auto across providers. A server names its provider; Auto names
// none, so with it only the groups that apply to every server are in.
// `flag` is the artwork's path, as the select-server-btn takes it (the folder is FLAG_DIR, system/servers-shared.jsx).
const ROUTING_SERVERS = {
  glitch: { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', provider: 'Example VPN', ping: 42 },
  auto: { title: 'Auto', auto: true, balancing: true, provider: 'All providers', ping: 58 },
};

// A value long enough to wrap in the value column, on the desktop and on the phone.
const LONG_RULE = { type: 'domain', value: 'origin-collector.telemetry.example-analytics.com', outcome: 'reject' };

const SAMPLE_RULES = [
  { type: 'domain', value: 'youtube.com', outcome: 'proxy' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct' },
  { type: 'app', value: 'Telegram', outcome: 'direct' },
  { type: 'ip/cidr', value: '192.168.0.0/16', outcome: 'direct' },
  { type: 'process', value: 'steam.exe', outcome: 'reject' },
];

const INVALID_RULE = { type: 'geosite', value: 'category-tr', outcome: 'proxy', message: 'Category not found in the geosite file' };

// One rule per line, `<outbound> <matcher>`; the text is also the export format.
const TEXT_RULES = ['direct domain:sberbank.ru', 'direct geosite:category-ru', 'proxy geosite:youtube', 'block keyword:ads', 'prxy domain:ok.ru', 'direct 192.168.0.0/16', 'block process:steam.exe', 'proxy full:api.telegram.org', 'proxy domain:openai.com'];
const TEXT_ERRORS = { 4: '"prxy" is not an action' };

const NP3_RULES = [
  { ...SAMPLE_RULES[0], checked: true },
  { ...SAMPLE_RULES[1], checked: true },
  INVALID_RULE,
  { ...SAMPLE_RULES[3], checked: true },
  SAMPLE_RULES[4],
  LONG_RULE,
];

// ── K18 · Split tunneling ──

const WINDOWS_APPS = [
  { name: 'Google Chrome', id: 'chrome.exe', checked: true },
  { name: 'Telegram', id: 'telegram.exe' },
  { name: 'Steam', id: 'steam.exe' },
  { name: 'Discord', id: 'discord.exe' },
];

// What runs on Windows now, each executable once, by name: the name Windows gives the exe (its file
// description), or with none the exe's own; the path whole. A portable tool has no installed entry.
const WINDOWS_RUNNING = [
  { name: 'curl.exe', path: 'D:\\Tools\\curl\\bin\\curl.exe' },
  { name: 'Discord', path: 'C:\\Users\\Alex\\AppData\\Local\\Discord\\app-1.0.9187\\Discord.exe' },
  { name: 'Google Chrome', path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', checked: true },
  { name: 'syncthing.exe', path: 'D:\\PortableApps\\Syncthing\\syncthing.exe' },
  { name: 'Telegram', path: 'C:\\Users\\Alex\\AppData\\Roaming\\Telegram Desktop\\Telegram.exe' },
];

// A name the group holds that no installed app has: typed, or picked by Browse….
const HELD_PROCESS = { name: 'curl.exe', checked: true };

const ANDROID_APPS = [
  { name: 'Google Chrome', id: 'com.android.chrome', checked: true },
  { name: 'Telegram', id: 'org.telegram.messenger' },
  { name: 'Weather Tracker', id: 'com.weather.tracker' },
  { name: 'YouTube', id: 'com.google.android.youtube' },
];

// ── K19 · DNS ──

// A server that does not read (a draft string).
const DNS_SERVER_ERROR = { value: 'https//dns.google/dns-query', message: 'Not a DNS server address' };

const SAMPLE_RECORDS = [
  { domain: 'example.com', addresses: ['168.0.1.23'] },
  { domain: 'internal.work', addresses: ['168.0.1.11', '168.0.1.12'] },
];

// A record that does not read: its address (a draft string).
const RECORD_ERROR = { domain: 'printer.home', addresses: ['192.168.1.300'], state: 'error', message: 'Not an IP address' };

// ── K20 · About ──

// What the core reports for an engine is a Go module version: a release (v1.19.33) or the pseudo-version of
// a build from a commit, so the values are long and have no spaces; the app's own is short, and so is the
// core's own, its release tag (CoreVersions.core). The list draws them as given. «Core» stands first among
// the engines; a core too old to report its tag leaves the row out (WITHOUT_CORE) — unlike an engine,
// which keeps its row with «—». «Core» is a draft for the copywriter.
const VERSIONS = [
  { name: 'Glitch', version: '1.0.1' },
  { name: 'Core', version: 'v0.2.17' },
  { name: 'Xray-Core', version: 'v1.260327.1-0.20261021115930-1b1647cd9ddf' },
  { name: 'Mihomo', version: 'v1.19.34-0.20261105120044-7e1c4f9a2b3d' },
];
const WITHOUT_CORE = VERSIONS.filter((v) => v.name !== 'Core');

// ── K21 · The phone's Routing screen ──

const MOBILE_RULES = [
  { type: 'app', value: 'Telegram', outcome: 'proxy' },
  { type: 'geosite', value: 'category-ru', outcome: 'direct' },
  INVALID_RULE,
  { type: 'domain', value: 'youtube.com', outcome: 'proxy' },
  LONG_RULE,
];

// Two rules picked by a long press: every row shows its checkbox and the bar turns to the actions.
const MOBILE_RULES_SELECTED = [{ ...MOBILE_RULES[0], checked: true }, MOBILE_RULES[1], MOBILE_RULES[2], { ...MOBILE_RULES[3], checked: true }];

Object.assign(window, {
  PROXY_SAMPLE,
  STANDARD_ENTRIES,
  ADS_FILE,
  waitingEntries,
  waitingRules,
  BLOCK_ENTRIES,
  STANDARD_PROVIDERS,
  COUNTRIES,
  ROUTING_SERVERS,
  LONG_RULE,
  SAMPLE_RULES,
  INVALID_RULE,
  TEXT_RULES,
  TEXT_ERRORS,
  NP3_RULES,
  WINDOWS_APPS,
  WINDOWS_RUNNING,
  HELD_PROCESS,
  ANDROID_APPS,
  DNS_SERVER_ERROR,
  SAMPLE_RECORDS,
  RECORD_ERROR,
  VERSIONS,
  WITHOUT_CORE,
  MOBILE_RULES,
  MOBILE_RULES_SELECTED,
});
