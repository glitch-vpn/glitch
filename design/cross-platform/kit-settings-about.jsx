// Cross-platform app — K20, about: the versions with copying and the Support row that opens diagnostics.

// ── K20: about ──

const VERSIONS = [
  { name: 'Glitch VPN', version: '1.0.1' },
  { name: 'Xray-Core', version: '1.260204.0' },
  { name: 'Mihomo', version: '1.19.15' },
];

const VERSIONS_WIDTH = 400;

// One version, a row of the versions' list: 40 on the desktop (LIST_ROW), padding 0 6 0 12, gap 12; the
// name in row-title, «ver. 1.0.1» in code-s strong-muted, then copy as an F1 ghost icon-btn (28) — a
// copied row's icon turns into check in accent-green. With no version the row reads «ver. —» in muted-fg
// and offers nothing to copy; the button's slot stays.
function VersionRow({ name, version, copied = false }) {
  const known = version != null;
  return (
    <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 6px 0 12px', display: 'flex', alignItems: 'center', gap: 12 }}>
      <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>{name}</span>
      <span style={{ ...T.codeS, color: known ? 'var(--strong-muted)' : 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{known ? `ver. ${version}` : 'ver. —'}</span>
      {known ? <IconBtn icon="copy" copied={copied} /> : <span style={{ width: 'var(--icon-btn)', flexShrink: 0 }} />}
    </div>
  );
}

// The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop) of the four rows,
// divided by its lines, 400 wide and centred in the body. `copied` names the row just copied.
function VersionsList({ versions = VERSIONS, copied = null }) {
  return (
    <SettingsGroup style={{ width: VERSIONS_WIDTH, maxWidth: '100%', margin: '0 auto' }}>
      {versions.map((v) => (
        <VersionRow key={v.name} {...v} copied={v.name === copied} />
      ))}
    </SettingsGroup>
  );
}

// The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary
// «Collect diagnostics». desktop — a block of one 40 row in the versions' 400 column, padding 0 4 0 12,
// the button 32 at its end; phone — the ABOUT section's F19 group, one 48 row with the compact secondary
// at its end.
function SupportRow({ form = 'desktop' }) {
  const action = <BtnSecondary label="Collect diagnostics" size={form === 'phone' ? 'compact' : undefined} />;
  if (form === 'phone') {
    return (
      <SettingsGroup>
        <SettingsGroupRow icon="support_agent" label="Support" control={action} />
      </SettingsGroup>
    );
  }
  return (
    <SettingsGroup>
      <div style={{ height: LIST_ROW, boxSizing: 'border-box', padding: '0 4px 0 12px', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        <span style={{ ...SET_LABEL, flex: 1, ...ONE_LINE }}>Support</span>
        {action}
      </div>
    </SettingsGroup>
  );
}

// The desktop About tab: the versions, 24, the support row, in one 400 column centred in the body.
function AboutTab({ copied = null }) {
  return (
    <div style={{ width: VERSIONS_WIDTH, maxWidth: '100%', margin: '0 auto', display: 'flex', flexDirection: 'column', gap: 24 }}>
      <VersionsList copied={copied} />
      <SupportRow />
    </div>
  );
}

XP.specs.K20 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="About · desktop — версии всех движков, под ними Support">
        {desktopStageFor(VERSIONS_WIDTH + 48, <AboutTab />, 24)}
      </Specimen>
      <Specimen caption="Glitch VPN скопирован — copy → check; Mihomo версию не сообщил">
        {desktopStageFor(VERSIONS_WIDTH + 48, <VersionsList copied="Glitch VPN" versions={[...VERSIONS.slice(0, 2), { name: 'Mihomo' }]} />, 24)}
      </Specimen>
      <Specimen caption="Support · телефон — группа F19 секции ABOUT">
        {stageFor(PHONE_COLUMN + 32, <SupportRow form="phone" />)}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Строки',
          items: [
            'Один список, а не карточка на каждую версию: блок F19 (surface без кольца, радиус 8 на десктопе) шириной 400 по центру тела, строки Glitch VPN, Xray-Core, Mihomo разделены линиями border. Строка 40 — сетка десктопа, padding 0 6 0 12.',
            'Имя — row-title слева; «ver. 1.0.1» — code-s strong-muted справа, за ним copy — F1 ghost icon-btn 28.',
            'Версии нет — «ver. —» (settings.about.versionUnknown) в muted-fg, копировать нечего: место кнопки пусто.',
          ],
        },
        {
          t: 'Копирование',
          items: [
            'Отклик — сама иконка, без тоста F8: copy на 1s сменяется check в accent-green и возвращается, как состояние «скопировано» F1 (settings.about.copied — её aria-label).',
            'Simple и advanced одинаковы; status bar на simple — как в SS1.',
          ],
        },
        {
          t: 'Support',
          items: [
            'Вход в диагностику для поддержки провайдера (K26–K28): строка «Support» с F1 secondary «Collect diagnostics». Сама диагностика ничего не запускает: прогон начинается только кнопкой «Run» в мастере.',
            'Desktop — под версиями через 24, в той же колонке 400: блок из одной строки 40, padding 0 4 0 12, подпись row-title слева, кнопка 32 у правого края. Simple и advanced одинаковы.',
            'Телефон — секция ABOUT в конце главной настроек: группа F19 из одной строки 48 — support_agent, «Support» и F1 secondary compact 32 у правого края.',
            '«Collect diagnostics» открывает мастер «Diagnostics»: дровер F12 на desktop, шторка F6 без × на телефоне.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  VERSIONS,
  VersionRow,
  VersionsList,
  SupportRow,
  AboutTab,
});
