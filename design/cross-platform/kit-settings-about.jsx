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

// The entry to the open-source licences: one F19 link row, description and «Open-source licences» with › 12 —
// 40 on the desktop, 48 on the phone — in a block of its own, the About tab's last. It opens the licences'
// container: the F12 drawer on the desktop, the F6 sheet without × on the phone (LicencesDrawer, LicencesSheet).
function LicencesRow({ density, state }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow density={density} icon="description" label="Open-source licences" trail="link" state={state} />
    </SettingsGroup>
  );
}

// The entry to what a TV sends (K38, B-0473): one F19 link row, devices, «Receive from TV» and › 12 — 40 on the
// desktop, 48 on the phone — in a block of its own under Support. It opens «Receive from TV»: the F12 drawer on the
// desktop, the F6 sheet without × on the phone.
function ReceiveFromTvRow({ density, state }) {
  return (
    <SettingsGroup>
      <SettingsGroupRow density={density} icon="devices" label="Receive from TV" trail="link" state={state} />
    </SettingsGroup>
  );
}

// The desktop About tab: the versions, 24, the support row, 24, Receive from TV, 24, the licences' row, in the
// page's column.
function AboutTab({ copied = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <VersionsList copied={copied} />
      <SupportRow />
      <ReceiveFromTvRow density="desktop" />
      <LicencesRow density="desktop" />
    </div>
  );
}

// The phone's ABOUT section: the versions, then Support, Receive from TV and the licences' row, 24 apart, one F19
// block each.
function AboutPhone() {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>
      <VersionsList />
      <SupportRow form="phone" />
      <ReceiveFromTvRow />
      <LicencesRow />
    </div>
  );
}

// ── K20: open-source licences ──

// The address «Source code» opens: the app's repository at this version's tag, where the core and the engines
// are reached by their pinned refs. A TV has no browser to hand it to, so there it is written out.
const LICENCES_SOURCE = 'github.com/glitch-vpn/glitch-client';

// What ships, grouped: the app, the core's engines, the fonts and the icon set, then the Flutter packages from
// Flutter's licence registry (LicenseRegistry) — a long list, the transitive packages and the engine's own
// libraries among them, sorted by name. `windows` marks what only the Windows build carries. A Flutter package's
// licence is named from its text; the registry gives only the text.
const LICENCE_GROUPS = [
  { title: 'App', items: [{ name: 'Glitch VPN', licence: 'MPL-2.0' }] },
  {
    title: 'Core and engines',
    items: [
      { name: 'Xray-Core', licence: 'MPL-2.0' },
      { name: 'Mihomo', licence: 'GPL-3.0' },
      { name: 'sing-tun', licence: 'GPL-3.0' },
      { name: 'AmneziaWG', licence: 'MIT' },
      { name: 'tun2socks', licence: 'MIT' },
      { name: 'gVisor', licence: 'Apache-2.0' },
      { name: 'Wintun', licence: 'Prebuilt Binaries License', windows: true },
    ],
  },
  {
    title: 'Fonts and icons',
    items: [
      { name: 'Tektur', licence: 'OFL-1.1' },
      { name: 'Fira Sans', licence: 'OFL-1.1' },
      { name: 'JetBrains Mono', licence: 'OFL-1.1' },
      { name: 'Material Symbols', licence: 'Apache-2.0' },
    ],
  },
  {
    title: 'Flutter packages',
    items: [
      { name: 'async', licence: 'BSD-3-Clause' },
      { name: 'camera', licence: 'BSD-3-Clause' },
      { name: 'collection', licence: 'BSD-3-Clause' },
      { name: 'crypto', licence: 'BSD-3-Clause' },
      { name: 'cupertino_icons', licence: 'MIT' },
      { name: 'drift', licence: 'MIT' },
      { name: 'ffi', licence: 'BSD-3-Clause' },
      { name: 'file_selector', licence: 'BSD-3-Clause' },
      { name: 'flutter', licence: 'BSD-3-Clause' },
      { name: 'flutter_riverpod', licence: 'MIT' },
      { name: 'flutter_secure_storage', licence: 'BSD-3-Clause' },
      { name: 'flutter_svg', licence: 'MIT' },
      { name: 'intl', licence: 'BSD-3-Clause' },
      { name: 'package_info_plus', licence: 'BSD-3-Clause' },
      { name: 'path', licence: 'BSD-3-Clause' },
      { name: 'path_provider', licence: 'BSD-3-Clause' },
      { name: 'qr_flutter', licence: 'BSD-3-Clause' },
      { name: 'riverpod', licence: 'MIT' },
      { name: 'riverpod_annotation', licence: 'MIT' },
      { name: 'share_plus', licence: 'BSD-3-Clause' },
      { name: 'slang', licence: 'MIT' },
      { name: 'slang_flutter', licence: 'MIT' },
      { name: 'sqlite3', licence: 'MIT' },
      { name: 'url_launcher', licence: 'BSD-3-Clause' },
      { name: 'vector_graphics', licence: 'BSD-3-Clause' },
      { name: 'window_manager', licence: 'MIT' },
      { name: 'yaml', licence: 'MIT' },
    ],
  },
];

