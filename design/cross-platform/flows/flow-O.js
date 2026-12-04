// Area: onboarding | Cross-platform app — flow O, the first run and the permission screens («Первый запуск и
// разрешения», B-0611): the step rules, the frame labels and the frames the page draws for it. The page's
// renderVals() reads it from XP.flows; the strings are the page's documentation, in Russian.

const onboardingSteps = [
  { n: '1', name: 'Когда и сколько раз', rule: 'K44. При первом запуске, до Home. Не больше трёх шагов, каждый пропускается; показ один раз — когда пройден последний шаг или пропущен; если приложение закрыли посреди, при следующем запуске шаги начинаются снова с первого. Тема (следует системе) и разрешения в шаги не входят: каждое разрешение спрашивается там, где оно нужно (K45).' },
  { n: '2', name: 'Add servers', rule: 'K44, OM1, OM2, OS1, OB1, TV128. Строки F19 открывают K7: Paste link or config — шаг 1 со считанным буфером; Scan QR code — шторка F20, читает и код провайдера, и код Share другого устройства (K29), поэтому «с другого устройства» — та же строка. На desktop камеры нет — одна строка. Добавленное встаёт над строками своим блоком с зелёной галочкой; действие Skip становится Next. На TV — экран связи K34, уже слушающий код: телефон или компьютер шлёт конфиг через Send to TV; Other ways открывает способы TV18; Skip — на пустой Home.' },
  { n: '3', name: 'Ссылка импорта провайдера', rule: 'K44, OM5. Если приложение запущено ссылкой glitchvpn:// провайдера, сначала её подтверждение (AM10) и шаги K7, а шаги первого запуска начинаются после Done с Home style — один из двух: импорт уже идёт, Add servers не нужен.' },
  { n: '4', name: 'Home style', rule: 'K44, K43, OM3, OS2, OB2. Миниатюры K43 крупнее (×2, на desktop ×1.75) в больших плитках выбора, во всю колонку; под названием — строка, чего не видно новичку на картинке. Телефон и планшет — Button и List, desktop — ещё Table. Button выбран по умолчанию; Next сохраняет выбранное. На TV шага нет: главная TV одна.' },
  { n: '5', name: 'Settings mode', rule: 'K44, K43, OM4. Standard или Advanced — переключатель Advanced settings из K43 как два выбора с радио в одном блоке F19; Standard по умолчанию. Done закрывает шаги и открывает Home выбранного стиля. На TV шага нет: Advanced settings на TV нет (K43) — вопрос человеку.' },
  { n: '6', name: 'Раскрытие VPN', rule: 'K45, OM6, OM9, OB3, TV129. Правило Google Play о VpnService: свой экран, не вместе с другими раскрытиями, зачем приложению служба VPN и как оно её использует, согласие явным действием. Слова — только за приложение: оно клиент, а не провайдер (q87) — трафик идёт через выбранный сервер по правилам маршрутизации, приложение ничего о пользователе не сообщает, а что видит сервер — дело провайдера. Показывается при первом нажатии Connect, до системного диалога VpnService.prepare; телефон, планшет, TV (на desktop такого согласия нет). Continue — единственное согласие, ведёт в системный диалог; Not now, Back и Home — не согласие: возврат на Home, ничего не спрошено, следующий Connect покажет раскрытие снова. После «OK» в системном диалоге раскрытие больше не показывается; если пользователь отозвал VPN в настройках Android — показывается снова перед следующим диалогом.' },
  { n: '7', name: 'Объяснение уведомлений', rule: 'K45, OM10–OM13, OB4. О чём приложение уведомляет (одобрено 2026-12-04, B-0651): статус туннеля и уведомления K46 — объявления провайдеров, окончание подписки, обновления приложения; заголовок Notifications, строка «Connection status, announcements, subscription endings and app updates.», миниатюра — статус (Connected, трафик, Disconnect) и под ним свёрнутая группа уведомлений приложения из трёх строк. Спрашивается при первом Connected — когда уведомление появилось бы — экраном того же вида, что раскрытие VPN (q88). Continue — системный запрос Android 13+; Not now закрывает. После отказа — ещё раз один раз, при первом Connected следующей сессии, с выходом Don\'t ask again; дальше приложение само не спрашивает, остаётся строка Status notification в Settings › Connection, открывающая настройки уведомлений приложения в Android. На TV не спрашивается: шторки уведомлений нет. На Android до 13 разрешения нет — объяснения нет.' },
];

