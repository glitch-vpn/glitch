// Cross-platform app — the app on an Android tablet (K36): in landscape the TV Home's frame at a finger's density,
// Settings and Info as a list and its detail, the right drawer standing for every sheet; in portrait the phone's
// shell. Home's parts are kit-tv.jsx's at `touch` density (TvDensity); what is the tablet's own is here: the stage
// with the system's bars, the band, the pages' frames and the keyboard's place.

// ── K36: the stage ──

// 1280 × 800 dp is a 10-inch tablet in landscape — the emulator Medium_Tablet, 2560 × 1600 at xhdpi. The layout
// holds from 840 wide and 480 high (the window classes «expanded» and «medium»): a phone turned on its side is
// wider than 840 but under 480 high, and keeps the phone's shell, as a tablet in portrait does.
const TABLET = { width: 1280, height: 800 };
const TABLET_PORTRAIT = { width: 800, height: 1280 };
const TABLET_COMPACT = { width: 960, height: 600 };

// The system's bars, at Android's geometry and drawn edge to edge over the app's bg: the status bar 24 at the top,
// the gesture bar 24 at the bottom with its handle.
const TABLET_STATUS = 24;
const TABLET_GESTURE = 24;

// The app's insets inside them: 24 at the sides, as the desktop's page (the screen is wide), and 16 above and below.
const TABLET_SIDE = 24;
const TABLET_EDGE = 16;
const TABLET_GUTTER = 24;
const TABLET_BAND = 56;

// The lead column holds the hero, the settings' sections or the connection card; the main column the rest. Under
// 1024 wide the lead narrows to 240 with the mascot at D 168 (the extension's), and the countries column to 160, so
// the server's name keeps about 150 of the row.
function tabletGeometry(width = TABLET.width) {
  const compact = width < 1024;
  const lead = compact ? 240 : 320;
  return {
    name: 'touch',
    lead,
    main: width - 2 * TABLET_SIDE - lead - TABLET_GUTTER,
    mascot: compact ? 168 : 217,
    countryWidth: compact ? 160 : 200,
  };
}

// The device's chrome, not the app's: the clock at the left, signal, Wi-Fi and battery at the right.
function TabletStatusBar({ plate = 'transparent' }) {
  return (
    <div style={{ height: TABLET_STATUS, boxSizing: 'border-box', padding: `0 ${TABLET_SIDE}px`, display: 'flex', alignItems: 'center', justifyContent: 'space-between', background: plate, flexShrink: 0 }}>
      <span style={{ ...T.labelS, color: 'var(--fg)' }}>13:04</span>
      <span style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        <ArtGlyph file="ios-signal.svg" width={17} height={11} />
        <ArtGlyph file="ios-wifi.svg" width={15} height={11} />
        <span style={{ position: 'relative', width: 24.5, height: 10.5, flexShrink: 0 }}>
          <ArtLayer file="ios-battery-body.svg" color="var(--fg)" box={{ left: 0, top: 0, width: 22, height: 11 }} style={{ opacity: 0.34 }} />
          <ArtLayer file="ios-battery-cap.svg" color="var(--fg)" box={{ left: 22.49, top: 3.5, width: 2, height: 4 }} style={{ opacity: 0.34 }} />
          <span style={{ position: 'absolute', right: 4.5, top: '50%', transform: 'translateY(-50%)', width: 18, height: 6.5, borderRadius: 1, background: 'var(--fg)' }} />
        </span>
      </span>
    </div>
  );
}

function TabletGestureBar() {
  return (
    <div aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TABLET_GESTURE, display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 40, pointerEvents: 'none' }}>
      <span style={{ width: 112, height: 4, borderRadius: 999, background: 'var(--divider)' }} />
    </div>
  );
}

// The system keyboard in landscape, about 320 of 800: Android's own surface, which the pages do not draw. The app
// resizes over it, so an overlay ends at its top edge.
const TABLET_KEYBOARD = 320;

function TabletKeyboard() {
  return (
    <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: TABLET_KEYBOARD, background: 'var(--surface2)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 35, ...SPEC_CAPTION }}>
      системная клавиатура Android, альбомная, около 320 dp
    </div>
  );
}

