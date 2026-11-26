// F2 — fields: every type in every state, search compact, the config editor's formats and its height
// limit, and config on one line. The config rows are drawn by the app page's F2 replica, `Field` in
// cross-platform/system/F2-fields.jsx and F2-config-editor.jsx, so the card and the screens wrap, number, colour and fit a value one way. Every type is drawn at its real width
// (FIELD_WIDTH), in bands of three states, since seven columns of 400 do not fit the card.

const { cell, head, rowc, fieldBase, GridCard } = UIKIT.grid;

const fstates = ['default', 'hover', 'focused', 'filled', 'warning', 'error', 'disabled'];
// A ring carries a hue only for a warning or an error; focused is the fg ring inside the focus outline.
const ring = (st) => st === 'focused' ? 'inset 0 0 0 1px var(--fg)' : st === 'warning' ? 'inset 0 0 0 1px var(--warning-mark)' : st === 'error' ? 'inset 0 0 0 1px var(--danger)' : st === 'hover' ? 'inset 0 0 0 1px var(--fg)' : 'inset 0 0 0 1px var(--strong-muted)';
const fDefs = {
  'app-input': (st) => ({ text: st === 'filled' || st === 'warning' ? 'youtube.com' : st === 'error' ? 'google' : st === 'focused' ? 'netf' : 'Введите URL сайта', tc: st === 'filled' || st === 'focused' || st === 'warning' || st === 'error' ? 'var(--fg)' : 'var(--muted-fg)', caret: st === 'focused', help: st === 'error' ? 'Введите корректный домен' : st === 'warning' ? 'Уже в другом списке' : '', hc: st === 'error' ? 'var(--danger-fg)' : st === 'warning' ? 'var(--warning-fg)' : 'var(--muted-fg)' }),
  'search': (st) => st === 'warning' || st === 'error' ? null : ({ hd: 'inline', h: '40px', r: '8px', bg: st === 'hover' ? 'var(--surface3)' : 'var(--surface2)', lead: true, cut: true, text: st === 'filled' || st === 'focused' ? 'Amst' : 'Поиск по странам', tc: st === 'filled' || st === 'focused' ? 'var(--fg)' : 'var(--muted-fg)', caret: st === 'focused', trail: st === 'filled' || st === 'focused', trailI: 'close', _sh: st === 'focused' ? 'inset 0 0 0 1px var(--fg)' : 'none' }),
  'search · desktop · compact': (st) => { const d = fDefs['search'](st); return d && Object.assign(d, { h: '32px' }); },
  'rename': (st) => ({ text: st === 'error' ? '' : st === 'warning' ? 'Рабочий ноутб' : 'Pixel 8', tc: st === 'error' ? 'var(--muted-fg)' : 'var(--fg)', pr: '4px', actions: true, help: st === 'error' ? 'Имя не может быть пустым' : st === 'warning' ? '13/13 — лимит' : st === 'focused' ? '7/13' : '', hc: st === 'error' ? 'var(--danger-fg)' : st === 'warning' ? 'var(--warning-fg)' : 'var(--muted-fg)', caret: st === 'focused' }),
};
const codeDef = (st) => st === 'warning' ? null : ({ text: st === 'error' ? 'k7f3-92mx' : st === 'default' || st === 'hover' ? 'Введите код восстановления' : 'k7f3-92md', ff: "'JetBrains Mono',monospace", ls: '0.03em', tc: st === 'default' || st === 'hover' ? 'var(--muted-fg)' : 'var(--fg)', caret: st === 'focused', help: st === 'error' ? 'Неверный код' : '', hc: 'var(--danger)' });

const specimen = (d, st) => Object.assign({}, fieldBase, d, { sh: d._sh || ring(st), ol: st === 'focused' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, mh: '56px' });