const firstRunLabels = {
  OM1: 'Add servers, ничего не добавлено — маскот в покое, как на пустой Home; тап по строке открывает K7 (Paste) или сканер F20; действие Skip',
  OM2: 'Add servers, Glitch VPN добавлен через K7 — блок с 19 серверами и галочкой над строками; действие Next',
  OM3: 'Home style — Button выбран (кольцо picked), List рядом; ← назад к Add servers; Next',
  OM4: 'Settings mode — Standard выбран; Done закрывает шаги и открывает Home',
  OM5: 'Запуск по ссылке импорта провайдера — после Done в K7 шаги начинаются с Home style, один из двух',
  OM6: 'Раскрытие VPN при первом Connect — свой экран, два факта строками: трафик через выбранный сервер, никакой телеметрии; Continue — системный диалог, Not now — назад на Home',
  OM9: 'Системный диалог Android после Continue — «Connection request», Cancel и OK; это экран системы, не приложения',
  OM10: 'Первое Connected — экран «Notifications» того же вида, что раскрытие: статус подключения, объявления, окончание подписки и обновления; миниатюра — статус и группа уведомлений приложения; Continue — запрос Android, Not now закрывает',
  OM11: 'Системный запрос Android 13+ после Continue — Allow и Don\'t allow',
  OM12: 'После отказа, первое Connected следующей сессии — тот же экран «Notifications», выход Don\'t ask again; больше приложение само не спросит',
  OM13: 'Settings › Connection — первой строкой Status notification: Off, ↗ открывает настройки уведомлений приложения в Android',
  OS1: 'Desktop, Add servers — в окне без rail, колонка 560; без камеры одна строка Paste link or config; действие Skip справа',
  OS2: 'Desktop, Home style — Button, List и Table, курсор над List (surface2); Back слева, Next справа',
  OS3: 'Desktop, Settings mode — Standard выбран; Done',
  OB1: 'Планшет, Add servers — колонка 480 по центру экрана, плотность касания',
  OB2: 'Планшет, Home style — List выбран; миниатюры телефона, как в Settings планшета (K43)',
  OB3: 'Планшет, раскрытие VPN — экран телефона в колонке 480',
  OB4: 'Планшет, первое Connected — экран «Notifications», экран телефона в колонке 480',
  TV128: 'TV, первый запуск — один шаг Add servers: экран связи K34 уже слушает; фокус на Other ways (TV18); ↑ — Skip на пустой Home',
  TV129: 'TV, раскрытие VPN при первом Connect — фокус на Continue; Back и Not now — назад на Home без согласия',
};

const firstRunFrame = (id) => ({ id, label: firstRunLabels[id], status: 'approved 2026-12-03 B-0611' });
// The notifications' rationale, redrawn for the notices B-0651 adds and approved again.
const rationaleStatus = { OM10: 'approved 2026-12-04 B-0651', OM12: 'approved 2026-12-04 B-0651', OB4: 'approved 2026-12-04 B-0651' };
const onboardingFrame = (id) => (rationaleStatus[id] ? { id, label: firstRunLabels[id], status: rationaleStatus[id] } : firstRunFrame(id));

XP.flows.O = {
  id: 'O',
  name: 'Первый запуск и разрешения',
  short: 'Короткие шаги первого запуска — серверы, стиль главной, режим настроек — и экраны перед системными запросами: раскрытие VPN перед первым Connect и объяснение уведомлений.',
  note: 'B-0611, одобрено 2026-12-03 (q85–q88): телефон, desktop, планшет и TV. Решения и отвергнутые варианты — в правилах K44 и K45; отвергнутые живьём — design/explorations/B-0611-first-run.html.',
  steps: onboardingSteps,
  rows: [
    { name: 'Первый запуск · телефон', size: '390 × 844', note: 'K44.', w: '390px', h: '844px', r: '24px', frames: ['OM1', 'OM2', 'OM3', 'OM4', 'OM5'].map(firstRunFrame) },
    { name: 'Раскрытие VPN · телефон', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM6', 'OM9'].map(firstRunFrame) },
    { name: 'Уведомления · телефон', size: '390 × 844', note: 'K45.', w: '390px', h: '844px', r: '24px', frames: ['OM10', 'OM11', 'OM12', 'OM13'].map(onboardingFrame) },
    { name: 'Первый запуск · desktop', size: '744 × 730', note: 'K44; без rail.', w: '744px', h: '730px', r: '16px', frames: ['OS1', 'OS2', 'OS3'].map(firstRunFrame) },
    { name: 'Первый запуск и разрешения · планшет', size: '1280 × 800', note: 'K44, K45, K36.', w: '1280px', h: '800px', r: '16px', frames: ['OB1', 'OB2', 'OB3', 'OB4'].map(onboardingFrame) },
    { name: 'Первый запуск и раскрытие VPN · Android TV', size: '960 × 540', note: 'K44, K45, K34.', w: '960px', h: '540px', r: '16px', frames: ['TV128', 'TV129'].map(firstRunFrame) },
  ],
};
