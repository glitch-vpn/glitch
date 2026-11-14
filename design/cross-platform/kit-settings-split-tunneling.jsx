// Cross-platform app — K18, split tunneling: the rule type, an app's row, and the body of the drawer
// and the sheet.

// ── K18: split tunneling ──

// «Rule type»: which list the picked apps join, direct or proxy (never reject — VpnService cannot).
function RuleTypeRow({ selected = 'direct' }) {
  return (
    <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 12 }}>
      <span style={{ ...SET_LABEL, flex: 1 }}>Rule type</span>
      <OutboundSelector options={APP_OUTBOUNDS} selected={selected} />
    </div>
  );
}

// routing-select-app's row, a list row: 56 on the phone and 48 on the desktop (LIST_ROW_TALL), padding
// 0 12, radius 8, no fill or ring at rest — hover surface2, pressed surface3: the app's icon, 32 (AppIcon),
// the name in row-title over the exe or package in code-s muted-fg, the F3 checkbox. Rows stand 8 apart on
// the phone and with no gap on the desktop. `conflict` names the opposite list that already holds the
// app: the row grows by one body-s line in warning-fg, «In Through VPN, moves here»; checking it moves
// the app. `path` is a running process's (Windows): the whole path in place of the exe, on one line, cut
// at its start so the exe and its folder stay in view. With neither `id` nor `path` the row is a name the
// group holds that the open list has no row for — the name alone, one line (LIST_ROW).
function AppRow({ name, id, path, checked = false, conflict = null, state = 'default' }) {
  const detail = id || path;
  return (
    <div
      style={{
        boxSizing: 'border-box',
        padding: conflict ? '0 12px 8px' : '0 12px',
        borderRadius: 8,
        display: 'flex',
        flexDirection: 'column',
        minWidth: 0,
        flexShrink: 0,
        background: APP_ROW_TINT[state] || 'transparent',
      }}
    >
      <div style={{ height: detail ? LIST_ROW_TALL : LIST_ROW, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <AppIcon name={name} size={32} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
          <span style={{ ...SET_LABEL, ...ONE_LINE }}>{name}</span>
          {id && <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...ONE_LINE }}>{id}</span>}
          {path && (
            <span style={PATH_LINE} title={path}>
              <bdi dir="ltr">{path}</bdi>
            </span>
          )}
        </div>
        <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <Checkbox on={checked} />
        </span>
      </div>
      {conflict && <span style={{ ...SET_WARNING, ...ONE_LINE }}>{movesHere(conflict)}</span>}
    </div>
  );
}

const APP_ROW_TINT = { hover: 'var(--surface2)', pressed: 'var(--surface3)' };

// A path is cut at its start, not its end: the right-to-left box puts the ellipsis at the left, and the
// isolated left-to-right run keeps the path's own order.
const PATH_LINE = { ...T.codeS, color: 'var(--muted-fg)', ...ONE_LINE, direction: 'rtl', textAlign: 'left' };

// The search's offer of what was typed as a process (Windows), the last row of the list: a list row of one
// line (LIST_ROW), padding 0 12, radius 8, no fill at rest — hover surface2, pressed surface3; add 16 in
// the icon's 32 column, so the label lines up with the names, and «Use curl.exe» in row-title; no
// checkbox — it adds the name, which then stands first in the list, checked. DRAFT string.
function TypedProcessRow({ name, state = 'default' }) {
  return (
    <div
      style={{
        boxSizing: 'border-box',
        height: LIST_ROW,
        padding: '0 12px',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        gap: 12,
        minWidth: 0,
        flexShrink: 0,
        background: APP_ROW_TINT[state] || 'transparent',
      }}
    >
      <span style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="add" size={16} />
      </span>
      <span style={{ ...SET_LABEL, ...ONE_LINE, flex: 1 }}>{`Use ${name}`}</span>
    </div>
  );
}

