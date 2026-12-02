// Area: settings | K43 · Home style and the Connect button: the Settings rows that choose which Home the app opens on
// (Button, List, Table) and which look Connect takes (Glitch Dog, Power Comet), each a value row opening its thumbnails
// in a sheet or a drawer; and the Advanced
// settings switch, which only reveals the advanced settings. Its rules: K43-home-style.rules.md.

// ── The thumbnails ──

// Home's styles. Button is the Home with the large Connect (the mascot or Power Comet) and the server in a sheet or a
// drawer; List the Home with the servers on the page and Play in the bottom bar (K42); Table the advanced servers table
// with the Connect in its right column (K5, K12), on the desktop only. The words are drafts until the copywriter.
const HOME_STYLES = [
  { id: 'button', label: 'Button' },
  { id: 'list', label: 'List' },
  { id: 'table', label: 'Table', desktopOnly: true },
];
const homeStylesFor = (platform) => HOME_STYLES.filter((style) => platform === 'desktop' || !style.desktopOnly);

// Connect's looks: a list that will grow (seasonal looks and looks for fun). Glitch Dog is the default everywhere but on
// the TV, where Power Comet is.
const CONNECT_LOOKS = [
  { id: 'dog', label: 'Glitch Dog' },
  { id: 'comet', label: 'Power Comet' },
];

// A tile of a thumbnail picker, as Mimic to app's (K14): 96 wide, padding 8, radius 8, the picture over its name in
// label-s; bare at rest, surface2 under the pointer, and only the chosen one carries a cue — the picked ring.
const PICKER_TILE = 96;

function PickerTile({ label, selected = false, hover = false, children }) {
  return (
    <div
      role="radio"
      aria-checked={selected}
      aria-label={label}
      style={{
        width: PICKER_TILE,
        boxSizing: 'border-box',
        padding: 8,
        borderRadius: 8,
        background: hover && !selected ? 'var(--surface2)' : 'transparent',
        boxShadow: selected ? ring(PICKED.ring) : 'none',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        gap: 8,
        minWidth: 0,
        flexShrink: 0,
      }}
    >
      {children}
      <span style={{ ...T.labelS, color: 'var(--fg)', ...ONE_LINE, maxWidth: '100%' }}>{label}</span>
    </div>
  );
}

function PickerTiles({ children }) {
  return (
    <div role="radiogroup" style={{ display: 'flex', flexWrap: 'wrap', gap: 12 }}>
      {children}
    </div>
  );
}

// A Home in miniature: the screen as bg in a border ring, and in it only what tells one Home from another, in blocks of
// surface3 — the Connect in its idle blue (accent-bg-blue, its ring accent-blue-fg), as the mascot's visor and Power
// Comet's sign are while idle. The phone's screen is 44 × 88, about its 390 × 844; the desktop's window 80 × 56.
const THUMB = { phone: { width: 44, height: 88, radius: 8 }, desktop: { width: 80, height: 56, radius: 4 } };

const block = (left, top, width, height, background = 'var(--surface3)', radius = 1) => (
  <span style={{ position: 'absolute', left, top, width, height, borderRadius: radius, background }} />
);
const connectDot = (left, top, size) => (
  <span style={{ position: 'absolute', left, top, width: size, height: size, boxSizing: 'border-box', borderRadius: '50%', background: 'var(--accent-bg-blue)', boxShadow: ring('var(--accent-blue-fg)') }} />
);
const playDot = (left, top, size) => <span style={{ position: 'absolute', left, top, width: size, height: size, borderRadius: '50%', background: 'var(--accent-blue-fg)' }} />;
const rows = (left, top, width, count, height = 4, gap = 3) => Array.from({ length: count }, (_, i) => <React.Fragment key={i}>{block(left, top + i * (height + gap), width, height)}</React.Fragment>);

const THUMB_ART = {
  phone: {
    // The large Connect, its status and the server's button, the navigation at the bottom.
    button: () => [connectDot(10, 16, 24), block(14, 46, 16, 2, 'var(--muted-fg)'), block(6, 56, 32, 8, 'var(--surface3)', 2), block(12, 76, 20, 6, 'var(--surface3)', 3)],
    // The status line, the servers on the page, the navigation with Play beside it.
    list: () => [block(6, 8, 20, 2, 'var(--muted-fg)'), ...rows(6, 16, 32, 7), block(8, 76, 18, 6, 'var(--surface3)', 3), playDot(29, 75, 8)],
  },
  desktop: {
    button: () => [block(0, 0, 6, 56, 'var(--surface)', 0), connectDot(35, 9, 18), block(36, 32, 16, 2, 'var(--muted-fg)'), block(28, 39, 32, 6, 'var(--surface3)', 2), block(6, 50, 74, 6, 'var(--surface)', 0)],
    list: () => [block(0, 0, 6, 56, 'var(--surface)', 0), ...rows(10, 6, 12, 5, 3, 3), ...rows(26, 6, 48, 6, 4, 3), playDot(46, 46, 8)],
    table: () => [block(0, 0, 6, 56, 'var(--surface)', 0), block(10, 5, 42, 2, 'var(--muted-fg)'), ...rows(10, 10, 42, 7, 3, 3), block(56, 0, 1, 56, 'var(--border)', 0), connectDot(62, 6, 12), ...rows(60, 23, 16, 3, 2, 3)],
  },
};