// A frame: the system's bars, the app inside its insets, and `overlay` (a scrim with a drawer, a dialog) from the
// status bar down to the screen's bottom, or to the keyboard's top while `keyboard` is up.
function TabletStage({ width = TABLET.width, children, overlay, keyboard = false }) {
  return (
    <TvDensity.Provider value={tabletGeometry(width)}>
      <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur, overflow: 'hidden' }}>
        <TabletStatusBar />
        <div style={{ position: 'absolute', left: TABLET_SIDE, right: TABLET_SIDE, top: TABLET_STATUS + TABLET_EDGE, bottom: TABLET_GESTURE + TABLET_EDGE, display: 'flex', flexDirection: 'column' }}>{children}</div>
        {overlay && <div style={{ position: 'absolute', left: 0, right: 0, top: TABLET_STATUS, bottom: keyboard ? TABLET_KEYBOARD : 0, zIndex: 20 }}>{overlay}</div>}
        {keyboard && <TabletKeyboard />}
        {!keyboard && <TabletGestureBar />}
      </div>
    </TvDensity.Provider>
  );
}

// ── K36: the band ──

// The band over both columns, 56: the logo centred over the lead, on the mascot's axis as on the TV; over the main
// the F5 pill at its start and at its end the phone header's actions — Add, QR and the bell (K1), ghost icon-btns 32,
// 16 apart so their 48 hit areas meet. Nothing in it scrolls away: a finger reaches it from anywhere, so a page has
// no way back to scroll for. The pill stays here and does not go under the logo as the TV's does: see K36,
// «Навигация».
function TabletBand({ active = 'home', unread = false }) {
  const d = useTabletGeometry();
  return (
    <div style={{ height: TABLET_BAND, display: 'flex', alignItems: 'center', gap: TABLET_GUTTER, flexShrink: 0 }}>
      <div style={{ width: d.lead, flexShrink: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <LogoText />
      </div>
      <div style={{ flex: 1, minWidth: 0, display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP }}>
        <BottomNav active={active} />
        <span style={{ flex: 1 }} />
        <IconBtn icon="add" />
        <IconBtn icon="qr_scan" />
        <HeaderBell unread={unread} plate="var(--bg)" />
      </div>
    </div>
  );
}

const useTabletGeometry = () => React.useContext(TvDensity);

// ── K36: Home ──

// Home is the TV's one page at touch density: the hero (TvHero, no logo — the band holds it) in the lead, the shelf
// and the open tile's head and servers in the main. Nothing scrolls away: the shelf and the head stand, and the
// list and the countries column each scroll on their own under the head — about seven rows of 56 at 1280 × 800.
// `scroll`, `swiping` and `press` are the shelf's (TvShelf); `empty` is K3's no-servers home.
function TabletHome({ width = TABLET.width, state = 'disconnected', tiles = TV_TILES, open = 'Glitch VPN', selected = 'Glitch VPN', scroll = null, swiping = false, press = null, empty = false, unread = false, overlay, keyboard = false, children }) {
  return (
    <TabletStage width={width} overlay={overlay} keyboard={keyboard}>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
        <TabletBand active="home" unread={unread} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TABLET_GUTTER }}>
          <TvHero state={state} empty={empty} head={false} />
          <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
            {!empty && <TvShelf tiles={tiles} open={open} selected={selected} add={false} scroll={scroll} swiping={swiping} press={press} />}
            <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div>
          </div>
        </div>
      </div>
    </TabletStage>
  );
}

// The open tile's head on a tablet: the TV's, with the provider's ⋮ after Update and Ping all.
function TabletHead(props) {
  return <TvPaneHead options {...props} />;
}

// The F18 menu of the open provider, under the head's ⋮ and right-aligned on it (the column's right edge).
function TabletProviderMenu() {
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, top: 'calc(var(--control) + 4px)', right: 0 }}>
      {MENUS.provider.map((item) => (
        <MenuItem key={item.label} {...item} />
      ))}
    </MenuPanel>
  );
}

