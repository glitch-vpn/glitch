// Area: tv | TV23–TV28, TV93, TV31, TV32, TV36–TV39, TV44–TV48, TV60–TV62, TV66–TV68, TV106–TV108, TV119, TV120 · Android TV, Settings, the
// diagnostics and Info: flow T's row of frames and their labels, drawn by screens/T-tv-settings.jsx.
// The strings are the page's documentation, in Russian.

const labels = {
  23: 'Settings, Interface — простой список без блоков: Language и App theme со значением и ›, Reduce motion — переключатель. D-pad: ↑↓ строки; OK (или →) на Language — выбор на месте (TV24), на App theme — тоже (TV106); OK на Reduce motion переключает; ← разделы; ↑ с первой строки — навигация в lead',
  93: 'Settings, Interface, Reduce motion включён — D-pad на строке Reduce motion (Меньше анимации, K40): OK переключает, Home сразу в новом виде; ↑ App theme',
  119: 'Settings, Interface по K43 — без Home style (главная TV одна), строка Connect button со значением Power Comet (по умолчанию на TV); D-pad на ней, OK открывает выбор',
  120: 'Connect button — виды на месте с миниатюрами, Power Comet в силе, D-pad на Glitch Dog: проход ничего не меняет, OK применяет',
  24: 'OK на Language — выбор открылся на месте, в main: над ним «Interface» (куда ведут Back и ←) и заголовок; разделы в lead, Interface отмечен. D-pad: ↑↓ шесть языков (действующий отмечен радио и в фокусе при входе); OK применяет и возвращает на строку Language; Back и ← — на строку без изменений; ↑ с первого — никуда',
  25: 'Settings, Routing — простой список без блоков и надчерт. D-pad: ↑↓ Routing mode › (выбор на месте, TV107), Ads and trackers (OK переключает), Split tunneling › (экран TV60), DNS server › (выбор на месте, TV39); ← разделы',
  26: 'Settings, Announcements — простой список переключателей. D-pad: ↑↓ провайдеры, OK переключает; ← разделы',
  27: 'Settings, About — простой список: версии для чтения, без фокуса; Collect diagnostics и Open-source licences — строки с ›. D-pad: на Collect diagnostics, OK — диагностика (TV37); ↓ — Open-source licences, OK — их экран (TV40, флоу N); ← разделы',
  28: 'Диагностика, шаг 3, результат — D-pad: «Send» в фокусе, OK — связь «Send to another device» (TV29); ← «Settings» в полосе; ↓ список (прокрутка); Back или «Settings» — «Discard the report?»',
  31: 'Info — D-pad: строки Logs и Routing Inspector — в lead под навигацией, как разделы Settings; ↑↓ по ним, OK открывает; ↑ с Logs — навигация; карточка K22 в main не фокусируется',
  32: 'Logs, D-pad поднялся в полосу — D-pad: фокус на «Info» (OK = Back — на Info, фокус на строке Logs); → Send (связь, TV33); ↓ уровень (←→ Off / Errors / Info / Debug), затем строки, прокрутка. Экран открывается с фокусом на уровне',
  36: 'Routing Inspector — D-pad: экран открывается на вкладке исхода в силе (All); ←→ вкладки, список следует сразу; ↓ строки, прокрутка; ↑ — полоса: «Info», → Send (связь с «Hide app names», как TV33); Back — Info',
  37: 'Диагностика, шаг 1 — D-pad: ↑↓ провайдеры (OK ставит радио и переводит фокус на Run), Check addresses (OK раскрывает), Run; ↑ с первой строки — «Settings» в полосе; Back — About',
  38: 'Диагностика, шаг 2, прогон — D-pad: Stop в фокусе (OK — остановить и к результату); ← «Settings»: тоже останавливает и ведёт к результату; Back — то же',
  39: 'OK на DNS server — выбор K19 на месте, под «Routing» и заголовком; Custom последним, свой адрес второй строкой. D-pad: ↑↓ серверы и Custom; OK на готовом применяет и возвращает на строку DNS server (с поднятым туннелем — тост, TV44); OK на Custom — оверлей набора (TV46); Back и ← — на строку без изменений',
  44: 'Тост K16 после Ads and trackers, туннель поднят — у низа безопасной зоны под строками простого списка. D-pad: фокус сразу на «Reconnect» в тосте, стрелки его не уводят; OK — переподключиться, тост уходит, фокус на строку Ads and trackers; Back — закрыть тост без переподключения, фокус на ту же строку. Так же после выбора на месте Routing mode и DNS server — когда он вернулся на строку',
  45: 'Диагностика, шаг 1, OK на адресе проверки — оверлей набора K34 над TV37: экран под scrim, панель «Check addresses» с полем в фокусе стоит на клавиатуре системы. D-pad: у клавиатуры; ← → двигают каретку, где D-pad у поля; ↑ ↓ никуда. Done записывает и закрывает, фокус — на строке этого адреса; первый Back прячет клавиатуру (TV48)',
  46: 'DNS server на месте, OK на Custom, своего адреса ещё нет — оверлей набора поверх страницы: «DNS server», поле пустое с плейсхолдером, под ним строка форматов K19. D-pad: у клавиатуры. Done (или Save без клавиатуры) с адресом, что читается, выбирает Custom и возвращает на строку DNS server в Routing; на пустом — как Cancel: на строку Custom, выбор не меняется; первый Back прячет клавиатуру, второй — как Cancel',
  47: 'DNS server, Done или Save с адресом, что не читается — оверлей стоит: кольцо danger и «Not a DNS server address» в строке сообщения, клавиатура на месте (после Save возвращается сама); набор снимает ошибку. Первый Back прячет клавиатуру, второй или Cancel закрывают: Custom не выбран, сохранённый адрес прежний',
  48: 'Первый Back над TV45 — клавиатуру убрала система, панель стоит с набранным и на прежнем месте, под полем Cancel и Save, фокус на Save. D-pad: ← → Cancel / Save; ↑ — поле, OK на нём возвращает клавиатуру (TV45); OK на Save записывает, как Done; Cancel и второй Back закрывают без записи — адрес остаётся прежним; фокус — на строке этого адреса',
  60: 'Split tunneling, экран под Settings — со строки Split tunneling в Routing. В lead «Hide system apps» (чекбокс F3, включён по умолчанию, не запоминается) и под ним тип правила — строки выбора «Bypass VPN» и «Through VPN», как списки Standard; режим маршрутизации All through VPN, поэтому экран открылся на Bypass VPN. В main приложения по имени одним блоком F19 под надчертой «Choose apps», отмеченные не поднимаются; отмечены те, что в списке Bypass VPN. Twitch — в Through VPN: «Moves from Through VPN», отметить — перенести. D-pad: экран открывается на первой строке, здесь он на Spotify; ↑↓ по строкам (по одной за нажатие, удержание — автоповтор), OK ставит или снимает галочку, строка не уезжает; ← — строка lead, с которой D-pad ушёл (в первый раз — тип в силе); ↑ с первой строки — «Settings» в полосе; Back и «Settings» — на строку Split tunneling (с поднятым туннелем и правкой — TV62)',
  61: '«Hide system apps» снят — D-pad на нём: список — все пакеты по имени, системные среди приложений (Chromecast built-in — то, через что идёт трансляция с телефона; запускаемых у него нет). Список начинается снова с верха. D-pad: OK — снова скрыть; ↓ — тип правила; → — первая строка списка; ↑ — «Settings» в полосе; Back — на строку Split tunneling',
  62: 'Назад в Routing после правки списка, туннель поднят — тост K16 «Applies on next connection», фокус сразу на «Reconnect»; строка показывает новое число. Тост поднимается один раз, при выходе с экрана, а не на каждую галочку или смену типа: тост на TV забирает фокус, и каждая галочка стоила бы Back. D-pad: OK — переподключиться; Back — закрыть без переподключения; после — фокус на строке Split tunneling',
  66: 'OK на TLS fingerprint в Connection (TV42) — выбор на месте, как языка (TV24): под «Connection» и заголовком «From the server» и имена K15 при Engine Auto, строки выбора K16, действующее отмечено радио. Список длиннее колонки и уходит под её низ в затухание. Общая настройка, без выбора по провайдеру (решение человека 2026-11-23). D-pad: уровень открывается на действующем; ↑↓ по именам, список прокручивается за фокусом; OK применяет и возвращает на строку TLS fingerprint; Back и ← — на строку без изменений',
  106: 'OK на App theme — четыре темы на месте, под «Interface» и заголовком, у каждой в начале образец её цвета (K14). D-pad: прошёл вниз на Light Rose — проход ничего не меняет, Dark в силе; OK применяет тему сразу и возвращает на строку App theme; Back и ← — без изменений',
  107: 'OK на Routing mode — два режима на месте, под «Routing» и заголовком; All through VPN в силе, D-pad на Selected only. OK применяет и возвращает на строку Routing mode — с поднятым туннелем тост K16, как TV44; Back и ← — без изменений',
  108: 'OK на Connection mode в Connection — VPN и Proxy на месте, под «Connection» и заголовком; Proxy в силе и в фокусе. OK на VPN применяет и возвращает на строку, строка Proxy уходит из списка; Back и ← — без изменений',
  67: '↓ с «Bypass VPN» на «Through VPN» — проход ничего не меняет: кольцо и заливка hover на «Through VPN», радио и список остаются у Bypass VPN. Отвергнуто: сегменты — стрелки по ним меняют выбор, и → к списку переключало бы тип по пути. D-pad: OK — выбрать (TV68); ↑ — «Bypass VPN», ещё ↑ — «Hide system apps»; → — первая строка списка; Back — на строку Split tunneling',
  68: 'OK на «Through VPN» — радио перешло, список перечитан: те же строки в том же порядке, отмечен Twitch, а Kodi, Plex и VLC — в Bypass VPN: «Moves from Bypass VPN», отметить — перенести. Фокус остался на нажатой строке. D-pad: ↑ «Bypass VPN» (OK — вернуть); → — первая строка списка; Back — на строку Split tunneling (с поднятым туннелем и правкой — TV62)',
};

