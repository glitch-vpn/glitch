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
});