const licenceGroupsFor = (platform) =>
  LICENCE_GROUPS.map((g) => ({ ...g, items: g.items.filter((i) => platform === 'windows' || !i.windows) }));

// The opening of a licence's text, as the registry gives it: paragraphs, set in body strong-muted, 12 apart.
const GPL3_OPENING = [
  'GNU GENERAL PUBLIC LICENSE',
  'Version 3, 29 June 2007',
  'Copyright (C) 2007 Free Software Foundation, Inc. <https://fsf.org/>',
  'Everyone is permitted to copy and distribute verbatim copies of this license document, but changing it is not allowed.',
  'Preamble',
  'The GNU General Public License is a free, copyleft license for software and other kinds of works.',
  'The licenses for most software and other practical works are designed to take away your freedom to share and change the works. By contrast, the GNU General Public License is intended to guarantee your freedom to share and change all versions of a program--to make sure it remains free software for all its users. We, the Free Software Foundation, use the GNU General Public License for most of our software; it applies also to any other work released under it by its authors. You can apply it to your programs, too.',
  'When we speak of free software, we are referring to freedom, not price. Our General Public Licenses are designed to make sure that you have the freedom to distribute copies of free software (and charge for them if you wish), that you receive source code or can get it if you want it, that you can change the software or use pieces of it in new free programs, and that you know you can do these things.',
  'To protect your rights, we need to prevent others from denying you these rights or asking you to surrender the rights. Therefore, you have certain responsibilities if you distribute copies of the software, or if you modify it: responsibilities to respect the freedom of others.',
  'For example, if you distribute copies of such a program, whether gratis or for a fee, you must pass on to the recipients the same freedoms that you received. You must make sure that they, too, receive or can get the source code. And you must show them these terms so they know their rights.',
];

// The line at the top of the list: the shipped app links GPL-3.0 engines, so as distributed it is a GPL-3.0
// combined work, while its own sources stay MPL-2.0 (the App row under it). One body-s muted-fg line and the
// F1 external link «Source code»; where the line and the link do not share a line in a locale, the link wraps
// under the words. `tv`: no browser to open — the address stands under the line in code-s instead.
function LicencesNote({ tv = false }) {
  const words = <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>This app as a whole is licensed under GPL-3.0</span>;
  if (tv) {
    return (
      <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
        {words}
        <span style={{ ...T.codeS, color: 'var(--strong-muted)' }}>{LICENCES_SOURCE}</span>
      </div>
    );
  }
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', alignItems: 'center', columnGap: 8, minWidth: 0 }}>
      {words}
      <BtnLink label="Source code" external />
    </div>
  );
}

// One component: its name over its licence, › 12 — an F19 link row; a tap opens the licence's text as the next
// step of the same container.
function LicenceRow({ name, licence, density, state }) {
  return <SettingsGroupRow density={density} label={name} value={licence} trail="link" state={state} />;
}

// The list: the note, then one section per group — an overline over one F19 block — 24 apart, from the top of the
// container's body. `platform` windows keeps Wintun; `row` wraps a row and `group` its block (TV's focus).
function LicencesList({ density, platform = 'android', tv = false, row = (item, node) => node, group = (children) => <SettingsGroup>{children}</SettingsGroup> }) {
  return (
    <Sections>
      <LicencesNote tv={tv} />
      {licenceGroupsFor(platform).map((g) => (
        <Section key={g.title} title={g.title}>
          {group(g.items.map((item) => <div key={item.name} data-licence={item.name}>{row(item, <LicenceRow {...item} density={density} />)}</div>))}
        </Section>
      ))}
    </Sections>
  );
}

// One licence's text: the paragraphs in body strong-muted, wrapping in full, 12 apart; never a field, never cut.
function LicenceText({ paragraphs = GPL3_OPENING }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {paragraphs.map((p, i) => (
        <p key={i} style={{ ...T.body, color: 'var(--strong-muted)', margin: 0, overflowWrap: 'break-word' }}>{p}</p>
      ))}
    </div>
  );
}