// A server's long press: the F18 menu under the row, right-aligned on its buttons. It holds what the row's buttons
// do, in words, and for a server of the user's own its options (Rename, Share).
function TabletServerMenu({ favourite = false, own = false }) {
  const items = [
    { icon: favourite ? 'star' : 'star_outline', label: favourite ? 'Remove from favourites' : 'Add to favourites' },
    { icon: 'pulse', label: 'Check ping' },
    ...(own ? MENUS.myConfig : []),
  ];
  return (
    <MenuPanel style={{ position: 'absolute', zIndex: 10, top: 'calc(100% + 4px)', right: 8 }}>
      {items.map((item) => (
        <MenuItem key={item.label} {...item} />
      ))}
    </MenuPanel>
  );
}

// ── K36: the pages ──

// A page with the band: the lead and the main column under it. `main` is the main column's content; `column` holds
// it to the desktop settings' 640 at the main column's start, so a row's toggler stays near its label.
function TabletPage({ width = TABLET.width, active, lead, column = false, overlay, keyboard = false, unread = false, children }) {
  return (
    <TabletStage width={width} overlay={overlay} keyboard={keyboard}>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: TABLET_EDGE }}>
        <TabletBand active={active} unread={unread} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TABLET_GUTTER }}>
          <TabletLead>{lead}</TabletLead>
          <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>
            {column ? <div style={{ width: SETTINGS_COLUMN, maxWidth: '100%', flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div> : children}
          </div>
        </div>
      </div>
    </TabletStage>
  );
}

function TabletLead({ children }) {
  const d = useTabletGeometry();
  return <div style={{ width: d.lead, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 12 }}>{children}</div>;
}

// A column that scrolls on its own, ending in a fade where it goes on.
function TabletScroll({ children, more = false }) {
  return (
    <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24 }}>{children}</div>
      {more && <MoreBelow />}
    </div>
  );
}

// Settings: the phone's sections, one list in the lead (TvSectionList at touch density), the one tapped in the main
// as the phone draws it — its F19 blocks in the 640 column. Routing, a screen of its own on the phone, is a section
// here: a list and its detail have no level to push.
const TABLET_SECTIONS = [
  { id: 'interface', icon: 'palette', label: 'Interface' },
  { id: 'notifications', icon: 'notifications', label: 'Announcements' },
  { id: 'connection', icon: 'globe', label: 'Connection' },
  { id: 'routing', icon: 'route', label: 'Routing' },
  { id: 'about', icon: 'info', label: 'About' },
];

function TabletSettings({ width, section = 'interface', overlay, more = false, children }) {
  return (
    <TabletPage width={width} active="settings" column overlay={overlay} lead={<TvSectionList sections={TABLET_SECTIONS} active={section} />}>
      <TabletScroll more={more}>{children}</TabletScroll>
    </TabletPage>
  );
}

// Info: the K22 card in the lead, beside the hero's place on Home; in the main the K13 tabs Logs and Routing
// Inspector with the stream's actions at the line's end (the phone's header actions, PhoneStreamActions), the
// toolbar on one line, the phone's two-line rows (K23, K24) under it. A record opens its details in the drawer.
function TabletInfo({ width, tab = 'logs', toolbar, overlay, children }) {
  return (
    <TabletPage width={width} active="info" overlay={overlay} lead={<ConnectionSummaryCard state="connected" />}>
      <div style={{ height: 'var(--control)', display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP, flexShrink: 0 }}>
        <Segmented tabs options={INFO_TABS.map((t) => ({ id: t.id, label: t.label, icon: t.icon }))} selected={tab} />
        <span style={{ flex: 1 }} />
        <PhoneStreamActions />
      </div>
      {toolbar}
      <div style={{ position: 'relative', flex: 1, minHeight: 0, overflow: 'hidden' }}>
        {children}
        <MoreBelow />
      </div>
    </TabletPage>
  );
}

// The Logs toolbar on one line: «Log level» and the level, then the search across the rest — every control 32.
function TabletLogsToolbar({ level = 'info' }) {
  return (
    <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 12, flexShrink: 0 }}>
      <span style={{ ...T.label, color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Log level</span>
      <LogLevelSegmented selected={level} />
      <Field type="search" size="compact" placeholder="Search logs" style={{ flex: '1 1 0', minWidth: 200 }} />
    </div>
  );
}

// ── K36: portrait ──

