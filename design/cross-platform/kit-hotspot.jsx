// Cross-platform app — K37, the Wi-Fi hotspot (B-0486, Windows only): Windows Mobile Hotspot started from the VPN
// adapter's connection, so whatever joins it goes through the tunnel and the user's routing. Its switch is the last
// row of the connection mode's block in Settings › Connection (K15, HotspotSwitchRow); while the switch is on, the
// rail carries the hotspot's screen (K2), drawn here: the hotspot's state, its network — name, password, band — and
// the devices on it. The strings are drafts until the copywriter.

const HOTSPOT = {
  name: 'Network name',
  password: 'Password',
  band: 'Band',
  devices: 'Devices',
  retry: 'Retry',
  block: 'Block',
  unblock: 'Unblock',
  blocked: 'Blocked',
  unnamed: 'Unnamed device',
  none: 'No devices connected',
  // Windows lets at most 8 devices join.
  limit: 8,
  count: (n) => `${n} of 8`,
  nameLimit: 32,
  passwordShort: 'At least 8 characters',
};

// The hotspot's state, the second line of its block's first row, in the state's colour: the words of a state are
// its -fg shade, as K22's status.
const HOTSPOT_STATES = {
  running: { label: 'Running', color: 'var(--accent-green-fg)' },
  starting: { label: 'Starting…', color: 'var(--warning-fg)' },
  waiting: { label: 'Starts when the VPN connects', color: 'var(--muted-fg)' },
  error: { label: "Couldn't start", color: 'var(--danger-fg)' },
};

// Why it did not start, in a few words: Windows' tethering status, or the message Windows gives with it.
const HOTSPOT_ERRORS = {
  wifiOff: 'Wi-Fi is off',
  busy: 'Wi-Fi adapter is busy',
  noAdapter: 'No Wi-Fi adapter',
  windows: 'The operation is not supported on this network',
};

// The network as first started: the name is «Glitch» and four characters, so two computers differ; the password
// is 12 lower-case letters and digits without look-alikes (0 o, 1 l), so it is typed on a TV's on-screen keyboard.
const HOTSPOT_NETWORK = { name: 'Glitch 7F3A', password: 'k7rm2xqp9vtd', mask: '********', longName: 'Glitch hotspot, living room TV 2' };
const HOTSPOT_BANDS = [
  { id: 'auto', label: 'Auto' },
  { id: '2.4', label: '2.4 GHz' },
  { id: '5', label: '5 GHz' },
];

// The devices: the host name and the address from the lease, the MAC Windows reports. A blocked device stays listed
// after the others, whether it is on the network or not: the block list is kept.
const HOTSPOT_DEVICES = [
  { name: 'LivingRoom-TV', ip: '192.168.137.12', mac: '5c:e8:83:4a:21:0f' },
  { name: 'PS5-0A3C', ip: '192.168.137.47', mac: '78:c8:81:0a:3c:91' },
  { name: null, ip: '192.168.137.88', mac: '3a:1f:9e:d2:44:07' },
  { name: 'Galaxy-S21', mac: 'a4:6c:f1:9b:02:5e', blocked: true },
];
const HOTSPOT_BLOCKED = HOTSPOT_DEVICES.filter((d) => d.blocked);

// The state row: wifi_tethering and «Wi-Fi hotspot», the state as its second line in the state's colour; a failed
// start reads «Couldn't start» and its reason, and Retry, the F1 secondary compact, stands at the row's end.
function HotspotStateRow({ state = 'running', error = 'wifiOff', retry = 'calm' }) {
  const look = HOTSPOT_STATES[state];
  const words = state === 'error' ? `${look.label}: ${HOTSPOT_ERRORS[error]}` : look.label;
  return (
    <SettingsGroupRow
      density="desktop"
      icon={HOTSPOT_SWITCH.icon}
      label={HOTSPOT_SWITCH.label}
      description={words}
      tone={look.color}
      control={state === 'error' ? <BtnSecondary label={HOTSPOT.retry} size="compact" state={retry} /> : undefined}
    />
  );
}

