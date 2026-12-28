// Area: servers | K3, K7 · Why a subscription brought no servers, in the words of somebody at the screen, and the one step that works from
// there: what K3's state on every Home and K7's step 3.1 are filled from. The subscription and the provider are made up.

// The name a subscription has before its first answer: its address's host. SPELLBOX is the one it gets with the answer.
const WAITING_HOST = 'spellbox.io';
const SPELLBOX = 'Spellbox VPN';

// `title` what happened; `body` one more fact, where there is one: a host, a date; `action` the one step (`update` reads «Try again» in
// the stepper, «Update» on Home). The words are the app's.
const NO_SERVERS = {
  offline: { title: 'No internet', action: 'update' },
  unreachable: { title: 'Address unreachable', body: `${WAITING_HOST}, timed out`, action: 'update' },
  down: { title: 'Server unavailable (503)', action: 'update' },
  devices: { title: 'Device limit reached', action: 'account' },
  ended: { title: 'Subscription expired', action: 'renew' },
  spent: { title: 'Traffic used up', body: 'Resets 12.08', action: 'renew' },
  refused: { title: 'Not found (404)', action: 'paste' },
  empty: { title: 'No servers', action: 'support' },
  unreadable: { title: 'Unsupported server format', action: 'support' },
};

// The same where the kill switch holds the download, on every Home and in the stepper: the question names where it goes, and a download
// let through that ended without an answer says how. `stored: false`: nothing is stored yet, so the stepper has no Later.
// `held` (proposal #1355): `ask` on Home where the press on Update itself asks (K15's BypassKillSwitchDialog), so the reason stands alone.
const KILL_SWITCH_DOWNLOAD = {
  ask: { title: 'Download blocked by Kill switch', body: `${WAITING_HOST}, once without the VPN`, action: 'allow', stored: false },
  askHttp: { title: 'Download blocked by Kill switch', body: `${WAITING_HOST}, once without the VPN or encryption`, action: 'allow', stored: false },
  held: { title: 'Download blocked by Kill switch', action: 'update' },
  redirect: { title: 'Redirect to cdn.example.com', body: 'once without the VPN or encryption', action: 'allow' },
  notLetThrough: { title: 'Kill switch blocked the download', action: 'again' },
  interrupted: { title: 'Download interrupted', action: 'again' },
  noPass: { title: 'Download blocked by Kill switch', body: 'Connect or turn off Kill switch', action: 'setting', stored: false },
  noService: { title: "The VPN service isn't running", body: 'Restart the computer', action: 'again' },
};

const NO_SERVERS_ACTION = {
  update: 'Update',
  account: 'Account',
  renew: 'Renew',
  support: 'Support',
  paste: 'Paste link',
  allow: 'Allow',
  again: 'Try again',
  setting: 'Kill switch',
};

const NO_SERVERS_ICON = { update: 'reset', again: 'reset', account: 'account_circle', renew: 'account_circle', support: 'help_center', paste: 'content_paste' };

const LOADING_SERVERS = 'Fetching server configs…';
// The app's own next try stands beside the last one; with no network, or while the kill switch holds, there is no time to name.
const LAST_TRY = 'Last try 13:04, next 13:09';
const LAST_TRY_ALONE = 'Last try 13:04';
const triedAt = (reason) => (reason === NO_SERVERS.offline || Object.values(KILL_SWITCH_DOWNLOAD).includes(reason) ? LAST_TRY_ALONE : LAST_TRY);

// What the provider said with an answer that holds no servers, at the length a panel writes.
const PROVIDER_SAID = 'Device limit reached: 3 of 3. Remove a device in the bot, then update the subscription.';
const PROVIDER_SUPPORT = 't.me/spellbox_support';

// The longest of the six locales, for the narrow frames.
const GERMAN_UNREACHABLE = {
  reason: { title: 'Adresse nicht erreichbar', body: `${WAITING_HOST}, Zeitüberschreitung`, action: 'update' },
  words: { update: 'Aktualisieren', again: 'Erneut versuchen', later: 'Später' },
  tried: 'Letzter Versuch 13:04',
};

const HAPP_LINK = 'happ://crypt4/kQ7xV2mZr9LbT0uYpW3sEo8aJcNdHf';
const TWO_SUBSCRIPTION_LINKS = `https://${WAITING_HOST}/sub/8f3ac91e2b7dasdpja\nhttps://mugvpn.example/s/4b1c7e90`;

Object.assign(window, {
  WAITING_HOST,
  SPELLBOX,
  NO_SERVERS,
  KILL_SWITCH_DOWNLOAD,
  NO_SERVERS_ACTION,
  NO_SERVERS_ICON,
  LOADING_SERVERS,
  LAST_TRY,
  triedAt,
  PROVIDER_SAID,
  PROVIDER_SUPPORT,
  GERMAN_UNREACHABLE,
  HAPP_LINK,
  TWO_SUBSCRIPTION_LINKS,
});
