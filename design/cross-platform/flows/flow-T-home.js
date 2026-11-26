// TV1–TV7 · Android TV, the shell and Home: flow T's row of frames and their labels, drawn by
// screens/T-tv-home.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  1: 'Home, не подключено — D-pad: старт на маскоте (кольцо strong-muted по визору в поясе bg и hover F4: рамка переливается, подпись мигает glitch при приходе фокуса); → полка; ↑ навигация над маскотом; ↓ сервер в силе; OK подключает; Back — диалог выхода',
  2: 'Навигация в lead — D-pad: ←→ Home / Info / Settings, подпись идёт за фокусом (активный Home — синий, без слова); OK — на страницу; ↓ маскот; → с последнего пункта — полка; Back — маскот',
  3: 'Home, подключение — D-pad: фокус на маскоте, OK заблокирован, Back отменяет подключение',
  4: 'Home, подключено — D-pad: маскот (OK — отключить; кольцо strong-muted в поясе bg читается и на белом арте пса тёмной темы, F4); → полка; ↓ строка Auto в силе; Amsterdam 1 — «Connected»',
  5: 'Home, ошибка — D-pad: маскот RETRY (OK — повтор); → полка',
  6: 'Home, серверов нет — D-pad: единственная кнопка «Add configuration» (маскот не фокусируется); ↑ или ← — навигация в lead; Back — диалог выхода',
  7: 'Back на Home — D-pad: ←→ Cancel / Exit, фокус на Cancel; Back = Cancel',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n] });

XP.flows.T.rows.push(
  { name: 'Android TV · оболочка и Home', size: '960 × 540', note: 'K32, K33.', w: '960px', h: '540px', r: '0px', frames: [1, 2, 3, 4, 5, 6, 7].map(frame) },
);
