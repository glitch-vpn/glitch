// Area: tv | TV18–TV22, TV29, TV30, TV33, TV49, TV69–TV72, TV84–TV86 · Android TV, the device link and adding a config without a
// keyboard: flow T's row of frames and their labels, drawn by screens/T-tv-link.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  18: 'Добавить конфиг (плитка «+» или пустой Home) — D-pad: ↑↓ Receive from phone or computer / Import from file / Type a link; OK открывает; ↑ с первой строки — «Home» в полосе; Back — Home, фокус на «+»',
  19: 'Receive from phone or computer — D-pad: на экране выбирать нечего, фокус на «Add configuration» в полосе (OK = Back, связь закрывается); пришёл конфиг — сам к шагу 2.2 K7 (TV21)',
  20: 'Type a link — оверлей набора K34 над TV18, панель во всю безопасную зону: длинная ссылка переносится по токенам, панель доросла до верха безопасной зоны, поле прокручивается внутри и показывает конец с кареткой. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля. Done со ссылкой, что читается, — шаг 2.2 K7 (TV21); с нечитаемой — оверлей стоит, «This link could not be read»; на пустой — как Cancel. Первый Back прячет клавиатуру (Cancel и Save, как TV48), второй — TV18 на строке «Type a link», набранное не хранится',
  21: 'Пришёл конфиг, шаг 2.2 K7 — D-pad: ↑↓ Supported formats, Add (в фокусе, OK добавляет); ↑ — «Home» в полосе; Back или «Home» — диалог «Stop adding?» (F13)',
  84: 'Подписка добавлена, шаг 4 K7 (B-0574) — две колонки как в TV63: в lead сводка K7 и замаскированный адрес подписки (без показа и копирования, всегда на виду, не фокусируются), в main блоки TV63 (Updates, Routing profile, DNS), в правом краю полосы кнопка Done (как Send на TV28). Отвергнуто: одна колонка в main с Done внизу — фокус на Done уводил сводку и адрес за верх экрана, и пульт не мог до них докрутить. D-pad: фокус на Done (OK — Home); ← «Home» в полосе; ↓ Update, ↓ Interval (←→ выбирают сразу), ↓ Routing profile (остановка для чтения), ↓ DNS; Back — Home',
  85: 'Ссылка подписки извне (B-0574) — подтверждение K7 для TV: в main замаскированная строка подписки без показа и копирования (как на TV63: копировать некуда, экран на всю комнату; для http — жёлтая рамка и предупреждение), в правом краю полосы кнопка Add. Пока экран не отрисован, ввод удерживается, чтобы случайный OK не добавил ссылку. D-pad: фокус на Add (OK — загрузка подписки); ← «Home» в полосе; Back или «Home» — закрыть без добавления',
  86: 'Ссылка сервера извне (B-0574) — подтверждение K7 для TV: в main только блок Server (без Connection и TLS fingerprint — на TV это общая настройка, TV66), как остановка для чтения при длинных полях; в правом краю полосы кнопка Add, поэтому Name и Address видны сразу с верха экрана. D-pad: фокус на Add (OK — добавить сервер и вернуться на Home); ↓ блок Server (остановка для чтения и прокрутки); ← «Home» в полосе; Back или «Home» — закрыть без добавления',
  22: 'Код закрыт (время вышло или три неверных кода) — D-pad: «New code» в фокусе (новые порт и ключ); ↑ — «Add configuration» в полосе; Back — способы',
  29: 'Отправка отчёта — D-pad: выбирать нечего, фокус на «Diagnostics» в полосе (OK = Back, связь закрывается); телефон или компьютер принял — сам к TV30',
  30: 'Отправлено — D-pad: фокус на «Diagnostics» в полосе; OK и Back — к результату диагностики',
  33: 'Отправка логов — D-pad: «Hide app names» в фокусе (OK переключает, код не меняется); ↑ — «Logs» в полосе; Back — Logs',
  49: 'Файл не прочёлся — снова TV18, фокус на Import from file, сообщение второй строкой строки в danger-fg: «This file could not be read». D-pad: OK — снова выбор файла; ↑↓ другие способы, сообщение уходит; Back — Home, фокус на «+»',
  69: 'Нет сети (B-0551) — у TV нет адреса на Wi-Fi или Ethernet, код не открылся: на месте QR карточка TV22 с wifi_off, «No network connection» и «Connect the TV to Wi-Fi or Ethernet». Было: сразу «Connection closed». D-pad: «New code» в фокусе (OK — снова открыть, когда сеть есть; без сети — та же карточка); ↑ — «Add configuration» в полосе; Back — способы',
  70: 'Нет сети при Send (B-0551) — та же карточка, что TV69, на месте QR; что уходит, стоит слева. Так же на экранах отправки логов и маршрутов (TV33, TV36). D-pad: «New code» в фокусе; ↑ — «Diagnostics» в полосе; Back — результат диагностики',
  71: 'Приём идёт (B-0553) — компьютер доказал код, конфиг идёт: на месте QR карточка с лоадером и «Receiving from DESKTOP-4F7K2QX», строка под QR, адрес и код — 0.4, срока нет (слушатель на паузе, и «Closes in» прыгал к 2:00). D-pad: фокус на «Add configuration» в полосе (OK = Back — связь закрыта, передача брошена); пришёл — сам к шагу 2.2 K7 (TV21)',
  72: 'Отправка идёт (B-0553) — телефон доказал код, отчёт уходит: на месте QR карточка с лоадером и «Sending to Pixel 8», строка под QR, адрес и код — 0.4, срока нет. D-pad: фокус на «Diagnostics» в полосе (OK = Back — связь закрыта, отправка брошена); принял — сам к TV30',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV18: 'approved 2026-11-16 B-0469', TV19: 'approved 2026-11-16 B-0469', TV21: 'approved 2026-11-16 B-0469',
  TV22: 'approved 2026-11-16 B-0469', TV29: 'approved 2026-11-16 B-0469', TV30: 'approved 2026-11-16 B-0469',
  TV33: 'approved 2026-11-16 B-0469', TV20: 'approved 2026-11-19 B-0469', TV49: 'approved 2026-11-19 B-0469',
  TV69: 'approved 2026-11-24 B-0473', TV70: 'approved 2026-11-24 B-0473', TV71: 'approved 2026-11-24 B-0473',
  TV72: 'approved 2026-11-24 B-0473', TV84: 'approved 2026-11-27 B-0574', TV85: 'approved 2026-11-27 B-0574', TV86: 'approved 2026-11-27 B-0574',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · связь с устройством и добавить конфиг', size: '960 × 540', note: 'K34; полоса с кнопкой назад — K32.', w: '960px', h: '540px', r: '0px', frames: [18, 20, 49, 19, 71, 21, 84, 85, 86, 22, 69, 29, 72, 30, 70, 33].map(frame) },
);