// The config editor's specimens, made up: every key is FAKE padded to base64's 44, every id zeros.
const FAKE_KEY = 'FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=';
const FAKE_UUID = '00000000-0000-4000-8000-000000000000';
const EDITOR_INI = ['# AmneziaWG', '[Interface]', `PrivateKey = ${FAKE_KEY}`, 'Address = 10.8.0.2/32', 'Jc = 4', 'H1 = 1033759284', '', '[Peer]', 'Endpoint = 203.0.113.7:51820', 'AllowedIPs = 0.0.0.0/0, ::/0'].join('\n');
const EDITOR_YAML = ['proxies:', '  - name: glitch-ams', '    type: vless', '    server: 203.0.113.7', '    port: 443', '    tls: true # reality', 'rules:', '  - MATCH,glitch-ams'].join('\n');
const EDITOR_JSON = ['{', '  "outbounds": [', '    {', '      "protocol": "vless",', '      "address": "203.0.113.7",', '      "port": 443,', `      "id": "${FAKE_UUID}"`, '    }', '  ]', '}'].join('\n');
const EDITOR_LONG = ['proxies:', ...['ams', 'fra', 'waw', 'hel', 'sto', 'lon', 'par', 'mad'].flatMap((city, i) => [`  - name: glitch-${city}`, '    type: vless', `    server: 203.0.113.${10 + i}`, '    port: 443']), 'rules:', '  - MATCH,glitch-ams'].join('\n');
const EDITOR_LINK = 'https://spellbox.io/sub/8f3ac91e2b7dasdpja';
// The container the long specimen stands in, at its maximum height: the field fills it and scrolls.
const EDITOR_LIMIT_BOX = { height: 212, display: 'flex', flexDirection: 'column', width: '100%' };
const editorCell = (value, caption) => (st) => st === 'filled' && nodeCell(<Field type="config" editor state={st} value={value} />, caption);

// One line only for a value that fits the field whole: a DNS server's address, K19's placeholder and
// error.
const SHORT_VALUE = {
  default: {},
  hover: {},
  focused: { value: 'tls://1.1' },
  filled: { value: 'tls://1.1.1.1' },
  error: { value: 'tls//1.1.1.1', message: 'Not a DNS server address' },
  disabled: { value: 'tls://1.1.1.1' },
};

// The phone's rename stands in a sheet's row: 358 less the row's padding 12 on each side.
const RENAME_TOUCH_ROW = 334;

// The width each type is drawn at: «Ширина и перенос» — a URL or an address 400, a name and search 200;
// the code field fills the popup card's inside, 304, where it stands in for F15's cells.
const FIELD_WIDTH = { 'app-input': '400px', search: '200px', 'search · desktop · compact': '200px', rename: '200px', code: '304px' };

// A row's cell per state, or none where the row has no such state.
const nodeCell = (node, caption = '') => node && cell({ isNode: true, node, mh: '56px', hasCap: !!caption, cap: caption });
const specimenCell = (k, def) => (st) => { const d = def(st); return d && cell(Object.assign(specimen(d, st), { fw: FIELD_WIDTH[k] })); };
const rows = {
  ...Object.fromEntries(Object.keys(fDefs).map((k) => [k, specimenCell(k, fDefs[k])])),
  'code': specimenCell('code', codeDef),
  'config': (st) => nodeCell(<Field type="config" editor state={st} />),
  'config · INI': editorCell(EDITOR_INI, 'WireGuard / AmneziaWG'),
  'config · YAML': editorCell(EDITOR_YAML, 'mihomo'),
  'config · JSON': editorCell(EDITOR_JSON, 'xray'),
  'config · у предела': (st) => st === 'filled' && nodeCell(<div style={EDITOR_LIMIT_BOX}><Field type="config" editor state={st} value={EDITOR_LONG} /></div>, 'контейнер на максимуме — поле прокручивается'),
  'config · ссылка': editorCell(EDITOR_LINK, 'одна строка — без номеров и подсветки'),
  'config · одна строка · короткое значение': (st) => SHORT_VALUE[st] && nodeCell(<Field type="config" state={st} singleLine placeholder="1.1.1.1" {...SHORT_VALUE[st]} />),
  'rename · телефон': (st) => st !== 'hover' && nodeCell(<div style={{ width: RENAME_TOUCH_ROW }}><Field type="rename" touch state={st} /></div>, 'строка шторки 334 · × и ✓ — icon-btn 32, зона 48'),
};

// Three states of 400 to a band; a row with no state in a band is left out of it.
const BAND = 3;
const grids = [];
for (let from = 0; from < fstates.length; from += BAND) {
  const band = fstates.slice(from, from + BAND);
  const cells = [head(''), ...band.map(head)];
  Object.keys(rows).filter((k) => band.some((st) => rows[k](st))).forEach((k) => { cells.push(rowc(k)); band.forEach((st) => cells.push(rows[k](st) || cell({ mh: '56px' }))); });
  grids.push({ cols: `88px repeat(${band.length},400px)`, cells });
}