// Starts the nearest scroller at the row of `name`, so the cut falls between rows.
function ScrolledToLicence({ name, children }) {
  const marker = React.useRef(null);
  React.useLayoutEffect(() => {
    const apply = () => {
      const start = marker.current && marker.current.parentElement;
      let el = start;
      while (el && !(el.scrollHeight > el.clientHeight && getComputedStyle(el).overflowY === 'auto')) el = el.parentElement;
      const row = start && start.querySelector(`[data-licence="${name}"]`);
      if (el && row) el.scrollTop += row.getBoundingClientRect().top - el.getBoundingClientRect().top;
    };
    apply();
    const timer = setTimeout(apply, 200);
    return () => clearTimeout(timer);
  });
  return <div ref={marker} style={{ display: 'contents' }}>{children}</div>;
}

// The container. Desktop: the F12 drawer «Open-source licences», the list; a row opens its text in the same
// drawer with ← and the component's name as the title. `touch`: the tablet's drawer, at the phone's sizes (K36).
function LicencesDrawer({ open = null, touch = false, platform = 'windows' }) {
  return open ? (
    <RightDrawer title={open} back touch={touch}>
      <LicenceText />
    </RightDrawer>
  ) : (
    <RightDrawer title="Open-source licences" touch={touch}>
      <LicencesList density={touch ? undefined : 'desktop'} platform={platform} />
    </RightDrawer>
  );
}

// The phone: the F6 sheet without × (swipe, back, scrim), description in the header, up to 80 % (675); the
// body scrolls under the 36 fade. A row replaces the content with its text, ← in the icon's place.
// `scrolledTo` starts the list at that row.
function LicencesSheet({ open = null, scrolledTo = null }) {
  if (open) {
    return (
      <Sheet title={open} back close={false} maxHeight={PHONE_SHEET_MAX}>
        <LicenceText />
      </Sheet>
    );
  }
  const list = <LicencesList />;
  return (
    <Sheet title="Open-source licences" icon="description" close={false} maxHeight={PHONE_SHEET_MAX}>
      {scrolledTo ? <ScrolledToLicence name={scrolledTo}>{list}</ScrolledToLicence> : list}
    </Sheet>
  );
}

