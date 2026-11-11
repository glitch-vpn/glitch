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

// A tab is a fill and never a ring: the active one surface2, hover surface, pressed surface3.
const TAB_LOOK = {
  default: { background: 'transparent' },
  hover: { background: 'var(--surface)' },
  pressed: { background: 'var(--surface3)' },
  active: { background: 'var(--surface2)' },
};

// settings-desktop-menu-item: 32 tall (--tab), padding 0 12, radius 8, gap 8; icon 16 and the label
// (Tektur 500 14/20). Active is the surface2 fill with the icon in accent-green; hover a surface fill with
// an fg icon; pressed one step down on surface3. state: default | hover | pressed | active.
function SettingsTab({ icon, label, state = 'default', style }) {
  return (
    <div
      role="tab"
      aria-selected={state === 'active'}
      style={{
        height: 'var(--tab)',
        boxSizing: 'border-box',
        padding: '0 12px',
        borderRadius: 8,
        display: 'flex',
        alignItems: 'center',
        gap: 8,
        minWidth: 0,
        color: 'var(--fg)',
        ...TAB_LOOK[state],
        ...style,
      }}
    >
      <Icon name={icon} size={16} color={state === 'active' ? 'var(--accent-green)' : 'var(--fg)'} />
      <span style={{ ...T.label, color: 'var(--fg)', ...ONE_LINE }}>{label}</span>
    </div>
  );
}

// The strip at the top of the body, 40 (--tab-strip): padding 4 24 (the page's side padding) round the
// 32 tabs, which hug their labels at the left, 4 apart, and a 1 px border line closes it. `tabs`:
// SETTINGS_TABS on advanced, SIMPLE_TABS on simple.
// `hover` names a tab under the pointer.
function SettingsTabStrip({ tabs = SETTINGS_TABS, active = 'general', hover = null }) {
  return (
    <div role="tablist" style={{ height: 'var(--tab-strip)', boxSizing: 'border-box', padding: '4px 24px', display: 'flex', alignItems: 'center', gap: 4, boxShadow: 'inset 0 -1px 0 0 var(--border)', flexShrink: 0 }}>
      {tabs.map((tab) => (
        <SettingsTab key={tab.id} icon={tab.icon} label={tab.label} state={tab.id === active ? 'active' : tab.id === hover ? 'hover' : 'default'} />
      ))}
    </div>
  );
}

// The desktop setting row of General: the lead icon and the label take what is left, the control sits in
// a 360 column (a dropdown fills it, a segmented row or the swatches start at its left, a toggle ends
// at its right). Min height 40, the desktop's row on its 32 grid; rows stand with no gap between them,
// and a taller control (the scale) grows its row. The label wraps and is never cut: a longer one grows the
// row by its lines, padding 4 above and below (a 32 control in a 40 row).
function SettingRow({ icon, label, control, controlAlign = 'flex-start' }) {
  return (
    <div style={{ minHeight: 40, boxSizing: 'border-box', padding: '4px 0', display: 'flex', alignItems: 'center', gap: 24, minWidth: 0 }}>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: 4 }}>
        {icon && <SettingsLeadIcon name={icon} />}
        <span style={{ ...SET_LABEL, overflowWrap: 'break-word', minWidth: 0 }}>{label}</span>
      </div>
      <div style={{ width: CONTROL_COLUMN, flexShrink: 0, display: 'flex', justifyContent: controlAlign }}>{control}</div>
    </div>
  );
}

const DESCRIBED_LABEL_COLUMN = 240;

