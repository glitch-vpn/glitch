// Cross-platform app — Android TV (K32 the shell and the focus language, K33 server and provider choice,
// K34 adding a config without a keyboard, K35 Settings and Info). The TV draws the app's own components: a TV
// stage is the desktop scope of the tokens (a remote has no pointer and the desktop's rows are 48, not 56)
// at TV_SCALE, so every row, button and glyph of the other cards stands here as it does there, larger. What is
// TV's own is below: the stage, the focus ring, the shell, the country head and the jump rail.

// ── K32: the stage ──

// 960 × 540 dp is Android TV's logical size: 1920 × 1080 at xhdpi, the person's stick 1280 × 720 at 213 dpi.
// The app is laid out at TV_SCALE on the desktop's grid, so a 14 body reads 17.5 dp from three metres and a
// 48 row is 60 dp. The title-safe inset is 48 dp at the sides and 27 dp above and below; everything the
// viewer must see stands inside it, and only a scrim or a backdrop reaches the edge.
const TV_SCALE = 1.25;
const TV_CANVAS = { width: 960, height: 540 };
const TV_SAFE = { x: 48, y: 27 };
const TV_AREA = { width: TV_CANVAS.width - 2 * TV_SAFE.x, height: TV_CANVAS.height - 2 * TV_SAFE.y };
const TV_BOX = { width: TV_AREA.width / TV_SCALE, height: TV_AREA.height / TV_SCALE };

// The ring's width on the TV: the F1 focus ring (`FOCUS_OUTLINE`) at 3, so it reads 3.75 dp.
const TV_FOCUS_WIDTH = '3px';
const TV_RING = 'inset 0 0 0 var(--focus-width, 3px) var(--accent-blue-fg)';

function TvZoom({ children, width, style }) {
  return (
    <div data-platform="desktop" style={{ zoom: TV_SCALE, width, '--focus-width': TV_FOCUS_WIDTH, color: 'var(--fg)', ...style }}>
      {children}
    </div>
  );
}

// A frame: `children` stand in the title-safe area, `overlay` (a scrim and a dialog) fills the whole canvas.
function TvStage({ children, overlay }) {
  return (
    <div data-platform="desktop" style={{ position: 'absolute', inset: 0, background: 'var(--bg)', '--focus-width': TV_FOCUS_WIDTH, fontFamily: FONT.tektur }}>
      <div style={{ position: 'absolute', left: TV_SAFE.x, top: TV_SAFE.y, width: TV_AREA.width, height: TV_AREA.height }}>
        <div style={{ position: 'relative', width: TV_BOX.width, height: TV_BOX.height, zoom: TV_SCALE }}>{children}</div>
      </div>
      {overlay && (
        <div style={{ position: 'absolute', inset: 0 }}>
          <div style={{ position: 'relative', width: TV_CANVAS.width / TV_SCALE, height: TV_CANVAS.height / TV_SCALE, zoom: TV_SCALE }}>{overlay}</div>
        </div>
      )}
    </div>
  );
}

// ── K32: focus ──

// A focus ring never takes the place of a state: it stands over it. Inside (the default) it is the row's
// own edge, for a row in a pane that clips; `outside` stands 5 off the element, 2 of them clear, for a button
// or the mascot.
function Focus({ on = false, radius = 12, outside = false, children, style }) {
  return (
    <div style={{ position: 'relative', borderRadius: radius, flexShrink: 0, minWidth: 0, ...style }}>
      {children}
      {on && (
        <span
          aria-hidden="true"
          style={{ position: 'absolute', inset: outside ? -5 : 0, borderRadius: outside ? radius + 5 : radius, boxShadow: TV_RING, pointerEvents: 'none', zIndex: 3 }}
        />
      )}
    </div>
  );
}

// The server the tunnel runs through: a green dot and the word, apart from the selected row's fill and check.
function ConnectedTag() {
  return (
    <span style={{ display: 'flex', alignItems: 'center', gap: 4, ...T.labelS, color: 'var(--accent-green-fg)', whiteSpace: 'nowrap', flexShrink: 0 }}>
      <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green)' }} />
      Connected
    </span>
  );
}

// The selected row's trailing check, in a slot of its own so the pings of every row share one edge.
function SelectedMark({ on }) {
  return <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>{on && <Icon name="check" size={16} color="var(--accent-green-fg)" />}</span>;
}

