// Area: settings | Cross-platform app — flow G, Start automatically («Автозапуск», B-0672): the step rules, the frame labels
// and the rows of frames the page draws for it. The page's renderVals() reads it from XP.flows; the strings are the page's
// documentation, in Russian.

const autostartSteps = [
  { n: '1', name: 'Переключатель', rule: 'K51, GM1, GB1, TV158. «Start automatically» — свой блок F19 в CONNECTION между блоком режима и блоком подключения, в обеих глубинах; выключен по умолчанию. Описание одной строкой — запуск системой, одно на всех устройствах: приложение стартует при включении устройства (на Windows при входе, K49); обновление в приложении считается таким запуском (q127). На TV — строка простого списка после режима, OK переключает на месте. Над ним в том же блоке — Connect on launch (B-0474), выключен, без разрешений. Только Start automatically — запуск системой возвращает туннель, если он был поднят; только Connect on launch — подключает, когда приложение открыл пользователь; оба — подключают при каждом запуске, даже если VPN был выключен. Исключения: сервер не выбран, пользователь отключился сам в этом сеансе.' },
  { n: '2', name: 'Что ему нужно', rule: 'K51, GM2, GM3, GB1, TV159. Только пока включён: под ним по строке на разрешение, состояние читается из системы при каждом возврате в приложение. Телефон и планшет — VPN connection, Battery usage, Notifications, на Xiaomi (MIUI, HyperOS) ещё Autostart; TV — только VPN connection. Разрешено — факт в muted-fg, не цель. Нет или не прочитать — warning-fg и ↗: строка ведёт туда, где это даётся (диалог Android, страница уведомлений приложения, страница Autostart MIUI).' },
  { n: '3', name: 'Окно обновления', rule: 'K51, K47, GM4, GM5, TV160, TV161. На шаге Install при поднятом туннеле строка над кнопками: включён и всё разрешено — строка K47 «reconnects by itself»; иначе — «Open the app to reconnect» и путь к настройке: на телефоне и планшете ссылка F1 с её именем, на TV — путь строкой code-s. Без туннеля, при обоих включённых и всём данном — «The VPN connects by itself after the install.» (GM7); иначе без туннеля строки нет, как в K47.' },
  { n: '4', name: 'Настройка найдена', rule: 'K51, GM6. Ссылка из окна открывает Settings на CONNECTION: строка переключателя — F19 found, accent-bg-blue 2 с, затем тает (как K50).' },
];

const autostartLabels = {
  GM1: 'Settings, Standard — свой блок под режимом: Connect on launch и Start automatically, оба выключены',
  GM2: 'Оба включены — под Start automatically три разрешения, все даны',
  GM3: 'Включён, Xiaomi — батарея Optimized и Autostart MIUI не прочитать: warning-fg и ↗',
  GM4: 'Окно обновления, Install, туннель поднят — включён и всё дано: подключится сам (строка K47)',
  GM5: 'Окно обновления, Install — выключен или чего-то нет: Open the app to reconnect и ссылка Start automatically',
  GM7: 'Окно обновления, Install, туннель не поднят — оба включены и всё дано: подключится после установки',
  GM6: 'После ссылки — Settings на CONNECTION, строка переключателя найдена (F19 found)',
  GB1: 'Планшет — Settings › Connection: блок режима, Start automatically включён на Xiaomi, блок подключения',
  TV158: 'TV — Settings › Connection, после режима Connect on launch и Start automatically, оба выключены, D-pad на Start automatically',
  TV159: 'TV — оба включены, согласие VPN забрало другое приложение: строка с отступом, D-pad на ней, OK — диалог Android',
  TV160: 'TV — экран обновления, Install, туннель поднят, не готов: строка и путь к настройке',
  TV161: 'TV — экран обновления, Install, туннель поднят, включён и всё дано: подключится сам',
};

const autostartFrame = (id) => ({ id, label: autostartLabels[id], status: 'approved 2026-12-07 B-0672' });

XP.flows.G = {
  id: 'G',
  name: 'Автозапуск',
  short: 'Переключатель «Start automatically» в Settings › Connection, выключен по умолчанию: когда включён и система дала всё нужное, приложение стартует вместе с системой — при включении устройства, на Windows при входе — и возвращает туннель; обновление в приложении считается таким запуском. Что нужно и его состояние под переключателем; две строки окна обновления — телефон, планшет, TV.',
  note: 'B-0672: решение человека 2026-12-07 (q126) — автозапуск настройкой, выключен по умолчанию; окно обновления обещает переподключение, только когда он включён и разрешения правда даны. Рисунок — предложение. Решения и отвергнутое — в правилах K51.',
  steps: autostartSteps,
  rows: [
    { name: 'Телефон', size: '390 × 844', note: 'K51, K15, K47.', w: '390px', h: '844px', r: '24px', frames: ['GM1', 'GM2', 'GM3', 'GM4', 'GM5', 'GM6', 'GM7'].map(autostartFrame) },
    { name: 'Планшет', size: '1280 × 800', note: 'K51, K36.', w: '1280px', h: '800px', r: '16px', frames: ['GB1'].map(autostartFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K51, K35, K47.', w: '960px', h: '540px', r: '16px', frames: ['TV158', 'TV159', 'TV160', 'TV161'].map(autostartFrame) },
  ],
};