function HomeStyleThumb({ style, platform = 'phone' }) {
  const box = THUMB[platform];
  return (
    <div aria-hidden="true" style={{ position: 'relative', width: box.width, height: box.height, borderRadius: box.radius, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: 0 }}>
      {THUMB_ART[platform][style]()}
    </div>
  );
}

// Connect's look in miniature, idle, on a 56 plate of bg in a border ring, as the Home thumbnails stand: the mascot at
// D 40 without its word (the visor 1.2 D, its lens as F4 draws it), or Power Comet's track round its sign at 16, about
// the 45 % of the real button. Every look takes the same plate, so a tile is the same size for any look the list grows
// to. At D 40 the dog's stripes are a pixel wide and blend into the plate, so the dog takes --mascot-thumbnail-dog
// (accent-bg-blue in dark, brand-blue in the light themes) and the frame accent-blue-fg, as a small blue glyph does:
// the dog reads against bg as it does at full size, in every theme.
const LOOK_BOX = 56;
const LOOK_DOG = 40;
const LOOK_PLATE = { position: 'relative', width: LOOK_BOX, height: LOOK_BOX, borderRadius: 8, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: 0 };

function ConnectLookThumb({ look }) {
  if (look === 'comet') {
    return (
      <div aria-hidden="true" style={LOOK_PLATE}>
        <OrbitRing inset={8} width={2} background="var(--border)" />
        <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name="power_settings_new" size={16} color="var(--accent-blue-fg)" />
        </div>
      </div>
    );
  }
  const scale = (1.2 / 168) * LOOK_DOG;
  return (
    <div aria-hidden="true" style={{ ...LOOK_PLATE, display: 'flex', justifyContent: 'center', alignItems: 'center' }}>
      <div style={{ position: 'relative', width: LOOK_DOG, height: LOOK_DOG / (535.69 / 608.94) }}>
        <span style={{ position: 'absolute', inset: 0, background: 'var(--mascot-thumbnail-dog)', ...maskOf('dog.svg') }} />
        <div style={{ position: 'absolute', left: '50%', top: 0.2946 * LOOK_DOG, width: 168, height: 84, transformOrigin: 'top center', transform: `translateX(-50%) scale(${scale})` }}>
          <span style={{ position: 'absolute', inset: 0, background: 'var(--accent-blue-fg)', ...maskOf('vr_headset_outline.svg', 'cover') }} />
          <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: 'var(--accent-bg-blue)', ...maskOf('vr_headset_inner.svg', 'cover') }} />
        </div>
      </div>
    </div>
  );
}

// ── The rows and their containers ──

// Home style and Connect button are value rows, as Language and Mode are (K14): the choice in force under the label and
// › at the row's end. A tap opens the tiles — an F6 sheet without × on the phone, an F12 drawer on the desktop — since a
// choice that needs a list of pictures does not stand inline in a settings row (the review rules' «A setting's own
// controls»). A pick applies and closes the container; the current one only closes it.
const homeStyleLabel = (id) => HOME_STYLES.find((style) => style.id === id).label;
const connectLookLabel = (id) => CONNECT_LOOKS.find((look) => look.id === id).label;

function HomeStyleRow({ selected = 'button', density = 'phone', state }) {
  return <SettingsGroupRow icon="home" label="Home style" value={homeStyleLabel(selected)} trail="link" state={state} density={density} />;
}

function ConnectButtonRow({ selected = 'dog', density = 'phone', state }) {
  return <SettingsGroupRow icon="power_settings_new" label="Connect button" value={connectLookLabel(selected)} trail="link" state={state} density={density} />;
}

// The containers' body is the tiles alone: three on the desktop, two on the phone and the tablet, where Table does not
// exist. `hover` names the tile under the pointer.
function HomeStyleChoices({ selected = 'button', platform = 'phone', hover = null }) {
  return (
    <PickerTiles>
      {homeStylesFor(platform).map((style) => (
        <PickerTile key={style.id} label={style.label} selected={style.id === selected} hover={style.id === hover}>
          <HomeStyleThumb style={style.id} platform={platform} />
        </PickerTile>
      ))}
    </PickerTiles>
  );
}

