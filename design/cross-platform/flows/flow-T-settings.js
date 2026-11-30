// Area: tv | TV23–TV28, TV93, TV31, TV32, TV36–TV39, TV44–TV48, TV60–TV62, TV66–TV68 · Android TV, Settings, the diagnostics and
// Info: flow T's row of frames and their labels, drawn by screens/T-tv-settings.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  23: 'Settings, Interface — D-pad: ↑↓ Language / App theme; OK на Language — экран выбора (TV24); на теме ←→ по образцам; ← разделы; ↑ с первой строки — навигация в lead',
  93: 'Settings, Interface, Reduce motion включён — D-pad на строке Reduce motion (Меньше анимации, K40): OK переключает, Home сразу в новом виде; ↑ App theme',
  24: 'Выбор языка, экран под Settings — D-pad: ↑↓ шесть языков (текущий отмечен и в фокусе при входе); OK применяет и возвращает на Language; ↑ с первой строки — «Settings» в полосе; Back — на строку без изменений',
  25: 'Settings, Routing — D-pad: ↑↓ Routing mode (←→ сегменты), Ads and trackers (OK переключает), Split tunneling › (TV60), DNS server › (TV39); ← разделы',
  26: 'Settings, Announcements — D-pad: ↑↓ провайдеры, OK переключает; ← разделы',
  27: 'Settings, About — D-pad: версии не фокусируются; фокус на «Collect diagnostics», OK — диагностика (TV37); ↓ — Open-source licences, OK — их экран (TV40, флоу N); ← разделы',
  28: 'Диагностика, шаг 3, результат — D-pad: «Send» в фокусе, OK — связь «Send to another device» (TV29); ← «Settings» в полосе; ↓ список (прокрутка); Back или «Settings» — «Discard the report?»',
  31: 'Info — D-pad: строки Logs и Routing Inspector — в lead под навигацией, как разделы Settings; ↑↓ по ним, OK открывает; ↑ с Logs — навигация; карточка K22 в main не фокусируется',
  32: 'Logs, D-pad поднялся в полосу — D-pad: фокус на «Info» (OK = Back — на Info, фокус на строке Logs); → Send (связь, TV33); ↓ уровень (←→ Off / Errors / Info / Debug), затем строки, прокрутка. Экран открывается с фокусом на уровне',
  36: 'Routing Inspector — D-pad: экран открывается на вкладке исхода в силе (All); ←→ вкладки, список следует сразу; ↓ строки, прокрутка; ↑ — полоса: «Info», → Send (связь с «Hide app names», как TV33); Back — Info',
  37: 'Диагностика, шаг 1 — D-pad: ↑↓ провайдеры (OK ставит радио и переводит фокус на Run), Check addresses (OK раскрывает), Run; ↑ с первой строки — «Settings» в полосе; Back — About',
  38: 'Диагностика, шаг 2, прогон — D-pad: Stop в фокусе (OK — остановить и к результату); ← «Settings»: тоже останавливает и ведёт к результату; Back — то же',
  39: 'DNS server, экран под Settings — D-pad: ↑↓ серверы и Custom (свой адрес — второй строкой); OK на готовом применяет и возвращает на строку DNS server; OK на Custom — оверлей набора (TV46); ↑ с первой строки — «Settings» в полосе; Back — на строку без изменений',
  44: 'Тост K16 после Ads and trackers, туннель поднят — D-pad: фокус сразу на «Reconnect» в тосте, стрелки его не уводят; OK — переподключиться, тост уходит, фокус на строку Ads and trackers; Back — закрыть тост без переподключения, фокус на ту же строку. Так же после Routing mode и DNS server',
  45: 'Диагностика, шаг 1, OK на адресе проверки — оверлей набора K34 над TV37: экран под scrim, панель «Check addresses» с полем в фокусе стоит на клавиатуре системы. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля; ↑ ↓ никуда. Done записывает и закрывает, фокус — на строке этого адреса; первый Back прячет клавиатуру (TV48)',
  46: 'DNS server, OK на Custom, своего адреса ещё нет — оверлей набора: «DNS server», поле пустое с плейсхолдером, под ним строка форматов K19. D-pad: у клавиатуры. Done (или Save без клавиатуры) с адресом, что читается, выбирает Custom и возвращает на строку DNS server в Routing; на пустом — как Cancel: на строку Custom, выбор не меняется; первый Back прячет клавиатуру, второй — как Cancel',
  47: 'DNS server, Done или Save с адресом, что не читается — оверлей стоит: кольцо danger и «Not a DNS server address» в строке сообщения, клавиатура на месте (после Save возвращается сама); набор снимает ошибку. Первый Back прячет клавиатуру, второй или Cancel закрывают: Custom не выбран, сохранённый адрес прежний',
  48: 'Первый Back над TV45 — клавиатуру убрала система, панель стоит с набранным и на прежнем месте, под полем Cancel и Save, фокус на Save. D-pad: ← → Cancel / Save; ↑ — поле, OK на нём возвращает клавиатуру (TV45); OK на Save записывает, как Done; Cancel и второй Back закрывают без записи — адрес остаётся прежним; фокус — на строке этого адреса',
  60: 'Split tunneling, экран под Settings — со строки Split tunneling в Routing. В lead «Hide system apps» (чекбокс F3, включён по умолчанию, не запоминается) и под ним тип правила — строки выбора «Bypass VPN» и «Through VPN», как списки Standard; режим маршрутизации All through VPN, поэтому экран открылся на Bypass VPN. В main приложения по имени одним блоком F19 под надчертой «Choose apps», отмеченные не поднимаются; отмечены те, что в списке Bypass VPN. Twitch — в Through VPN: «Moves from Through VPN», отметить — перенести. D-pad: экран открывается на первой строке, здесь он на Spotify; ↑↓ по строкам (по одной за нажатие, удержание — автоповтор), OK ставит или снимает галочку, строка не уезжает; ← — строка lead, с которой D-pad ушёл (в первый раз — тип в силе); ↑ с первой строки — «Settings» в полосе; Back и «Settings» — на строку Split tunneling (с поднятым туннелем и правкой — TV62)',
  61: '«Hide system apps» снят — D-pad на нём: список — все пакеты по имени, системные среди приложений (Chromecast built-in — то, через что идёт трансляция с телефона; запускаемых у него нет). Список начинается снова с верха. D-pad: OK — снова скрыть; ↓ — тип правила; → — первая строка списка; ↑ — «Settings» в полосе; Back — на строку Split tunneling',
  62: 'Назад в Routing после правки списка, туннель поднят — тост K16 «Applies on next connection», фокус сразу на «Reconnect»; строка показывает новое число. Тост поднимается один раз, при выходе с экрана, а не на каждую галочку или смену типа: тост на TV забирает фокус, и каждая галочка стоила бы Back. D-pad: OK — переподключиться; Back — закрыть без переподключения; после — фокус на строке Split tunneling',
  66: 'TLS fingerprint, экран под Settings — со строки TLS fingerprint в Connection (TV42), как выбор языка (TV24): «From the server» и имена K15 при Engine Auto, пункты F18, текущий отмечен. Список длиннее колонки и уходит под её низ в затухание. Общая настройка, без выбора по провайдеру (решение человека 2026-11-23). D-pad: экран открывается на текущем; ↑↓ по именам, список прокручивается за фокусом; OK применяет и возвращает на строку TLS fingerprint; ↑ с первой строки — «Settings» в полосе; Back — на строку без изменений',
  67: '↓ с «Bypass VPN» на «Through VPN» — проход ничего не меняет: кольцо и заливка hover на «Through VPN», радио и список остаются у Bypass VPN. Отвергнуто: сегменты — стрелки по ним меняют выбор, и → к списку переключало бы тип по пути. D-pad: OK — выбрать (TV68); ↑ — «Bypass VPN», ещё ↑ — «Hide system apps»; → — первая строка списка; Back — на строку Split tunneling',
  68: 'OK на «Through VPN» — радио перешло, список перечитан: те же строки в том же порядке, отмечен Twitch, а Kodi, Plex и VLC — в Bypass VPN: «Moves from Bypass VPN», отметить — перенести. Фокус остался на нажатой строке. D-pad: ↑ «Bypass VPN» (OK — вернуть); → — первая строка списка; Back — на строку Split tunneling (с поднятым туннелем и правкой — TV62)',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV23: 'approved 2026-11-16 B-0469', TV24: 'approved 2026-11-16 B-0469', TV25: 'approved 2026-11-16 B-0469',
  TV26: 'approved 2026-11-16 B-0469', TV27: 'approved 2026-11-16 B-0469', TV28: 'approved 2026-11-16 B-0469',
  TV31: 'approved 2026-11-16 B-0469', TV45: 'approved 2026-11-19 B-0469', TV46: 'approved 2026-11-19 B-0469',
  TV47: 'approved 2026-11-19 B-0469', TV48: 'approved 2026-11-19 B-0469',
  TV93: 'approved 2026-11-30 B-0579',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · Settings, диагностика и Info', size: '960 × 540', note: 'K35; полоса с кнопкой назад — K32.', w: '960px', h: '540px', r: '0px', frames: [23, 93, 24, 66, 39, 46, 47, 25, 60, 61, 67, 68, 62, 44, 26, 27, 37, 45, 48, 38, 28, 31, 32, 36].map(frame) },
);