// ── K32: the shell ──

const TV_RAIL = 56;
const TV_GAP = 12;

// The rail, a floating card inside the safe area (a rail against the screen's edge would put its icons in the
// overscan): three destinations, icons only. `focus` rings one of them. `open` is the rail with the D-pad on
// it: it widens to RAIL_LABELLED over the page, which a scrim dims, so each destination is named without a
// tooltip.
function TvShell({ active = 'home', focus = null, open = false, children }) {
  return (
    <div style={{ position: 'relative', display: 'flex', gap: TV_GAP, height: '100%' }}>
      <div style={{ width: TV_RAIL, flexShrink: 0, borderRadius: 'var(--round-card)', overflow: 'hidden' }}>
        <Rail mode="advanced" active={active} toggler={false} focus={open ? null : focus} focusRing={{ boxShadow: TV_RING }} />
      </div>
      <div style={{ position: 'relative', flex: 1, minWidth: 0 }}>
        {children}
        {open && <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', borderRadius: 'var(--round-card)' }} />}
      </div>
      {open && (
        <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: RAIL_LABELLED, borderRadius: 'var(--round-card)', overflow: 'hidden', zIndex: 4, boxShadow: '0 0 0 1px var(--border)' }}>
          <Rail mode="advanced" active={active} toggler={false} labels focus={focus} focusRing={{ boxShadow: TV_RING }} />
        </div>
      )}
    </div>
  );
}