// One tile per look; as the list grows the tiles wrap onto further lines, and the container scrolls past its height.
function ConnectButtonChoices({ selected = 'dog', hover = null }) {
  return (
    <PickerTiles>
      {CONNECT_LOOKS.map((look) => (
        <PickerTile key={look.id} label={look.label} selected={look.id === selected} hover={look.id === hover}>
          <ConnectLookThumb look={look.id} />
        </PickerTile>
      ))}
    </PickerTiles>
  );
}

function HomeStyleSheet({ selected = 'button' }) {
  return <Sheet title="Home style" icon="home" close={false} maxHeight={PHONE_SHEET_MAX}><HomeStyleChoices selected={selected} /></Sheet>;
}

function HomeStyleDrawer({ selected = 'button', hover = null }) {
  return <RightDrawer title="Home style"><HomeStyleChoices selected={selected} platform="desktop" hover={hover} /></RightDrawer>;
}

function ConnectButtonSheet({ selected = 'dog' }) {
  return <Sheet title="Connect button" icon="power_settings_new" close={false} maxHeight={PHONE_SHEET_MAX}><ConnectButtonChoices selected={selected} /></Sheet>;
}

function ConnectButtonDrawer({ selected = 'dog', hover = null }) {
  return <RightDrawer title="Connect button"><ConnectButtonChoices selected={selected} hover={hover} /></RightDrawer>;
}

// Advanced settings: the usage mode as an F3 switch (the person, q67, 2026-12-02). On, it reveals the advanced settings
// on every tab; it chooses no layout. The line under the label says what it reveals; the words are drafts until the
// copywriter.
const ADVANCED_SETTINGS = { icon: 'tune', label: 'Advanced settings', description: 'Routing, DNS and connection in full' };

function AdvancedSettingsRow({ on = false, density }) {
  return <SettingsGroupRow icon={ADVANCED_SETTINGS.icon} label={ADVANCED_SETTINGS.label} description={ADVANCED_SETTINGS.description} control={<Toggle on={on} />} density={density} />;
}

// Reduce motion's line in this layout: the mode stills the logo and the Connect button, whichever look it takes, and
// swaps nothing (K40). A draft until the copywriter; lib/i18n still holds the line of the mode that swapped the button.
const REDUCE_MOTION_DRAFT = 'Still logo and Connect button';

// Connect button stands under Button and Table, whose Homes carry the large Connect; under List, Play in the bottom bar
// is the Connect, so the row is not shown.
const showsConnectButton = (style) => style !== 'list';

// The phone's Settings with these rows (the tablet takes the phone's blocks): General first, Advanced settings alone; then
// Interface: Home style, Connect button where it applies, Language, App theme, Interface scale, Reduce motion, Mimic to app.
function PhoneGeneralGroup({ mode = 'standard' }) {
  return (
    <SettingsGroup>
      <AdvancedSettingsRow on={mode === 'advanced'} />
    </SettingsGroup>
  );
}

function PhoneInterfaceStyled({ style = 'button', look = 'dog', theme = 'dark', reduceMotion = false }) {
  return (
    <SettingsGroup>
      <HomeStyleRow selected={style} />
      {showsConnectButton(style) && <ConnectButtonRow selected={look} />}
      <LanguageRow value="English" />
      <ThemeRow selected={theme} />
      <ScaleRow selected="1" />
      <ReduceMotionRow on={reduceMotion} description={REDUCE_MOTION_DRAFT} />
      <MimicRow selected="glitch" />
    </SettingsGroup>
  );
}

// The desktop's General with these rows: Advanced settings first, alone in its block with the advanced rows it reveals
// (Engine and the balancer strategies); then the Home block, Home style and Connect button; then the look of the app.
function DesktopGeneralStyled({ mode = 'standard', style = 'button', look = 'dog', engine = 'auto' }) {
  const advanced = mode === 'advanced';
  return (
    <>
      <SettingsGroup>
        <AdvancedSettingsRow density="desktop" on={advanced} />
        {advanced && <EngineDesktopRow selected={engine} />}
        {advanced && balancerEngines(engine).map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} />)}
      </SettingsGroup>
      <SettingsGroup>
        <HomeStyleRow selected={style} density="desktop" />
        {showsConnectButton(style) && <ConnectButtonRow selected={look} density="desktop" />}
      </SettingsGroup>
      <SettingsGroup>
        <LanguageRow density="desktop" value="English" />
        <ThemeDesktopRow selected="dark" />
        <ScaleRow density="desktop" selected="1" />
        <ReduceMotionRow density="desktop" on={false} description={REDUCE_MOTION_DRAFT} />
      </SettingsGroup>
    </>
  );
}

