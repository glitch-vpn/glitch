// Area: settings | N · Settings («Настройки»): flow N's head, the frame labels and the rows of frames the page draws for it. Its
// steps are in flow-N-steps-1-12.js, -13-43.js and -44-74.js, which load after this file and add to `steps`.
// The page's renderVals() reads it from XP.flows; the strings are the page's documentation, in Russian.

const settingsLabels = {
  44: 'Language',
  1: 'General', 2: 'Connection', 3: 'Routing, Standard', 4: 'Add rule, тип', 5: 'Add rule, страна', 6: 'Add rule, сайт', 7: 'Routing, Standard, DNS server', 8: 'About',
  9: 'Routing, группа провайдера', 10: 'Routing, текст', 11: 'Routing, раздельное туннелирование', 12: 'Routing, My rules, DNS',
  13: 'Интерфейс', 14: 'Подключение', 15: 'Routing, Standard', 16: 'Add rule, тип', 17: 'Add rule, приложение', 18: 'Routing, Standard, DNS server', 19: 'Routing, Advanced, текст', 20: 'Routing, Geo files', 21: 'Routing, Advanced, выбор',
  22: 'Routing, ⋮ своей группы', 23: 'Routing, удаление группы', 24: 'Routing, New group', 25: 'Routing, What applies',
  26: 'Routing, группа провайдера', 27: 'Routing, My rules, DNS', 28: 'Routing, What applies', 29: 'Routing, профиль по http ждёт Apply', 30: 'Routing, записи за бортом',
  31: 'Download updates', 32: 'Download updates, свой прокси', 33: 'Download updates, сервер', 34: 'Download updates, выбор сервера', 35: 'Download updates, сброс на Auto', 36: 'Download updates, сброс на Direct',
  37: 'Connection, Download updates, свой прокси', 38: 'Connection, Download updates, сервер', 39: 'Connection, Download updates, выбор сервера',
  40: 'Routing, правила', 41: 'Routing, Add rule', 42: 'Routing, Add rule, заполнено', 43: 'Routing, Edit rule',
  45: 'TLS fingerprint', 46: 'Routing, исход — сервер', 47: 'Routing, Route to', 48: 'Routing, Route to, серверы провайдера', 49: 'Routing, Route to, цепочка', 50: 'Routing, Add rule, server', 51: 'Подключение, Advanced', 52: 'Mode', 53: 'Mimic to app, смена облика',
  54: 'Routing, раздельное туннелирование, набранное имя', 55: 'Routing, раздельное туннелирование, запущенные', 56: 'Engine',
  65: 'Open-source licences', 66: 'Open-source licences, Mihomo', 67: 'Open-source licences, пакеты Flutter',
  68: 'Режим подключения, Proxy', 69: 'Режим подключения, System proxy, панель', 70: 'Выключение Auth', 71: 'Панель Proxy', 72: 'Android: блокировка без VPN', 73: 'Wi-Fi hotspot', 74: 'Wi-Fi hotspot недоступна',
  57: 'Ping address', 58: 'Ping address, свой адрес', 59: 'Ping address, адрес не читается', 60: 'Стратегия балансировщика', 61: 'Routing, Add rule', 62: 'Routing, Edit rule', 63: 'Routing, Applies to', 64: 'Routing, DNS группы провайдера',
};
const settingsFrames = (prefix, pairs) => pairs.map(([frame, step]) => ({ id: prefix + frame, label: settingsLabels[step] }));
// The Interface settings with the light look's switch (K40, K14), on, beside the Interface frames; drawn for the person's review.
const liteFrame = (id) => ({ id, label: 'Интерфейс, Simple mode включён (лёгкий вид, K40)', status: 'proposal B-0579' });
const settings = {
  id: 'N',
  name: 'Настройки',
  short: 'Вкладки General, Connection, Routing, About; Routing в двух глубинах — Standard на simple и Advanced; DNS — часть Routing; группы правил говорят, где применяются; мастер Add rule, New group; на телефоне Routing — свой экран.',
  note: 'Обе глубины правят одни данные: упорядоченный список групп правил (My rules — группа по умолчанию, свои группы пользователя и группа каждого провайдера), у каждой — правила, Split tunneling, Geo files и DNS; вне групп — Catch All и FakeIp. Группа провайдера применяется только на серверах своего провайдера, своя группа пользователя — на всех серверах или на отмеченных группах серверов (в Advanced); первая применяющаяся группа выигрывает, DNS — первой применяющейся группы, которая его задаёт; что в силе для сервера, показывает просмотр «What applies». Standard — проекция: то, что он не может показать, не удаляется, а считается ссылкой «N more rules in Advanced mode». Раскладка: внутри страницы не больше одного уровня контейнеров, секция — это overline и строки; основные секции не сворачиваются; в строке контролы одной высоты на одной оси; отступы только 24, 12 и 8, padding карточки 16 (на телефоне 12), боковой отступ страницы 24 на desktop и 16 на телефоне; кадр показывает начальную прокрутку, кроме прокрученных шагов, где срез идёт между строками. Добавление в Standard — мастер «Add rule»: дровер F12 на desktop, шторка F6 без × на телефоне. Правки применяются при следующем подключении: при подключении тост F8 «Applies on next connection» с «Reconnect» (K16). Выбранный контрол (сегмент, чип) зелёный, выбранная строка — нейтральная заливка surface3 без кольца; выбор выхода красится цветом выхода. Строки групп, Applies to, строки о сбросе, New group, Delete и просмотра — черновики для копирайтера.',
  steps: [],
  rows: [
    { name: 'Desktop · simple', size: '744 × 730', note: 'Rail 56 из двух пунктов, home и settings, активны настройки; полоса вкладок General, Connection (только режим подключения), Routing, About, внизу статус-бар во всю ширину окна. Каждая вкладка — колонка 640 у левого отступа, списки Routing — блоки F19; Routing — Standard: без Catch All, Geo files и таблицы, последней секцией DNS SERVER. Мастер Add rule — дровер F12.', w: '744px', h: '730px', r: '16px', frames: [...settingsFrames('NS', [[1, 1]]), liteFrame('NS16'), ...settingsFrames('NS', [[8, 44], [9, 52], [2, 3], [3, 4], [4, 5], [5, 6], [6, 7], [7, 8], [10, 65], [11, 66], [12, 68], [13, 71], [14, 73], [15, 74]])] },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'Четыре вкладки, статус-бара нет. Routing — Advanced: колонка групп 256 между отступами 24 (сверху Catch All и FakeIp) и колонка содержимого с отступом 24, каждая прокручивается сама и показана с начала.', w: '1180px', h: '730px', r: '16px', frames: settingsFrames('NP', [[1, 1], [18, 44], [24, 52], [30, 60], [2, 2], [19, 45], [27, 57], [28, 58], [29, 59], [15, 37], [16, 38], [17, 39], [35, 69], [36, 74], [3, 9], [6, 12], [8, 20], [33, 63], [34, 64], [4, 10], [5, 11], [25, 54], [26, 55], [9, 22], [10, 23], [11, 24], [12, 25], [13, 29], [14, 30], [20, 46], [21, 47], [22, 48], [23, 49], [31, 61], [32, 62], [7, 8]]) },
    { name: 'Mobile', size: '390 × 844', note: 'Главная настроек — шапка 100, прокручиваемая страница колонкой 358, нижняя навигация из трёх пунктов; настройки секции — один блок F19. Routing — свой экран с шапкой ← и заголовком; Mode в INTERFACE задаёт его глубину; мастер Add rule и New group — шторки F6 без ×, просмотр What applies — шторка F6; в Advanced правило добавляется и правится в шторке (Add rule, Edit rule), долгое нажатие выбирает. В CONNECTION в Standard — Kill switch, открывающий системные настройки VPN, и Background downloads on Wi-Fi only (только телефон); в Advanced над ней HWID, IPv6, UDP, Engine со шторкой движков, стратегии балансировщика выбранного движка со шторкой стратегий, TLS fingerprint и Ping address со шторкой, под ней Download updates со значением и ›, открывает шторку (K15).', w: '390px', h: '844px', r: '0px', frames: [...settingsFrames('NM', [[1, 13]]), liteFrame('NM51'), ...settingsFrames('NM', [[27, 44], [34, 52], [35, 53], [2, 14], [33, 51], [36, 56], [40, 60], [28, 45], [37, 57], [38, 58], [39, 59], [3, 15], [4, 16], [5, 17], [6, 18], [7, 19], [23, 40], [8, 21], [24, 41], [25, 42], [26, 43], [29, 46], [30, 50], [31, 47], [32, 49], [9, 26], [10, 27], [41, 63], [42, 64], [43, 20], [11, 22], [12, 23], [13, 24], [14, 28], [15, 29], [16, 30], [17, 31], [18, 32], [19, 33], [20, 34], [21, 35], [22, 36], [44, 65], [45, 67], [46, 66], [47, 68], [49, 71], [48, 70], [50, 72]])] },
    { name: 'Android TV', size: '960 × 540', note: 'K32, K35; экраны под Settings с кнопкой назад в полосе. Лицензии — из About (TV27).', w: '960px', h: '540px', r: '0px', frames: [
      { id: 'TV42', label: 'Settings › Connection, Proxy — под блоком режима — блок TLS fingerprint (общая настройка, в любом режиме, без выбора по провайдеру; решение человека 2026-11-23). D-pad: на строке Proxy, OK открывает экран Proxy (TV43); ↑ — строка режима, ←→ на ней между VPN и Proxy; ↓ — TLS fingerprint, OK открывает экран выбора (TV66); ← — раздел Connection в lead' },
      { id: 'TV43', label: 'Proxy, экран под Settings — D-pad: на Wi-Fi в LISTEN ON, OK выбирает; ↑↓ по строкам колонки, ← в левую колонку на Auth; порт, логин и пароль — для чтения, у пароля «New password»; Back и «Settings» — строка Proxy' },
      { id: 'TV40', label: 'Open-source licences, экран под Settings — D-pad: ↑↓ строки (OK открывает текст, TV41); ↑ с первой строки — «Settings» в полосе; Back — About, строка лицензий' },
      { id: 'TV41', label: 'Лицензия Mihomo, экран под списком — D-pad: на тексте, ↑↓ прокручивают; ↑ у начала текста — «Licences» в полосе; Back — список на Mihomo' },
    ] },
    { name: 'Планшет', size: '1280 × 800', note: 'K36: drawer F12 в touch-охвате вместо шторки.', w: '1280px', h: '800px', r: '16px', frames: [
      { id: 'TB19', label: 'Settings › Connection, Proxy — строка Proxy открыла панель прокси в drawer touch справа; копирование логина подтвердила сама кнопка; ×, тап по скриму или системный back закрывают' },
      { id: 'TB18', label: 'Settings › About, Open-source licences — список в drawer справа, строки 56; тап по строке открывает текст в том же drawer с ←' },
    ] },
  ],
};

XP.flows.N = settings;
