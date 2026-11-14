// Cross-platform app — K13, the settings page: the desktop tab strip, the setting rows and the stand-alone
// setting card of the desktop tabs, and the section overline of the phone's page. The frames in
// screens-settings.jsx compose these; nothing here knows its window.

// ── K13: the settings page ──

const SETTINGS_TABS = [
  { id: 'general', icon: 'settings', label: 'General' },
  { id: 'connection', icon: 'mobiledata_arrows', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'about', icon: 'info', label: 'About' },
];

// Simple has no Connection tab: its three rows are advanced-only.
const SIMPLE_TABS = SETTINGS_TABS.filter((tab) => tab.id !== 'connection');

// The strip at the top of the body: K14's segmented control as tabs (`tabs`) — one row in a 1 px surface3
// ring, radius 8, each tab 32 (--tab) with its icon 16 and its label in label (Tektur stays on tabs), the
// chosen one the picked green, hover surface2 — hugging its labels at the left, between the page's side
// padding 24. The strip is 40 (--tab-strip), the row centred in it. `clear` (the settings pages) stands it
// clear of the window header by the page's own 12 (--spacing-sm); the Info page's strip sits under its own
// connection strip and has none. `tabs`: SETTINGS_TABS on advanced, SIMPLE_TABS on simple. `hover` names a
// tab under the pointer. `iconsOnly`: the body is too narrow for the labels whole (a drawer open on the simple
// desktop), so the tabs show their icons alone, each label its tooltip and accessible name; the labels come
// back as soon as they fit.
function SettingsTabStrip({ tabs = SETTINGS_TABS, active = 'general', hover = null, clear = false, iconsOnly = false }) {
  return (
    <div style={{ height: clear ? 'calc(var(--tab-strip) + var(--spacing-sm))' : 'var(--tab-strip)', boxSizing: 'border-box', padding: clear ? 'calc(var(--spacing-sm) + 4px) 24px 4px' : '4px 24px', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
      <Segmented tabs options={tabs.map((tab) => ({ id: tab.id, label: tab.label, icon: tab.icon }))} selected={active} hover={hover} iconsOnly={iconsOnly} />
    </div>
  );
}

// The label column of a field row.
const DESCRIBED_LABEL_COLUMN = 240;

// The row whose control is a field or a list of them (a routing group's DNS servers, the records): the label in
// the 240 column, centred on the field's first 32 line, the field across the rest. Padding 8 0, no gap
// between rows.
function FieldRow({ label, children, labelWidth = DESCRIBED_LABEL_COLUMN }) {
  return (
    <div style={{ boxSizing: 'border-box', padding: '8px 0', display: 'grid', gridTemplateColumns: `${labelWidth}px minmax(0, 1fr)`, gap: 24, alignItems: 'start' }}>
      <span style={{ ...SET_LABEL, paddingTop: 6 }}>{label}</span>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>{children}</div>
    </div>
  );
}

// A stand-alone card: CARD's fill, padding 12, gap 8. The header is 32 (the lead
// icon, the label over an optional value line, the control or the chevron at the end); the notes and any
// body follow it. Only for a thing with its own content and state — K22's connection card; a setting
// is a row of an F19 group. `title`: the label role, or the title role for a card that holds a section.
function SettingCard({ icon, title, titleRole = 'label', value, control, description, warning, danger, children, gap = 8, style }) {
  return (
    <div style={{ ...CARD, padding: 12, display: 'flex', flexDirection: 'column', gap, ...style }}>
      <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
        {icon && <SettingsLeadIcon name={icon} />}
        <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column' }}>
          <span style={{ ...(titleRole === 'title' ? SET_TITLE : SET_LABEL), ...ONE_LINE }}>{title}</span>
          {value && <span style={{ ...SET_DESCRIPTION, ...ONE_LINE }}>{value}</span>}
        </div>
        {control}
      </div>
      <SettingNotes description={description} warning={warning} danger={danger} />
      {children}
    </div>
  );
}

// A section head of the phone page and of the groups list: overline in muted-fg.
function SectionOverline({ children, style }) {
  return <span style={{ ...SET_OVERLINE, display: 'block', ...style }}>{children}</span>;
}

// ── Cards ──

const DESKTOP_SIMPLE_BODY = 792;

XP.specs.K13 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="tabs · Segmented tabs — общая вкладка: иконка и подпись, выбрана зелёная, под курсором surface2">
        <Stage padding={16}>
          <Segmented tabs options={[{ id: 'a', label: 'General', icon: 'settings' }, { id: 'b', label: 'Routing', icon: 'route' }, { id: 'c', label: 'About', icon: 'info' }]} selected="b" hover="c" />
        </Stage>
      </Specimen>
      <Specimen caption="section overline">
        <Stage padding={16} width={240}>
          <SectionOverline>Interface</SectionOverline>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="tab strip · advanced — тело 1124, General активна, Routing под курсором">
      <Stage width={DESKTOP_ADVANCED_BODY + 32}>
        <SettingsTabStrip active="general" hover="routing" clear />
      </Stage>
    </Specimen>
    <Specimen caption="tab strip · simple — тело 824, без Connection">
      <Stage width={DESKTOP_SIMPLE_BODY + 32}>
        <SettingsTabStrip tabs={SIMPLE_TABS} active="routing" clear />
      </Stage>
    </Specimen>
    <Specimen caption="tab strip · подписи не помещаются целиком (simple с открытой панелью, тело 370–440) — только иконки, подпись в tooltip и aria-label">
      <Stage width={440 + 32}>
        <SettingsTabStrip tabs={SIMPLE_TABS} active="routing" clear iconsOnly />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="settings group · desktop — F19, строки 40: значение второй строкой, контрол с отступом 12 от края блока">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <LanguageRow density="desktop" state="hover" />
            <ThemeDesktopRow />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="settings group · desktop, строки с описанием — 48, описание второй строкой, тоглер у правого отступа">
      <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
        <SettingsGroup>
          <SettingsGroupRow density="desktop" icon="person_alert" label="Share HWID with providers" description={HWID_DESCRIPTION} control={<Toggle on />} />
          <SettingsGroupRow density="desktop" icon="phone_cancel" label="Disable UDP" description="Breaks QUIC, DoH and WebRTC" tone="var(--danger-fg)" control={<Toggle />} />
        </SettingsGroup>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="settings group · phone — F19: строки секции в одном блоке, линии между ними; значение под подписью">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <Section title="Connection">
            <SettingsGroup>
              <SettingsGroupRow icon="person_alert" label="Share HWID with providers" description={HWID_DESCRIPTION} control={<Toggle on />} />
              <SettingsGroupRow icon="language" label="Language" value="English" trail="link" state="hover" />
            </SettingsGroup>
          </Section>
        </Stage>
      </Specimen>
      <Specimen caption="settings group · phone · ru — подпись и описание переносятся, строка растёт">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <Section title="Подключение">
            <SettingsGroup>
              <SettingsGroupRow icon="person_alert" label="Передавать HWID провайдерам" description="Позволяет провайдерам ограничивать число устройств" control={<Toggle on />} />
              <SettingsGroupRow icon="vpn_lock" label="Стратегия балансировщика Mihomo" value="URL-тест" trail="collapsed" />
            </SettingsGroup>
          </Section>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Вкладки',
          items: [
            'Вкладки — сегменты K14 (Segmented tabs): один ряд в кольце surface3 1px, радиус 8, вкладка 32 (--tab), padding 0 12, иконка 16 и подпись label 14/20 через 8 (Tektur остаётся у вкладок); ряд по ширине подписей, слева от отступа 24. Подпись не режется никогда: когда подписи не помещаются целиком в тело (simple с открытой панелью), вкладки показывают одни иконки (32×32, --tab), подпись — tooltip и aria-label; как только места хватает, возвращаются иконка и подпись.',
            'Выбранная — зелёная плашка K14: заливка accent-bg-green, иконка и подпись accent-green; остальные strong-muted, под курсором заливка surface2. Тот же компонент на странице Info (Logs, Routing Inspector).',
            'Полоса вкладок 40: ряд по центру, padding 4 24 — боковой отступ страницы; линии под полосой нет — ряд сам один признак. На страницах настроек (clear) сверху от шапки окна отступ 12 (--spacing-sm, свой отступ страницы; у полосы страницы Info его нет). На simple вкладки Connection нет.',
          ],
        },
        {
          t: 'Строки desktop',
          items: [
            'Страницы General, Connection, Routing и About — одна колонка 640 у левого края, в simple и в advanced, отступ страницы 24. Каждая секция — один блок группы F19 (`SettingsGroup`, заливка surface без кольца, радиус 8): строки 40, 48 со второй строкой (density desktop, padding 4 12), между ними линия border с отступом 12. Контрол стоит у правого отступа строки — 12 от края блока: тоглер, сегменты, плитки тем, выпадающий список; высокий контрол (масштаб) растит свою строку.',
            'Значение выбора (Mode, Language, стратегия балансировщика) — второй строкой под подписью, › у правого отступа, как на телефоне. Текст настроек не обрезается: подпись, значение и описание переносятся и растят строку. Заголовок секции (Notifications) — overline над блоком, до блока 12, блоки через 24.',
            'Строка с полем (FieldRow; серверы и записи DNS в группе маршрутизации): подпись в колонке 240 по центру первой строки поля 32, поле — на остаток колонки, padding 8 0, без зазора между строками. Одна настройка — строка, не карточка (F19).',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Настройки одной секции — один блок, группа настроек F19 (UI-kit): заливка surface без кольца, радиус 12; подписи строк — Fira Sans 500 14/20; строки от 48, со второй строкой от 56, padding 8 12, между ними линия border с отступом 12 слева. Подпись, выбранное значение и описание переносятся и не обрезаются; значение — второй строкой под подписью, не справа, и подпись держит ширину строки (F19, «Перенос»). Крупный контрол (темы, масштаб, Mimic) — высокая строка того же блока, не своя карточка.',
            'Шеврон 12 muted-fg у правого отступа строки: › — переход на свой экран, ⌄ — раскрывается на месте, ⌃ — раскрыто, свернуть; шеврона влево нет.',
            'Заголовок секции (INTERFACE, CONNECTION, PROVIDERS RULES) — overline в muted-fg, до блока 12, блоки через 24. Отдельная карточка (SettingCard: заливка surface без кольца, радиус 12 на телефоне и 8 на десктопе, padding 12, шапка 32) — только у вещи со своим содержимым и состоянием: карточка подключения K22.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  SETTINGS_TABS,
  SIMPLE_TABS,
  SettingsTabStrip,
  DESCRIBED_LABEL_COLUMN,
  FieldRow,
  SettingCard,
  SectionOverline,
});
