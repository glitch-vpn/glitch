// Area: tablet | Cross-platform app — flow B, the app on an Android tablet («Планшет»): the step rules, the frame labels and the
// frames the page draws for it. The page's renderVals() reads it from XP.flows; the strings are the page's
// documentation, in Russian. Every frame's label says what a finger does on it.

const tabletSteps = [
  { n: '1', name: 'Когда и сетка', rule: 'K36. Раскладка планшета — окно от 840 по ширине и от 480 по высоте; иначе (портрет, телефон на боку, разделённый экран) — оболочка телефона. Кадр 1280 × 800, системные полосы 24, поля 24 по бокам. Сетка TV: полоса 56 (логотип; F5 сверху, Add, QR, колокольчик), lead 320 и main 888. Под 1024 — lead 240, маскот D 168, страны 160.' },
  { n: '2', name: 'Home касанием', rule: 'K36, TB1–TB10. Части Home из TV с плотностью touch: строки 56, icon-btn 32 с зоной 48, без колец фокуса; тап там, где на TV фокус. Полка листается свайпом и стоит, список и столбец стран прокручиваются сами. ★ и пинг — на каждой строке; долгое нажатие — меню F18 строки; ⋮ провайдера — в голове и долгим нажатием на плитке. Плитки «+» нет: Add и QR — в полосе.' },
  { n: '3', name: 'Settings, Info и контейнеры', rule: 'K36, TB11–TB15. Settings — список разделов в lead и раздел в main блоками F19 телефона в колонке 640; Routing — раздел. Info — карточка K22 в lead, вкладки Logs и Routing Inspector с действиями потока и строки телефона в main. Каждая шторка F6 — drawer F12 справа в touch-охвате; с клавиатурой drawer кончается над ней. Как есть: центр уведомлений K30, диалог F13, тост F8.' },
  { n: '4', name: 'Портрет и малый экран', rule: 'K36, TB16, TB17. Портрет — оболочка телефона, содержимое в колонке до 500 по центру (ширина шторки F6), шапка и навигация во всю ширину. Альбомный 960 × 600 — та же сетка с lead 240, маскотом D 168 и столбцом стран 160.' },
];

const tabletLabels = {
  1: 'Home, не подключено — тап по маскоту подключает; тап по плитке открывает её серверы; тап по строке выбирает сервер; свайп по полке листает её',
  2: 'Home, подключено — Auto выбран (surface3), Amsterdam 1 — узел туннеля («Connected»); у колокольчика точка непрочитанного',
  3: 'Тап по Germany в столбце стран — список уехал к Germany, столбец стоит; страна в виде — surface3',
  4: 'Плитка Favourites — под головой закреплён Auto избранного, как у провайдера, без подписи стратегии (тап выбирает его); ниже избранное всех провайдеров, второй строкой провайдер; тап по ★ снимает; без столбца стран и ⋮',
  5: 'Плитка Auto — строка Auto по всем провайдерам, справа от неё кнопки Update all и Ping all, и раскрытая строка «left out»',
  6: 'Долгое нажатие на Amsterdam 2 — строка pressed, под ней меню F18: Remove from favourites, Check ping; у своего сервера ещё Rename, Share, Send to TV и Delete',
  7: 'Ping all идёт — лоадер в кнопке и в слоте пинга у ещё не измеренных; порядок строк не меняется',
  8: 'Десять подписок, полка под пальцем — ряд уехал на две с половиной плитки, срезанные плитки по обе стороны, бегунок виден, пока ряд едет; Glitch VPN (открыта) ушла влево наполовину',
  9: 'Серверов нет — маскот 60 % и не нажимается, пустое состояние K3 с «Add configuration» в main, полки нет',
  10: '⋮ провайдера в голове — меню F18 K10: Account, Support, Details, Send to TV, Delete; то же — долгим нажатием на плитку',
  11: 'Settings › Interface — разделы в lead (тап выбирает), блок INTERFACE телефона в колонке 640',
  12: 'Settings › Routing, Standard — экран Routing телефона разделом; колонка прокручивается сама',
  13: 'Language — выбор в drawer справа, пункты F18 по 48, текущий с check; × , скрим или back закрывают',
  14: 'Info › Logs — карточка K22 в lead; вкладки и справа пауза, Clear, Share; уровень и поиск одной строкой; строки телефона во всю ширину, тап открывает детали в drawer',
  15: 'Add configuration с клавиатурой — ссылка вставлена и прочитана (K7, шаг 2.2), drawer кончается над клавиатурой: заголовок, поле и Paste видны',
  16: 'Портрет 800 × 1280 — оболочка телефона: шапка, маскот и K9, колонка 500 с кнопкой сервера и статусом подписки, F5 внизу',
  17: 'Альбомный 960 × 600 — lead 240, маскот D 168, страны 160; в списке Auto и около четырёх серверов',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TB1: 'proposal B-0477', TB2: 'proposal B-0477', TB3: 'proposal B-0477', TB4: 'proposal B-0477',
  TB5: 'proposal B-0477', TB6: 'proposal B-0477', TB7: 'proposal B-0477', TB8: 'proposal B-0477',
  TB9: 'proposal B-0477', TB10: 'proposal B-0477', TB11: 'proposal B-0477', TB12: 'proposal B-0477',
  TB13: 'proposal B-0477', TB14: 'proposal B-0477', TB15: 'proposal B-0477', TB16: 'proposal B-0477',
  TB17: 'proposal B-0477',
};

const tabletFrame = (n) => ({ id: 'TB' + n, label: tabletLabels[n], status: status['TB' + n] });

const tabletRange = (from, to) => Array.from({ length: to - from + 1 }, (_, i) => from + i);

XP.flows.B = {
  id: 'B',
  name: 'Планшет',
  short: 'Приложение на планшете Android: в альбомной ориентации Home TV для пальца, Settings и Info списком и деталью, drawer вместо шторки; в портрете — оболочка телефона.',
  note: 'Планшет (B-0477, код — B-0478). Альбомный — от 840 по ширине и 480 по высоте — берёт сетку Home TV (K32, K33) с плотностью касания: токены телефона, цели 48, без колец фокуса, тап вместо фокуса, свайп по полке. Портрет — оболочка телефона. Решения и отвергнутые варианты — в правилах K36.',
  steps: tabletSteps,
  rows: [
    { name: 'Планшет · Home, альбомный', size: '1280 × 800', note: 'K36; части Home — K33 с плотностью touch.', w: '1280px', h: '800px', r: '16px', frames: tabletRange(1, 10).map(tabletFrame) },
    { name: 'Планшет · Settings, Info и контейнеры', size: '1280 × 800', note: 'K36; блоки — телефона (K13–K21, K22, K23), drawer — F12 touch.', w: '1280px', h: '800px', r: '16px', frames: tabletRange(11, 15).map(tabletFrame) },
    { name: 'Планшет · портрет', size: '800 × 1280', note: 'K36: оболочка телефона.', w: '800px', h: '1280px', r: '16px', frames: [tabletFrame(16)] },
    { name: 'Планшет · малый альбомный', size: '960 × 600', note: 'K36: lead 240, маскот D 168.', w: '960px', h: '600px', r: '16px', frames: [tabletFrame(17)] },
  ],
};
