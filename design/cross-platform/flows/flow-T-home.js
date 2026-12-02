// Area: tv | TV1–TV7, TV87–TV92, TV114–TV118 · Android TV, the shell and Home, and Home in Reduce motion: flow T's rows of frames and
// their labels, drawn by screens/T-tv-home.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  1: 'Home, не подключено — D-pad: старт на маскоте (кольцо strong-muted по визору в поясе bg и hover F4: рамка переливается, подпись мигает glitch при приходе фокуса); → полка; ↑ навигация над маскотом; ↓ сервер в силе; OK подключает; Back — диалог выхода',
  2: 'Навигация в lead — D-pad: ←→ Home / Info / Settings, подпись идёт за фокусом (активный Home — синий, без слова); OK — на страницу; ↓ маскот; → с последнего пункта — полка; Back — маскот',
  3: 'Home, подключение — D-pad: фокус на маскоте, OK заблокирован, Back отменяет подключение',
  4: 'Home, подключено — D-pad: маскот (OK — отключить; кольцо strong-muted в поясе bg читается и на белом арте пса тёмной темы, F4); → полка; ↓ строка Auto в силе; Amsterdam 1 — «Connected»',
  5: 'Home, ошибка — D-pad: маскот RETRY (OK — повтор); → полка',
  6: 'Home, серверов нет — D-pad: единственная кнопка «Add configuration» (маскот не фокусируется); ↑ или ← — навигация в lead; Back — диалог выхода',
  7: 'Back на Home — D-pad: ←→ Cancel / Exit, фокус на Cancel; Back = Cancel',
  87: 'Power Comet и Меньше анимации, Home, не подключено — D-pad: старт на кнопке питания (кольцо F1 3 по кругу, 2 от орбиты, ничего не движется); → полка; ↑ навигация; ↓ сервер в силе; OK подключает',
  88: 'Power Comet и Меньше анимации, Home, подключение — D-pad: фокус на кнопке, контур и знак жёлтые, ничего не движется; OK заблокирован, Back отменяет подключение',
  89: 'Power Comet и Меньше анимации, Home, подключено — D-pad: кнопка (OK — отключить); → полка; ↓ строка Auto в силе; Amsterdam 1 — «Connected»',
  90: 'Power Comet и Меньше анимации, Home, ошибка — D-pad: кнопка (OK — повтор); → полка',
  91: 'Power Comet и Меньше анимации, Home, фокус на плитке Glitch VPN — кнопка питания без кольца, в покое',
  92: 'Power Comet и Меньше анимации, Home, подключено, фокус в списке на Amsterdam 2 — полка свёрнута, кнопка без кольца; ← из списка — на кнопку',
  114: 'Меньше анимации, Home, не подключено — маскот неподвижен; D-pad: старт на маскоте, кольцо по визору в поясе bg, рамка не переливается, glitch-тень подписи стоит; → полка; ↑ навигация; OK подключить',
  115: 'Меньше анимации, Home, подключение — маскот неподвижен, четыре полосы лоадера во весь рост; OK заблокирован, Back отменяет подключение',
  116: 'Меньше анимации, Home, подключено — пёс на одном кадре своего глитча; D-pad: маскот (OK — отключить); → полка; ↓ строка Auto в силе',
  117: 'Меньше анимации, Home, ошибка — маскот RETRY неподвижен (OK — повтор); → полка',
  118: 'Меньше анимации, Home, подключено, фокус в списке на Amsterdam 2 — полка свёрнута, маскот без кольца и неподвижен; ← из списка — на маскот',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV1: 'approved 2026-11-16 B-0469', TV2: 'approved 2026-11-16 B-0469', TV3: 'approved 2026-11-16 B-0469',
  TV4: 'approved 2026-11-16 B-0469', TV5: 'approved 2026-11-16 B-0469', TV6: 'approved 2026-11-16 B-0469',
  TV7: 'approved 2026-11-16 B-0469',
  TV87: 'approved 2026-11-30 B-0579', TV88: 'approved 2026-11-30 B-0579', TV89: 'approved 2026-11-30 B-0579', TV90: 'approved 2026-11-30 B-0579',
  TV91: 'approved 2026-11-30 B-0579', TV92: 'approved 2026-11-30 B-0579',
  TV114: 'approved 2026-12-02 B-0618', TV115: 'approved 2026-12-02 B-0618', TV116: 'approved 2026-12-02 B-0618', TV117: 'approved 2026-12-02 B-0618', TV118: 'approved 2026-12-02 B-0618',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · оболочка и Home', size: '960 × 540', note: 'K32, K33.', w: '960px', h: '540px', r: '0px', frames: [1, 2, 3, 4, 5, 6, 7].map(frame) },
  { name: 'Android TV · Home, Power Comet и Меньше анимации', size: '960 × 540', note: 'K40: неподвижный логотип и Power Comet (свой вид Connect; режим её больше не подменяет, B-0618), B-0579; одобрена 2026-11-30 (q32), кнопка перерисована плоской по заметке человека того же дня (B-0599).', w: '960px', h: '540px', r: '0px', frames: [87, 88, 89, 90, 91, 92].map(frame) },
  { name: 'Android TV · Home, Меньше анимации', size: '960 × 540', note: 'K40: неподвижный логотип и неподвижный маскот F4 still, B-0618; одобрено 2026-12-02 (q66).', w: '960px', h: '540px', r: '0px', frames: [114, 115, 116, 117, 118].map(frame) },
);
