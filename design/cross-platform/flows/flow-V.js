// Area: settings | Cross-platform app — flow V, app updates («Обновления приложения», B-0149): the step rules, the frame
// labels and the rows of frames the page draws for it. The page's renderVals() reads it from XP.flows; the strings are
// the page's documentation, in Russian.

const updateSteps = [
  { n: '1', name: 'Окно «новая версия»', rule: 'K47, VM1, VM2, VS1, VB1, TV140. Ежедневная проверка (release.json выпуска, не чаще раза в сутки, решение человека 2026-12-03) нашла версию новее — окно показывается один раз на версию, когда приложение на экране; пункт центра K46 создаётся прочитанным и держит Update. Диалог F13, вид «новость со ссылкой наружу»: заголовок — версия, Installed, заметки выпуска на языке приложения, строка куда ведёт Update; Later и Update — обе F1 secondary. Установка из Play — Update открывает страницу в Play и узнаёт только о версии, которую Play уже раздаёт; установщик Windows — страницу выпуска на GitHub; сборка GitHub на Android скачивает выпуск сама (шаг 7).' },
  { n: '2', name: 'Исправление безопасности', rule: 'K47, VM3, VS2, TV142. Тон warning F13: shield_lock в warning-mark на accent-bg-yellow и первым под заголовком предупреждение F5 «This version fixes a security issue.», как жёлтая подложка с кольцом у пункта K46. Кнопка та же — secondary, без primary (B-0654). Один показ, как у обычной версии; дальше держат пункт K46 с жёлтой подложкой, звук канала в шторке и строка About в warning-fg.' },
  { n: '3', name: 'Строка About', rule: 'K47, VM4–VM9, VS3, VS4, VB2, TV143. Первый блок About: «App updates», состояние второй строкой, справа Check now. Up to date; Checking… — кнопка disabled; новее — «1.4.0 is available», окно открывается сразу (VM6), после Later кнопка What\'s new открывает его снова (VM7); исправление — строка в warning-fg (VS4); отказ — «Couldn\'t reach GitHub» в danger-fg (VM8); проверка выключена — «Automatic checks off» (VM9). На TV — строка «Check for updates», OK проверяет, со › когда нашлась новее.' },
  { n: '4', name: 'Переключатель', rule: 'K47, K46. Один: Settings › Notifications › App updates (K46: UM9, US9, TV131), вкл. по умолчанию; решает и проверку, и уведомление. В About своего переключателя нет; выключен — строка About говорит об этом (VM9), Check now работает всегда.' },
  { n: '5', name: 'Заметки: крайние случаи', rule: 'K47, VM10–VM12. Пустые — окно без абзацев (VM10). Бюджет 400 знаков на язык: диалог растёт по содержимому без прокрутки; у бюджета немецкий — окно около 500 из 800 доступных на телефоне (VM11); длиннее — приложение режет по слову с «…». Нет языка приложения — английские, без пометки (VM12, русское приложение).' },
  { n: '6', name: 'TV', rule: 'K47, TV140, TV142, TV143. Экран своего уровня над Home, как раскрытие K45: Back — Later, D-pad на Update. Из Play — Play есть на Android TV.' },
  { n: '7', name: 'Сборка GitHub обновляется сама', rule: 'K47, VM1, VM13–VM19, TV141, TV144–TV147. Решение человека 2026-12-04 (q104): на любом Android сборка GitHub по Update скачивает APK выпуска, сверяет SHA-256 из release.json и отдаёт системному установщику; Play-сборка открывает Play (VM2). Окно остаётся на месте, меняется только строка над кнопками: «Downloads 31 MB, then Android asks to install it.» (VM1) → полоса K17 с мегабайтами, Later становится Cancel, Update disabled (VM15) → скачано и сверено: установщик Android поверх окна, у окна Install, чтобы открыть его снова, и при подключении — «The VPN pauses during the install and reconnects by itself.» (VM16): VPN был включён — после установки приложение подключается снова само (q105). В первый раз, до загрузки, окно становится шагом «Allow installs from Glitch VPN» с Open settings (VM13), который открывает страницу Android Install unknown apps для приложения (VM14); вернулись с разрешением — загрузка идёт сама. Сбои — строка в danger-fg: нет сети и битый файл — Try again (VM17, VM18); Android отказал (другой ключ) — Open release (VM19). На TV тот же путь экраном (TV141, TV146), шаг разрешения с путём в настройках на случай, если страница не откроется (TV144), панель Unknown sources Android TV (TV145), отказ — QR выпуска для телефона (TV147).' },
];

