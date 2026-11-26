// Areas · the design's areas for the views page (design/index.html): what each holds, by K-card and by a flow's
// rows of frames, and, for an area that has a view of its own, the files that view loads.
// Read by views/viewer.jsx. The strings are the pages' documentation, in Russian.
//
// `rows` picks a flow's rows of frames: all of them, or by a word in the row's name (`with`, `without`).
// `view.files` are paths under design/cross-platform/, in the order of the full page's `from` lists: what the
// area's cards and frames draw with, and nothing else. An area without `view` links to the full page.

window.DESIGN_AREAS = [
  {
    id: 'shell',
    name: 'Главная и оболочка',
    line: 'Окно и шапка, rail, пустое состояние, полоса статуса подписки, шапка таблицы advanced и статус под маскотом. Главная с выбором сервера — в кадрах раздела «Серверы».',
    cards: ['K1', 'K2', 'K3', 'K4', 'K5', 'K9'],
    rows: [],
  },
  {
    id: 'add',
    name: 'Добавление конфига',
    line: 'Пустая главная, семь шагов добавления подписки или конфига, сканер QR, ссылки извне, детали подписки и её перенос на другой адрес.',
    cards: ['K6', 'K7'],
    rows: [{ flow: 'A', without: 'Send to TV' }],
    view: {
      cardsLine: 'Компоненты добавления с образцами и правилами под каждым: список поддерживаемых форматов и семь шагов степпера.',
      stepsLine: 'Что происходит на каждом шаге флоу A и какие карточки и кадры его показывают; ряды Send to TV — в разделе «Диагностика и связь с устройством».',
      files: [
        'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js',
        'flow-B.js', 'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/add-samples.js', 'cards/K6-supported-formats.jsx',
        'cards/K7-add-stepper.jsx', 'data/servers-samples.js', 'system/servers-shared.jsx', 'cards/K8-ping-protocol.jsx',
        'cards/K9-mascot-status.jsx', 'cards/K10-provider-choice.jsx', 'cards/K11-server-choice.jsx',
        'cards/K12-servers-table.jsx', 'cards/K29-share-server.jsx', 'kit-settings-shared.jsx', 'kit-settings-page.jsx',
        'kit-settings-interface.jsx', 'kit-settings-connection.jsx', 'kit-settings-routing.jsx',
        'kit-settings-split-tunneling.jsx', 'kit-settings-about.jsx', 'kit-settings-phone.jsx', 'kit-notifications.jsx',
        'system/add-shared.jsx', 'screens/A-desktop-add.jsx', 'screens/A-phone-add.jsx', 'screens/A-desktop-links-details.jsx',
        'screens/A-phone-links-details.jsx', 'screens/A-phone-scanner.jsx', 'system/servers-homes.jsx',
        'data/info-samples.js', 'system/info-shared.jsx', 'cards/K31-record-share.jsx', 'data/diagnostics-samples.js',
        'system/diagnostics-wizard.jsx', 'cards/K26-diagnostics-provider.jsx', 'cards/K27-diagnostics-run.jsx',
        'cards/K28-diagnostics-result.jsx', 'data/link-samples.js', 'cards/K38-device-link.jsx',
        'screens/A-phone-send-to-tv.jsx',
      ],
    },
  },
  {
    id: 'servers',
    name: 'Серверы',
    line: 'Главная без подключения и с ним, пинг и протокол, выбор провайдера и сервера, таблица серверов advanced, избранное и Share своего сервера.',
    cards: ['K8', 'K10', 'K11', 'K12', 'K29'],
    rows: [{ flow: 'S' }],
    view: {
      cardsLine: 'Компоненты выбора сервера с образцами и правилами под каждым: пинг и протокол, выбор провайдера и сервера, таблица advanced, Share своего сервера.',
      stepsLine: 'Что происходит на каждом шаге флоу S и какие карточки и кадры его показывают.',
      files: [
        'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js',
        'flow-B.js', 'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/servers-samples.js',
        'system/servers-shared.jsx', 'cards/K8-ping-protocol.jsx', 'cards/K9-mascot-status.jsx',
        'cards/K10-provider-choice.jsx', 'cards/K11-server-choice.jsx', 'cards/K12-servers-table.jsx',
        'cards/K29-share-server.jsx', 'kit-settings-shared.jsx', 'kit-settings-page.jsx', 'kit-settings-interface.jsx',
        'kit-settings-connection.jsx', 'kit-settings-routing.jsx', 'kit-settings-split-tunneling.jsx',
        'kit-settings-about.jsx', 'kit-settings-phone.jsx', 'kit-notifications.jsx', 'system/servers-homes.jsx',
        'screens/S-desktop-servers.jsx', 'screens/S-phone-servers.jsx', 'data/info-samples.js',
        'system/info-shared.jsx', 'cards/K22-connection-info.jsx', 'cards/K31-record-share.jsx',
        'data/diagnostics-samples.js', 'system/diagnostics-wizard.jsx', 'cards/K26-diagnostics-provider.jsx',
        'cards/K27-diagnostics-run.jsx', 'cards/K28-diagnostics-result.jsx', 'data/link-samples.js',
        'cards/K38-device-link.jsx', 'screens/S-desktop-send-to-tv.jsx', 'screens/S-phone-send-to-tv.jsx',
      ],
    },
  },
  {
    id: 'settings',
    name: 'Настройки',
    line: 'Вкладки General, Connection, Routing и About; маршрутизация в двух глубинах, DNS, geo-файлы, раздельное туннелирование; на телефоне Routing — свой экран.',
    cards: ['K13', 'K14', 'K15', 'K16', 'K17', 'K18', 'K19', 'K20', 'K21'],
    rows: [{ flow: 'N', without: ['Android TV', 'Планшет'] }],
  },
  {
    id: 'info',
    name: 'Сведения и Routing Inspector',
    line: 'Полоса и карточка подключения, логи с открытой записью, Routing Inspector с вкладками исходов, детали записи и Share логов и маршрутов.',
    cards: ['K22', 'K23', 'K24', 'K25', 'K31'],
    rows: [{ flow: 'I' }],
    view: {
      cardsLine: 'Компоненты сведений с образцами и правилами под каждым: полоса и карточка подключения, логи, Routing Inspector и его запись, детали записи, Share.',
      stepsLine: 'Что происходит на каждом шаге флоу I и какие карточки и кадры его показывают.',
      files: [
        'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js',
        'flow-B.js', 'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/servers-samples.js',
        'system/servers-shared.jsx', 'cards/K8-ping-protocol.jsx', 'cards/K9-mascot-status.jsx',
        'cards/K10-provider-choice.jsx', 'cards/K11-server-choice.jsx', 'cards/K12-servers-table.jsx',
        'cards/K29-share-server.jsx', 'kit-settings-shared.jsx', 'kit-settings-page.jsx', 'kit-settings-interface.jsx',
        'kit-settings-connection.jsx', 'kit-settings-routing.jsx', 'kit-settings-phone.jsx',
        'system/servers-homes.jsx', 'data/info-samples.js', 'system/info-shared.jsx', 'cards/K22-connection-info.jsx',
        'cards/K23-logs.jsx', 'cards/K24-inspector.jsx', 'cards/K25-record-details.jsx', 'cards/K31-record-share.jsx',
        'screens/I-desktop-info.jsx', 'screens/I-phone-info.jsx', 'data/inspector-samples.js',
        'cards/K24-inspector-recording.jsx', 'screens/I-desktop-inspector.jsx', 'screens/I-phone-inspector.jsx',
      ],
    },
  },
  {
    id: 'link',
    name: 'Диагностика и связь с устройством',
    line: 'Диагностика для поддержки провайдера — выбор, прогон, итог с Save и Share; Send to TV и Receive from TV на телефоне и компьютере.',
    cards: ['K26', 'K27', 'K28', 'K38'],
    rows: [{ flow: 'D' }, { flow: 'A', with: 'Send to TV' }],
    view: {
      cardsLine: 'Компоненты диагностики и связи с образцами и правилами под каждым: три шага мастера Diagnostics, Send to TV и Receive from TV.',
      stepsLine: 'Что происходит на каждом шаге флоу D и какие карточки и кадры его показывают; ряд Send to TV — из флоу A.',
      files: [
        'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js',
        'flow-B.js', 'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/servers-samples.js',
        'system/servers-shared.jsx', 'cards/K8-ping-protocol.jsx', 'cards/K9-mascot-status.jsx',
        'cards/K10-provider-choice.jsx', 'cards/K11-server-choice.jsx', 'cards/K12-servers-table.jsx',
        'cards/K29-share-server.jsx', 'kit-settings-shared.jsx', 'kit-settings-page.jsx', 'kit-settings-interface.jsx',
        'kit-settings-connection.jsx', 'kit-settings-routing.jsx', 'kit-settings-split-tunneling.jsx',
        'kit-settings-about.jsx', 'kit-settings-phone.jsx', 'kit-notifications.jsx', 'system/servers-homes.jsx',
        'screens-settings.jsx', 'data/info-samples.js', 'system/info-shared.jsx', 'cards/K31-record-share.jsx',
        'data/diagnostics-samples.js', 'system/diagnostics-wizard.jsx', 'cards/K26-diagnostics-provider.jsx',
        'cards/K27-diagnostics-run.jsx', 'cards/K28-diagnostics-result.jsx', 'screens/D-desktop-diagnostics.jsx',
        'screens/D-phone-diagnostics.jsx', 'data/link-samples.js', 'cards/K38-device-link.jsx',
        'screens/A-desktop-send-to-tv.jsx', 'screens/A-phone-send-to-tv.jsx', 'screens/D-desktop-receive-from-tv.jsx',
        'screens/D-phone-receive-from-tv.jsx',
      ],
    },
  },
  {
    id: 'notify',
    name: 'Уведомления и точка доступа',
    line: 'Объявление провайдера и центр уведомлений за колокольчиком; точка доступа Wi-Fi на Windows — переключатель, экран, сеть и устройства.',
    cards: ['K30', 'K37'],
    rows: [{ flow: 'U' }, { flow: 'H' }],
  },
  {
    id: 'tv',
    name: 'Android TV',
    line: 'Приложение для пульта: оболочка и язык фокуса, Home с плитками провайдеров и их серверами, связь с телефоном и компьютером, Settings, диагностика и Info.',
    cards: ['K32', 'K33', 'K34', 'K35'],
    rows: [{ flow: 'T' }, { flow: 'N', with: 'Android TV', title: 'Экраны под Settings, из флоу N' }],
    view: {
      cardsLine: 'Компоненты TV с образцами и правилами под каждым: холст и фокус, Home, связь с устройством, Settings и Info.',
      stepsLine: 'Что происходит на каждом шаге флоу T и какие карточки и кадры его показывают.',
      files: [
        'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js',
        'flow-B.js', 'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/add-samples.js',
        'cards/K6-supported-formats.jsx', 'cards/K7-add-stepper.jsx', 'data/servers-samples.js',
        'system/servers-shared.jsx', 'cards/K8-ping-protocol.jsx', 'cards/K9-mascot-status.jsx',
        'cards/K10-provider-choice.jsx', 'cards/K11-server-choice.jsx', 'cards/K12-servers-table.jsx',
        'cards/K29-share-server.jsx', 'kit-settings-shared.jsx', 'kit-settings-page.jsx', 'kit-settings-interface.jsx',
        'kit-settings-connection.jsx', 'kit-settings-routing.jsx', 'kit-settings-geo.jsx',
        'kit-settings-split-tunneling.jsx', 'kit-settings-dns.jsx', 'kit-settings-about.jsx', 'kit-settings-phone.jsx',
        'kit-notifications.jsx', 'system/servers-homes.jsx', 'data/info-samples.js', 'system/info-shared.jsx',
        'cards/K22-connection-info.jsx', 'cards/K23-logs.jsx', 'cards/K24-inspector.jsx',
        'cards/K25-record-details.jsx', 'cards/K31-record-share.jsx', 'data/diagnostics-samples.js',
        'system/diagnostics-wizard.jsx', 'cards/K26-diagnostics-provider.jsx', 'cards/K27-diagnostics-run.jsx',
        'cards/K28-diagnostics-result.jsx', 'data/link-samples.js', 'cards/K38-device-link.jsx',
        'system/add-shared.jsx', 'system/tv-stage.jsx', 'data/tv-samples.js', 'cards/K32-tv-shell.jsx',
        'cards/K33-tv-home-shelf.jsx', 'cards/K33-tv-home-servers.jsx', 'cards/K33-tv-home-provider.jsx',
        'cards/K33-tv-home.jsx', 'cards/K34-tv-link.jsx', 'cards/K35-tv-settings.jsx', 'screens-tv-shell.jsx',
        'screens-tv-select.jsx', 'screens-tv-add.jsx', 'screens-tv-settings.jsx', 'data/inspector-samples.js',
        'cards/K24-inspector-recording.jsx', 'screens/T-tv-inspector.jsx',
      ],
    },
  },
  {
    id: 'tablet',
    name: 'Планшет',
    line: 'Альбомная раскладка: Home TV для пальца, строка с ★ и пингом, Settings и Info списком и деталью, drawer вместо шторки; в портрете — оболочка телефона.',
    cards: ['K36'],
    rows: [{ flow: 'B' }, { flow: 'N', with: 'Планшет' }],
  },
  {
    id: 'cards',
    name: 'Все K-карточки',
    line: 'Компоненты, которые есть только в приложении, с состояниями и правилами, K1–K38 подряд; общие — на странице UI-kit.',
    cards: 'all',
    rows: [],
  },
];