// Home: the mascot at the left, 217, and at the right of it the status (K9, the phone's form: the timer and the
// traffic under the name) over the select-server-btn. A 16 : 9 screen is wide, so the two stand side by side
// and the mascot keeps its size. `focus`: connect | server | rail.
const TV_HOME_SERVER = { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', auto: true, provider: 'Glitch VPN', ping: 87 };
const TV_HOME_LIVE = { title: 'Amsterdam 1', flag: './assets/images/flags/nl.png', auto: true, provider: 'Glitch VPN', ping: 87 };
const TV_HOME_SELECTION = { disconnected: TV_HOME_SERVER, connecting: TV_HOME_LIVE, connected: TV_HOME_LIVE, error: TV_HOME_SERVER };

function TvHomeBody({ state = 'disconnected', focus = 'connect', empty = false }) {
  const selection = TV_HOME_SELECTION[state];
  if (empty) {
    return (
      <div style={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
        <ConnectBtn state="disconnected" dimmed />
        <EmptyState layout="desktop" focus />
      </div>
    );
  }
  return (
    <div style={{ height: '100%', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
      <Focus on={focus === 'connect'} radius={24} outside>
        <ConnectBtn state={state} />
      </Focus>
      <div style={{ width: 340, display: 'flex', flexDirection: 'column', gap: 16 }}>
        <ConnectionStatus layout="mobile" state={state} location={selection.title} />
        <Focus on={focus === 'server'} radius="var(--round-card)">
          <SelectServerBtn variant="desktop" {...selection} style={{ width: '100%' }} />
        </Focus>
      </div>
    </div>
  );
}

function TvHome({ state, focus, rail = null, railOpen = false, empty = false, overlay }) {
  return (
    <TvStage overlay={overlay}>
      <TvShell active="home" focus={rail} open={railOpen}>
        <TvHomeBody state={state} focus={focus} empty={empty} />
      </TvShell>
    </TvStage>
  );
}

// ── K32: the specimens ──

const TV_SPECIMEN_ROW = { flag: 'nl', name: 'Amsterdam 1 Amsterdam 1', protocol: { transport: 'vless', network: 'xhttp' }, ping: 87 };

function TvSpecimenRow({ focused = false, selected = false, connected = false, previewed = false }) {
  return (
    <Focus on={focused}>
      <ServerListRow state={focused || previewed ? 'hover' : undefined} selected={selected}>
        <Flag code={TV_SPECIMEN_ROW.flag} />
        <ServerTwoLines title={TV_SPECIMEN_ROW.name} sub={<ProtocolLine {...TV_SPECIMEN_ROW.protocol} />} />
        {connected && <ConnectedTag />}
        <Ping ms={TV_SPECIMEN_ROW.ping} />
        <SelectedMark on={selected} />
      </ServerListRow>
    </Focus>
  );
}

const TV_ON_SURFACE = { background: 'var(--surface)', borderRadius: 12, padding: 8 };

const tvCell = (label, node, width = 380) => ({ label, cells: [<TvZoom width={width}><div style={TV_ON_SURFACE}>{node}</div></TvZoom>] });

function TvCanvasDiagram() {
  const half = 0.5;
  return (
    <div style={{ position: 'relative', width: TV_CANVAS.width * half, height: TV_CANVAS.height * half, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', borderRadius: 4 }}>
      <div style={{ position: 'absolute', left: TV_SAFE.x * half, top: TV_SAFE.y * half, right: TV_SAFE.x * half, bottom: TV_SAFE.y * half, border: '1px dashed var(--accent-blue-fg)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <span style={{ ...SPEC_CAPTION, textAlign: 'center' }}>title-safe 864 × 486 dp{'\n'}в нём весь контент</span>
      </div>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: 4, top: 2 }}>48</span>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: TV_CANVAS.width * half * 0.5 - 8, top: 2 }}>27</span>
    </div>
  );
}

XP.specs.K32 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="холст 960 × 540 dp, вполовину: 1920 × 1080 на xhdpi, у палки 1280 × 720 при 213 dpi">
        <TvCanvasDiagram />
      </Specimen>
      <SpecGrid
        columns={['строка списка · TV, ×1.25']}
        labelWidth={150}
        rows={[
          tvCell('rest', <TvSpecimenRow />),
          tvCell('focused', <TvSpecimenRow focused />),
          tvCell('selected', <TvSpecimenRow selected />),
          tvCell('selected · focused', <TvSpecimenRow selected focused />),
          tvCell('connected', <TvSpecimenRow connected />),
          tvCell('selected · connected', <TvSpecimenRow selected connected />),
          tvCell('previewed', <TvSpecimenRow previewed />),
        ]}
      />
      <SpecGrid
        columns={['кнопки, строка настроек, рейка']}
        labelWidth={150}
        rows={[
          tvCell('primary · rest', <BtnPrimary label="Add configuration" />, 260),
          tvCell('primary · focused', <div style={{ padding: 4 }}><BtnPrimary label="Add configuration" state="focus" /></div>, 260),
          tvCell('secondary · focused', <div style={{ padding: 4 }}><BtnSecondary label="Ping all" icon="pulse" state="focus" /></div>, 260),
          tvCell('setting · focused', <Focus on><SettingsGroupRow density="desktop" icon="language" label="Language" value="English" trail="link" state="hover" /></Focus>, 380),
          tvCell('toggle row · focused', <Focus on><SettingsGroupRow density="desktop" icon="notifications" label="Glitch VPN" control={<Toggle on />} state="hover" /></Focus>, 380),
          { label: 'rail · focused', cells: [<TvZoom><div style={{ width: 56, height: 190, borderRadius: 8, overflow: 'hidden' }}><Rail mode="advanced" toggler={false} focus="home" focusRing={{ boxShadow: TV_RING }} /></div></TvZoom>] },
        ]}
      />
    </div>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap' }}>
      <Specimen caption="TV1 — домой: фокус на маскоте. Рейка закрыта, её значки в безопасной зоне">
        <div style={{ position: 'relative', width: TV_CANVAS.width / 2, height: TV_CANVAS.height / 2, overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 0, top: 0, width: TV_CANVAS.width, height: TV_CANVAS.height, transform: 'scale(0.5)', transformOrigin: 'top left' }}>
            <TvHome state="disconnected" focus="connect" />
          </div>
        </div>
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Масштаб',
          items: [
            'У TV нет указателя и нет касания, поэтому сцена TV — десктопный охват токенов (--control 32, строка списка 48, F19-строка 40), умноженный на 1.25 (TV_SCALE). Тот же приём, что движок «масштаб интерфейса» (K14): ни одного нового размера, ни одной перерисованной строки — карточки K10, K11, K14, K15, K20, K22 стоят на экране как они есть.',
            'Тело 14 читается как 17.5 dp, подпись 12 — 15 dp, строка 48 — 60 dp; в 486 dp безопасной высоты помещается 7 строк списка. Отвергнуто: ×1.5 (5 строк) и телефонный охват (строки 56 при ×1.25 — 6 строк, и кнопки 40 без нужды). Холст 960 × 540 dp; безопасная зона 48 dp по бокам и 27 dp сверху и снизу — в ней весь контент, за её краем только скрим.',
            'Не показано и решает кодирование: Flutter на TV берёт devicePixelRatio системы (2.0 на 1080p, 1.33 у палки), TV_SCALE — логическое увеличение поверх него.',
          ],
        },
        {
          t: 'Фокус',
          items: [
            'Фокус на экране всегда один и никогда не пропадает: после любого действия он на живом элементе того же экрана (закрыли шторку — на элементе, который её открыл). Кольцо — кольцо F1: 2px accent-blue-fg, но шириной --focus-width = 3 (3.75 dp на экране), поверх состояния, не вместо него.',
            'Строка списка: кольцо по её краю изнутри (панель режет снаружи) плюс заливка hover (surface2) — на 3 метрах различимо и по кольцу, и по заливке. Кнопка и маскот: кольцо в 5 от края, 2 из них зазор. Строка настроек — кольцо и hover. Пункт рейки — кольцо.',
            'Отвергнуто: масштаб 1.05 при фокусе (как в Leanback) — строки в списке разной ширины «дышат», а у маскота и кнопок кольца достаточно; подсветка одной заливкой — теряется на surface3 выбранной строки.',
          ],
        },
        {
          t: 'Строка: фокус, выбрано, подключено',
          items: [
            'Три разные вещи — три разных знака. Фокус — кольцо (куда нажмёт OK). Выбрано (сервер, который запустится) — нейтральная заливка surface3 и галочка check accent-green-fg в хвосте, как у выбранной строки приложения. Подключено (сервер, через который идёт туннель сейчас) — зелёная точка 8 и слово «Connected» в accent-green-fg перед пингом. Просматривается (провайдер, чьи серверы стоят справа, пока фокус там) — заливка surface2 без кольца.',
            'Выбрано и подключено — не одно и то же: под Auto выбран Auto, а подключён узел «Amsterdam 1». Тогда галочка на Auto, а метка «Connected» — на узле и на провайдере, которому узел принадлежит.',
          ],
        },
        {
          t: 'Навигация и Back',
          items: [
            'Оболочка: рейка слева, три пункта — Home, Info, Settings, — и страница. Стрелка ← с левого края страницы переводит фокус на рейку, и она раскрывается поверх страницы (168, слова у значков, скрим над страницей); OK или → закрывают её. Отвергнуто: верхняя панель — путь от списка к ней вверх через весь длинный список, и каждая страница теряет строку.',
            'Back — на один уровень вверх, всегда: закрывает меню, ряд, панель и экран выбора и возвращает фокус туда, откуда открыли. С рейки — на страницу. С Home (рейка закрыта) Back открывает F13 «Exit Glitch VPN?» с Cancel (фокус по умолчанию) и Exit; тело «The VPN stays on.», когда туннель поднят. Второй Back подряд на Home — это Cancel.',
            'OK — основное действие; долгое нажатие OK или кнопка Menu — меню строки (F18) вместо ⋮; Play/Pause — Ping all в выборе сервера, CH+/CH− или ⏩/⏪ — страница списка. D-pad-порядок написан над каждым кадром.',
          ],
        },
      ]}
    />
  </Spec>
);

