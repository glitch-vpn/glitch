// Cross-platform app — K15, connection: HWID, IPv6 and UDP on desktop, and the phone's CONNECTION group
// with the balancer strategies.

// ── K15: connection ──

const CONNECTION_SETTINGS = {
  hwid: { icon: 'person_alert', label: 'Share HWID with providers', description: HWID_DESCRIPTION },
  ipv6: { icon: 'globe_2_question', label: 'Disable IPv6', description: 'Prevents IPv6 leaks' },
  udp: { icon: 'phone_cancel', label: 'Disable UDP', danger: 'Breaks QUIC, DoH and WebRTC' },
};

const CONNECTION_DEFAULTS = { hwid: true, ipv6: false, udp: false };

// ── K15: TLS fingerprint ──

// The uTLS fingerprints each engine lists (the core plugin's fingerprintsFor); AmneziaWG has none. Under
// Engine Auto the select offers the names both engines list, so a choice holds whichever engine connects.
// The subscription details and a server's link confirmation offer the same names after «From the settings»
// (screens-add-config-more.jsx).
const TLS_FINGERPRINTS = {
  xray: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'randomizednoalpn', 'unsafe'],
  mihomo: ['chrome', 'firefox', 'safari', 'ios', 'android', 'edge', '360', 'qq', 'random', 'randomized', 'chrome120', 'firefox120', 'safari16'],
};
const tlsFingerprintsFor = (engine) => {
  if (engine === 'awg') return [];
  if (engine === 'xray' || engine === 'mihomo') return TLS_FINGERPRINTS[engine];
  return TLS_FINGERPRINTS.xray.filter((name) => TLS_FINGERPRINTS.mihomo.includes(name));
};
// The default: every server keeps the fingerprint its own link sets. Strings are drafts.
const FROM_SERVER = 'From the server';
const TLS_FINGERPRINT = { icon: 'shield_lock', label: 'TLS fingerprint', description: 'Replaces the one each server sets', awg: 'Not used by AmneziaWG' };
const fingerprintOptions = (engine) => [FROM_SERVER, ...tlsFingerprintsFor(engine)];

// Desktop: a described row of the Connection tab ending in the K14 select, 200 wide at the control's 32.
// Opened, the F18 panel hangs under it at its width, the current item checked. With AmneziaWG pinned the
// select is disabled and the description says why.
const FINGERPRINT_SELECT_WIDTH = 200;

function FingerprintDesktopRow({ value = FROM_SERVER, state = 'calm', engine = 'auto' }) {
  const awg = engine === 'awg';
  return (
    <DescribedRow
      label={TLS_FINGERPRINT.label}
      description={awg ? TLS_FINGERPRINT.awg : TLS_FINGERPRINT.description}
      control={<SettingsSelect value={value} options={fingerprintOptions(engine)} state={awg ? 'disabled' : state} width={FINGERPRINT_SELECT_WIDTH} />}
    />
  );
}

// The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet
// of the names, as Language does — the list is too long to open in place.
function FingerprintRow({ value = FROM_SERVER, state }) {
  return <SettingsGroupRow icon={TLS_FINGERPRINT.icon} label={TLS_FINGERPRINT.label} value={value} trail="link" state={state} />;
}

function FingerprintChoices({ value = FROM_SERVER, engine = 'auto' }) {
  return (
    <div role="menu" aria-label={TLS_FINGERPRINT.label} style={{ display: 'flex', flexDirection: 'column' }}>
      {fingerprintOptions(engine).map((label) => <MenuItem key={label} label={label} checked={label === value} />)}
    </div>
  );
}

function FingerprintSheet({ value = FROM_SERVER }) {
  return <Sheet title={TLS_FINGERPRINT.label} icon={TLS_FINGERPRINT.icon} close={false} maxHeight={PHONE_SHEET_MAX}><FingerprintChoices value={value} /></Sheet>;
}

