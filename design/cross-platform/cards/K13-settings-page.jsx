// Area: settings | K13 · The settings page: the desktop tab strip, the setting rows and the stand-alone setting card of the
// desktop tabs, and the section overline of the phone's page. The frames (screens/N-*-settings.jsx) compose
// these; nothing here knows its window. Its rules: K13-settings-page.rules.md.

const SETTINGS_TABS = [
  { id: 'general', icon: 'settings', label: 'General' },
  { id: 'connection', icon: 'mobiledata_arrows', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'about', icon: 'info', label: 'About' },
];

// The strip at the top of the body: K14's segmented control as tabs (`tabs`) — one row in a 1 px surface3
// ring, radius 8, each tab 32 (--tab) with its icon 16 and its label in label (Tektur stays on tabs), the
// chosen one the picked green, hover surface2 — hugging its labels at the left, between the page's side
// padding 16. The strip is 40 (--tab-strip), the row centred in it. `clear` (the settings pages) stands it
// clear of the window header, so the row stands 16 under it, as far as from the page's left edge; the Info page's strip sits under its own
// connection strip and has none. `tabs`: SETTINGS_TABS on both desktop modes; simple's Connection holds the connection mode alone (K15). `hover` names a
// tab under the pointer. `iconsOnly`: the body is too narrow for the labels whole (a drawer open on the simple
// desktop), so the tabs show their icons alone, each label its tooltip and accessible name; the labels come
// back as soon as they fit.
function SettingsTabStrip({ tabs = SETTINGS_TABS, active = 'general', hover = null, clear = false, iconsOnly = false }) {
  return (
    <div style={{ height: clear ? 'calc(var(--tab-strip) + var(--spacing-sm))' : 'var(--tab-strip)', boxSizing: 'border-box', padding: clear ? 'calc(var(--spacing-sm) + 4px) var(--spacing-md) 4px' : '4px var(--spacing-md)', display: 'flex', alignItems: 'center', flexShrink: 0 }}>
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
      <Specimen caption="tabs · Segmented tabs — a shared tab: icon and label, the green one selected, surface2 under the pointer">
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
    <Specimen caption="tab strip · advanced — body 1124, General active, Routing under the pointer">
      <Stage width={DESKTOP_ADVANCED_BODY + 32}>
        <SettingsTabStrip active="general" hover="routing" clear />
      </Stage>
    </Specimen>
    <Specimen caption="tab strip · simple — body 824; Connection is only the connection mode (K15)">
      <Stage width={DESKTOP_SIMPLE_BODY + 32}>
        <SettingsTabStrip active="routing" clear />
      </Stage>
    </Specimen>
    <Specimen caption="tab strip · the labels do not fit whole (simple with a panel open, body 370–440) — icons only, the label in the tooltip and the aria-label">
      <Stage width={440 + 32}>
        <SettingsTabStrip active="routing" clear iconsOnly />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="settings group · desktop — F19, rows of 40: the value on a second line, the control inset 12 from the block's edge">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <LanguageRow density="desktop" state="hover" />
            <ThemeDesktopRow />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption="settings group · desktop, rows with a description — 48, the description on a second line, the toggle at the right inset">
      <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
        <SettingsGroup>
          <SettingsGroupRow density="desktop" icon="person_alert" label="Share HWID with providers" description={HWID_DESCRIPTION} control={<Toggle on />} />
          <SettingsGroupRow density="desktop" icon="phone_cancel" label="Disable UDP" description="Breaks QUIC, DoH and WebRTC" tone="var(--danger-fg)" control={<Toggle />} />
        </SettingsGroup>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="settings group · phone — F19: a section's rows in one block, lines between them; the value under the label">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <Section title="Connection">
            <SettingsGroup>
              <SettingsGroupRow icon="person_alert" label="Share HWID with providers" description={HWID_DESCRIPTION} control={<Toggle on />} />
              <SettingsGroupRow icon="language" label="Language" value="English" trail="link" state="hover" />
            </SettingsGroup>
          </Section>
        </Stage>
      </Specimen>
      <Specimen caption="settings group · phone · ru — the Russian label and description wrap, and the row grows">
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
    <SpecRules columns={3} rules={rulesFrom('cards/K13-settings-page.rules.md')} />
  </Spec>
);

Object.assign(window, {
  SETTINGS_TABS,
  SettingsTabStrip,
  DESCRIBED_LABEL_COLUMN,
  FieldRow,
  SettingCard,
  SectionOverline,
});