// The desktop row with an explanation (Connection, FakeIp, Domain Strategy): the
// label in a 240 column (`labelWidth` widens it for a longer label), the description with its warning or
// danger line in the middle, the control at the end. Padding 8 0: one line of notes makes it 40, as the
// rows of General, and rows stand with no gap. The label and the notes start at the top; the control is
// centred on the label's first line. `notes` replaces the notes column (a note in its own tone).
function DescribedRow({ label, description, warning, danger, notes, control, labelWidth = DESCRIBED_LABEL_COLUMN }) {
  return (
    <div style={{ boxSizing: 'border-box', padding: '8px 0', display: 'grid', gridTemplateColumns: `${labelWidth}px minmax(0, 1fr) auto`, gap: 24, alignItems: 'start' }}>
      <span style={{ ...SET_LABEL, paddingTop: 2 }}>{label}</span>
      <div style={{ paddingTop: 4, minWidth: 0 }}>
        {notes || <SettingNotes description={description} warning={warning} danger={danger} />}
      </div>
      <div style={{ minHeight: 24, display: 'flex', alignItems: 'center', justifyContent: 'flex-end' }}>{control}</div>
    </div>
  );
}

// The desktop row whose control is a field or a list of them (the DNS servers, the records): the label in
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
      <Specimen caption="settings-desktop-menu-item · default / hover / pressed / active">
        <Stage padding={16}>
          <div style={{ display: 'flex', gap: 8 }}>
            {['default', 'hover', 'pressed', 'active'].map((s) => (
              <SettingsTab key={s} icon="route" label="Routing" state={s} style={{ width: 152 }} />
            ))}
          </div>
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
        <SettingsTabStrip active="general" hover="routing" />
      </Stage>
    </Specimen>
    <Specimen caption="tab strip · simple — тело 824, без Connection">
      <Stage width={DESKTOP_SIMPLE_BODY + 32}>
        <SettingsTabStrip tabs={SIMPLE_TABS} active="routing" />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="setting row · desktop — иконка и подпись, контрол в колонке 360">
        <Stage platform="desktop" width={DESKTOP_SIMPLE_BODY + 32} padding="8px 16px">
          <LanguageDesktopRow />
          <SettingRow icon="dark_mode" label="App theme" control={<ThemePicker />} />
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="described row · desktop — подпись 240, описание и предупреждение, контрол в конце">
      <Stage platform="desktop" width={DESKTOP_ADVANCED_BODY + 32} padding="4px 16px">
        <DescribedRow label="Share HWID with providers" description={HWID_DESCRIPTION} control={<Toggle on />} />
        <DescribedRow label="Disable UDP" danger="Breaks QUIC, DoH and WebRTC" control={<Toggle />} />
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
            'settings-desktop-menu-item: высота 32, padding 0 12, радиус 8, иконка 16, gap 8, подпись label 14/20 (Tektur остаётся у вкладок).',
            'Активная — заливка surface2, иконка accent-green; кольца нет ни в одном состоянии. hover — заливка surface, иконка fg; pressed — surface3.',
            'Полоса вкладок 40: padding 4 24 — боковой отступ страницы; вкладки по ширине своих подписей, слева от отступа 24, через 4; снизу линия border 1px. На simple вкладки Connection нет.',
          ],
        },
        {
          t: 'Строки desktop',
          items: [
            'General: ведущая иконка 16 в 32, подпись row-title, контрол в колонке 360 справа: выпадающий список её заполняет, сегменты и темы начинаются с её левого края, тоглер стоит у правого. Строка 40 — сетка 32 десктопа; строки идут без зазора, их делит собственный отступ; высокий контрол (масштаб) растит свою строку. Колонка 640 на simple и 792 на advanced остаётся читаемой: подпись и контрол не расходятся дальше колонки.',
            'Текст настроек не обрезается: подпись строки General переносится и растит строку, padding 4 0 (контрол 32 в строке 40); у строки с описанием переносятся и подпись, и описание.',
            'Строка с описанием: подпись в колонке 240, в середине описание body-s muted-fg, под ним предупреждение accent-yellow или опасность danger, контрол в конце; padding 8 0 — с одной строкой описания 40. Подпись и текст сверху, контрол по центру первой строки.',
            'Строка с полем (FieldRow; серверы и записи DNS): подпись в колонке 240 по центру первой строки поля 32, поле — на остаток колонки, padding 8 0, без зазора между строками. Одна настройка — строка, не карточка (F19).',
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
  SettingsTab,
  SettingsTabStrip,
  SettingRow,
  DESCRIBED_LABEL_COLUMN,
  DescribedRow,
  FieldRow,
  SettingCard,
  SectionOverline,
});
