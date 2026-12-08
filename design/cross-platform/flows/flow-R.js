// Area: settings | Cross-platform app — flow R, the app's own traffic («Собственный трафик приложения», B-0460): the step
// rules, the frame labels and the rows of frames the page draws for it. The page's renderVals() reads it from XP.flows;
// the strings are the page's documentation, in Russian.

const ownTrafficSteps = [
  { n: '1', name: 'Строка', rule: 'K50, RM1, RS1, RP1, TV148. «Download updates» стала «App\'s own traffic» и стоит в обеих глубинах: телефон — последней в CONNECTION, desktop simple — своим блоком под режимом подключения, advanced — последней в блоке подключения, TV — последней в Connection. Значение второй строкой, на desktop и TV описание третьей.' },
  { n: '2', name: 'Выбор пути', rule: 'K50, RM2, RM3, RS2, RP1, TV149, TV150. Standard и TV — Direct и Through a server, Advanced добавляет Through my proxy. Выбор применяется сразу. Под выбранным сервером одна строка исключения: имя самого сервера ищет DNS пользователя. На TV пулы на месте, без отдельных серверов.' },
  { n: '3', name: 'Путь не отвечает', rule: 'K50, RM4, RS3, TV151. Собственный трафик ждёт, на Direct не переходит; тост F8 warning с Settings, один раз на эпизод, не без сети. На TV фокус сразу на Settings, до OK или Back.' },
  { n: '4', name: 'Строка найдена', rule: 'K50, RM5, RS4, TV148. Settings открывает настройки на строке: F19 found — accent-bg-blue 2 с, затем тает; на TV — фокус пульта на строке.' },
];

const ownTrafficLabels = {
  RM1: 'Settings, Advanced — App\'s own traffic последней в CONNECTION',
  RM2: 'Шторка, Standard — Through a server, исключение под сервером',
  RM3: 'Шторка, Advanced — три варианта, Through a server',
  RM4: 'Тост над Home — сервер собственного трафика не отвечает, Settings',
  RM5: 'После Settings в тосте — Settings на CONNECTION, строка найдена (F19 found)',
  RS1: 'Settings › Connection, simple — строка своим блоком под режимом',
  RS2: 'Дровер, Standard — Through a server, исключение под сервером',
  RS3: 'Тост над главной — не отвечает, Settings',
  RS4: 'После Settings в тосте — Settings › Connection, строка найдена',
  RP1: 'Settings › Connection, advanced — строка последней и её дровер, три варианта',
  TV148: 'TV — Settings › Connection, строка последней, D-pad на ней; сюда же приводит Settings в тосте',
  TV149: 'TV — выбор на месте: Direct и Through a server с пулом, исключение под вариантами',
  TV150: 'TV — OK на Through a server: пулы на месте, Example VPN Auto в силе',
  TV151: 'TV — тост над Home, D-pad сразу на Settings',
};

const ownTrafficFrame = (id) => ({ id, label: ownTrafficLabels[id], status: 'approved 2026-12-05 B-0460' });

XP.flows.R = {
  id: 'R',
  name: 'Собственный трафик приложения',
  short: 'Одна настройка пути для подписок, профилей маршрутизации, geo-файлов, проверки выпуска и имён резолверов и серверов: строка в обеих глубинах, выбор с одним раскрытым исключением, тост, когда путь не отвечает, и найденная строка — телефон, desktop, TV.',
  note: 'B-0460: решения человека 2026-12-05 (q108–q112), рисунок одобрен 2026-12-05 (q115, q116). Решения и отвергнутое — в правилах K50. Заменяет кадры K15 «Download updates» (NM17–NM22, NP15–NP17).',
  steps: ownTrafficSteps,
  rows: [
    { name: 'Телефон', size: '390 × 844', note: 'K50, K15.', w: '390px', h: '844px', r: '24px', frames: ['RM1', 'RM2', 'RM3', 'RM4', 'RM5'].map(ownTrafficFrame) },
    { name: 'Desktop · simple', size: '744 × 730', note: 'K50, K13.', w: '744px', h: '730px', r: '16px', frames: ['RS1', 'RS2', 'RS3', 'RS4'].map(ownTrafficFrame) },
    { name: 'Desktop · advanced', size: '1180 × 730', note: 'K50, K15.', w: '1180px', h: '730px', r: '16px', frames: ['RP1'].map(ownTrafficFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K50, K35.', w: '960px', h: '540px', r: '16px', frames: ['TV148', 'TV149', 'TV150', 'TV151'].map(ownTrafficFrame) },
  ],
};
