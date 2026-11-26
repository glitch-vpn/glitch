// Area: notify | U · The notifications' samples: the providers' announcements — one with a live link and one with a link as text,
// one at the 300-character budget in Russian and in English, the advanced table's providers' — the centres the
// frames open, and the providers whose switches Settings shows. Made up.

// The providers' own text, so the at-budget Russian one stands beside English ones. A link is live only
// where it points at the subscription's host, its support-url or its profile-web-page-url.
const ANNOUNCEMENTS = {
  maintenance: {
    provider: 'Glitch VPN',
    unread: true,
    time: '2 h ago',
    body: [
      'Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ',
      { link: 'glitchvpn.net/status', live: true },
      '. Partner offer: ',
      { link: 'vpn-deals.example/glitch', live: false },
    ],
  },
  newServers: { provider: 'SecureNet VPN', unread: false, time: '3 days ago', body: 'New servers in Istanbul and Warsaw are in the list.' },
  tableMaintenance: {
    provider: 'StreamGuard VPN',
    unread: true,
    time: '2 h ago',
    body: ['Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ', { link: 'streamguard.example/status', live: true }, '.'],
  },
  tableServers: { provider: 'SecureNet Pro', unread: false, time: '3 days ago', body: 'New servers in Istanbul and Warsaw are in the list.' },
  budgetRu: {
    provider: 'SecureNet VPN',
    unread: true,
    time: '1 h ago',
    body: [
      'Плановые работы на серверах в Германии и Нидерландах пройдут в ночь на субботу с 02:00 до 04:00 по Москве. В это время подключение может прерываться на несколько минут. Если сервер не отвечает, выберите Auto. Новые серверы в Турции и в Казахстане уже в списке. Статус работ: ',
      { link: 'securenet.example/status', live: true },
      '.',
    ],
  },
  budgetEn: {
    provider: 'Glitch VPN',
    unread: true,
    time: '2 h ago',
    body: [
      "Maintenance on our servers in Germany and the Netherlands runs on Saturday night from 02:00 to 04:00 UTC. Connections might drop for a few minutes during this window. If a server doesn't answer, pick Auto or another. New servers in Turkey and Kazakhstan are in the list. Status: ",
      { link: 'glitchvpn.net/status', live: true },
      '.',
    ],
  },
};

// The providers whose subscriptions the frames hold; SpeedyVPN's notices are off.
const ANNOUNCEMENT_SWITCHES = [
  { name: 'Glitch VPN', on: true },
  { name: 'SecureNet VPN', on: true },
  { name: 'SpeedyVPN', on: false },
];

// The centres the frames open: two announcements, one unread with links; the two at the budget; the advanced
// table's providers'.
const CENTRE = [ANNOUNCEMENTS.maintenance, ANNOUNCEMENTS.newServers];
const CENTRE_AT_BUDGET = [ANNOUNCEMENTS.budgetRu, { ...ANNOUNCEMENTS.budgetEn, unread: false }];
const TABLE_CENTRE = [ANNOUNCEMENTS.tableMaintenance, ANNOUNCEMENTS.tableServers];

Object.assign(window, {
  ANNOUNCEMENTS,
  ANNOUNCEMENT_SWITCHES,
  CENTRE,
  CENTRE_AT_BUDGET,
  TABLE_CENTRE,
});