// The Connection tab (advanced only): three described rows, each ending in its toggle, the TLS fingerprint
// (`fingerprint`: its value, the select's state, the engine whose names it offers), then the row of how
// updates download (`updates`, the route), which opens its drawer.
function ConnectionRows({ values = CONNECTION_DEFAULTS, fingerprint = {}, updates = 'direct' }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column' }}>
      {Object.entries(CONNECTION_SETTINGS).map(([id, s]) => (
        <DescribedRow key={id} label={s.label} description={s.description} danger={s.danger} control={<Toggle on={values[id]} />} />
      ))}
      <FingerprintDesktopRow {...fingerprint} />
      <UpdatesDesktopRow route={updates} />
    </div>
  );
}

// The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under
// the label — the description in muted-fg, or the danger note in danger.
function ConnectionRow({ id, on = CONNECTION_DEFAULTS[id] }) {
  const s = CONNECTION_SETTINGS[id];
  return <SettingsGroupRow icon={s.icon} label={s.label} description={s.description || s.danger} tone={s.danger ? 'var(--danger)' : undefined} control={<Toggle on={on} />} />;
}

// ── K15: how the phone downloads updates ──

// On Android the app's own traffic stays outside the tunnel, so subscriptions, routing profiles and geo
// files download directly unless this setting routes them (B-0315); Windows has it too, for a proxy of the
// user's own. Advanced only — the desktop's Connection tab, the phone's CONNECTION in Advanced: in Standard
// they always try Auto across all of the user's servers, and the row is not shown. The strings are drafts.
const UPDATES_ROUTE = { icon: 'download', label: 'Download updates', description: 'Subscriptions and geo files' };
const UPDATES_ROUTES = { direct: 'Direct', proxy: 'Through my proxy', server: 'Through a server' };
const UPDATES_PROXY = { value: 'socks5://me:pw@10.0.0.2:1080', placeholder: 'socks5://host:port', formats: 'http://, https://, socks5://' };
const UPDATES_SERVERS = {
  picked: { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', provider: 'Glitch VPN', ping: 87 },
  providerAuto: { title: 'Auto', balancing: true, provider: 'Glitch VPN', ping: 87 },
};
// The notice when the chosen server goes, over Settings once the sheet is closed or on the next refresh:
// a provider's server gone on a refresh falls back to that provider's Auto, a server of the user's own the
// user deleted to Direct.
const UPDATES_RESET = { provider: 'Updates now go through Glitch VPN Auto', own: 'Updates now go directly' };

// The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the
// setting's sheet.
function UpdatesRouteRow({ route = 'direct', state }) {
  return <SettingsGroupRow icon={UPDATES_ROUTE.icon} label={UPDATES_ROUTE.label} value={UPDATES_ROUTES[route]} trail="link" state={state} />;
}

// Desktop: a described row of the Connection tab — the label, «Subscriptions and geo files», and at the end
// the current route in body muted-fg and › 12; the whole row opens the drawer, so the drawer does not repeat
// the description.
function UpdatesDesktopRow({ route = 'direct' }) {
  const control = (
    <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
      <span style={{ ...T.body, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{UPDATES_ROUTES[route]}</span>
      <Icon name="arrow_forward_ios" size={12} color="var(--muted-fg)" />
    </span>
  );
  return <DescribedRow label={UPDATES_ROUTE.label} description={UPDATES_ROUTE.description} control={control} />;
}

// What the chosen route holds, under its choice row and inset to its label (the row's 12, the radio 16 and
// the gap 12): the proxy's F2 field in code, credentials inside the address, with the schemes 4 under it in
// body-s muted-fg as the field's message line (danger on an error); or the chosen server as the home's
// select-server-btn on a surface2 plate, as the What applies sheet shows one — a tap opens the picker in
// the same sheet.
const CHOICE_INSET = 40;

function UpdatesProxyField({ value = UPDATES_PROXY.value, error }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
      <Field type="config" state={error ? 'error' : 'default'} value={value} placeholder={UPDATES_PROXY.placeholder} messageLine={false} />
      <span style={error ? SET_DANGER : SET_DESCRIPTION}>{error || UPDATES_PROXY.formats}</span>
    </div>
  );
}

// The desktop's button ends in «Change» (32), the phone's in ›.
const UpdatesServerButton = ({ server = UPDATES_SERVERS.picked, desktop = false }) => (
  <SelectServerBtn variant={desktop ? 'desktop' : 'mobile'} title={server.title} flag={server.flag} balancing={server.balancing} provider={server.provider} ping={server.ping} style={{ background: 'var(--surface2)' }} />
);

// The container's body: on the phone the line saying what downloads, then the three routes as K16 choice
// rows, the chosen one carrying its proxy or its server.
function UpdatesChoices({ route = 'direct', server, error, desktop = false }) {
  const extra = { proxy: <UpdatesProxyField error={error} />, server: <UpdatesServerButton server={server} desktop={desktop} /> }[route];
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      {!desktop && <span style={SET_DESCRIPTION}>{UPDATES_ROUTE.description}</span>}
      <div role="radiogroup" style={{ display: 'flex', flexDirection: 'column', gap: LIST_GAP, minWidth: 0 }}>
        {Object.entries(UPDATES_ROUTES).map(([id, label]) => (
          <div key={id} style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
            <ChoiceRow label={label} selected={id === route} />
            {id === route && extra && <div style={{ paddingLeft: CHOICE_INSET, paddingRight: 12, minWidth: 0 }}>{extra}</div>}
          </div>
        ))}
      </div>
    </div>
  );
}

// The setting's F6 sheet, without × on the phone. `picker`: the server button replaced the content with the
// home's choose-provider (K10) under ←; a provider leads on to its servers (K11) the same way.
function UpdatesSheet({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <Sheet title="Choose a provider" back close={false} maxHeight={PHONE_SHEET_MAX}>
        <ProviderList selected="Glitch VPN" />
      </Sheet>
    );
  }
  return (
    <Sheet title={UPDATES_ROUTE.label} close={false} maxHeight={PHONE_SHEET_MAX}>
      <UpdatesChoices route={route} server={server} />
    </Sheet>
  );
}

