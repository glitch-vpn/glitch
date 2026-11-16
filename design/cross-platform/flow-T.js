// Cross-platform app — flow T, Android TV («Android TV»): the step rules, the frame labels and the frames the
// page draws for it. The page's renderVals() reads it from XP.flows; the strings are the page's documentation,
// in Russian. Every frame's label ends with its D-pad order.

const tvSteps = [
  { n: '1', name: 'Оболочка и фокус', rule: 'K32. Холст 960 × 540 dp, безопасная зона 48 / 27; сцена — десктопный охват ×1.25. Рейка из трёх пунктов слева, Back на Home спрашивает. Фокус — кольцо 3 поверх состояния; выбрано, подключено и просматривается — свои знаки.' },
  { n: '2', name: 'Home и подключение', rule: 'TV1, TV12–TV16. Маскот слева, статус и кнопка выбора сервера справа. Фокус стартует на маскоте; OK подключает; состояния — как у K9 и F4. Серверов нет — единственная кнопка «Add configuration».' },
];

const tvLabels = {
  1: 'Home, не подключено — D-pad: старт на маскоте; ↓ кнопка сервера; ← рейка; OK подключает; Back — диалог выхода',
  2: 'Рейка с фокусом — D-pad: ↑↓ между Home, Info, Settings; → или OK на странице; Back — на страницу',
  12: 'Home, подключение — D-pad: фокус на маскоте, OK заблокирован, Back отменяет подключение',
  13: 'Home, подключено — D-pad: маскот (OK — отключить) ↓ кнопка сервера (OK — выбор, переподключит) ← рейка',
  14: 'Home, ошибка — D-pad: маскот RETRY (OK — повтор) ↓ кнопка сервера ← рейка',
  15: 'Home, серверов нет — D-pad: единственная кнопка «Add configuration»; ← рейка; Back — диалог выхода',
  16: 'Back на Home — D-pad: ←→ Cancel / Exit, фокус на Cancel; Back = Cancel',
};

const tvFrame = (n) => ({ id: 'TV' + n, label: tvLabels[n] });

XP.flows.T = {
  id: 'T',
  name: 'Android TV',
  short: 'Приложение на Android TV для пульта: оболочка и фокус, выбор провайдера и сервера, Home и подключение, добавление конфига без клавиатуры, Settings и Info.',
  note: 'TV — цель v1 (B-0469). Всё рисуется на холсте 960 × 540 dp (1920 × 1080 xhdpi; у палки 1280 × 720 при 213 dpi), в безопасной зоне 48 dp по бокам и 27 dp сверху и снизу, из компонентов приложения: сцена — десктопный охват токенов ×1.25, без указателя и касания. На каждом экране фокус один, виден и не пропадает; Back — на уровень вверх, с Home спрашивает. Над кадром написан порядок D-pad. Где был выбор между настоящими вариантами, выбранное и отвергнутое названо в правилах карточек K32–K35.',
  steps: tvSteps,
  rows: [
    { name: 'Android TV · оболочка и Home', size: '960 × 540', note: 'K32.', w: '960px', h: '540px', r: '0px', frames: [1, 2, 12, 13, 14, 15, 16].map(tvFrame) },
  ],
};