// The TV: no Home style (its Home is the shelf alone); Connect button is a row with its value that opens its choice in
// place, each look with its thumbnail, Power Comet the default.
const TV_CONNECT_CHOICES = CONNECT_LOOKS.map((look) => ({ id: look.id, label: look.label, lead: <div style={{ zoom: 0.5, flexShrink: 0 }}><ConnectLookThumb look={look.id} /></div> }));
const TV_DEFAULT_LOOK = 'comet';

// ── K43: the specimens ──

const THEME_IDS = ['dark', 'light-neutral', 'light-rose', 'light-cyan'];

// A specimen in a theme of its own: the theme's tokens are scoped to the wrapper. `height` gives a sheet or a drawer the
// stage it stands on.
const themed = (theme, node, platform, height) => (
  <div data-theme={theme} style={{ color: 'var(--fg)' }}>
    <Stage width={platform === 'desktop' ? 600 : 390} height={height} padding={height ? 0 : 16} platform={platform}>
      {node}
    </Stage>
  </div>
);

// The tiles of both pickers as the sheet holds them, on the sheet's surface, for the four themes' row.
const SheetBody = ({ children }) => (
  <div style={{ boxSizing: 'border-box', padding: 16, borderRadius: 12, background: 'var(--surface)', display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div>
);

XP.specs.K43 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Строки — как Language и Mode: выбор в силе под подписью, › в конце; нажатие открывает миниатюры в шторке или дровере</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · Button, Glitch Dog (по умолчанию)">
        {themed('dark', <SettingsGroup><HomeStyleRow /><ConnectButtonRow /></SettingsGroup>)}
      </Specimen>
      <Specimen caption="desktop · Table, Power Comet; курсор на Home style">
        {themed('dark', <SettingsGroup><HomeStyleRow density="desktop" selected="table" state="hover" /><ConnectButtonRow density="desktop" selected="comet" /></SettingsGroup>, 'desktop')}
      </Specimen>
    </div>
    <span style={SPEC_HEAD}>Шторка F6 без × на телефоне — плитки как у Mimic to app; выбранная в кольце picked. Телефон и планшет — Button и List</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="Home style · Button выбран (NM54)">{themed('dark', <HomeStyleSheet />, undefined, 300)}</Specimen>
      <Specimen caption="Connect button · Glitch Dog выбран (NM55)">{themed('dark', <ConnectButtonSheet />, undefined, 300)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Дровер F12 на desktop — те же плитки, у Home style ещё Table; список видов растёт (сезонные и для фана) и переносится</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="Home style · Table выбран, курсор над List (NS19)">{themed('dark', <HomeStyleDrawer selected="table" hover="list" />, 'desktop', 300)}</Specimen>
      <Specimen caption="Connect button · Power Comet выбран, курсор над Glitch Dog (NS20)">{themed('dark', <ConnectButtonDrawer selected="comet" hover="dog" />, 'desktop', 300)}</Specimen>
    </div>
    <span style={SPEC_HEAD}>Четыре темы — миниатюры шторки на токенах каждой темы</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {THEME_IDS.map((theme) => (
        <Specimen key={theme} caption={`${theme} · Button, Power Comet`}>
          {themed(theme, (
            <SheetBody>
              <HomeStyleChoices />
              <ConnectButtonChoices selected="comet" />
            </SheetBody>
          ))}
        </Specimen>
      ))}
    </div>
    <span style={SPEC_HEAD}>Advanced settings — переключатель первой группой (q67); только открывает продвинутые настройки, раскладку не выбирает</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · выключен">{themed('dark', <PhoneGeneralGroup />)}</Specimen>
      <Specimen caption="desktop · включён, под ним Engine и стратегии балансировщика">
        {themed('dark', (
          <SettingsGroup>
            <AdvancedSettingsRow density="desktop" on />
            <EngineDesktopRow selected="auto" />
            {balancerEngines('auto').map((id) => <BalancerStrategyRow key={id} density="desktop" engine={id} />)}
          </SettingsGroup>
        ), 'desktop')}
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K43-home-style.rules.md')} />
  </Spec>
);

Object.assign(window, {
  HOME_STYLES,
  CONNECT_LOOKS,
  PickerTile,
  HomeStyleThumb,
  ConnectLookThumb,
  HomeStyleRow,
  ConnectButtonRow,
  HomeStyleChoices,
  ConnectButtonChoices,
  HomeStyleSheet,
  HomeStyleDrawer,
  ConnectButtonSheet,
  ConnectButtonDrawer,
  ADVANCED_SETTINGS,
  AdvancedSettingsRow,
  PhoneGeneralGroup,
  PhoneInterfaceStyled,
  DesktopGeneralStyled,
  TV_CONNECT_CHOICES,
  TV_DEFAULT_LOOK,
  REDUCE_MOTION_DRAFT,
});