const updateLabels = {
  VM1: 'Окно над Home — сборка GitHub: Update скачивает 31 MB, затем установщик Android',
  VM2: 'Окно над Home — установка из Play: Update открывает Play',
  VM3: 'Исправление безопасности — тон warning и предупреждение F5',
  VM4: 'About — App updates первой строкой: Up to date',
  VM5: 'About — Checking…, Check now disabled',
  VM6: 'About — Check now нашёл 1.4.0: окно сразу поверх',
  VM7: 'About — после Later: 1.4.0 is available, What\'s new',
  VM8: 'About — Couldn\'t reach GitHub, Check now повторяет',
  VM9: 'About — проверка выключена в Notifications: Automatic checks off',
  VM10: 'Заметок нет — окно без абзацев',
  VM11: 'Заметки у бюджета 400 — немецкий, пять абзацев',
  VM12: 'Нет заметок на языке приложения — русское окно, английские заметки',
  VS1: 'Desktop — окно над главной, установщик Windows',
  VS2: 'Desktop — исправление безопасности',
  VS3: 'Desktop — About, App updates первой строкой: Up to date',
  VS4: 'Desktop — About, 1.4.1 fixes a security issue',
  VB1: 'Планшет — окно 358 по центру над Home, из Play',
  VB2: 'Планшет — Settings › About, 1.4.0 is available',
  TV140: 'TV — экран окна, из Play, D-pad на Update',
  TV141: 'TV — сборка GitHub: Update скачивает, затем установщик Android',
  TV142: 'TV — исправление безопасности',
  TV143: 'TV — About, Check for updates первой строкой, нашлась 1.4.0',
  VM13: 'Первое обновление — шаг окна: разрешить установку из Glitch VPN, Open settings',
  VM14: 'Android — Install unknown apps для Glitch VPN, Allow from this source включён',
  VM15: 'Загрузка — полоса K17 12 / 31 MB, Cancel, Update disabled',
  VM16: 'Скачано и сверено — установщик Android поверх окна; у окна Install, VPN прервётся и подключится сам',
  VM17: 'Сбой — нет соединения, Try again',
  VM18: 'Сбой — файл повреждён, удалён, Try again',
  VM19: 'Сбой — Android не установил, Open release',
  TV144: 'TV — разрешить установку: шаги и путь в настройках, D-pad на Open settings',
  TV145: 'TV — панель Android TV Unknown sources, Glitch VPN включён',
  TV146: 'TV — загрузка, D-pad на Cancel',
  TV147: 'TV — Android не установил: QR выпуска для телефона, Close',
};


const updateFrame = (id) => ({ id, label: updateLabels[id], status: 'approved 2026-12-04 B-0149' });

XP.flows.V = {
  id: 'V',
  name: 'Обновления приложения',
  short: 'Окно «новая версия» после ежедневной проверки и его вариант для исправления безопасности, строка About с Check now, один переключатель в Notifications, крайние случаи заметок, самообновление сборки GitHub — телефон, desktop, планшет и TV.',
  note: 'B-0149: одобрено 2026-12-04 (q104, самообновление — q105). Решения и отвергнутое — в правилах K47; вид «новость со ссылкой наружу» добавлен в F13 UI-kit. Живьём — design/explorations/B-0149-app-update.html.',
  steps: updateSteps,
  rows: [
    { name: 'Окно · телефон', size: '390 × 844', note: 'K47.', w: '390px', h: '844px', r: '24px', frames: ['VM1', 'VM2', 'VM3'].map(updateFrame) },
    { name: 'Самообновление · телефон', size: '390 × 844', note: 'K47, сборка GitHub.', w: '390px', h: '844px', r: '24px', frames: ['VM13', 'VM14', 'VM15', 'VM16', 'VM17', 'VM18', 'VM19'].map(updateFrame) },
    { name: 'About · телефон', size: '390 × 844', note: 'K47, K20.', w: '390px', h: '844px', r: '24px', frames: ['VM4', 'VM5', 'VM6', 'VM7', 'VM8', 'VM9'].map(updateFrame) },
    { name: 'Заметки · телефон', size: '390 × 844', note: 'K47.', w: '390px', h: '844px', r: '24px', frames: ['VM10', 'VM11', 'VM12'].map(updateFrame) },
    { name: 'Desktop · simple', size: '744 × 730', note: 'K47, K20.', w: '744px', h: '730px', r: '16px', frames: ['VS1', 'VS2', 'VS3', 'VS4'].map(updateFrame) },
    { name: 'Планшет', size: '1280 × 800', note: 'K47, K36.', w: '1280px', h: '800px', r: '16px', frames: ['VB1', 'VB2'].map(updateFrame) },
    { name: 'Android TV', size: '960 × 540', note: 'K47, K32, K35.', w: '960px', h: '540px', r: '16px', frames: ['TV140', 'TV141', 'TV142', 'TV143'].map(updateFrame) },
    { name: 'Самообновление · Android TV', size: '960 × 540', note: 'K47, K32, сборка GitHub.', w: '960px', h: '540px', r: '16px', frames: ['TV144', 'TV145', 'TV146', 'TV147'].map(updateFrame) },
  ],
};