// The setting's F12 drawer on the desktop; `picker` as the sheet's.
function UpdatesDrawer({ route = 'direct', server, picker = false }) {
  if (picker) {
    return (
      <RightDrawer title="Choose a provider" back>
        <ProviderList selected="Glitch VPN" />
      </RightDrawer>
    );
  }
  return (
    <RightDrawer title={UPDATES_ROUTE.label}>
      <UpdatesChoices route={route} server={server} desktop />
    </RightDrawer>
  );
}

// The background-download switch as a row of the phone's CONNECTION group: icon, label, toggle, 48.
function WifiOnlyRow({ on = false }) {
  return <SettingsGroupRow icon={BACKGROUND_WIFI_ONLY.icon} label={BACKGROUND_WIFI_ONLY.label} control={<Toggle on={on} />} />;
}

// The phone's CONNECTION section: one F19 group. Advanced holds HWID, IPv6 and UDP, the TLS fingerprint and
// the Xray and Mihomo balancer strategies (K14), which the phone, with no engine control, keeps here; then
// the background-download switch, the one row of both depths; in Advanced, last, the row of how updates
// download. `updates`: the route, or null in Standard, which shows the background-download switch alone.
// What Advanced set stays in force in Standard: the rows are hidden, their values are not reset.
function ConnectionGroup({ values = CONNECTION_DEFAULTS, wifiOnly = false, updates = null, fingerprint = FROM_SERVER }) {
  const advanced = Boolean(updates);
  return (
    <SettingsGroup>
      {advanced && Object.keys(CONNECTION_SETTINGS).map((id) => (
        <ConnectionRow key={id} id={id} on={values[id]} />
      ))}
      {advanced && <FingerprintRow value={fingerprint} />}
      {advanced && <BalancerStrategyRow engine="xray" />}
      {advanced && <BalancerStrategyRow engine="mihomo" />}
      <WifiOnlyRow on={wifiOnly} />
      {advanced && <UpdatesRouteRow route={updates} />}
    </SettingsGroup>
  );
}

