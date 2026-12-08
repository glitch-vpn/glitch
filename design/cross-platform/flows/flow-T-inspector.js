// Area: tv | TV76–TV80 · Android TV, the Routing Inspector's recording: flow T's row of frames and their labels, drawn by
// screens/T-tv-inspector.jsx.
// The strings are the design's documentation, in Russian.

const labels = {
  76: 'Routing Inspector до первой записи (B-0577) — Start recording уже у конца строки вкладок, как в TV78, список — шапка и «Nothing recorded»; вкладки и Send выключены. D-pad: фокус на Start recording в строке вкладок (единственная остановка); ↑ — «Info» в полосе; Back — Info',
  77: 'Запись идёт — у конца строки вкладок точка, «4:48 left» и Stop, список наполняется. D-pad: фокус на Stop (встал на место Start); ← вкладки исходов; ↑ — Send в полосе; ↓ строки; Home на пульте — запись идёт дальше',
  78: 'Запись остановлена — «1,284 routes» и Start recording у конца строки вкладок; новая запись пишет в тот же буфер. D-pad: кончилась при открытом экране — фокус на Start recording (на месте Stop); ↑ — Send (связь с «Hide app names», как TV33); Back — Info',
  79: 'Вернулись из другого приложения во время записи — список полон трафиком видео и мессенджера, вид у конца, «2:31 left». D-pad: фокус там, где был, — на Stop; Back — Info',
  80: 'Info во время записи — у строки Routing Inspector вторая строка: точка и «2:31 left»; вне приложения на TV знака нет. D-pad: фокус на Routing Inspector, OK открывает экран записи (TV79); ↑ с Logs — навигация',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV76: 'approved 2026-11-25 B-0577', TV77: 'approved 2026-11-25 B-0577', TV78: 'approved 2026-11-25 B-0577',
  TV79: 'approved 2026-11-25 B-0577', TV80: 'approved 2026-11-25 B-0577',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · Routing Inspector, запись', size: '960 × 540', note: 'K24 (блок «Запись»), K35; B-0577. Статус и кнопка записи — у конца строки вкладок исходов, Send — в полосе.', w: '960px', h: '540px', r: '0px', frames: [76, 77, 78, 79, 80].map(frame) },
);