// The frames' status (design/cross-platform/README.md, *Status*), by id; a frame not listed is unmarked.
const status = {
  TV28: 'approved 2026-11-16 B-0469', TV31: 'approved 2026-11-16 B-0469', TV45: 'approved 2026-11-19 B-0469',
  TV48: 'approved 2026-11-19 B-0469',
  TV23: 'approved 2026-12-01 B-0593', TV93: 'approved 2026-12-01 B-0593', TV119: 'proposal B-0618', TV120: 'proposal B-0618', TV24: 'approved 2026-12-01 B-0593',
  TV106: 'approved 2026-12-01 B-0593', TV66: 'approved 2026-12-01 B-0593', TV39: 'approved 2026-12-01 B-0593',
  TV46: 'approved 2026-12-01 B-0593', TV47: 'approved 2026-12-01 B-0593', TV25: 'approved 2026-12-01 B-0593',
  TV107: 'approved 2026-12-01 B-0593', TV62: 'approved 2026-12-01 B-0593', TV44: 'approved 2026-12-01 B-0593',
  TV26: 'approved 2026-12-01 B-0593', TV27: 'approved 2026-12-01 B-0593', TV108: 'approved 2026-12-01 B-0593',
};

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · Settings, диагностика и Info', size: '960 × 540', note: 'K35: раздел — простой список, выбор открывается на месте; полоса с кнопкой назад у экранов — K32.', w: '960px', h: '540px', r: '0px', frames: [23, 93, 119, 120, 24, 106, 108, 66, 25, 107, 39, 46, 47, 60, 61, 67, 68, 62, 44, 26, 27, 37, 45, 48, 38, 28, 31, 32, 36].map(frame) },
);