XP.specs.K20 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="About · desktop — версии приложения, ядра (Core — ЧЕРНОВИК) и движков, под ними Support и Open-source licences">
        {desktopStageFor(STAGE_SIMPLE, <AboutTab />, 24)}
      </Specimen>
      <Specimen caption="Core скопирован — copy → check; Mihomo версию не сообщил">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList copied="Core" versions={[...VERSIONS.slice(0, 3), { name: 'Mihomo' }]} />, 24)}
      </Specimen>
      <Specimen caption="старое ядро своего тега не сообщает — строки Core нет, а не «—»">
        {desktopStageFor(STAGE_SIMPLE, <VersionsList versions={WITHOUT_CORE} />, 24)}
      </Specimen>
      <Specimen caption="ABOUT · телефон — версии, Support и Open-source licences, группы F19">
        {stageFor(PHONE_COLUMN + 32, <AboutPhone />)}
      </Specimen>
      <Specimen caption="Open-source licences · тело дровера F12 (504): строка о совместной работе, группы — начало списка">
        {desktopStageFor(SET_DRAWER_BODY + 32, <div style={{ height: 520, overflow: 'hidden' }}><LicencesList density="desktop" platform="windows" /></div>, 16)}
      </Specimen>
      <Specimen caption="Текст одной лицензии — следующий шаг того же контейнера (Mihomo, GPL-3.0)">
        {desktopStageFor(SET_DRAWER_BODY + 32, <div style={{ height: 520, overflow: 'hidden' }}><LicenceText /></div>, 16)}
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
        {
          t: 'Receive from TV (B-0473, K38)',
          items: [
            'То, что присылает ТВ — отчёт диагностики, логи, соединения Routing Inspector, — принимается здесь: строка-ссылка F19 devices, «Receive from TV», › 12 в своём блоке через 24 под Support; 40 на десктопе, 48 на телефоне. Открывает «Receive from TV» (K38): дровер F12 на desktop, шторка F6 без × на телефоне.',
            'Почему в About: это единственное место, которое есть на всех трёх оболочках (в simple нет Info), и ТВ шлёт то, что нужно поддержке, — его отчёт собирается в About › Support на самом ТВ. Отдельный блок, а не вторая строка Support: кнопка и › в одном блоке дают два правых края (то же решение, что у лицензий).',
            'Отвергнуто: Info — в simple её нет, а принятые логи читались бы как логи этого устройства; шторка добавления — это не добавление конфига; кнопка в шапке Home — редкое действие на самом дорогом месте.',
          ],
        },
        {
          t: 'Open-source licences (B-0158)',
          items: [
            'Вход — строка-ссылка F19 (description, «Open-source licences», › 12) в отдельном блоке, последним в About, через 24 под блоком Receive from TV (K38): 40 на десктопе, 48 на телефоне. Отвергнуто: строкой в блоке Support — поддержка провайдера и лицензии самого приложения про разное, а кнопка и › на одном блоке дают два разных правых края; строкой в списке версий — там строки-значения, ссылка в них читается как ещё одна версия. Последней — как «Legal information» в настройках Android и iOS: справочное внизу.',
            'Контейнер — как у любого чтения: дровер F12 «Open-source licences» на desktop в обоих режимах (advanced как simple), шторка F6 без × на телефоне (иконка description, до 80 % — 675), на планшете в альбомной — дровер F12 касанием (K36), на TV — экран под Settings с кнопкой назад (K32). Не центр уведомлений: правая шторка на телефоне — только его исключение (K30).',
            'Сверху одна строка body-s muted-fg «This app as a whole is licensed under GPL-3.0» и внешняя ссылка F1 «Source code» ↗ — браузер на теге этой версии в github.com/glitch-vpn/glitch-client (ядро и движки — по их закреплённым ref). Причина: собранное приложение линкует Mihomo и sing-tun под GPL-3.0, поэтому распространяется как совместная работа под GPL-3.0, и GPL требует дать путь к соответствующему исходному коду; при этом свои исходники остаются MPL-2.0 — это строка App ниже, и «as a whole» объясняет, почему они не спорят. Слова «combined work» не пишем: юридический термин, пользователю он ничего не добавляет. Не влезает в строку на языке — ссылка переносится под слова. На TV браузера нет: адрес строкой code-s под словами. ЧЕРНОВИК для копирайтера.',
            'Список — секции через 24: оверлайн над одним блоком F19 (App, Core and engines, Fonts and icons, Flutter packages), строка — имя (row-title) и лицензия второй строкой (SPDX-идентификатор, body-s muted-fg: это название, не значение конфига, поэтому не code-s), › 12. Порядок групп — от своего к чужому; внутри движков — как в About, шрифты — как в типографике, пакеты Flutter — по имени. Wintun — только в сборке Windows.',
            'Пакеты Flutter — из реестра лицензий Flutter (LicenseRegistry), длинный список (транзитивные пакеты и библиотеки движка Flutter тоже). Реестр даёт только текст: лицензию строки код называет по тексту; у пакета с несколькими текстами — все через запятую.',
            'Поиска нет. Экран справочный, открывают его редко и затем, чтобы пролистать или найти одно известное имя: группы с оверлайнами и порядок по имени находят его прокруткой. Поле поиска добавило бы на телефоне клавиатуру и второй фокус ради сотни строк; стандартные экраны лицензий Android и Flutter (LicensePage) обходятся без него. Число строк в оверлайне тоже не ставим: длину показывают прокрутка и затухание.',
            'Длинный список прокручивается целиком: в дровере — тело под шапкой (тонкий бегунок при наведении и прокрутке), в шторке — тело под затуханием 36, шапка стоит; строка о GPL уходит вверх вместе со списком.',
            'Текст лицензии — следующий шаг того же контейнера, второго нет: ← и имя компонента заголовком (дровер, шторка — ← на месте иконки), абзацы body 14/20 strong-muted через 12, переносятся целиком, без поля и без обрезки; тело прокручивается. Несколько лицензий одного пакета идут подряд, между ними линия border через 24. Отступ абзаца из реестра — 16 на уровень; центрированный абзац ставится влево. Отдельной строки с SPDX над текстом нет: первая строка текста сама её называет. Назад — ←, системный back, на TV — кнопка назад в полосе.',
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
  ReceiveFromTvRow,
  AboutTab,
  AboutPhone,
  LicencesRow,
  LICENCES_SOURCE,
  LICENCE_GROUPS,
  LicencesNote,
  LicenceRow,
  LicencesList,
  LicenceText,
  LicencesDrawer,
  LicencesSheet,
});
