// TV18–TV22, TV29, TV30, TV33, TV49, TV69–TV72 · Android TV, the device link and adding a config without a
// keyboard: flow T's row of frames and their labels, drawn by screens/T-tv-link.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  18: 'Добавить конфиг (плитка «+» или пустой Home) — D-pad: ↑↓ Receive from phone or computer / Import from file / Type a link; OK открывает; ↑ с первой строки — «Home» в полосе; Back — Home, фокус на «+»',
  19: 'Receive from phone or computer — D-pad: на экране выбирать нечего, фокус на «Add configuration» в полосе (OK = Back, связь закрывается); пришёл конфиг — сам к шагу 2.2 K7 (TV21)',
  20: 'Type a link — оверлей набора K34 над TV18, панель во всю безопасную зону: длинная ссылка переносится по токенам, панель доросла до верха безопасной зоны, поле прокручивается внутри и показывает конец с кареткой. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля. Done со ссылкой, что читается, — шаг 2.2 K7 (TV21); с нечитаемой — оверлей стоит, «This link could not be read»; на пустой — как Cancel. Первый Back прячет клавиатуру (Cancel и Save, как TV48), второй — TV18 на строке «Type a link», набранное не хранится',
  21: 'Пришёл конфиг, шаг 2.2 K7 — D-pad: ↑↓ Supported formats, Add (в фокусе, OK добавляет); ↑ — «Home» в полосе; Back или «Home» — диалог «Stop adding?» (F13)',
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

const frame = (n) => ({ id: 'TV' + n, label: labels[n] });

XP.flows.T.rows.push(
  { name: 'Android TV · связь с устройством и добавить конфиг', size: '960 × 540', note: 'K34; полоса с кнопкой назад — K32.', w: '960px', h: '540px', r: '0px', frames: [18, 20, 49, 19, 71, 21, 22, 69, 29, 72, 30, 70, 33].map(frame) },
);