// Where the Windows picker's rows come from: the installed apps, or what runs now. DRAFT strings.
const PROCESS_SOURCES = [
  { id: 'installed', label: 'Installed' },
  { id: 'running', label: 'Running' },
];

// The search's line on Windows: the F2 search across the rest, at least 200, and the K14 segmented
// «Installed | Running» raised to the line's 32, as the rules toolbar raises «Table | Text».
function ProcessSearchLine({ search, source }) {
  return (
    <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" value={search} state={search ? 'filled' : 'default'} style={{ flex: 1, minWidth: 200 }} />
      <Segmented options={PROCESS_SOURCES} selected={source} height="var(--control)" style={{ alignSelf: 'center' }} />
    </div>
  );
}

// The phone's search block: the F2 search across the full width, and under it, left-aligned with the
// field's edge, the F3 checkbox «Hide system apps» at the control's height (gap 12, as between the body's
// other children), on by default and not remembered. On, the list holds the apps a person can launch;
// off, every package.
function HideSystemAppsLine({ search, hideSystem = true }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <Field type="search" placeholder="Search" value={search} state={search ? 'filled' : 'default'} style={{ minWidth: 0 }} />
      <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: 8 }}>
        <Checkbox on={hideSystem} />
        <span style={{ ...T.rowTitle, color: 'var(--fg)', whiteSpace: 'nowrap' }}>Hide system apps</span>
      </div>
    </div>
  );
}

const WINDOWS_APPS = [
  { name: 'Google Chrome', id: 'chrome.exe', checked: true },
  { name: 'Telegram', id: 'telegram.exe' },
  { name: 'Steam', id: 'steam.exe' },
  { name: 'Discord', id: 'discord.exe' },
];

// What runs on Windows now, each executable once, by name: the name Windows gives the exe (its file
// description), or with none the exe's own; the path whole. A portable tool has no installed entry.
const WINDOWS_RUNNING = [
  { name: 'curl.exe', path: 'D:\\Tools\\curl\\bin\\curl.exe' },
  { name: 'Discord', path: 'C:\\Users\\Alex\\AppData\\Local\\Discord\\app-1.0.9187\\Discord.exe' },
  { name: 'Google Chrome', path: 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe', checked: true },
  { name: 'syncthing.exe', path: 'D:\\PortableApps\\Syncthing\\syncthing.exe' },
  { name: 'Telegram', path: 'C:\\Users\\Alex\\AppData\\Roaming\\Telegram Desktop\\Telegram.exe' },
];

// A name the group holds that no installed app has: typed, or picked by Browse….
const HELD_PROCESS = { name: 'curl.exe', checked: true };

const ANDROID_APPS = [
  { name: 'Google Chrome', id: 'com.android.chrome', checked: true },
  { name: 'Telegram', id: 'org.telegram.messenger' },
  { name: 'Weather Tracker', id: 'com.weather.tracker' },
  { name: 'YouTube', id: 'com.google.android.youtube' },
];

// The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android:
// «Choose apps»): the rule type, the list's label, the search («Search»), the rows; gap 12, rows gap 8.
// `ruleType` null: the App step of Standard's «Add rule» — the search and the rows alone; the wizard's
// action picks the list. On Windows the search shares its line with «Installed | Running» (`source`), and
// `offer` is the typed name the list ends with, «Use curl.exe» (`offerState` its row's state). Android lists
// installed apps alone: no sources and no offer, and the search stands over «Hide system apps» (`hideSystem`).
function SplitTunnelingBody({ platform = 'windows', ruleType = 'direct', apps, search, source = 'installed', offer, offerState, hideSystem = true }) {
  const windows = platform === 'windows';
  const rows = apps || (windows ? (source === 'running' ? WINDOWS_RUNNING : WINDOWS_APPS) : ANDROID_APPS);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {ruleType && <RuleTypeRow selected={ruleType} />}
      {ruleType && <span style={SET_LABEL}>{windows ? 'Choose processes' : 'Choose apps'}</span>}
      {windows ? (
        <ProcessSearchLine search={search} source={source} />
      ) : (
        <HideSystemAppsLine search={search} hideSystem={hideSystem} />
      )}
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
        {rows.map((app) => (
          <AppRow key={app.path || app.id || app.name} {...app} />
        ))}
        {windows && offer && <TypedProcessRow name={offer} state={offerState} />}
      </div>
    </div>
  );
}

