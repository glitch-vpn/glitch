// Cross-platform app — K20, about: the versions with copying and the Support row that opens diagnostics.

// ── K20: about ──

// What the core reports for an engine is a Go module version: a release (v1.19.33) or the pseudo-version of
// a build from a commit, so the values are long and have no spaces; the app's own is short, and so is the
// core's own, its release tag (CoreVersions.core). The list draws them as given. «Core» stands first among
// the engines; a core too old to report its tag leaves the row out (WITHOUT_CORE) — unlike an engine,
// which keeps its row with «—». «Core» is a draft for the copywriter.
const VERSIONS = [
  { name: 'Glitch VPN', version: '1.0.1' },
  { name: 'Core', version: 'v0.2.17' },
  { name: 'Xray-Core', version: 'v1.260327.1-0.20261021115930-1b1647cd9ddf' },
  { name: 'Mihomo', version: 'v1.19.34-0.20261105120044-7e1c4f9a2b3d' },
];
const WITHOUT_CORE = VERSIONS.filter((v) => v.name !== 'Core');

// One version, a row of the versions' list: an F19 value row (SettingsGroupValueRow) — the name in label-s
// muted-fg on the label line, with copy at its right end as an F1 ghost icon-btn (28 on the desktop, 32 on
// the phone); under it «1.0.1» in code-s strong-muted, wrapping at its tokens' edge (after / . : , —
// breakAtTokens) over as many 16 lines as it needs, never cut or shortened. A copied row's icon turns into
// check in accent-green. With no version the value reads «—» in muted-fg and there is no button:
// nothing to copy.
// TV (K35): `copyable` false leaves out the copy button — a remote has nothing to paste the version into.
function VersionRow({ name, version, copied = false, copyable = true }) {
  const showsCopy = version != null && copyable;
  return (
    <SettingsGroupValueRow label={name} actions={showsCopy ? <IconBtn icon="copy" copied={copied} /> : undefined}>
      <span style={{ ...T.codeS, color: version != null ? 'var(--strong-muted)' : 'var(--muted-fg)', ...TOKEN_WRAP }}>{version != null ? breakAtTokens(version) : '—'}</span>
    </SettingsGroupValueRow>
  );
}

// The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop, 12 on the phone) of
// the rows, divided by its lines, across the page's column on the desktop and the phone's. `copied` names the row just copied.
function VersionsList({ versions = VERSIONS, copied = null, copyable = true }) {
  return (
    <SettingsGroup>
      {versions.map((v) => (
        <VersionRow key={v.name} {...v} copied={v.name === copied} copyable={copyable} />
      ))}
    </SettingsGroup>
  );
}

// The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary
// «Collect diagnostics» at the end of one F19 row — 40 on the desktop (the button 32), 48 on the phone with
// the compact secondary.
function SupportRow({ form = 'desktop' }) {
  const phone = form === 'phone';
  return (
    <SettingsGroup>
      <SettingsGroupRow density={phone ? undefined : 'desktop'} icon="support_agent" label="Support" control={<BtnSecondary label="Collect diagnostics" size={phone ? 'compact' : undefined} />} />
    </SettingsGroup>
  );
}

// The desktop About tab: the versions, 24, the support row, in the page's column.
function AboutTab({ copied = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <VersionsList copied={copied} />
      <SupportRow />
    </div>
  );
}

// The phone's ABOUT section: the versions, then Support, 24 apart, one F19 block each.
function AboutPhone() {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <VersionsList />
      <SupportRow form="phone" />
    </div>
  );
}

XP.specs.K20 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="About · desktop — версии приложения, ядра (Core — ЧЕРНОВИК) и движков, под ними Support">
        {desktopStageFor(STAGE_SIMPLE, <AboutTab />, 24)}
      </Specimen>
      <Specimen caption="Core скопирован — copy → check; Mihomo версию не сообщил">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList copied="Core" versions={[...VERSIONS.slice(0, 3), { name: 'Mihomo' }]} />, 24)}
      </Specimen>
      <Specimen caption="старое ядро своего тега не сообщает — строки Core нет, а не «—»">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList versions={WITHOUT_CORE} />, 24)}
      </Specimen>
      <Specimen caption="ABOUT · телефон — версии и Support, группы F19">
        {stageFor(PHONE_COLUMN + 32, <AboutPhone />)}
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Строки',
          items: [
            'Один список, а не карточка на каждую версию: блок F19 (surface без кольца, радиус 8 на десктопе) на колонку страницы 640 у левого края, строки Glitch VPN, Core, Xray-Core, Mihomo разделены линиями border. Строка — значение F19 (SettingsGroupValueRow): имя в label-s muted-fg, под ним значение.',
            'Core — версия самого ядра, его тег релиза (CoreVersions.core, например v0.2.17); строка первая среди движков, сразу под Glitch VPN, копируется, как остальные. Входит в блок как есть: имя короткое, версия в одну строку 16 — ни переноса, ни меньшего кегля. «Core» — ЧЕРНОВИК для копирайтера.',
            'Версия — как её сообщает ядро: у Xray-Core и Mihomo это версия Go-модуля, например v1.260327.1-0.20261021115930-1b1647cd9ddf, без пробелов. Поэтому она стоит второй строкой под именем (голая строка версии, code-s strong-muted, без слова «ver.»), переносится по краю токена (после / . : ,) на столько строк по 16, сколько нужно, и не обрезается и не сокращается. Copy — F1 ghost icon-btn (28 на десктопе, 32 на телефоне) на строке имени, у правого края; копируется вся строка.',
            'Движок версию не сообщил — «—» в muted-fg, копировать нечего: кнопки нет. Старое ядро, которое своего тега не сообщает, — строки Core нет вовсе, без «—».',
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
            'Desktop — под версиями через 24, в той же колонке: блок F19 из одной строки 40 (density desktop) — support_agent, «Support», кнопка 32 у правого отступа строки. Simple и advanced одинаковы.',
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
  AboutPhone,
});
