// Area: servers | K3, K7 · Why a subscription brought no servers, in the words of somebody at the screen, and the one step that works from
// there: what K3's state on every Home and K7's step 3.1 are filled from. The subscription and the provider are made up.

// The name a subscription has before its first answer: its address's host. SPELLBOX is the one it gets with the answer.
const WAITING_HOST = 'spellbox.io';
const SPELLBOX = 'Spellbox VPN';

// `title` what happened; `body` what helps, or what the app does by itself; `action` the one step (`update` where trying again can
// help, and it then reads «Try again» in the stepper, «Update» on Home); `detail` the technical reason, in the stepper alone, for
// whoever writes to support; `note` a warning on the action. `fixed`: the body on a computer and a TV, which have no mobile data of
// their own; `row`: the title in a row that already names the subscription.
const NO_SERVERS = {
  offline: { title: 'No internet', body: 'The servers will load when the network is back', action: 'update' },
  unreachable: { title: `${WAITING_HOST} doesn't open`, body: 'Try another Wi-Fi network or mobile data', fixed: "Try another network, such as your phone's hotspot", row: "Doesn't open on this network", action: 'update', detail: 'Timed out' },
  down: { title: "The provider's server is down", body: 'The servers will load when it answers', action: 'update', detail: 'Server unavailable (503)' },
  devices: { title: 'Too many devices', body: "Remove one in your provider's account", action: 'account' },
  ended: { title: 'This subscription has ended', body: 'The servers will load once it is renewed', action: 'renew' },
  refused: { title: "The provider didn't accept this link", body: 'Ask the provider for a new one', action: 'paste', detail: 'Not found (404)' },
  empty: { title: 'No servers in the subscription', body: 'Ask the provider why its list is empty', action: 'support' },
  unreadable: { title: "Glitch can't read these servers", body: 'Ask the provider for a Clash or Xray link', action: 'support' },
  killSwitch: { title: 'Kill switch blocks the download', body: 'Turn it off for the download, it comes back on by itself', action: 'pause', note: 'Until then apps go online without the VPN' },
};

// The stepper's words where the kill switch holds the download and the core can let one past it: the question names where it goes, and
// a download let through that ended without an answer says how. `stored: false`: nothing is stored yet, so there is no Later.
const KILL_SWITCH_DOWNLOAD = {
  ask: { title: 'Download blocked by Kill switch', detail: `${WAITING_HOST}, once without the VPN`, action: 'allow', stored: false },
  askHttp: { title: 'Download blocked by Kill switch', detail: `${WAITING_HOST}, once without the VPN or encryption`, action: 'allow', stored: false },
  redirect: { title: 'Redirect to cdn.example.com', detail: 'once without the VPN', action: 'allow' },
  notLetThrough: { title: 'Kill switch blocked the download', action: 'update' },
  interrupted: { title: 'Download interrupted', action: 'update' },
};

const NO_SERVERS_ACTION = {
  update: 'Update',
  account: 'Account',
  renew: 'Renew',
  support: 'Support',
  paste: 'Paste new link',
  pause: 'Turn off and load',
  allow: 'Allow',
};

const NO_SERVERS_ICON = { update: 'reset', account: 'account_circle', renew: 'account_circle', support: 'help_center', paste: 'content_paste', pause: 'arrow_downward' };

const LOADING_SERVERS = 'Loading servers…';
// The app's own next try stands beside the last one; with no network, or while the kill switch holds, there is no time to name.
const LAST_TRY = 'Last try at 13:04, next at 13:09';
const LAST_TRY_OFFLINE = 'Last try at 13:04';
const triedAt = (reason) => ([NO_SERVERS.offline, NO_SERVERS.killSwitch].includes(reason) ? LAST_TRY_OFFLINE : LAST_TRY);

// What the provider said with an answer that holds no servers, at the length a panel writes.
const PROVIDER_SAID = 'Device limit reached: 3 of 3. Remove a device in the bot, then update the subscription.';
const PROVIDER_SUPPORT = 't.me/spellbox_support';

// The longest of the six locales, for the narrow frames.
const GERMAN_UNREACHABLE = {
  reason: { title: `${WAITING_HOST} öffnet nicht`, body: 'Versuche ein anderes WLAN oder mobile Daten', action: 'update' },
  words: { update: 'Aktualisieren', again: 'Wiederholen', later: 'Später' },
  tried: 'Letzter Versuch 13:04',
};

// The same reason in the words of a computer or a TV.
const onFixed = (reason) => (reason.fixed ? { ...reason, body: reason.fixed } : reason);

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
  onFixed,
  PROVIDER_SAID,
  PROVIDER_SUPPORT,
  GERMAN_UNREACHABLE,
  HAPP_LINK,
  TWO_SUBSCRIPTION_LINKS,
});