// The network's rows, each the F19 value row the proxy's panel uses (ProxyValueRow, K15): the label on its line,
// the field 8 under it across the row with its message line. Name is an F2 app-input; Password an F2 field in code,
// masked until shown, with show, regenerate and copy at the label line's end. Band is the K14 segments at the row's
// end, only the bands the adapter has: with one band there is no row.
function HotspotNetworkRows({ name = HOTSPOT_NETWORK.name, nameMessage = '', shown = false, password = HOTSPOT_NETWORK.password, passwordMessage = '', copied = false, band = 'auto', bands = HOTSPOT_BANDS }) {
  return [
    <SettingsGroupValueRow key="name" label={HOTSPOT.name} control>
      <Field type="app-input" state={nameMessage ? 'warning' : 'filled'} value={name} message={nameMessage} />
    </SettingsGroupValueRow>,
    <SettingsGroupValueRow
      key="password"
      label={HOTSPOT.password}
      control
      actions={
        <>
          <IconBtn icon={shown ? 'visibility_off' : 'visibility'} />
          <IconBtn icon="reset" />
          <IconBtn icon="copy" copied={copied} />
        </>
      }
    >
      <Field type="config" singleLine state={passwordMessage ? 'error' : 'filled'} value={shown || passwordMessage ? password : HOTSPOT_NETWORK.mask} message={passwordMessage} />
    </SettingsGroupValueRow>,
    bands.length > 1 && <SettingsGroupRow key="band" density="desktop" label={HOTSPOT.band} control={<Segmented options={bands} selected={band} plate />} />,
  ];
}

// The hotspot's block: the state, then the network. The first block of the screen, with no overline.
function HotspotBlock({ state = 'running', error, retry, ...network }) {
  return (
    <SettingsGroup>
      <HotspotStateRow state={state} error={error} retry={retry} />
      {HotspotNetworkRows(network)}
    </SettingsGroup>
  );
}

// A device's second line: the address and the MAC in code-s, two slots 8 apart with no separator; a blocked device
// shows «Blocked» in place of the address — it has none worth reading, its traffic goes nowhere.
function DeviceFacts({ device }) {
  return (
    <span style={{ display: 'inline-flex', alignItems: 'baseline', flexWrap: 'wrap', columnGap: 8 }}>
      {device.blocked ? <span>{HOTSPOT.blocked}</span> : <span style={T.codeS}>{device.ip}</span>}
      <span style={T.codeS}>{device.mac}</span>
    </span>
  );
}

// A device: an F19 row of 48 — `devices` 16 (a blocked one `block`), the host name in row-title («Unnamed
// device» when the lease gives none), the facts as its second line, Block or Unblock, the F1 secondary compact, at
// its end. The row itself does nothing, so it takes no hover; the button does.
function DeviceRow({ device, action = 'calm' }) {
  return (
    <SettingsGroupRow
      density="desktop"
      icon={device.blocked ? 'block' : 'devices'}
      label={device.name || HOTSPOT.unnamed}
      value={<DeviceFacts device={device} />}
      control={<BtnSecondary label={device.blocked ? HOTSPOT.unblock : HOTSPOT.block} size="compact" state={action} />}
    />
  );
}

// DEVICES: the overline and, at its line's end, how many are on the network of 8 (Windows' count: a blocked device
// on the network holds a place); the rows in one F19 block. None — one line «No devices connected», body muted-fg,
// no block. While the hotspot does not run only the kept blocked devices stand, with no count; with none, no section.
function HotspotDevices({ devices = HOTSPOT_DEVICES, running = true, hovered = null }) {
  const listed = running ? devices : devices.filter((d) => d.blocked);
  if (!running && listed.length === 0) return null;
  const on = devices.filter((d) => !d.blocked || d.ip).length;
  const count = running && on > 0 ? <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{HOTSPOT.count(on)}</span> : undefined;
  return (
    <Section title={HOTSPOT.devices} trailing={count}>
      {listed.length ? (
        <SettingsGroup>
          {listed.map((d, i) => (
            <DeviceRow key={d.mac} device={d} action={i === hovered ? 'hover' : 'calm'} />
          ))}
        </SettingsGroup>
      ) : (
        <span style={{ ...T.body, color: 'var(--muted-fg)' }}>{HOTSPOT.none}</span>
      )}
    </Section>
  );
}

// The screen's content, in the page's 640 column: the hotspot's block, 24, the devices.
function HotspotPage({ state = 'running', devices = HOTSPOT_DEVICES, hovered, ...block }) {
  return (
    <Sections>
      <HotspotBlock state={state} {...block} />
      <HotspotDevices devices={devices} running={state === 'running'} hovered={hovered} />
    </Sections>
  );
}

