// Cross-platform app — K37, the Wi-Fi hotspot (B-0486, Windows only): Windows Mobile Hotspot, running while its switch
// is on whatever the tunnel does. While the tunnel is up whatever joins it goes through the tunnel and the user's
// routing; while it is down «Block connections without VPN» decides: no internet, or out directly. Its switch is the last
// row of the connection mode's block in Settings › Connection (K15, HotspotSwitchRow); while the switch is on, the
// rail carries the hotspot's screen (K2), drawn here: the hotspot's state with its one action, its network — name,
// password, band — as one F19 facts row that opens the network's panel, the block switch, the Share Wi-Fi panel with
// the code that joins the network, and the devices on it. The strings are drafts until the copywriter.

const HOTSPOT = {
  name: 'Network name',
  password: 'Password',
  band: 'Band',
  devices: 'Devices',
  retry: 'Retry',
  share: 'Share Wi-Fi',
  blockWithoutVpn: 'Block connections without VPN',
  network: 'Wi-Fi network',
  save: 'Save',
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
// its -fg shade, as K22's status. Running with the tunnel down says what the devices get: no internet (the block
// switch on) or the internet without VPN (off), both in the warning's words.
const HOTSPOT_STATES = {
  running: { label: 'Running', color: 'var(--accent-green-fg)' },
  blocked: { label: 'Running without internet', color: 'var(--warning-fg)' },
  direct: { label: 'Running without VPN', color: 'var(--warning-fg)' },
  starting: { label: 'Starting…', color: 'var(--warning-fg)' },
  error: { label: "Couldn't start", color: 'var(--danger-fg)' },
};
// The states the network is on the air in, so Share Wi-Fi is there and the devices are counted.
const HOTSPOT_ON_AIR = ['running', 'blocked', 'direct'];
// Running is told by the tunnel and the block switch.
const hotspotState = (state, tunnel, blockWithoutVpn) => (state === 'running' && !tunnel ? (blockWithoutVpn ? 'blocked' : 'direct') : state);

// Why it did not start, in a few words: Windows' tethering status, or the message Windows gives with it.
const HOTSPOT_ERRORS = {
  wifiOff: 'Wi-Fi is off',
  busy: 'Wi-Fi adapter is busy',
  noAdapter: 'No Wi-Fi adapter',
  windows: 'The operation is not supported on this network',
};

// The network as first started: the name is «Glitch» and four characters, so two computers differ; the password
// is 12 lower-case letters and digits without look-alikes (0 o, 1 l), so it is typed on a TV's on-screen keyboard.
const HOTSPOT_NETWORK = { name: 'Glitch 7F3A', password: 'k7rm2xqp9vtd', mask: '********', longName: 'Glitch hotspot, living room TV 2', edited: 'Glitch living room' };
const HOTSPOT_BANDS = [
  { id: 'auto', label: 'Auto' },
  { id: '2.4', label: '2.4 GHz' },
  { id: '5', label: '5 GHz' },
];
const bandLabel = (band) => HOTSPOT_BANDS.find((b) => b.id === band).label;

// The text the Share Wi-Fi code carries: the standard a phone's camera reads (WPA, the name, the password), with
// \ ; , : " in the name or the password escaped by a backslash.
const wifiQrText = (name, password) => {
  const escape = (text) => text.replace(/([\\;,:"])/g, '\\$1');
  return `WIFI:T:WPA;S:${escape(name)};P:${escape(password)};;`;
};

// The devices: the host name and the address from the lease, the MAC Windows reports. A blocked device stays listed
// after the others, whether it is on the network or not: the block list is kept.
const HOTSPOT_DEVICES = [
  { name: 'LivingRoom-TV', ip: '192.168.137.12', mac: '5c:e8:83:4a:21:0f' },
  { name: 'PS5-0A3C', ip: '192.168.137.47', mac: '78:c8:81:0a:3c:91' },
  { name: null, ip: '192.168.137.88', mac: '3a:1f:9e:d2:44:07' },
  { name: 'Galaxy-S21', mac: 'a4:6c:f1:9b:02:5e', blocked: true },
];
const HOTSPOT_BLOCKED = HOTSPOT_DEVICES.filter((d) => d.blocked);

// The state's one action, at the state row's end: an F1 secondary, 32 (the desktop's --control), in every state —
// on the air, with the tunnel up or down, «Share Wi-Fi» with qr_code; starting, the same disabled, so the row does
// not change when the network comes up; a failed start, «Retry».
function HotspotStateAction({ state, action = 'calm' }) {
  if (HOTSPOT_ON_AIR.includes(state)) return <BtnSecondary label={HOTSPOT.share} icon="qr_code" state={action} />;
  if (state === 'starting') return <BtnSecondary label={HOTSPOT.share} icon="qr_code" state="disabled" />;
  return <BtnSecondary label={HOTSPOT.retry} state={action} />;
}

// The state row: «Wi-Fi hotspot», the state as its second line in the state's colour, the state's action at the
// row's end; a failed start reads «Couldn't start» and its reason. No lead glyph: the block's rows start on one
// edge, and the rail's item already carries wifi_tethering.
function HotspotStateRow({ state = 'running', error = 'wifiOff', action = 'calm' }) {
  const look = HOTSPOT_STATES[state];
  const words = state === 'error' ? `${look.label}: ${HOTSPOT_ERRORS[error]}` : look.label;
  return (
    <SettingsGroupRow
      density="desktop"
      label={HOTSPOT_SWITCH.label}
      description={words}
      tone={look.color}
      control={<HotspotStateAction state={state} action={action} />}
    />
  );
}

// The network on the screen: one F19 facts row — Network name, Password masked in code (read whole in Share Wi-Fi
// or in the panel), Band — and one › on its centre line; the whole row opens the «Wi-Fi network» panel on this
// screen. Band only where the adapter has more than one band. `state`: calm, hover, pressed, focus.
function HotspotNetworkRow({ name = HOTSPOT_NETWORK.name, band = 'auto', bands = HOTSPOT_BANDS, state = 'calm' }) {
  return (
    <SettingsGroupFactsRow
      label={HOTSPOT.network}
      state={state}
      facts={[
        { label: HOTSPOT.name, value: name },
        { label: HOTSPOT.password, value: HOTSPOT_NETWORK.mask, code: true },
        bands.length > 1 && { label: HOTSPOT.band, value: bandLabel(band) },
      ]}
    />
  );
}

// What the devices get while the tunnel is down: an F19 row of 40, the label and the F3 toggler, a press anywhere
// on the row toggles it. On by default — no internet, the Wi-Fi stays; off — out directly, without VPN. While the
// tunnel is up it does nothing: the devices' traffic goes through the tunnel.
function BlockWithoutVpnRow({ on = true, state = 'calm' }) {
  return <SettingsGroupRow density="desktop" label={HOTSPOT.blockWithoutVpn} control={<Toggle on={on} state={state === 'hover' ? 'hover' : 'calm'} />} state={state} />;
}

// The hotspot's block: the state, the network, the block switch. The first block of the screen, with no overline.
// `network`: the network row's state; `tunnel`: whether the VPN's tunnel is up.
function HotspotBlock({ state = 'running', tunnel = true, blockWithoutVpn = true, error, action, network, ...values }) {
  return (
    <SettingsGroup>
      <HotspotStateRow state={hotspotState(state, tunnel, blockWithoutVpn)} error={error} action={action} />
      <HotspotNetworkRow state={network} {...values} />
      <BlockWithoutVpnRow on={blockWithoutVpn} />
    </SettingsGroup>
  );
}

// The network's panel body, the proxy's panel's build (ProxySettings, K15): one F19 block. Network name — the F1
// value row with the F2 app-input across it and its message line (a byte counter from 80 % of 32); Password — the
// value row with the F2 field in code on one line, masked until shown, show, regenerate and copy at the label line's
// end; Band — the K14 segments at the row's end, only the bands the adapter has. `focus`: the field the caret is
// in — Network name when the panel opens. The footer is Save (hotspotSave).
function HotspotNetworkSettings({ focus = null, name = HOTSPOT_NETWORK.name, nameMessage = '', shown = false, password = HOTSPOT_NETWORK.password, passwordMessage = '', copied = false, band = 'auto', bands = HOTSPOT_BANDS }) {
  const nameState = nameMessage ? 'warning' : focus === 'name' ? 'focused' : 'filled';
  const passwordState = passwordMessage ? 'error' : focus === 'password' ? 'focused' : 'filled';
  return (
    <SettingsGroup>
      <SettingsGroupValueRow label={HOTSPOT.name} control>
        <Field type="app-input" state={nameState} value={name} message={nameMessage} />
      </SettingsGroupValueRow>
      <SettingsGroupValueRow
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
        <Field type="config" singleLine state={passwordState} value={shown || passwordMessage ? password : HOTSPOT_NETWORK.mask} message={passwordMessage} />
      </SettingsGroupValueRow>
      {bands.length > 1 && <SettingsGroupRow density="desktop" label={HOTSPOT.band} control={<Segmented options={bands} selected={band} plate />} />}
    </SettingsGroup>
  );
}

// Save, the panel's footer: the F1 secondary across the width, disabled until a value is changed and while a value
// has an error.
const hotspotSave = (state = 'calm') => <BtnSecondary label={HOTSPOT.save} state={state} block />;

// The network's panel on the desktop: the F12 drawer «Wi-Fi network» over the hotspot's screen.
function HotspotNetworkDrawer({ save = 'calm', ...settings }) {
  return (
    <RightDrawer title={HOTSPOT.network} footer={hotspotSave(save)}>
      <HotspotNetworkSettings {...settings} />
    </RightDrawer>
  );
}

// Share Wi-Fi's body: the code that joins the network (K29's QR code, 240, centred), 24 under it one F19 block —
// Network name in body fg and Password in code fg, shown whole and wrapping, each with copy at its label line's end
// (F1 «copied», no toast). The password is set in code 14/20, a step above the rows' code-s: it is read off the
// screen and typed with a remote.
function HotspotShare({ name = HOTSPOT_NETWORK.name, password = HOTSPOT_NETWORK.password, copied = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-lg)', minWidth: 0 }}>
      <QrCode seed={37} />
      <SettingsGroup style={{ alignSelf: 'stretch' }}>
        <SettingsGroupValueRow label={HOTSPOT.name} actions={<IconBtn icon="copy" copied={copied === 'name'} />}>
          <span style={{ ...T.body, color: 'var(--fg)', overflowWrap: 'anywhere' }}>{name}</span>
        </SettingsGroupValueRow>
        <SettingsGroupValueRow label={HOTSPOT.password} actions={<IconBtn icon="copy" copied={copied === 'password'} />}>
          <span style={{ ...T.code, color: 'var(--fg)', ...TOKEN_WRAP }}>{password}</span>
        </SettingsGroupValueRow>
      </SettingsGroup>
    </div>
  );
}

// Share Wi-Fi on the desktop: the F12 drawer over the hotspot's screen, no footer: ×, Esc and the scrim close it.
function HotspotShareDrawer(props) {
  return (
    <RightDrawer title={HOTSPOT.share}>
      <HotspotShare {...props} />
    </RightDrawer>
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
// no block. While the hotspot is not on the air (starting, a failed start) only the kept blocked devices stand, with no
// count; with none, no section.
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

// The screen's content, in the page's 640 column: the hotspot's block, 24, the devices. `hovered`: the device whose
// Block is under the pointer; `network`: the network row's state.
function HotspotPage({ state = 'running', devices = HOTSPOT_DEVICES, hovered, ...block }) {
  return (
    <Sections>
      <HotspotBlock state={state} {...block} />
      <HotspotDevices devices={devices} running={HOTSPOT_ON_AIR.includes(state)} hovered={hovered} />
    </Sections>
  );
}

const PANEL_STAGE = { width: SET_DRAWER_BODY, display: 'flex', flexDirection: 'column', gap: 12 };

XP.specs.K37 = () => (
  <Spec>
    <Specimen caption="Переключатель в Settings › Connection · desktop (ЧЕРНОВИК) — последняя строка блока режима: VPN, выключен / VPN, включён / Proxy, включён — туннеля нет, решает блокировка на экране / нет адаптера / запрещено Windows">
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
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="Строка состояния и её действие — работает, VPN подключён: Share Wi-Fi / то же, Share Wi-Fi под курсором / работает, VPN отключён, блокировка включена / то же, блокировка выключена / запускается: Share Wi-Fi 0.4 / не запустилась: причина и Retry">
        <Stage platform="desktop" width={SETTINGS_COLUMN + 32} padding={16}>
          <SettingsGroup>
            <HotspotStateRow state="running" />
            <HotspotStateRow state="running" action="hover" />
            <HotspotStateRow state="blocked" />
            <HotspotStateRow state="direct" />
            <HotspotStateRow state="starting" />
            <HotspotStateRow state="error" />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="Блок точки доступа на экране — состояние, сеть одной строкой-сводкой F19 с одним ›, переключатель блокировки: по умолчанию / 5 GHz, строка сети под курсором / VPN отключён, блокировка выключена, один диапазон — строки Band нет, имя у предела 32 байт">
        <Stage platform="desktop" width={SETTINGS_COLUMN * 3 + 80} padding={16}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock band="5" network="hover" /></div>
            <div style={{ width: SETTINGS_COLUMN }}><HotspotBlock tunnel={false} blockWithoutVpn={false} bands={HOTSPOT_BANDS.slice(1, 2)} name={HOTSPOT_NETWORK.longName} /></div>
          </div>
        </Stage>
      </Specimen>
    </div>
    <Specimen caption={`Панель «Wi-Fi network» · тело дровера ${SET_DRAWER_BODY} и Save — фокус в Network name, имя изменено / имя у предела 32 байт, пароль короче 8: Save 0.4 / пароль показан и скопирован`}>
      <Stage platform="desktop" width={SET_DRAWER_BODY * 3 + 80} padding={16} style={SET_SURFACE}>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          <div style={PANEL_STAGE}><HotspotNetworkSettings focus="name" name={HOTSPOT_NETWORK.edited} />{hotspotSave()}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings name={HOTSPOT_NETWORK.longName} nameMessage={`${HOTSPOT.nameLimit}/${HOTSPOT.nameLimit}`} password="k7rm2x" passwordMessage={HOTSPOT.passwordShort} />{hotspotSave('disabled')}</div>
          <div style={PANEL_STAGE}><HotspotNetworkSettings shown copied />{hotspotSave('disabled')}</div>
        </div>
      </Stage>
    </Specimen>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption={`Share Wi-Fi · тело дровера ${SET_DRAWER_BODY} — в коде ${wifiQrText(HOTSPOT_NETWORK.name, HOTSPOT_NETWORK.password)} для камеры телефона, под ним имя и пароль / пароль скопирован`}>
        <Stage platform="desktop" width={SET_DRAWER_BODY * 2 + 56} padding={16} style={SET_SURFACE}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare /></div>
            <div style={{ width: SET_DRAWER_BODY }}><HotspotShare copied="password" /></div>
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
            'Только Windows, только desktop. Точка доступа — Windows Mobile Hotspot. Она работает, пока включён её переключатель, что бы ни делал туннель (решение человека, 2026-11-16): смена сервера роняет туннель на миг, и Wi-Fi не должен падать вместе с ним. Туннель поднят — трафик устройств идёт через него и маршрутизацию пользователя, как раньше. Туннеля нет — решает переключатель «Block connections without VPN» на экране: включён (по умолчанию) — Wi-Fi остаётся, интернета нет, трафик устройств сбрасывается; выключен — устройства выходят в интернет напрямую, без VPN.',
            'Переключатель «Wi-Fi hotspot» (иконка wifi_tethering) — последняя строка блока режима подключения на вкладке Connection, в simple и в advanced (K15, NS14): под строкой режима, а в режиме прокси — под строкой Proxy. Работает в любом режиме: в Proxy и System proxy туннеля просто нет, и действует тот же переключатель блокировки (NS12, NP35 — тоглер доступен). В строке только тоглер (правило «A setting’s own controls»): имя, пароль, блокировка и устройства — на экране точки доступа. Описания нет: «Wi-Fi hotspot» — термин, а что он делится VPN, говорит место строки.',
            'Где Windows точку доступа не даёт, тоглер так же заперт и выключен, причина — второй строкой, несколько слов: нет адаптера Wi-Fi — «No Wi-Fi adapter» (NS15); по возможности тетеринга Windows — «Not supported by the Wi-Fi adapter», «Turned off by your organization» (групповая политика, NP36), «Not available in this edition of Windows». Причину пишем всегда, как у запертого Auth (K15).',
            'Отвергнуто: отдельный блок под блоком режима — блок из одной строки читается как отдельная настройка; строка в блоке настроек подключения advanced — в simple её бы не было; строка со значением и › в дровер — у точки доступа свой экран в навигации, второй вход в те же поля в списке не нужен (так решил человек). Отвергнуто прежнее: точка только при подключённом VPN, запуск и остановка вместе с ним, переключатель заперт в режимах прокси «Only in VPN mode» — при смене сервера Wi-Fi пропадал бы, и его приходилось бы поднимать снова из настроек.',
          ],
        },
        {
          t: 'Экран (HS1–HS7, HP1, HP2)',
          items: [
            'Пока переключатель включён, в rail перед Settings — пункт wifi_tethering (K2), в simple и в advanced; он открывает экран. Раскладка — страница настроек: колонка 640 у левого края, отступ 24, блоки F19 через 24; в simple внизу статус-бар, как везде. Заголовка нет, как у Home и Info: место называет пункт rail.',
            'Первый блок — сама точка доступа: строка состояния, затем сеть одной строкой-сводкой F19. Строка состояния — «Wi-Fi hotspot» без значка: строки блока начинаются от одного края, а wifi_tethering уже несёт пункт rail (отвергнуто: значок у каждой строки сети — у имени и диапазона нет своего глифа в шрифте, новый вектор ради выравнивания не нужен); состояние второй строкой в своём цвете, как статус K22: «Running» (accent-green-fg: туннель поднят), «Running without internet» (warning-fg: туннеля нет, блокировка включена, HS3), «Running without VPN» (warning-fg: туннеля нет, блокировка выключена), «Starting…» (warning-fg), «Couldn’t start: Wi-Fi is off» (danger-fg). Без туннеля строка состояния говорит, что получают устройства, а не что с VPN: что VPN отключён, видно на Home и в статус-баре, а здесь важно, есть ли у гостей интернет и идёт ли он мимо VPN. Отвергнуто: «Running, VPN is off» — не говорит, что получают устройства; «No internet: VPN is off» — пропадает, что точка работает; значок-предупреждение у состояния — у строки F19 значок цвета подписи, тон несёт слово. Причины — из статуса тетеринга Windows: «Wi-Fi is off», «Wi-Fi adapter is busy», «No Wi-Fi adapter», иначе сообщение, которое Windows даёт со статусом.',
            'В конце строки состояния — одно действие состояния, F1 secondary 32 (--control) во всех состояниях: работает — с туннелем или без — «Share Wi-Fi» с qr_code: сеть в эфире, войти в неё можно всегда; запускается — та же кнопка 0.4, чтобы строка не менялась, когда сеть поднимется (секунды: после включения переключателя и после Save в панели сети); не запустилась — «Retry», запускает снова.',
            'Переключатель «Block connections without VPN» — третья строка блока, под сетью: F19 40, подпись и тоглер F3, нажатие на всю строку переключает; включён по умолчанию. Включён — пока туннеля нет, устройства держат Wi-Fi без интернета; выключен — выходят напрямую, без VPN; туннель поднят — ни на что не влияет. Тоглер разрешён в строке (правило «A setting’s own controls»); описания нет — подпись говорит сама, а что получают устройства сейчас, пишет строка состояния. Подпись — стандартный термин: так называется тот же переключатель Android для своего устройства (NM50). Отвергнуто: «Kill switch» — в приложении это переключатель устройства (K15, Android), а здесь — гостей точки; строка в Settings › Connection рядом с переключателем точки — у точки свой экран, и все её настройки на нём; выбор из трёх (блокировать, напрямую, выключать точку) — выключать точку при падении туннеля и есть то, от чего отказались; выключено по умолчанию — гость незаметно выйдет мимо VPN при первой же смене сервера.',
            'Share Wi-Fi — secondary, не primary (второе ревью человека, 2026-11-16: primary на этом экране слишком громкий). Место прежнее, в конце строки состояния: кнопка делится тем, что сейчас в эфире, и стоит там, где состояние это говорит; слот действия теперь в каждом состоянии одного вида — secondary, как Retry, — и строка не меняет вес, когда точка падает или поднимается. Фокус экрана — сам блок точки доступа: состояние в его цвете и сеть под ним; аберрации на экране нет. Отвергнуто: secondary в конце строки-сводки сети — вся строка-сводка одна цель, кнопка в ней была бы целью в цели; secondary во всю ширину под блоком — на странице настроек таких кнопок нет, и кнопка отрывается от состояния; кнопка в шапке окна — там только ghost-кнопки окна, не действия экрана; QR прямо на экране — квадрат 240 и пароль всегда на виду, в том числе при показе экрана; icon-btn qr_code без слова — действие не читается; Share Wi-Fi и при запуске или ошибке — код вёл бы в сеть, которой нет в эфире.',
            'Сеть — один вход, строка-сводка F19 (SettingsGroupFactsRow, второе ревью человека: три строки с тремя › в один дровер читались тремя настройками). Строка на факт: подпись label-s muted-fg в колонке по самой длинной подписи, через 16 значение — Network name body 14/20 fg, Password «********» в code 14/20 (целиком пароль читают в Share Wi-Fi или в панели), Band — слово диапазона; строки через 4, padding 12, справа один › по центру строки. Вся строка открывает панель «Wi-Fi network» на этом же экране (HS6); hover surface2 на всю строку (HP1). С одним диапазоном строки Band нет. Длинное имя (32 байта) переносится в своей колонке, не обрезается.',
            'Почему сводка: имя, пароль и диапазон меняются вместе в одной панели, и вход у них один; значения не помещались в одну вторую строку («a single Network row» отвергнут в прошлом раунде) — в сводке у каждого своя строка, а › один. Вариант добавлен в карточку F19 и её реплику, на экране не перерисован. Отвергнуто: «Edit» (F1 secondary compact) на строке overline над блоком значений — в системе «Edit» включает режим правки списка на месте (ListEditButton, «Edit / Done»), здесь он открывал бы дровер — одно слово, два смысла; и блок фактов без своей цели не показывал бы hover; три строки-значения F19 без › и одна строка «Change» под ними — четыре строки и лишний уровень; одна строка «Wi-Fi network» со значениями через запятую второй строкой — пароль и диапазон в одну строку не встают, а разделитель-запятая между разными данными запрещён (S2 «Разделители»); колонки «подпись над значением» в одной строке — длинное имя в узкой колонке переносится на три строки, а в немецком подписи шире своих значений. Полей на экране нет (правило «A setting’s own controls», 2026-11-16). Переключателя точки на экране тоже нет: выключить на экране значило бы убрать экран из-под курсора, и у одной настройки было бы два контрола.',
            'Отвергнуто прежде и остаётся отвергнутым: заголовок display «Wi-Fi hotspot» над блоком — повторяет пункт rail; карточка SettingCard со статусом в шапке — второй уровень контейнеров; состояние подписью и значок в его цвете — у строки F19 значок всегда цвета подписи.',
          ],
        },
        {
          t: 'Панель «Wi-Fi network» (HS6, HP2)',
          items: [
            'Устроена как панель Proxy (ProxySettings, K15): дровер F12 справа над экраном точки доступа (×, Esc, скрим), один блок F19. Network name — строка-значение, под подписью поле F2 app-input во всю строку со строкой сообщения; до 32 байт UTF-8 (кириллица — 2 байта на букву), с 80 % — счётчик байт в строке сообщения, у предела — предупреждение F2, ввод не принимается. Password — строка-значение, поле F2 в code одной строкой, скрыто «********», пока не нажат show; справа в строке подписи visibility, reset (новый пароль в поле) и copy, копию подтверждает сама кнопка. WPA2, от 8 символов: короче — ошибка «At least 8 characters» после потери фокуса; открытой сети нет. Band — сегменты K14 на плашке в конце строки, только диапазоны адаптера.',
            'Одна панель на один вход: строка-сводка сети открывает её с фокусом в Network name (HS6); HP2 — пароль уже правят, фокус там. Отвергнуто: панель на каждый факт — имя и пароль, сменённые вместе, были бы двумя панелями и двумя перезапусками.',
            'Отличие от Proxy — футер: F1 secondary «Save» во всю ширину, 0.4, пока ничего не изменено и пока у значения ошибка. Работающую точку Windows перезапускает при каждой записи имени, пароля или диапазона, и все устройства отваливаются; Save пишет всё разом, один перезапуск: «Starting…» в строке состояния, устройства подключаются заново, а со сменой пароля — только те, кому дали новый (Share Wi-Fi). Отвергнуто: запись при потере фокуса, как у Proxy, — смена имени и затем пароля перезапустила бы точку дважды. Закрыть без Save (×, Esc, скрим) — правка не применяется, без диалога, как у панели Ping address. Пароль генерируется при первом запуске: 12 строчных букв и цифр без похожих (0 o, 1 l) — его вводят пультом. Имя по умолчанию — «Glitch» и четыре знака, чтобы два компьютера различались.',
          ],
        },
        {
          t: 'Share Wi-Fi (HS7)',
          items: [
            '«Share Wi-Fi» открывает дровер F12 «Share Wi-Fi» над экраном (×, Esc, скрим; футера нет). Сверху — код K29 (QrCode): 240 по центру, тёмные модули на светлой подложке в каждой теме, тихая зона 20. В коде — стандартная строка входа в сеть, которую читает камера телефона: WIFI:T:WPA;S:<имя>;P:<пароль>;; — символы \\ ; , : " в имени и пароле экранируются обратной косой.',
            'Через 24 — один блок F19: строка-значение Network name — имя body fg; строка-значение Password — пароль целиком в code 14/20 fg (на шаг крупнее code-s: его читают с экрана и набирают пультом), с переносом, без обрезки. У каждой copy в конце строки подписи, копию подтверждает сама кнопка (F1 «copied»), без тоста. Подписи к коду нет: квадрат QR говорит сам за себя.',
            'Код и пароль показываются только по нажатию и только пока дровер открыт; с экрана уходят камерой, копией или чужим глазом — как ссылка K29. Прежний раунд QR отверг («не просили, телевизор не прочтёт»); человек просит его: телефон гостя входит камерой, телевизор — по имени и паролю под кодом.',
          ],
        },
        {
          t: 'Устройства',
          items: [
            'DEVICES — overline, в конце его строки «3 of 8» (body-s muted-fg): сколько в сети из 8, по счёту Windows — заблокированное устройство в сети тоже занимает место. Строка устройства — F19 48: devices 16, имя хоста из аренды в row-title («Unnamed device», если имени нет), второй строкой адрес и MAC в code-s двумя слотами через 8, без разделителя; в конце F1 secondary compact «Block». Строка сама ничего не делает и не подсвечивается.',
            'Отключить устройство Windows не умеет, поэтому блокировка своя: трафик устройства сбрасывается, оно остаётся в списке после остальных — значок block, второй строкой «Blocked» и MAC — и «Unblock» возвращает его. Список блокировок хранится: заблокированное устройство видно, даже когда его нет в сети, и снова сброшено, когда подключится.',
            'Никого нет — одна строка «No devices connected» body muted-fg, без блока (HS2). Без туннеля устройства остаются в сети и в списке со счётом, как обычно (HS3). Точка не в эфире (запускается, не запустилась) — устройств нет: стоят только заблокированные, без счёта, а нет и их — секции нет (HS4, HS5). Отвергнуто: ⋮ с одним пунктом Block — меню из одного пункта; иконка block без слова — у действия, которое отрезает устройство, должно быть имя.',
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
  HOTSPOT_ON_AIR,
  hotspotState,
  wifiQrText,
  HotspotStateAction,
  HotspotStateRow,
  HotspotNetworkRow,
  BlockWithoutVpnRow,
  HotspotBlock,
  HotspotNetworkSettings,
  HotspotNetworkDrawer,
  HotspotShare,
  HotspotShareDrawer,
  DeviceFacts,
  DeviceRow,
  HotspotDevices,
  HotspotPage,
});