// ── K33: server and provider choice ──

// A screen of its own opened from Home, with no rail: two panes under one header line. At the left the
// providers (Auto across all of them first, then Favourites, then each provider by last use); at the right
// what the row the D-pad is on holds. Moving down the left pane changes the right one at once, so →
// lands in a list that is already there. Back returns to Home.
const TV_LEFT = 248;
const TV_HEADER = 32;

function TvPaneCard({ children, style }) {
  return (
    <div style={{ position: 'relative', boxSizing: 'border-box', padding: 8, borderRadius: 'var(--round-card)', background: 'var(--surface)', overflow: 'hidden', minHeight: 0, ...style }}>
      {children}
    </div>
  );
}

// The right pane's name and, at its right edge, the two actions as labelled buttons — an icon alone says
// nothing from three metres. `focus`: update | ping.
function TvPaneHeader({ name, updateLabel = 'Update', refreshing = false, pinging = false, focus = null, disabled = false }) {
  // A button that is busy keeps its ring: the loader replaces the label, not the focus.
  const state = (id, busy) => (disabled === id ? 'disabled' : busy ? 'loading' : focus === id ? 'focus' : 'calm');
  return (
    <div style={{ height: TV_HEADER, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
      <span style={{ ...T.title, flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{name}</span>
      <Focus on={focus === 'update' && refreshing} radius={8} outside>
        <BtnSecondary label={updateLabel} icon="reset" state={state('update', refreshing)} style={{ width: updateLabel === 'Update' ? 88 : 116 }} />
      </Focus>
      <Focus on={focus === 'ping' && pinging} radius={8} outside>
        <BtnSecondary label="Ping all" icon="pulse" state={state('ping', pinging)} style={{ width: 96 }} />
      </Focus>
    </div>
  );
}

function TvSplit({ title, header, left, right }) {
  return (
    <div style={{ height: '100%', display: 'flex', flexDirection: 'column', gap: 8 }}>
      <div style={{ display: 'flex', gap: 12, height: TV_HEADER, alignItems: 'center' }}>
        <span style={{ ...T.title, width: TV_LEFT, flexShrink: 0 }}>{title}</span>
        <div style={{ flex: 1, minWidth: 0 }}>{header}</div>
      </div>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: 12 }}>
        <TvPaneCard style={{ width: TV_LEFT, flexShrink: 0, display: 'flex', flexDirection: 'column' }}>{left}</TvPaneCard>
        <TvPaneCard style={{ flex: 1, minWidth: 0, display: 'flex', gap: 8 }}>{right}</TvPaneCard>
      </div>
    </div>
  );
}

// A row of the left pane that is not a provider: Favourites, the servers starred anywhere.
function FavouritesRow({ state, selected = false }) {
  return (
    <ServerListRow state={state} selected={selected}>
      <span style={{ width: 32, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        <Icon name="star" size={16} />
      </span>
      <ServerTwoLines title="Favourites" sub={<span style={ROW_META}>2 servers</span>} />
      <Ping ms={87} />
      <span style={{ width: 32, flexShrink: 0 }} />
    </ServerListRow>
  );
}

const TV_PROVIDERS = [
  { name: 'Glitch VPN', ping: 87, used: 12.5, limit: 20 },
  { name: 'SecureNet VPN', ping: 87, used: 2.3, limit: 30 },
  { name: 'SpeedyVPN', ping: 87, ended: true },
  { name: 'My own servers', ping: 87, mine: true, count: '5 servers' },
];

// The left pane. `focus` is the row the D-pad is on (auto | favourites | a provider's name), `previewed`
// the one the right pane shows when the D-pad has gone into it, `selected` the choice in force.
function TvProviderColumn({ focus = null, previewed = null, selected = 'Glitch VPN' }) {
  const look = (id) => ({ state: focus === id || previewed === id ? 'hover' : undefined, selected: selected === id });
  return (
    <>
      <Focus on={focus === 'auto'}>
        <AutoRow {...look('auto')} caption="All providers" />
      </Focus>
      <Focus on={focus === 'favourites'}>
        <FavouritesRow {...look('favourites')} />
      </Focus>
      {TV_PROVIDERS.map((p) => (
        <Focus key={p.name} on={focus === p.name}>
          <ProviderRow {...p} options={false} {...look(p.name)} />
        </Focus>
      ))}
    </>
  );
}

// A country's head in the servers list: the flag, the name, how many. It is not focusable: the D-pad skips
// it, and the jump rail is how a long list is crossed by country.
function CountryHead({ code, name, count }) {
  return (
    <div style={{ height: 28, display: 'flex', alignItems: 'center', gap: 8, padding: '0 12px', flexShrink: 0 }}>
      <Flag code={code} />
      <span style={{ ...T.label, color: 'var(--strong-muted)' }}>{name}</span>
      <span style={{ ...T.bodyS, color: 'var(--muted-fg)' }}>{count} servers</span>
    </div>
  );
}

// One server of the list: the flag, the name over its K8 protocol line, the connected mark, the ping (the
// F1 loader while it is being measured), the selected check.
// `held`: the row a menu is open on — its fill stays, the ring has gone into the menu.
function TvServerRow({ flag, name, protocol, ping, focused = false, held = false, selected = false, connected = false, pending = false }) {
  return (
    <Focus on={focused}>
      <ServerListRow state={focused || held ? 'hover' : undefined} selected={selected}>
        <Flag code={flag} />
        <ServerTwoLines title={name} sub={<ProtocolLine {...protocol} />} />
        {connected && <ConnectedTag />}
        {pending ? <Loader bars={3} /> : <Ping ms={ping} />}
        <SelectedMark on={selected} />
      </ServerListRow>
    </Focus>
  );
}

const XHTTP = { transport: 'vless', network: 'xhttp' };
const TV_COUNTRIES = [
  { code: 'nl', name: 'Netherlands', count: 38, rows: [
    { name: 'Amsterdam 1', ping: 87, protocol: XHTTP },
    { name: 'Amsterdam 2', ping: 94, protocol: XHTTP },
    { name: 'Amsterdam 3', ping: 112, protocol: XHTTP },
    { name: 'Rotterdam 1', ping: 131, protocol: { transport: 'hysteria2' } },
    { name: 'Rotterdam 2', ping: 148, protocol: { transport: 'hysteria2' } },
  ] },
  { code: 'de', name: 'Germany', count: 44, rows: [
    { name: 'Frankfurt 1', ping: 112, protocol: XHTTP },
    { name: 'Frankfurt 2', ping: 130, protocol: XHTTP },
    { name: 'Berlin 1', ping: 341, protocol: XHTTP },
    { name: 'Munich 1', ping: 402, protocol: { transport: 'wg' } },
    { name: 'Munich 2', ping: 455, protocol: { transport: 'wg' } },
    { name: 'Nuremberg 1', ping: 498, protocol: XHTTP },
  ] },
  { code: 'fi', name: 'Finland', count: 17, rows: [
    { name: 'Helsinki 1', ping: 720, protocol: XHTTP },
    { name: 'Helsinki 2', ping: 745, protocol: XHTTP },
  ] },
];

// The jump rail: the countries of a long list, a code and nothing else, one 28 apart from the next. Up and
// down move between them and the list follows; → or OK enters the list at that country's first server.
// `active` is the country in view, `focus` the one the D-pad is on.
const TV_JUMP = ['NL', 'DE', 'FI', 'GB', 'US', 'TR', 'FR', 'SE', 'PL', 'CA'];

function JumpRail({ active, focus = null, start = 0 }) {
  const shown = TV_JUMP.slice(start, start + 9);
  return (
    <div style={{ width: 44, flexShrink: 0, display: 'flex', flexDirection: 'column', alignItems: 'stretch', gap: 4 }}>
      <span style={{ height: 12, display: 'flex', justifyContent: 'center', opacity: start > 0 ? 1 : 0 }}>
        <Icon name="keyboard_arrow_up" size={12} color="var(--muted-fg)" />
      </span>
      {shown.map((code) => (
        <Focus key={code} on={focus === code} radius={8}>
          <div style={{ height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', background: active === code ? SELECTED_ROW : 'transparent', ...T.codeS, color: active === code ? 'var(--fg)' : 'var(--strong-muted)' }}>{code}</div>
        </Focus>
      ))}
      <span style={{ height: 12, display: 'flex', justifyContent: 'center' }}>
        <Icon name="keyboard_arrow_down" size={12} color="var(--muted-fg)" />
      </span>
    </div>
  );
}

// The list's end: a 36 fade into the pane where the list goes on, as the sheet's body does.
function MoreBelow() {
  return <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to bottom, transparent, var(--surface))', pointerEvents: 'none', zIndex: 2 }} />;
}

// The right pane of a provider: its summary (which scrolls away with the list), Auto, then the countries.
// `auto` false once Auto has scrolled away; `focus`: { auto } | { row: 'Amsterdam 1' } | null; `pending` the names
// whose ping is not back yet; `connected` the server the tunnel runs through; `selected` the choice in
// force ('auto' or a name).
function TvServerList({ summary = null, countries = TV_COUNTRIES, focus = null, held = null, selected = null, connected = null, pending = [], jump = null, jumpFocus = null, jumpStart = 0, auto = true, children }) {
  const active = (countries[0].code || '').toUpperCase();
  return (
    <>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4, overflow: 'hidden' }}>
        {summary}
        {children}
        {auto && <Focus on={focus === 'auto'}>
          <AutoRow caption={autoAcross('Glitch VPN')} lead={16} trailing={false} mark={selected === 'auto' ? <Icon name="check" size={16} color="var(--accent-green-fg)" /> : null} state={focus === 'auto' ? 'hover' : undefined} selected={selected === 'auto'} />
        </Focus>}
        {countries.map((c) => (
          <React.Fragment key={c.code}>
            <CountryHead code={c.code} name={c.name} count={c.count} />
            {c.rows.map((r) => (
              <TvServerRow key={r.name} flag={c.code} {...r} focused={focus === r.name} held={held === r.name} selected={selected === r.name} connected={connected === r.name} pending={pending.includes(r.name)} />
            ))}
          </React.Fragment>
        ))}
      </div>
      <JumpRail active={jump || active} focus={jumpFocus} start={jumpStart} />
      <MoreBelow />
    </>
  );
}

const TV_SUMMARY = <SubscriptionSummary state="normal" actions={false} count="312 servers" />;

// The frames' composer: the left pane, the header and the right pane in one call.
function TvSelect({ title = 'Choose a server', paneName = 'Glitch VPN', left, headerProps, right }) {
  return (
    <TvStage>
      <TvSplit title={title} header={<TvPaneHeader name={paneName} {...headerProps} />} left={left} right={right} />
    </TvStage>
  );
}

const TV_PANE_SURFACE = { background: 'var(--surface)', borderRadius: 8, padding: 8 };
const tvPaneCell = (label, node, width = 460) => ({ label, cells: [<TvZoom width={width}><div style={TV_PANE_SURFACE}>{node}</div></TvZoom>] });

XP.specs.K33 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <SpecGrid
        columns={['список серверов · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvPaneCell('country head', <CountryHead code="nl" name="Netherlands" count={38} />),
          tvPaneCell('row · rest', <TvServerRow flag="nl" name="Amsterdam 2" protocol={XHTTP} ping={94} />),
          tvPaneCell('row · focused', <TvServerRow flag="nl" name="Amsterdam 2" protocol={XHTTP} ping={94} focused />),
          tvPaneCell('row · selected', <TvServerRow flag="nl" name="Amsterdam 2" protocol={XHTTP} ping={94} selected />),
          tvPaneCell('row · connected', <TvServerRow flag="nl" name="Amsterdam 1" protocol={XHTTP} ping={87} selected connected />),
          tvPaneCell('row · ping pending', <TvServerRow flag="nl" name="Amsterdam 3" protocol={XHTTP} pending />),
          tvPaneCell('row · n/a, unencrypted', <TvServerRow flag="gb" name="Kestrel London" protocol={{ transport: 'socks', unencrypted: true }} ping={null} />),
        ]}
      />
      <SpecGrid
        columns={['колонка провайдеров · TV']}
        labelWidth={150}
        align="start"
        rows={[
          tvPaneCell('focus на Auto', <TvProviderColumn focus="auto" />, 260),
          tvPaneCell('focus в правой панели', <TvProviderColumn previewed="SecureNet VPN" />, 260),
        ]}
      />
      <Specimen caption="jump rail: фокус на DE, список показывает Германию">
        <TvZoom><div style={{ ...TV_PANE_SURFACE, height: 330, display: 'flex' }}><JumpRail active="DE" focus="DE" /></div></TvZoom>
      </Specimen>
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Экран',
          items: [
            'Экран выбора — свой экран без рейки, открывается с Home по OK на кнопке сервера; Back возвращает на Home и фокус на кнопку. Две панели под одной строкой заголовка: слева провайдеры — Auto по всем провайдерам первым, затем Favourites, затем провайдеры по последнему использованию (как K10); справа то, что держит строка, на которой стоит D-pad.',
            'Вниз и вверх по левой панели меняют правую сразу, без OK: → попадает в уже готовый список. Строка левой панели, чья правая панель сейчас на виду, пока фокус справа, — заливка surface2 без кольца («просматривается»). Выбранный провайдер — surface3. ⋮ в строках нет: опции строки открывает долгое OK или Menu (F18, TV11); › у провайдера остаётся, это и есть «→ внутрь».',
            'Заголовок правой панели — имя и две подписанные кнопки: Update и Ping all (у Auto и Favourites — «Update all»; для Favourites Update недоступна). Иконок без слов нет: с трёх метров reset и pulse ничего не говорят. Отвергнуто: K10-шапка с двумя иконками; поиск F2 — на пульте его не набрать.',
          ],
        },
        {
          t: 'Длинный список без ввода',
          items: [
            'Подписка из сотен серверов разбита по странам: заголовок страны (флаг, имя, число) и под ним серверы по пингу; страны — по лучшему пингу. Заголовок не фокусируется. Справа от списка jump rail — коды стран, 9 на экране: ↑↓ по рейке листает список к первому серверу страны, → или OK входит в список на нём. Из списка на рейку — стрелка →.',
            'Ещё две руки: CH+ и CH− (⏩ и ⏪) листают страницей в 6 серверов; удержание ↑ или ↓ разгоняется. Summary подписки — часть прокручиваемого списка и уходит вверх, поэтому по дороге серверов видно 7, а не 5. Favourites — звёзды на серверах всех провайдеров, собранные в одну строку левой панели: два нажатия до любимого.',
            'Отвергнуто: поиск на экранной клавиатуре (набор с пульта — главный враг, и поле F2 пропадает); рейка букв (имена «Amsterdam 1» не по алфавиту); раскрываемые страны — сотни серверов, и каждая страна ещё одно нажатие; голосовой поиск — нужен RECORD_AUDIO, и речь уходит в Google: выход в сеть, которого у приложения нет; поиск по номеру — выдуманная схема для пользователя.',
          ],
        },
        {
          t: 'Пинг и обновление',
          items: [
            'Ping all (и Play/Pause на пульте) меряет все серверы провайдера: пока идёт, на кнопке лоадер F1, кольцо остаётся, у ещё не измеренных серверов в слоте пинга лоадер из трёх полос, остальные уже с цифрами. Список не пересортировывается во время замера и после него: строка под фокусом не должна уезжать из-под пользователя; порядок по пингу обновляется, когда панель открывают снова.',
            'Update обновляет подписку, лоадер заменяет текст кнопки, фокус на ней, в сводке «Updating…». Список остаётся как был; когда ответ пришёл, панель перечитывается, а фокус остаётся на том же сервере. Ошибка — не тост (тост на TV исчезает за 3–5 с, и в него не попасть фокусом), а постоянная F5-строка предупреждения в панели с причиной словами K7 и фокус на Update: ещё раз OK — повтор. Предупреждение уходит со следующим успешным обновлением.',
            'Пустой провайдер (подписка пришла без серверов): в панели пустое состояние K3 с кнопкой Update, фокус на ней; Ping all недоступна (0.4).',
          ],
        },
        {
          t: 'Выбрано и подключено',
          items: [
            'Три знака K32: кольцо — фокус; surface3 и check — выбор, который запустится; зелёная точка и «Connected» — узел, через который идёт туннель. Под Auto (TV4) выбран Auto провайдера, а подключён «Amsterdam 1» — оба видны в одной панели. Выбор сервера при активном туннеле переподключает, как на телефоне; OK на уже выбранном закрывает экран.',
            'Меню строки (долгое OK или Menu): Add to favourites (звезда), Ping. У своих серверов добавляется Delete (K10); Rename и Share остаются телефону: для них на TV нужна клавиатура, а Share — экран камеры. Меню F18, первый пункт в фокусе, Back закрывает его, и фокус возвращается на строку.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  TV_SCALE,
  TV_CANVAS,
  TV_SAFE,
  TV_BOX,
  TV_RING,
  TvZoom,
  TvStage,
  Focus,
  ConnectedTag,
  SelectedMark,
  TvShell,
  TvHome,
  TvHomeBody,
  TvPaneCard,
  TvPaneHeader,
  TvSplit,
  FavouritesRow,
  TvProviderColumn,
  CountryHead,
  TvServerRow,
  JumpRail,
  TvServerList,
  TvSelect,
  TV_SUMMARY,
  TV_COUNTRIES,
  XHTTP,
});