// The files every view loads before its own: the flows, for the search and the start view's lists, and what
// the side menu draws with — the F2 search's look, the K14 theme swatches and segmented control.
window.DESIGN_VIEW_BASE = [
  'base.jsx', 'flow-A.js', 'flow-S.js', 'flow-N.js', 'flow-U.js', 'flow-I.js', 'flow-D.js', 'flow-T.js', 'flow-B.js',
  'flow-H.js', 'system.jsx', 'kit-shell.jsx', 'data/servers-samples.js', 'system/servers-shared.jsx',
  'cards/K8-ping-protocol.jsx', 'cards/K9-mascot-status.jsx', 'cards/K10-provider-choice.jsx',
  'cards/K11-server-choice.jsx', 'cards/K12-servers-table.jsx', 'cards/K29-share-server.jsx',
  'kit-settings-shared.jsx', 'kit-settings-interface.jsx',
];

// The other pages, listed on the start view.
window.DESIGN_PAGES = [
  { href: 'Cross-platform app.dc.html', name: 'Cross-platform app, целиком', line: 'Все карточки и кадры приложения на одном холсте, как до разбиения на разделы.' },
  { href: 'UI-kit - Design System.dc.html', name: 'UI-kit', line: 'Система для приложения и расширения: токены в четырёх темах, типографика, геометрия, иконки и карточки F1–F20.' },
  { href: 'Extension New.dc.html', name: 'Extension New', line: 'Экраны браузерного расширения.' },
];