XP.specs.K37 = () => (
  <Spec>
    <Specimen caption="Переключатель в Settings › Connection · desktop (ЧЕРНОВИК) — последняя строка блока режима: VPN, выключен / VPN, включён / Proxy — только в VPN / нет адаптера / запрещено Windows">
      <Stage platform="desktop" width={SETTINGS_COLUMN * 2 + 56} padding={16}>
        <div style={{ display: 'grid', gridTemplateColumns: `${SETTINGS_COLUMN}px ${SETTINGS_COLUMN}px`, gap: 24, alignItems: 'start' }}>
          <ConnectionModeGroup platform="windows" density="desktop" />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ on: true }} />
          <ConnectionModeGroup mode="proxy" platform="windows" density="desktop" hotspot={{ on: true }} />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ unavailable: 'noAdapter' }} />
          <ConnectionModeGroup platform="windows" density="desktop" hotspot={{ unavailable: 'policy' }} />
        </div>
      </Stage>
    </Specimen>
    <Specimen caption="Строка состояния — работает / запускается / ждёт VPN / не запустилась, с причиной и Retry">
      <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
        <SettingsGroup>
          <HotspotStateRow state="running" />
          <HotspotStateRow state="starting" />
          <HotspotStateRow state="waiting" />
          <HotspotStateRow state="error" />
        </SettingsGroup>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Сеть — пароль показан и скопирован / имя у предела 32 байт, пароль короче 8 / адаптер с одним диапазоном — строки Band нет">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock shown copied /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock name={HOTSPOT_NETWORK.longName} nameMessage={`${HOTSPOT.nameLimit}/${HOTSPOT.nameLimit}`} password="k7rm2x" passwordMessage={HOTSPOT.passwordShort} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock bands={HOTSPOT_BANDS.slice(1, 2)} /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Устройства — три в сети и одно заблокированное, Block под курсором / в сети никого / не работает: только заблокированные, без счёта">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices hovered={1} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices devices={[]} /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotDevices running={false} /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <SpecRules
      columns={3}
      rules={[
        {
          t: 'Что это и где включается (B-0486, ЧЕРНОВИК)',
          items: [
            'Только Windows, только desktop. Точка доступа — Windows Mobile Hotspot, запущенная от подключения VPN-адаптера: всё, что к ней подключилось, идёт через туннель и маршрутизацию пользователя. Вне туннеля трафик клиентов не уходит никогда: точка работает только при подключённом VPN в режиме VPN — запускается с подключением и останавливается с ним.',
            'Переключатель «Wi-Fi hotspot» (иконка wifi_tethering) — последняя строка блока режима подключения на вкладке Connection, в simple и в advanced (K15, NS14): под строкой режима, а в режиме прокси — под строкой Proxy. Зависимость от режима видна рядом: выбрали Proxy или System proxy — тоглер 0.4, выключен, второй строкой «Only in VPN mode» (NS12, NP35); выбор хранится и возвращается с VPN. В строке только тоглер (правило «A setting’s own controls»): имя, пароль и устройства — на экране точки доступа. Описания нет: «Wi-Fi hotspot» — термин, а что он делится VPN, говорит место строки.',
            'Где Windows точку доступа не даёт, тоглер так же заперт и выключен, причина — второй строкой, несколько слов: нет адаптера Wi-Fi — «No Wi-Fi adapter» (NS15); по возможности тетеринга Windows — «Not supported by the Wi-Fi adapter», «Turned off by your organization» (групповая политика, NP36), «Not available in this edition of Windows». Причину пишем всегда, как у запертого Auth (K15).',
            'Отвергнуто: отдельный блок под блоком режима — блок из одной строки читается как отдельная настройка, а зависимость от режима теряется; строка в блоке настроек подключения advanced — в simple её бы не было; строка со значением и › в дровер — у точки доступа свой экран в навигации, второй вход в те же поля в списке не нужен (так решил человек).',
          ],
        },
        {
          t: 'Экран (HS1–HS5, HP1)',
          items: [
            'Пока переключатель включён, в rail перед Settings — пункт wifi_tethering (K2), в simple и в advanced; он открывает экран. Раскладка — страница настроек: колонка 640 у левого края, отступ 24, блоки F19 через 24; в simple внизу статус-бар, как везде. Заголовка нет, как у Home и Info: место называет пункт rail.',
            'Первый блок — сама точка доступа: строка состояния, затем Network name, Password и Band. Строка состояния — wifi_tethering и «Wi-Fi hotspot», состояние второй строкой в своём цвете, как статус K22: «Running» (accent-green-fg), «Starting…» (warning-fg), «Starts when the VPN connects» (muted-fg: переключатель включён, VPN не подключён), «Couldn’t start: Wi-Fi is off» (danger-fg) и F1 secondary compact «Retry» в конце строки. Отвергнуто: состояние подписью и значок в его цвете — у строки F19 значок всегда цвета подписи, новый вариант строки ради одного экрана не нужен. Причины — из статуса тетеринга Windows: «Wi-Fi is off», «Wi-Fi adapter is busy», «No Wi-Fi adapter», иначе сообщение, которое Windows даёт со статусом. Retry запускает снова; следующее подключение VPN тоже.',
            'Второй блок — DEVICES (ниже). Переключателя на экране нет: выключить на экране значило бы убрать экран из-под курсора, и у одной настройки было бы два контрола. Отвергнуто: заголовок display «Wi-Fi hotspot» над блоком — повторяет пункт rail; карточка SettingCard со статусом в шапке — поля в карточке становятся вторым уровнем контейнеров; QR для входа в сеть (WIFI:…) — не просили, а телевизор и приставка его не прочтут.',
          ],
        },
        {
          t: 'Сеть и устройства',
          items: [
            'Network name — поле F2 app-input во всю строку со строкой сообщения; до 32 байт UTF-8 (кириллица — 2 байта на букву), с 80 % — счётчик байт в строке сообщения, у предела — предупреждение F2 и ввод не принимается. Password — поле F2 в code одной строкой, скрыто «********», пока не нажат show; справа в строке подписи visibility, reset (сгенерировать заново) и copy, копию подтверждает сама кнопка. WPA2, обязателен, от 8 символов: короче — ошибка «At least 8 characters» после потери фокуса, открытой сети нет. Пароль генерируется при первом запуске: 12 строчных букв и цифр без похожих (0 o, 1 l) — его вводят пультом. Имя по умолчанию — «Glitch» и четыре знака, чтобы два компьютера различались.',
            'Поле пишется при потере фокуса, как в панели Proxy (K15); пока точка работает, Windows перезапускает её с новыми именем или паролем: состояние «Starting…», устройства подключаются заново. Band — сегменты K14 на плашке surface2 в конце строки: Auto, 2.4 GHz, 5 GHz — только диапазоны, которые даёт адаптер; с одним диапазоном строки нет (отвергнуто: сегмент 5 GHz 0.4 — подсказка о причине видна только под курсором).',
            'DEVICES — overline, в конце его строки «3 of 8» (body-s muted-fg): сколько в сети из 8, по счёту Windows — заблокированное устройство в сети тоже занимает место. Строка устройства — F19 48: devices 16, имя хоста из аренды в row-title («Unnamed device», если имени нет), второй строкой адрес и MAC в code-s двумя слотами через 8, без разделителя; в конце F1 secondary compact «Block». Строка сама ничего не делает и не подсвечивается. Отключить устройство Windows не умеет, поэтому блокировка своя: трафик устройства сбрасывается, оно остаётся в списке после остальных — значок block, второй строкой «Blocked» и MAC — и «Unblock» возвращает его. Список блокировок хранится: заблокированное устройство видно, даже когда его нет в сети, и снова сброшено, когда подключится.',
            'Никого нет — одна строка «No devices connected» body muted-fg, без блока (HS2). Точка не работает — устройств нет: стоят только заблокированные, без счёта (HS3), а нет и их — секции нет (HS4, HS5). Отвергнуто: ⋮ с одним пунктом Block — меню из одного пункта; иконка block без слова — у действия, которое отрезает устройство, должно быть имя.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  HOTSPOT,
  HOTSPOT_STATES,
  HOTSPOT_ERRORS,
  HOTSPOT_NETWORK,
  HOTSPOT_BANDS,
  HOTSPOT_DEVICES,
  HOTSPOT_BLOCKED,
  HotspotStateRow,
  HotspotNetworkRows,
  HotspotBlock,
  DeviceFacts,
  DeviceRow,
  HotspotDevices,
  HotspotPage,
});