const fields = { w: '1384px', grids, rcols: 'repeat(4,1fr)', rules: [
  { t: 'Типы', items: ['app-input — однострочное значение: сайт для списков, имя группы. Enter или «+» добавляет.', 'search — фильтр серверов, фильтрует на лету, «×» очищает. Заливка surface2 без кольца (hover — surface3, в фокусе — кольцо fg и кольцо фокуса), радиус 8. Телефон — 40; десктоп — 32; compact — 32 и на телефоне, в тулбаре, где все контролы строки одной высоты.', 'rename — имя устройства, сервера, провайдера: ✓ сохраняет, × или Esc отменяет, blur сохраняет; Done клавиатуры сохраняет, «назад» отменяет.', 'rename · телефон — × и ✓ выходят из поля: F1 icon-btn 32 с глифом 16 и зоной касания 48 — × ghost, ✓ на подложке accent-bg-green в accent-green — через 16 друг от друга и от поля, так что зоны сходятся и не накрывают поле. Поле — на остаток строки; в строке списка rename занимает всю строку: ⋮, пинг и шеврон уходят, флаг сервера остаётся (K10, K11) — поле 238 из 334, у сервера 210. Строка 56 вмещает зону 48; с клавиатурой шторка прокручивает строку над ней.', 'code — код восстановления 2FA: одно поле, не ячейки. Коды авторизации (16 цифр) и 2FA (6 цифр) по ячейке на цифру — отдельный тип, F15.', 'config — вставка конфига или ссылки подписки (приложение, add-config-stepper): многострочное, растёт строками по 20px, сколько нужно значению, и не схлопывается по высоте. В степпере это редактор конфига (K7): номера строк, подсветка и прокрутка по вертикали у предела контейнера — см. «Редактор конфига». Перенос — после / . : , и пробела; «://» не рвётся, кусок через дефис до 20 знаков тоже, IP-адрес (v4 и v6) и CIDR — тоже: «10.8.0.2/32» переносится только после /. Прочитанное значение — обычная обводка strong-muted; ссылка по http — предупреждение «insecure http link», Add остаётся доступной; нечитаемая ссылка — ошибка «This link could not be read». config · одна строка — только для короткого значения, которое целиком влезает в ширину поля во всех шести локалях, например адрес DNS «tls://1.1.1.1»; многоточия у него не бывает (см. «Ширина и перенос»).'] },
  { t: 'Состояния', items: ['default — обводка strong-muted 1px, плейсхолдер muted-fg.', 'Цвет у обводки — только у warning и error. Цветная обводка фокуса или проверенного значения слишком громкая и не читается при нарушениях цветового зрения.', 'hover — обводка fg. focused — обводка fg 1px + кольцо фокуса 2px focus (strong-muted), отступ 2: двойное нейтральное кольцо с зазором — его не спутать с hover (одна обводка fg) и с тоном warning или error.', 'filled — обводка strong-muted у всех типов, и у проверенного значения config и code тоже; текста под полем нет.', 'warning — обводка accent-yellow, текст под полем warning-fg: http-ссылка в config, лимит символов в rename, сайт, который уже в другом списке, в app-input («Уже в другом списке»). Предупреждение, не запрет — действие остаётся доступным.', 'error — обводка danger, текст ошибки под полем danger, исчезает при вводе.', 'disabled — 0.4, ввод запрещён.'] },
  { t: 'Ширина и перенос', items: ['Поле никогда не прокручивается вбок и никогда не режет значение. Многострочное поле растёт; прокручиваться — только по вертикали — может один редактор конфига (K7), и только когда его контейнер (шторка, дровер, диалог) дошёл до максимальной высоты. URL, ссылка, адрес DNS, правило, ключ — всё, что пользователь вводит или должен проверить глазами, видно целиком: такое поле многострочное и растёт строками по 20. Перенос — на границе токена (/ . : , пробел), не посреди слова.', 'IP-адрес — один токен: IPv4, IPv6 и CIDR («10.8.0.2/32», «2606:4700::1111/128») не рвутся, перенос — только после /. Домен рвётся после точки, даже с цифрами вокруг неё.', 'Токен длиннее строки — например ключ в 44 знака — переносится по знаку, а не обрезается.', 'Многоточие — только у search и у имени в строке списка; поле ввода значения его не получает.', 'Ширина текста не меньше — по тому, что поле держит, а не по типу: URL, адрес, правило, сайт в app-input — 400 на десктопе, вся колонка на телефоне (334); code — карточка попапа изнутри, 304 (F15); имя (rename, имя группы в app-input) — 200; search — 200. Не помещается — поле встаёт на свою строку, а кнопки и селекты уходят под него, а не сжимают его.', 'Рядом с полем в строке — не больше одной icon-btn 32. Остальное — на строку ниже или в шапку экрана.', 'Одна строка (config · одна строка) — только для значения, которое целиком влезает в ширину поля во всех шести локалях.', 'У каждого поля, значение которого проверяется, есть своя строка сообщения; поле без места для ошибки не рисуется.', 'Плейсхолдер укладывается в ширину поля по кириллице. Исключение — плейсхолдер, который сам адрес: встроенный адрес geo-файла в K17, когда свой не задан, стоит в пустом поле config muted-fg тем же code 14/20 и переносится по токенам, как значение, — поле растёт строками по 20 и ничего не режет.'] },
  { t: 'Ввод', items: ['Одно поле — один стиль: плейсхолдер и значение одним кеглем. app-input, search, rename — body 14/20, Fira Sans; code и config — code 14/20, JetBrains Mono, плейсхолдер тоже.', 'Статус не пишется внутри поля: ни бейджа, ни метки, ни иконки статуса. Тон несёт обводка, слова — строка под полем.', 'Строка под полем зарезервирована всегда — зазор 4 и одна строка body-s 12/16, Fira Sans 400; пустая, когда сказать нечего, поэтому появившееся сообщение ничего ниже не сдвигает. Так у app-input, rename, code, config и у поля кода F15; у search строки нет.', 'Сообщение — одна строка body-s 12/16. Бюджет считается по ширине самого поля, а не контейнера: Fira Sans 12, кириллица 6.087 px на знак (латиница 5.269), вниз до кратного 4; например поле 328 — 52 символа, 358 — 56, 504 — 80. Локализованные сообщения пишутся под бюджет; ошибка не обрезается.', 'Высота 32 (search: телефон 40, десктоп и compact 32), радиус 8 у всех, search тоже, иконки 16; ✓ и × в rename — кнопки 24 с иконкой 12; × очистки в search — иконка 12 в зоне 24. config — padding 6 12: одна строка 32, каждая следующая +20 — 52, 72 и дальше, сколько нужно значению.', 'Ошибку показываем после blur или отправки, не на каждый символ.', 'Лимит символов — счётчик справа внизу с 80% лимита; на лимите — warning: обводка accent-yellow, счётчик warning-fg, ввод не принимается.', 'Коды 16 и 6 цифр — не F2: поле кода F15.'] },
  { t: 'Редактор конфига', items: ['Поле config в add-config-stepper (K7). Растёт с содержимым, пока контейнер — шторка на телефоне, дровер или диалог на десктопе — не дойдёт до максимальной высоты; дальше прокручивается внутри, только по вертикали, с тонким бегунком: 4 в ширину, divider, радиус full, 4 от кольца. По высоте не схлопывается и не раскрывается под курсором. Ниже трёх строк не сжимается — тогда прокручивается тело контейнера. С клавиатурой на телефоне шторка ниже, и поле упирается раньше.', 'Номера строк — когда в значении больше одной строки: колонка слева, code-s muted-fg, вправо, шириной в самый длинный номер, через 12 от текста. Строка, перенесённая по ширине, нового номера не получает: продолжение стоит под текстом, а не под колонкой. Одна ссылка — без колонки.', 'Подсветка — WireGuard / AmneziaWG INI, mihomo YAML, xray JSON. Ссылка и незнакомый текст не подсвечиваются. Цвет вида — переменная --syntax-*, объявлена по [data-theme] рядом с токенами, как --on-danger: производная от токенов, не новый токен.', 'Тёмная: секции ([Interface], [Peer]; в YAML ключ верхнего уровня без значения — proxies:, rules:) — accent-blue; ключи — fg; = : , и скобки — muted-fg; строки и значения — accent-green; числа, true / false / null — accent-yellow; комментарии — muted-fg. Курсива нет: у JetBrains Mono на страницах только прямое начертание.', 'Светлые: ни один accent не даёт 4.5:1 на bg (Light Neutral: accent-blue 3.0, accent-green 2.7, accent-yellow 1.8), поэтому подсветка — тёмными оттенками тех же цветов: секции rgb(0,105,165), строки rgb(22,121,48), числа rgb(150,90,0) — каждый выше 5:1 на всех светлых bg и surface; ключи — fg, пунктуация и комментарии — muted-fg (5.3:1).', 'Выше 2000 строк или 64 КБ подсветки нет: значение целиком простым текстом, без сообщения об этом. Номера строк остаются.', 'Сворачивание — только у подсвеченных JSON и YAML; INI и простой текст не сворачиваются. Строка, которая открывает объект или массив (в JSON — { или [, чья закрывающая скобка ниже; в YAML — ключ, под которым с отступом блок или список, и элемент списка, под которым с отступом его поля: «- name: spellbox-ams» над «type:», «server:»), получает в колонке номеров шеврон 12 muted-fg через 4 от номера: keyboard_arrow_down — раскрыто, arrow_forward_ios — свёрнуто. У остальных строк место шеврона пустое, номера стоят ровно. Свёрнутая строка кончается muted «…», в JSON — и закрывающей скобкой на той же строке («"outbounds": [ … ]»); скрытых строк нет, и номера их пропускают: следующая видимая строка — со своим настоящим номером.'] } ] };

UIKIT.cards.F2 = () => <GridCard {...fields} />;
