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
// 0 12, radius 8, no fill or ring at rest — hover surface2, pressed surface3: a 32 disc for the app's icon,
// the name in row-title over the exe or package in code-s muted-fg, the F3 checkbox. Rows stand 8 apart on
// the phone and with no gap on the desktop. `conflict` names the opposite list that already holds the
// app: the row grows by one body-s line in accent-yellow, «In Through VPN, moves here»; checking it moves
// the app.
function AppRow({ name, id, checked = false, conflict = null, state = 'default' }) {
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
      <div style={{ height: LIST_ROW_TALL, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ width: 32, height: 32, borderRadius: 999, background: 'var(--surface3)', boxShadow: ring('var(--border)'), flexShrink: 0 }} />
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
          <span style={{ ...SET_LABEL, ...ONE_LINE }}>{name}</span>
          <span style={{ ...T.codeS, color: 'var(--muted-fg)', ...ONE_LINE }}>{id}</span>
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

const WINDOWS_APPS = [
  { name: 'Google Chrome', id: 'chrome.exe', checked: true },
  { name: 'Telegram', id: 'telegram.exe' },
  { name: 'Steam', id: 'steam.exe' },
  { name: 'Discord', id: 'discord.exe' },
];

const ANDROID_APPS = [
  { name: 'Google Chrome', id: 'com.android.chrome', checked: true },
  { name: 'Telegram', id: 'org.telegram.messenger' },
  { name: 'Weather Tracker', id: 'com.weather.tracker' },
  { name: 'YouTube', id: 'com.google.android.youtube' },
];

// The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android:
// «Choose apps»): the rule type, the list's label, the search («Search»), the rows; gap 12, rows gap 8.
// `ruleType` null: the App step of Standard's «Add rule» — the search and the rows alone; the wizard's
// action picks the list.
function SplitTunnelingBody({ platform = 'windows', ruleType = 'direct', apps, search }) {
  const rows = apps || (platform === 'windows' ? WINDOWS_APPS : ANDROID_APPS);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {ruleType && <RuleTypeRow selected={ruleType} />}
      {ruleType && <span style={SET_LABEL}>{platform === 'windows' ? 'Choose processes' : 'Choose apps'}</span>}
      <Field type="search" placeholder="Search" value={search} state={search ? 'filled' : 'default'} />
      <div style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP }}>
        {rows.map((app) => (
          <AppRow key={app.id} {...app} />
        ))}
      </div>
    </div>
  );
}

// The drawer's footer on desktop: a process the list does not show is picked from disk. The phone sheet
// has none.
function SplitTunnelingFooter() {
  return (
    <div style={{ width: '100%', display: 'flex', justifyContent: 'center' }}>
      <BtnLink label="Browse…" />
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
    </div>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="тело дровера F12 · Windows 504 — Choose processes, футер «Not in the list?»">
        <Stage platform="desktop" width={SET_DRAWER_BODY + 24} padding={12} style={SET_SURFACE}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
            <SplitTunnelingBody />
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
            'Desktop — дровер F12 в DRAWER_BOX, тело 504; футер — ссылка F1 «Browse…» (выбрать exe с диска). Телефон — шторка F6, без футера. В шаге App мастера «Add rule» (Standard) — только поиск и строки: список выбирает действие мастера.',
          ],
        },
        {
          t: 'Строка приложения',
          items: [
            'Строка списка: 56 на телефоне через 8, 48 в дровере без зазора; padding 0 12, радиус 8; ни заливки, ни кольца в покое — hover surface2, pressed surface3. Диск 32 под иконку приложения, имя row-title, exe или пакет code-s muted-fg, чекбокс F3 в слоте 32.',
            'Сайт или приложение живёт в одном списке. Приложение из противоположного списка — строка растёт на одну строку body-s accent-yellow «In Through VPN, moves here» (или «In Bypass VPN, moves here»); отметить его — перенести. В шаге Site то же предупреждение стоит в строке сообщения поля F2.',
          ],
        },
        {
          t: 'Логика конфликта',
          items: [
            'Предупреждение бывает только для противоположного списка: при direct приложение, уже идущее direct, просто отмечено. Поэтому пример — список с типом proxy.',
            'Figma рисует в конфликтной строке галочку цвета fg — в F3 такого состояния нет; здесь чекбокс снят, пока пользователь его не отметит.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  RuleTypeRow,
  AppRow,
  WINDOWS_APPS,
  ANDROID_APPS,
  SplitTunnelingBody,
  SplitTunnelingFooter,
});