XP.specs.K15 = () => (
  <Spec>
    <Specimen caption="F3 toggler и чекбокс — реплики system.jsx: calm / hover / focus / disabled, выкл и вкл">
      <Stage padding={16}>
        <SpecGrid
          columns={['calm', 'hover', 'focus', 'disabled']}
          labelWidth={96}
          colWidth={72}
          rows={[
            { label: 'toggler off', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Toggle state={s} />) },
            { label: 'toggler on', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Toggle on state={s} />) },
            { label: 'checkbox off', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Checkbox state={s} />) },
            { label: 'checkbox on', cells: ['calm', 'hover', 'focus', 'disabled'].map((s) => <Checkbox on state={s} />) },
          ]}
        />
      </Stage>
    </Specimen>
    <Specimen caption="Connection · desktop advanced — значения по умолчанию: HWID вкл, IPv6 выкл, UDP выкл, TLS fingerprint — From the server, Download updates — Direct">
      <Stage platform="desktop" width={DESKTOP_ADVANCED_BODY + 32} padding="4px 16px">
        <ConnectionRows />
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="TLS fingerprint · desktop — селект открыт (Engine Auto: имена, общие для обоих движков) / Engine Xray-Core: выбран chrome / Engine AmneziaWG: недоступен">
        <Stage platform="desktop" width={DESKTOP_ADVANCED_BODY + 32} padding="4px 16px">
          <div style={{ display: 'flex', flexDirection: 'column' }}>
            <FingerprintDesktopRow state="open" />
            <div style={{ height: 368 }} />
            <FingerprintDesktopRow value="chrome" engine="xray" />
            <FingerprintDesktopRow engine="awg" />
          </div>
        </Stage>
      </Specimen>
      <Specimen caption="TLS fingerprint · телефон, Advanced — строка CONNECTION со значением и › / под курсором; шторка F6 без × — имена пунктами F18 48, текущий отмечен">
        <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start' }}>
          <Stage width={PHONE_COLUMN + 32} padding={16}>
            <SettingsGroup>
              <FingerprintRow />
              <FingerprintRow value="chrome" state="hover" />
            </SettingsGroup>
          </Stage>
          <Stage width={390} padding={0} style={{ position: 'relative', height: 720, overflow: 'hidden' }}>
            <FingerprintSheet value="chrome" />
          </Stage>
        </div>
      </Specimen>
    </div>
    <Specimen caption="CONNECTION · phone — одна группа F19: Standard — только фоновые загрузки; Advanced — HWID, IPv6, UDP, TLS fingerprint, стратегии, фоновые загрузки, Download updates (переход Routing — следующий блок, K21)">
      <Stage width={PHONE_COLUMN * 2 + 56} padding={16}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup /></Section></div>
          <div style={{ width: PHONE_COLUMN }}><Section title="Connection"><ConnectionGroup updates="direct" /></Section></div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Download updates · строка CONNECTION, Advanced — значение и ›; под курсором">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <UpdatesRouteRow />
            <UpdatesRouteRow route="proxy" />
            <UpdatesRouteRow route="server" state="hover" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Direct">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 330, overflow: 'hidden' }}>
          <UpdatesSheet />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Through my proxy: поле адреса под выбором">
        <Stage width={390} padding={0} style={{ position: 'relative', height: 410, overflow: 'hidden' }}>
          <UpdatesSheet route="proxy" />
        </Stage>
      </Specimen>
      <Specimen caption="шторка — Through a server: кнопка сервера под выбором; ниже — Auto провайдера">
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <Stage width={390} padding={0} style={{ position: 'relative', height: 400, overflow: 'hidden' }}>
            <UpdatesSheet route="server" />
          </Stage>
          <Stage width={390} padding={16} style={SET_SURFACE}>
            <div style={{ paddingLeft: CHOICE_INSET }}>
              <UpdatesServerButton server={UPDATES_SERVERS.providerAuto} />
            </div>
          </Stage>
        </div>
      </Specimen>
      <Specimen caption="Сброс выбора — тост F8 warning: сервер провайдера пропал / свой сервер удалён">
        <Stage width={PHONE_COLUMN + 32} padding={16}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
            <Toast tone="warning" title={UPDATES_RESET.provider} width={PHONE_COLUMN} />
            <Toast tone="warning" title={UPDATES_RESET.own} width={PHONE_COLUMN} />
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Desktop',
          items: [
            'Вкладка Connection — только advanced. Три строки с описанием (K13): подпись 240, описание body-s muted-fg, тоглер F3 в конце. В simple вкладки нет, а значения, заданные в advanced, остаются в силе (B-0368).',
            'Описание — одна короткая строка: HWID «Lets providers enforce device limits», IPv6 «Prevents IPv6 leaks». У Disable UDP описания нет, только строка в danger — «Breaks QUIC, DoH and WebRTC».',
            'По умолчанию HWID включён, IPv6 и UDP не отключены.',
            'Под Disable UDP — «TLS fingerprint» (B-0132, ЧЕРНОВИК): строка с описанием «Replaces the one each server sets» и в конце селект K14 200 × 32. По умолчанию «From the server» — каждый сервер берёт отпечаток из своей ссылки; дальше — имена uTLS движка (fingerprintsFor): при Engine Auto — общие для Xray-Core и Mihomo (chrome, firefox, safari, ios, android, edge, 360, qq, random, randomized), чтобы выбор держался на любом движке; при закреплённом движке — его список (у Xray ещё randomizednoalpn, unsafe; у Mihomo chrome120, firefox120, safari16). Открыт — панель F18 под полем по его ширине, пункты 32, текущий с check accent-green. При Engine AmneziaWG отпечатков нет: селект 0.4, описание «Not used by AmneziaWG».',
            'Выбор провайдера в деталях подписки (CONNECTION, «From the settings» по умолчанию) перекрывает настройку для серверов этого провайдера (B-0133). Имя, которого движок подключения не знает, не передаётся: сервер берёт отпечаток из ссылки. В simple вкладки Connection нет — отпечаток из ссылки или от провайдера.',
            'Последняя строка, под TLS fingerprint, — «Download updates» с описанием «Subscriptions and geo files» и в конце текущим значением body muted и › 12 (B-0315, ЧЕРНОВИК): вся строка открывает дровер F12 «Download updates» с теми же вариантами, что шторка телефона, — строки выбора 40 без зазора, поле прокси и кнопка сервера с «Change» под выбранным вариантом с отступом до подписи; строки описания в дровере нет — она на строке. «Change» заменяет содержимое дровера выбором провайдера с ← (SS3, SS4).',
          ],
        },
        {
          t: 'Телефон',
          items: [
            'Секция CONNECTION — один блок, группа настроек F19. В Standard в нём одна строка — Background downloads on Wi-Fi only. В Advanced: Share HWID with providers, Disable IPv6, Disable UDP — строки 56 с иконкой, подписью, строкой описания и тоглером; у UDP строка в danger; под ними TLS fingerprint; затем Xray balancer и Mihomo balancer (K14), строки 48 со значением и ⌄; за ними Background downloads on Wi-Fi only и последней — Download updates. Переход Routing — следующий блок через 24 (K21).',
            'HWID, IPv6, UDP и стратегии балансировщика — настройки Advanced (B-0368), на телефоне и на desktop. Что задано в Advanced, остаётся в силе в Standard: строки скрыты, значения не сбрасываются; стратегия, выбранная в Advanced, решает, как выбирает Auto и в Standard. Standard о скрытой включённой настройке ничего не пишет — ни строки, ни метки, как simple на desktop не пишет о вкладке Connection.',
            'Телефон: после стратегий балансировщика строка 48 блока CONNECTION «Background downloads on Wi-Fi only» (ЧЕРНОВИК, B-0324) — общая настройка приложения, в обеих глубинах: по умолчанию выключена — фоновое обновление geo-файлов идёт в любой сети; включена — ждёт Wi-Fi (сеть без лимита). Загрузка, начатая пользователем (Обновить, новое правило), идёт в любой сети всегда. Иконка mobiledata_arrows, тоглер F3; нажатие на всю строку переключает. Своей вкладки General на телефоне нет — главная настроек и есть общие настройки, а INTERFACE — только вид; поэтому строка стоит рядом с Download updates, второй настройкой загрузок. На desktop переключателя нет: desktop всегда считается сетью без лимита и качает в фоне в любой сети.',
            'Телефон, только Advanced: под Disable UDP строка 48 «TLS fingerprint» (иконка shield_lock), справа значение и › 12; нажатие поднимает шторку F6 без × «TLS fingerprint», как Language: «From the server» и имена пунктами F18 48, текущий с check accent-green; выбор применяется и закрывает шторку. Движка на телефоне не выбрать — список как при Engine Auto. В Standard строки нет.',
            'Иконки: person_alert, globe_2_question, phone_cancel. Тоглер и чекбокс — реплики F3 в system.jsx; переключение — по всей строке, у неё hover и pressed F19.',
          ],
        },
        {
          t: 'Загрузка обновлений (телефон, B-0315)',
          items: [
            'На Android приложение вне туннеля, поэтому подписки, профили маршрутизации и geo-файлы качаются напрямую. Только в Advanced последней строкой блока CONNECTION, под «Background downloads on Wi-Fi only», — «Download updates», 48, иконка download, справа текущее значение (Direct, Through my proxy, Through a server) и › 12. Нажатие поднимает шторку F6 без ×. Строки — ЧЕРНОВИКИ.',
            'Шторка «Download updates»: строка body-s muted «Subscriptions and geo files», через 12 три строки выбора K16 через 8 — радио, подпись; выбор применяется сразу, футера нет. Под выбранным вариантом — то, что он держит, с отступом до подписи (40): у Through my proxy поле F2 в code — адрес прокси одной строкой со схемой, логин и пароль внутри (socks5://user:pass@host:port), через 4 строка схем «http://, https://, socks5://» — она же строка сообщения поля, при ошибке на её месте причина в danger; у Through a server — выбранный сервер кнопкой главной (select-server-btn на плашке surface2, как в What applies): флаг, сервер, провайдер, пинг, ›. Сервер — часть варианта, а не отдельная настройка.',
            'Кнопка сервера заменяет содержимое той же шторки выбором с главной: Choose a provider с ←, затем серверы провайдера с ← (K10, K11); выбор возвращает к вариантам. Можно взять сервер или Auto провайдера (vpn_lock 16 на месте флага). Выбор держится, пока его не сменят.',
            'Сервер провайдера пропал при обновлении подписки — выбор становится Auto этого провайдера, тост F8 warning «Updates now go through Glitch VPN Auto»; свой сервер пользователь удалил — выбор становится Direct, тост «Updates now go directly». Тосты без действия, 3 с, над настройками — после закрытия шторки или при следующем обновлении.',
            'В Standard строки нет: обновления всегда идут через Auto по всем серверам пользователя. На Windows та же настройка — вкладка Connection, дровер (Desktop).',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  CONNECTION_SETTINGS,
  CONNECTION_DEFAULTS,
  TLS_FINGERPRINTS,
  FROM_SERVER,
  tlsFingerprintsFor,
  FingerprintDesktopRow,
  FingerprintRow,
  FingerprintChoices,
  FingerprintSheet,
  ConnectionRows,
  ConnectionRow,
  ConnectionGroup,
  WifiOnlyRow,
  UPDATES_SERVERS,
  UPDATES_RESET,
  UpdatesRouteRow,
  UpdatesProxyField,
  UpdatesServerButton,
  UpdatesChoices,
  UpdatesSheet,
  UpdatesDesktopRow,
  UpdatesDrawer,
});
