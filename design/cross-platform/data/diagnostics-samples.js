// Area: link | K26–K28 · Diagnostics' samples: the default check addresses, and a provider's servers in a run with their results.

// The default check addresses: the no-content pages of Google, Cloudflare, Microsoft and Apple, and the
// exit's IPv4 and IPv6 echo — the core's own echo hosts.
const CHECK_ADDRESSES = [
  'https://www.google.com/generate_204',
  'https://cp.cloudflare.com/generate_204',
  'http://www.msftconnecttest.com/connecttest.txt',
  'http://captive.apple.com/hotspot-detect.html',
  'https://api.ipify.org',
  'https://api6.ipify.org',
];

const CITIES = [
  { flag: 'nl', name: 'Amsterdam' },
  { flag: 'de', name: 'Frankfurt' },
  { flag: 'fi', name: 'Helsinki' },
  { flag: 'gb', name: 'London' },
  { flag: 'us', name: 'New York' },
  { flag: 'tr', name: 'Istanbul' },
];

// A provider's servers in a run: the first `done` have a result, the next is being checked, the rest
// wait. `failures` maps a row to its failure, `partial` a row to the checks it passed.
function sampleRun({ count = 30, done = 12, failures = {}, partial = {} }) {
  const total = CHECK_ADDRESSES.length;
  return Array.from({ length: count }, (_, i) => {
    const city = CITIES[i % CITIES.length];
    const server = { flag: city.flag, name: `${city.name} ${Math.floor(i / CITIES.length) + 1}` };
    if (i > done) return { ...server, state: 'waiting' };
    if (i === done) return { ...server, state: 'checking' };
    if (failures[i]) return { ...server, state: 'failed', failure: failures[i] };
    const ping = 48 + ((i * 53) % 420);
    return { ...server, state: 'done', ping, connect: ping * 2 + 140 + ((i * 31) % 90), passed: partial[i] ?? total, total };
  });
}

const RUN_FAILURES = { 3: 'Timed out', 8: 'TLS handshake failed' };
const RUN_PARTIAL = { 6: 4 };

Object.assign(window, {
  CHECK_ADDRESSES,
  sampleRun,
  RUN_FAILURES,
  RUN_PARTIAL,
});