// Portrait keeps the phone's shell: the header, the mascot and K9, the select column, the F5 pill at the bottom.
// The content stands in one column of at most 500 — the F6 sheet's widest — centred, so a sheet rising over it lines
// up with it; the header and the navigation keep the screen's width.
const PORTRAIT_COLUMN = 500;

function TabletPortraitHome({ state = 'connected' }) {
  return (
    <TabletPortraitStage>
      <div style={{ height: TABLET_BAND, boxSizing: 'border-box', padding: `0 ${TABLET_SIDE}px`, background: 'var(--surface)', display: 'flex', alignItems: 'center', gap: PHONE_ACTION_GAP, flexShrink: 0 }}>
        <LogoText />
        <span style={{ flex: 1 }} />
        <IconBtn icon="add" />
        <IconBtn icon="qr_scan" />
        <HeaderBell />
      </div>
      <div style={{ flex: 1, minHeight: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', paddingBottom: 10 }}>
        <div style={{ flex: 1, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 'var(--spacing-lg)' }}>
          <ConnectBtn state={state} />
          <ConnectionStatus layout="mobile" state={state} location="Amsterdam 1" />
        </div>
        <div style={{ width: PORTRAIT_COLUMN, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 'var(--spacing-xs)' }}>
          <SelectServerBtn variant="mobile" title="Amsterdam 1" flag="./assets/images/flags/nl.png" auto provider="Glitch VPN" ping={87} style={{ width: PORTRAIT_COLUMN }} />
          <StatusBar variant="mobile-refill" />
        </div>
      </div>
      <MobileNav active="home" />
    </TabletPortraitStage>
  );
}

function TabletPortraitStage({ children }) {
  return (
    <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', color: 'var(--fg)', fontFamily: FONT.tektur, overflow: 'hidden', display: 'flex', flexDirection: 'column', paddingBottom: TABLET_GESTURE, boxSizing: 'border-box' }}>
      <TabletStatusBar plate="var(--surface)" />
      {children}
      <TabletGestureBar />
    </div>
  );
}

// ── K36: the specimens ──

function TabletDiagram() {
  const k = 0.4;
  const g = tabletGeometry();
  const box = (style, label) => (
    <div style={{ position: 'absolute', border: '1px dashed var(--border)', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', textAlign: 'center', ...style }}>
      <span style={{ ...SPEC_CAPTION, whiteSpace: 'pre-line' }}>{label}</span>
    </div>
  );
  const top = (TABLET_STATUS + TABLET_EDGE) * k;
  const left = TABLET_SIDE * k;
  const band = TABLET_BAND * k;
  const body = top + band + TABLET_EDGE * k;
  const bottom = (TABLET_GESTURE + TABLET_EDGE) * k;
  const mainLeft = left + (g.lead + TABLET_GUTTER) * k;
  return (
    <div style={{ position: 'relative', width: TABLET.width * k, height: TABLET.height * k, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', borderRadius: 8, overflow: 'hidden' }}>
      {box({ left: 0, right: 0, top: 0, height: TABLET_STATUS * k, border: 'none', background: 'var(--surface)' }, '')}
      {box({ left, width: g.lead * k, top, height: band }, 'логотип по центру')}
      {box({ left: mainLeft, right: left, top, height: band }, 'F5 сверху · Add, QR, колокольчик')}
      {box({ left, width: g.lead * k, top: body, bottom }, 'lead 320\nhero: маскот D 217 и статус')}
      {box({ left: mainLeft, right: left, top: body, height: 72 * k }, 'полка, плитки 152 × 72, свайп')}
      {box({ left: mainLeft, right: left, top: body + (72 + 16) * k, height: 56 * k }, 'голова: имя, Update, Ping all, ⋮')}
      {box({ left: mainLeft, width: 200 * k, top: body + (72 + 16 + 56 + 12) * k, bottom }, 'страны\n200')}
      {box({ left: mainLeft + 216 * k, right: left, top: body + (72 + 16 + 56 + 12) * k, bottom }, 'серверы, строки 56\nсвой скролл')}
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: 4, top: TABLET_STATUS * k + 2 }}>24</span>
    </div>
  );
}

// A specimen stands on the page's bg in the phone scope, inside the tablet's geometry.
function TabletCell({ width = 560, children }) {
  return (
    <TvDensity.Provider value={tabletGeometry()}>
      <div data-platform="phone" style={{ width, padding: 8, boxSizing: 'border-box', background: 'var(--bg)', borderRadius: 8, display: 'flex', flexDirection: 'column', gap: 8, position: 'relative', color: 'var(--fg)' }}>{children}</div>
    </TvDensity.Provider>
  );
}

const tabletCell = (label, node, width) => ({ label, cells: [<TabletCell width={width}>{node}</TabletCell>] });

const SPECIMEN_ROW = { flag: 'nl', protocol: { transport: 'vless', network: 'xhttp' } };

XP.specs.K36 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="альбомный 1280 × 800 dp, в 0.4: lead 320 и main 888, системные полосы 24">
        <TabletDiagram />
      </Specimen>
      <SpecGrid
        columns={['части · планшет, касание 1:1']}
        labelWidth={150}
        align="start"
        rows={[
          tabletCell('плитки · покой, hover, pressed, открыта и в силе', (
            <div style={{ display: 'flex', gap: 12 }}>
              <TvTile tile={TV_TILES[3]} />
              <TvTile tile={TV_TILES[4]} look="hover" />
              <TvTile tile={TV_TILES[5]} look="pressed" />
              <TvTile tile={TV_TILES[2]} look="open" selected />
            </div>
          ), 680),
          tabletCell('строка · покой и избранное', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 2" ping={94} favourite />),
          tabletCell('строка · покой', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} />),
          tabletCell('строка · hover', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} state="hover" />),
          tabletCell('строка · pressed', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} state="pressed" />),
          tabletCell('строка · выбрана и подключена', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 1" ping={87} selected connected />),
          tabletCell('строка · пинг одного', <TvServerRow {...SPECIMEN_ROW} name="Amsterdam 3" ping={112} pinging />),
          tabletCell('голова · ⋮ провайдера', <TabletHead name="Glitch VPN" facts={<SubscriptionFacts />} />, 760),
          tabletCell('страны · в виде, покой', <TvCountryColumn countries={TV_COUNTRIES} more={[]} inView="Germany" />, 216),
          tabletCell('разделы Settings', <TvSectionList sections={TABLET_SECTIONS} active="interface" />, 336),
        ]}
      />
    </div>
    <SpecRules
      columns={4}
      rules={[
        {
          t: 'Когда раскладка планшета',
          items: [
            'Ширина окна от 840 и высота от 480 dp — классы окна «expanded» и «medium»; иначе оболочка телефона. Решает окно, а не устройство: планшет в портрете (800), разделённый экран, телефон на боку (840 × 390 — по высоте не влезают полка, голова и хотя бы три строки) получают телефон; раскрытый складной — планшет. Смена ширины (поворот, разделение экрана) меняет раскладку на лету: открытая плитка и выбор остаются (B-0478).',
            'Кадр 1280 × 800 dp (Medium_Tablet: 2560 × 1600 при xhdpi). Системные полосы — статус-бар 24 сверху и жестовая полоса 24 снизу — рисуются поверх bg приложения, край в край. Внутри них поля 24 по бокам (как страница десктопа: экран широкий) и 16 сверху и снизу. Сетка TV: полоса 56, под ней lead 320 и main 888, 24 между ними. Под 1024 по ширине lead — 240 с маскотом D 168, столбец стран — 160 (TB17).',
            'Портрет — оболочка телефона без изменений, только колонка: содержимое в одной колонке до 500 по центру (ширина шторки F6, поэтому шторка встаёт ровно над ней), шапка и навигация — во всю ширину (TB16). Отвергнуто: растянуть телефон на 800 — тогглер в 700 от подписи, кнопка сервера на 768; альбомная раскладка в портрете — в 800 lead и main оставляют списку меньше 300.',
          ],
        },
        {
          t: 'Плотность касания',
          items: [
            'Токены телефона, не TV ×1.25 и не десктоп: контролы 40, icon-btn 32 с зоной 48, строки списка 48 и 56 с двумя строками, расстояние между строками 8. Части Home — из kit-tv.jsx со значением density = touch (TvDensity): тот же код, другие размеры и состояния. Цель касания — 48 везде: где видимое меньше (icon-btn 32, страна 48 с шагом 56), зоны соседей сходятся и не перекрываются.',
            'Колец фокуса нет: касание не держит фокус. Где на TV фокус, на планшете тап: плитка открывает свои серверы, строка выбирает сервер, страна листает список. Hover (мышь, стилус) и pressed — как у строк кита: surface2 и surface3; выбранная строка и открытая плитка — surface3 и под пальцем не меняются. С клавиатурой (Bluetooth) кольцо F1 возвращается как на десктопе — 2, не 3.',
            'Отвергнуто: плотность TV ×1.25 — с вытянутой руки строка 70 и тело 17.5 избыточны, на экран влезает вдвое меньше серверов; плотность десктопа — строки 40 и icon-btn 28 меньше 48 под палец.',
          ],
        },
        {
          t: 'Home (TB1–TB10)',
          items: [
            'Одна страница, как на TV: hero слева (маскот D 217, под ним статус K9, имя сервера, провайдер с vpn_lock, если выбрал Auto, трафик), справа полка плиток, голова открытой плитки и её серверы со столбцом стран. Ничего не уезжает: полка и голова стоят, а список и столбец стран прокручиваются каждый сам — палец достаёт полку откуда угодно, и прятать её незачем (на TV она уезжала, чтобы отдать высоту списку под D-pad). При 800 по высоте в списке около семи строк.',
            'Полка листается свайпом. Плитка 152 × 72 (на TV 140): в колонке 888 пять плиток целиком и шестая срезана примерно наполовину в затухание у края экрана — это и говорит, что есть ещё. Бегунок под полкой — только пока ряд едет под пальцем, как системный скроллбар (TB8); в покое его нет. Плитки «+» нет: Add и QR стоят в полосе, как в шапке телефона, а в конце полки из десяти подписок «+» был бы в четырёх экранах свайпа. Порядок — как на TV: Auto, Favourites, провайдеры по последнему использованию.',
            'Опции провайдера (Account, Support, Details, Delete — меню F18 K10) — ⋮ в голове после Update и Ping all, и то же меню по долгому нажатию на плитку. Потянуть список вниз обновляет все подписки, как на телефоне (K10, K11): круг индикатора над списком, под головой. Пустой Home (K3): маскот 60 % и не нажимается, пустое состояние с «Add configuration» в main, полки нет (TB9).',
          ],
        },
        {
          t: 'Строка сервера, избранное и пинг',
          items: [
            'Строка — строка K11 56: флаг, имя над протоколом K8 (или над «Connected» с зелёной точкой у узла туннеля), пинг и две F1 ghost icon-btn 32 через 16 — ★ избранное и pulse — пинг этого сервера (B-0471, B-0472). Они видны на каждой строке: у пальца нет фокуса, который на TV их показывает. ★ не избранного — контурная star_outline, избранного — залитая star (K33). В покое контур и pulse — muted-fg, залитая ★ избранного — fg: столбец кнопок тихий рядом с именами. Тап по строке выбирает сервер (при поднятом туннеле — переподключает), тап по ★ — в избранное и обратно сразу, без тоста; тап по pulse — лоадер в кнопке, число встанет в слот пинга.',
            'Долгое нажатие на строку — меню F18 под строкой, по правому краю над кнопками: то же словами («Add to favourites» или «Remove from favourites», «Check ping»), а у своего сервера ещё Rename и Share (K11). Меню — путь для TalkBack и для тех, кто не узнаёт значки; кнопки — быстрый путь. Строки — черновики копирайтеру.',
            'Отвергнуто: кнопки только на выбранной строке — чтобы отметить сервер, его пришлось бы выбрать, а выбор переподключает; только долгое нажатие — избранное спрятано, а человек просил, чтобы оно было лёгким (B-0469, 8); число пинга как кнопка — не найти; ⋮ на каждой строке — третий значок там, где хватает двух.',
          ],
        },
        {
          t: 'Навигация',
          items: [
            'Выбрано: таблетка F5 вверху колонки main, в полосе вместе с Add, QR и колокольчиком справа; логотип — по центру над lead, на оси маскота, как на TV. Пункт в силе назван словом, полоса не уезжает — достаётся всегда.',
            'Таблетка под логотипом, как на TV (K32), здесь не берётся. На TV она ушла в lead ради лишней строки сервера в покое; на планшете полоса держит ещё Add, QR и колокольчик, и им вверху больше негде стоять: полка уходит к краю экрана, голова занята Update, Ping all и ⋮, а колокольчик и Add на Android стоят в правом верхнем углу. Полоса над main осталась бы ради трёх значков, и строки списку не прибавилось бы; а список здесь и так не уезжает и держит около семи строк при 800. Сетка с TV та же (lead и main, B-0478 строит её одним кодом), место таблетки — параметр раскладки.',
            'Отвергнуто: нижняя таблетка телефона — висит над последними строками списка и концом столбца стран, а в альбомной ориентации низ центра — между ладонями, дальше всего от больших пальцев; рейка десктопа размером под касание (56, пункты 40 с зоной 48) — значки без слов (на касании нет подсказки при наведении), четвёртая колонка слева перед hero и ещё 80 ширины у списка, и у неё свой язык активного пункта (surface2 и зелёный значок) рядом с синей таблеткой TV и телефона.',
          ],
        },
        {
          t: 'Settings и Info (TB11–TB14)',
          items: [
            'Settings — список и деталь, как настройки Android на планшете: разделы телефона строками 48 в lead (Interface, Announcements, Connection, Routing, About; TvSectionList с плотностью touch), раздел — в main блоками F19 телефона в колонке 640 у начала main, как вкладка десктопа: тогглер рядом с подписью. Заголовка раздела над блоками нет — он выбран в lead. Routing, на телефоне отдельный экран, здесь раздел: у списка с деталью нет уровня, куда толкать экран.',
            'Info — карточка соединения K22 в lead, на месте hero; в main вкладки K13 Logs и Routing Inspector и справа на их линии действия потока (пауза, Clear, Share — 32 через 16, как в шапке экрана телефона), под ними тулбар одной строкой (уровень и поиск; у Inspector — вкладки исхода и поиск), под ним строки телефона в две линии (K23, K24) во всю ширину. Запись открывает детали K25 в drawer.',
            'Выбор в настройках (Language, Mode, Engine, DNS…) открывается в drawer, а не шторкой (TB13): см. «Контейнеры».',
          ],
        },
        {
          t: 'Контейнеры',
          items: [
            'Выбрано: в альбомной раскладке каждая шторка F6 — drawer F12 справа, 536, от статус-бара до низа экрана, в мобильном охвате токенов (RightDrawer touch): контролы 40, ← и × — 32 с зоной 48, строки 48. Это добавление конфига (K7, TB15), выбор в настройках, детали подписки и записи, Share, мастер Add rule, диагностика (K26–K28) — по одному правилу, как на десктопе. Закрытие — ×, тап по скриму, системный back; «Stop adding?» после полезной работы — как везде (F13).',
            'Почему: шторка 500 посреди альбомного экрана — панель телефона, плавающая в центре, её ручка и свайп вниз далеко от обеих рук; с поднятой клавиатурой (≈ 320 из 800) шторке остаётся ≈ 430, и поле борется с клавиатурой — ловушка B-0476. Drawer начинается у верха, поэтому заголовок, поле и Paste стоят над клавиатурой (TB15). Material 3 для expanded тоже ставит боковую панель вместо нижней.',
            'Как есть: центр уведомлений K30 — уже правый drawer на всех оболочках (в touch-охвате, как остальные); диалог F13 — 358 по центру экрана, как на телефоне; тост F8 — телефонный, 358, в 16 под статус-баром по центру экрана. В портрете всё телефонное: шторки F6 до 500 по центру.',
          ],
        },
      ]}
    />
  </Spec>
);

Object.assign(window, {
  TABLET,
  TABLET_PORTRAIT,
  TABLET_COMPACT,
  tabletGeometry,
  TabletStage,
  TabletBand,
  TabletHome,
  TabletHead,
  TabletProviderMenu,
  TabletServerMenu,
  TabletPage,
  TabletSettings,
  TabletInfo,
  TabletLogsToolbar,
  TabletScroll,
  TabletPortraitHome,
  TABLET_SECTIONS,
});