// The drawer's footer on Windows: «Browse…» opens the system's open-file dialog for programs (.exe), and
// the file's exe name joins the list as a typed one does. The phone sheet has none.
function SplitTunnelingFooter({ state = 'calm' }) {
  return (
    <div style={{ width: '100%', display: 'flex', justifyContent: 'center' }}>
      <BtnLink label="Browse…" state={state} />
    </div>
  );
}

XP.specs.K18 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="rule type — direct / proxy">
        {stageFor(PHONE_COLUMN + 24, (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <RuleTypeRow selected="direct" />
            <RuleTypeRow selected="proxy" />
          </div>
        ), 12, undefined)}
      </Specimen>
      <Specimen caption="app row · desktop — снят / отмечен / hover / уже в Bypass VPN (тип правила proxy)">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column' }}>
            <AppRow name="Telegram" id="telegram.exe" />
            <AppRow name="Google Chrome" id="chrome.exe" checked />
            <AppRow name="Steam" id="steam.exe" state="hover" />
            <AppRow name="Discord" id="discord.exe" conflict="direct" />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows — запущенный процесс (путь режется с начала) / имя, которое держит группа / «Use curl.exe» и hover / Browse… и hover">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column' }}>
            <AppRow {...WINDOWS_RUNNING[4]} />
            <AppRow {...WINDOWS_RUNNING[1]} />
            <AppRow {...HELD_PROCESS} />
            <TypedProcessRow name="curl.exe" />
            <TypedProcessRow name="curl.exe" state="hover" />
            <div style={{ display: 'flex', gap: 24, padding: '12px 12px 0' }}>
              <BtnLink label="Browse…" />
              <BtnLink label="Browse…" state="hover" />
            </div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="тело дровера F12 · Windows 504 — Choose processes, Installed, первым имя, которое держит группа; футер «Browse…»">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody apps={[HELD_PROCESS, ...WINDOWS_APPS]} />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows · Running — что запущено сейчас">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody source="running" />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="Windows · набрано curl.exe, установленного нет — «Use curl.exe»">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody search="curl.exe" apps={[]} offer="curl.exe" />
            <SplitTunnelingFooter />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="тело шторки F6 · Android 358 — Choose apps, без футера">
        <Stage width={PHONE_COLUMN + 24} padding={12} style={SET_SURFACE}>
          <SplitTunnelingBody platform="android" />
        </Stage>
      </Specimen>
      <Specimen caption="телефон · уже в Bypass VPN — тип proxy">
        <Stage width={PHONE_COLUMN + 24} padding={12} style={SET_SURFACE}>
          <SplitTunnelingBody
            platform="android"
            ruleType="proxy"
            apps={[ANDROID_APPS[0], { ...ANDROID_APPS[1], conflict: 'direct' }, ANDROID_APPS[2]]}
          />
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Состав',
          items: [
            'Заголовок контейнера — «Split tunneling». Тип правила — direct / proxy (сегменты K16, direct — accent-blue); reject не предлагается: VpnService его не выражает.',
            'Подпись списка: «Choose processes» на Windows, «Choose apps» на Android. Поиск — F2 search «Search».',
            '«Hide system apps» (Android) — чекбокс F3 отдельной строкой под поиском на высоте контрола; по умолчанию включён, не запоминается: включён — список приложений, которые человек может запустить, выключен — все пакеты.',
            'Desktop — дровер F12 в DRAWER_BOX, тело 504; футер — ссылка F1 «Browse…» по центру (выбрать exe с диска). Телефон — шторка F6, без футера. В шаге App мастера «Add rule» (Standard) — только поиск и строки: список выбирает действие мастера; на Windows там же «Installed | Running» и строка «Use …», а «Browse…» стоит первой строкой футера мастера, через 12 над его сегментами.',
          ],
        },
        {
          t: 'Строка приложения',
          items: [
            'Строка списка: 56 на телефоне через 8, 48 в дровере без зазора; padding 0 12, радиус 8; ни заливки, ни кольца в покое — hover surface2, pressed surface3. Иконка приложения 32 (AppIcon: своя иконка по кругу, без неё — заглушка с grid_view), имя row-title, exe или пакет code-s muted-fg, чекбокс F3 в слоте 32.',
            'Сайт или приложение живёт в одном списке. Приложение из противоположного списка — строка растёт на одну строку body-s warning-fg «In Through VPN, moves here» (или «In Bypass VPN, moves here»); отметить его — перенести. В шаге Site то же предупреждение стоит в строке сообщения поля F2.',
          ],
        },
        {
          t: 'Логика конфликта',
          items: [
            'Предупреждение бывает только для противоположного списка: при direct приложение, уже идущее direct, просто отмечено. Поэтому пример — список с типом proxy.',
            'Figma рисует в конфликтной строке галочку цвета fg — в F3 такого состояния нет; здесь чекбокс снят, пока пользователь его не отметит.',
          ],
        },
        {
          t: 'Windows: не только установленные',
          items: [
            'Процесс выбирается тремя путями: из списка, набранным именем или файлом. На строке поиска — сегменты K14 «Installed | Running» (черновик), поднятые до 32 строки, как «Table | Text» у правил; поиск — остаток ширины, не уже 200. Installed — установленные приложения (имя и exe). Running — что запущено сейчас: каждый исполняемый файл один раз, по имени; процесс, чей путь Windows приложению не отдаёт, не показан; список читается заново, когда открывают вкладку.',
            'Строка запущенного процесса — та же строка приложения: иконка exe, если Windows её даёт, иначе заглушка AppIcon; имя — описание файла, которое даёт Windows, без него — имя exe; второй строкой полный путь code-s muted-fg в одну строку, длинный режется с начала «…», так что exe и его папка видны, весь путь — в подсказке. Правило берёт имя exe (process:curl.exe), не путь.',
            'Набранное имя: поиск предлагает набранное как процесс, когда в открытом списке нет для него строки — без совпадений любое имя файла («curl» предлагается как curl.exe), рядом с совпадениями только имя на .exe, которого нет ни у одной строки. Строка «Use curl.exe» (черновик) — последняя в списке: строка списка в одну строку (40 на desktop), add 16 в колонке иконки 32, подпись row-title, без чекбокса; hover surface2, pressed surface3. Нажатие очищает поиск, и имя встаёт первым, отмеченным.',
            '«Browse…» открывает системный диалог открытия файла с фильтром по программам (.exe); имя выбранного exe встаёт в список так же — первым, отмеченным. Путь не хранится. Сам диалог — системный, его не рисуем.',
            'Имя, которое группа держит, а в открытом списке строки для него нет, стоит первым, отмеченным, на обеих вкладках: заглушка и одно имя, строка в одну строку. Снять отметку — убрать правило.',
            'Телефон — без изменений: Android отдаёт только установленные приложения, имя пакета не набирается и из файла не выбирается — ни сегментов, ни «Use …», ни «Browse…».',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  RuleTypeRow,
  AppRow,
  TypedProcessRow,
  PROCESS_SOURCES,
  ProcessSearchLine,
  HideSystemAppsLine,
  WINDOWS_APPS,
  WINDOWS_RUNNING,
  HELD_PROCESS,
  ANDROID_APPS,
  SplitTunnelingBody,
  SplitTunnelingFooter,
});
