// Area: notify | U · The notifications' samples: the providers' announcements — one with a live link and one with a link as text,
// one at the 300-character budget in Russian and in English, the advanced table's providers' — the centres the
// frames open, and the providers whose switches Settings shows — made up; and the app's own toasts in three locales,
// quoted from lib/i18n.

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

// The app's own toasts in English, Russian and German, quoted from lib/i18n (B-0608): per locale, the five kinds the
// app raises — a success with Undo (settings.routing.removed, common.undo), a success alone (addConfig.added), a warning
// with Reconnect (settings.routing.appliesOnNextConnection, reconnect), the longest warning alone (geo.prepFailed),
// the longest toast of all, an error alone (storeFailure.keyUnavailable) — and the routing write's error the person
// saw cut on the TV (storeFailure.notSaved). The app raises no error with an action.
const TOAST_SAMPLES = {
  en: {
    undo: { tone: 'success', title: '12 rules removed', action: 'Undo' },
    added: { tone: 'success', title: '24 added' },
    reconnect: { tone: 'warning', title: 'Applies on next connection', action: 'Reconnect' },
    geo: { tone: 'warning', title: "Couldn't prepare the geo databases. Check your settings" },
    keychain: { tone: 'error', title: 'The system keychain did not answer, so the encrypted database stayed locked.' },
    notSaved: { tone: 'error', title: 'The local database could not be written, so this change was not saved.' },
  },
  ru: {
    undo: { tone: 'success', title: 'Удалено 12 правил', action: 'Отменить' },
    added: { tone: 'success', title: 'Добавлено: 24' },
    reconnect: { tone: 'warning', title: 'Применится при следующем подключении', action: 'Переподключить' },
    geo: { tone: 'warning', title: 'Не удалось подготовить гео-базы. Проверьте настройки' },
    keychain: { tone: 'error', title: 'Системное хранилище ключей не ответило, поэтому зашифрованная база данных осталась заблокированной.' },
    notSaved: { tone: 'error', title: 'Не удалось записать локальную базу данных, поэтому изменение не сохранено.' },
  },
  de: {
    undo: { tone: 'success', title: '12 Regeln entfernt', action: 'Rückgängig' },
    added: { tone: 'success', title: '24 hinzugefügt' },
    reconnect: { tone: 'warning', title: 'Gilt ab der nächsten Verbindung', action: 'Neu verbinden' },
    geo: { tone: 'warning', title: 'Die Geo-Datenbanken konnten nicht vorbereitet werden. Überprüfe deine Einstellungen' },
    keychain: { tone: 'error', title: 'Der Schlüsselbund des Systems hat nicht geantwortet, daher blieb die verschlüsselte Datenbank gesperrt.' },
    notSaved: { tone: 'error', title: 'Die lokale Datenbank konnte nicht beschrieben werden, daher wurde diese Änderung nicht gespeichert.' },
  },
};
// The order a board of one locale shows them in: the short ones first, the longest last.
const TOAST_BOARD = ['undo', 'added', 'reconnect', 'geo', 'keychain'];

Object.assign(window, {
  TOAST_SAMPLES,
  TOAST_BOARD,
  ANNOUNCEMENTS,
  ANNOUNCEMENT_SWITCHES,
  CENTRE,
  CENTRE_AT_BUDGET,
  TABLE_CENTRE,
});
