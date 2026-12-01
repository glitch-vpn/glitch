// Area: servers | K42 · Home with Play: the round Play button beside the bottom navigation, the connection's status and the
// chosen server at the top of the page, the countries as a strip, and the Settings row that switches this Home on. Its
// rules: K42-play-home.rules.md. The page built from these parts is K42-play-home-pages.jsx.

// ── K42: the Play button ──

// A round button 56 across, the navigation pill's height, on the pill's own plate: bg, the 1px border ring and the pill's
// shadow, the one other element allowed it, since it is a part of the bar. The glyph says the action — play_arrow
// connects, pause disconnects — in the colours of the person's sketch: Play green, Pause yellow, each the token's shade
// for a lone glyph (3:1 or more on bg in every theme). The contour says the state, as K40's Orbit does: a neutral ring
// at rest, closed and yellow while connecting, closed and green while connected, red with one break at the top right
// after an error, where the Orbit has its own. Nothing in it moves in any state, with or without Reduce motion. `label`
// is what a screen reader says.
const PLAY = 56;
const PLAY_CONTOUR = 2;
// The error's break is wider than the Orbit's 32°: on a circle of 56 that arc is 16 px of a 2 px line, which reads as a
// flaw rather than a break; 56° is 27 px.
const PLAY_BREAK = 56;
const PLAY_LOOK = {
  disconnected: { glyph: 'play_arrow', color: 'var(--accent-green-fg)', label: 'Connect' },
  connecting: { glyph: 'pause', color: 'var(--warning-mark)', contour: 'var(--warning-mark)', label: 'Connecting' },
  connected: { glyph: 'pause', color: 'var(--warning-mark)', contour: 'var(--accent-green-fg)', label: 'Disconnect' },
  error: { glyph: 'play_arrow', color: 'var(--danger-fg)', contour: 'var(--danger)', broken: true, label: 'Retry' },
};

// `disabled` is Home with no servers and before the core's first status: F1's disabled, 0.4, not pressable, the Play
// glyph on the neutral ring. `hover` (a pointer; pressed the same) lifts the plate to surface2. `focus` is the keyboard's
// ring, 2 clear of the round edge as on the power button (K40).
function PlayBtn({ state = 'disconnected', disabled = false, hover = false, focus = false }) {
  const look = disabled ? PLAY_LOOK.disconnected : PLAY_LOOK[state] || PLAY_LOOK.disconnected;
  const breakFrom = ORBIT_BREAK.at - PLAY_BREAK / 2;
  return (
    <div
      role="button"
      aria-label={look.label}
      aria-disabled={disabled || state === 'connecting' || undefined}
      style={{
        position: 'relative',
        width: PLAY,
        height: PLAY,
        borderRadius: '50%',
        flexShrink: 0,
        background: hover ? 'var(--surface2)' : 'var(--bg)',
        boxShadow: `${ring('var(--border)')}, 0 10px 14px 0 var(--overlay-inv)`,
        opacity: disabled ? 0.4 : 1,
        ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null),
      }}
    >
      {look.contour && !disabled && (
        <OrbitRing
          width={PLAY_CONTOUR}
          background={look.broken ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${PLAY_BREAK}deg, ${look.contour} ${PLAY_BREAK}deg 360deg)` : look.contour}
        />
      )}
      <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
        <Icon name={look.glyph} size={24} color={look.color} />
      </div>
    </div>
  );
}

// ── K42: the bar ──

// The phone's bottom bar with Play: the F5 pill and the button 12 apart, the two centred together in the 120 container,
// on every tab — the pill stands in one place whichever tab is open. `narrow` is a screen where the pill, the 12 and the
// button do not fit between the 16 sides: the pill keeps the bar's centre alone and the button floats over the page at
// the bar's right end, 16 from the screen's edge and 16 over the pill's top (the person's sketch). The app measures the
// pill, whose width the language and the font scale set; in English at 100 % the row needs 310, so the button floats only
// on a narrower screen, in a longer language (Turkish needs 336) or at a large font scale.
// `floating` lays the bar over the bottom of the scrolling page, as MobileNav does.
const PLAY_BAR_GAP = 12;
const PLAY_FLOAT_GAP = 16;

function PlayBar({ active = 'home', play = 'disconnected', disabled = false, narrow = false, floating = false }) {
  const button = <PlayBtn state={play} disabled={disabled} />;
  return (
    <div
      style={{
        position: floating ? 'absolute' : 'relative',
        left: 0,
        bottom: 0,
        width: '100%',
        height: MOBILE_NAV_AREA,
        boxSizing: 'border-box',
        padding: 'var(--spacing-xl) var(--spacing-md)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        gap: PLAY_BAR_GAP,
        flexShrink: 0,
        zIndex: 5,
      }}
    >
      <BottomNav active={active} />
      {narrow ? <div style={{ position: 'absolute', right: 'var(--spacing-md)', top: `calc(var(--spacing-xl) - ${PLAY_FLOAT_GAP + PLAY}px)` }}>{button}</div> : button}
    </div>
  );
}

// ── K42: the status at the top ──

// What Play acts on, at the very top of the page under the top bar: the status in body-s (danger after an error), the
// session's timer in code-s green while connected and, at the line's right end, the traffic as K9 writes it; under it the
// chosen server — the flag 24 × 16 and the name in headline, one line with an ellipsis (F7). Unlike K9 the name stands in
// every state, idle too: the select-server button that named the choice is gone, and Play needs to say what it connects.
// Under Auto, before the core names the node, the flag's slot holds vpn_lock 16 and the line is the pool («Balancing across
// 30 servers»). The block is the page's own, on bg, with no card: one cue — the list's selected row — already marks
// the choice. `layout` desktop puts Play at the left of the two lines (the desktop has no bottom bar) and leaves the timer
// to the K4 bar, as K9 does there.
function PlayStatusHead({ layout = 'phone', state = 'disconnected', flag = 'nl', name = 'Amsterdam 1', balancing = false, duration = '23m 58s', down = '4.2 MB', up = '429.1 KB', play, padding }) {
  const desktop = layout === 'desktop';
  const connected = state === 'connected';
  const lines = (
    <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
      <div style={{ height: 16, display: 'flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap' }}>
        <span style={{ ...T.bodyS, color: state === 'error' ? 'var(--danger-fg)' : 'var(--muted-fg)' }}>
          {STATUS_WORD[state]}
          {state === 'collecting' && <StatusDots />}
        </span>
        {connected && !desktop && <span style={{ ...T.codeS, color: 'var(--accent-green-fg)' }}>{duration}</span>}
        <span style={{ flex: 1 }} />
        {connected && !desktop && (
          <span style={{ display: 'flex', alignItems: 'center', gap: 16, ...T.codeS, color: 'var(--strong-muted)' }}>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_downward" size={12} />
              {down}
            </span>
            <span style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
              <Icon name="arrow_upward" size={12} />
              {up}
            </span>
          </span>
        )}
      </div>
      <div style={{ height: 28, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
        {balancing ? (
          <span style={{ width: 24, display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
            <Icon name="vpn_lock" size={16} />
          </span>
        ) : (
          <Flag code={flag} width={24} />
        )}
        <span style={{ ...T.headline, color: 'var(--fg)', flex: 1, minWidth: 0, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{balancing ? 'Balancing across 30 servers' : name}</span>
      </div>
    </div>
  );
  return (
    <div style={{ boxSizing: 'border-box', padding: padding ?? (desktop ? 0 : '12px var(--spacing-md)'), display: 'flex', alignItems: 'center', gap: 'var(--spacing-md)', flexShrink: 0, minWidth: 0 }}>
      {desktop && <PlayBtn {...play} />}
      {lines}
    </div>
  );
}

// ── K42: the countries as a strip ──

// The TV's countries column (K33) turned on its side for a phone's column: a strip of the provider's countries under the
// pinned Auto, by best ping as the list is, each a flag 16 × 12 and the name in body in a 32 tab, 8 apart so the 48 areas
// of two tabs meet over and under them. The country in view is the selected row's surface3 with its name in fg, the others
// surface and strong-muted — the shelf strip's look (TvShelfStrip), so the two strips read as one language. A tap scrolls
// the list to the country; scrolling the list moves the mark, and the strip brings the marked tab into view. It runs past
// the column to the screen's edge into the shelf's fade, the cut tab saying there is more. A provider in one country has
// no strip, as it has no column.
const COUNTRY_TAB = { height: 32, gap: 8 };

function CountryStrip({ countries = [...TV_COUNTRIES, ...TV_MORE_COUNTRIES], inView = 'Netherlands', offset = 0, density }) {
  const d = useDensity(density);
  return (
    <div style={{ position: 'relative', flexShrink: 0, marginRight: -d.bleed, overflow: 'hidden' }}>
      <div style={{ display: 'flex', gap: COUNTRY_TAB.gap, transform: `translateX(${-offset}px)` }}>
        {countries.map((c) => {
          const here = inView === c.name;
          return (
            <span
              key={c.name}
              style={{
                height: COUNTRY_TAB.height,
                boxSizing: 'border-box',
                padding: '0 12px',
                borderRadius: 8,
                display: 'flex',
                alignItems: 'center',
                gap: 8,
                flexShrink: 0,
                background: here ? SELECTED_ROW : 'var(--surface)',
                color: here ? 'var(--fg)' : 'var(--strong-muted)',
              }}
            >
              <Flag code={c.code} />
              <span style={{ ...T.body, whiteSpace: 'nowrap' }}>{c.name}</span>
            </span>
          );
        })}
      </div>
      {offset > 0 && <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, left: 0, width: SHELF_FADE, background: 'linear-gradient(to left, transparent, var(--bg))' }} />}
      <div aria-hidden="true" style={{ position: 'absolute', top: 0, bottom: 0, right: 0, width: SHELF_FADE, background: 'linear-gradient(to right, transparent, var(--bg))' }} />
    </div>
  );
}

// ── K42: the specimens ──

const PLAY_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const playCell = (node, platform, padding = 16) => (
  <Stage platform={platform} padding={padding}>
    {node}
  </Stage>
);

function PlayBarSpecimen({ width, height = MOBILE_NAV_AREA, play, narrow, disabled, caption }) {
  return (
    <Specimen caption={caption}>
      <Stage width={width} height={height}>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
          <PlayBar play={play} narrow={narrow} disabled={disabled} />
        </div>
      </Stage>
    </Specimen>
  );
}

function PhoneCell({ width = 390, children }) {
  return (
    <Stage width={width}>
      <TvDensity.Provider value={{ name: 'phone', main: width - 32, lead: 0, mascot: 0 }}>{children}</TvDensity.Provider>
    </Stage>
  );
}

XP.specs.K42 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Кнопка Play — пять состояний: знак говорит действие, контур — состояние; ничего не движется</span>
    <SpecGrid
      columns={['idle', 'connecting', 'connected', 'error', 'disabled']}
      labelWidth={128}
      gap="16px 24px"
      rows={[
        { label: 'телефон · 56', cells: [...PLAY_STATES.map((s) => playCell(<PlayBtn state={s} />)), playCell(<PlayBtn disabled />)] },
        { label: 'desktop · курсор', cells: [...PLAY_STATES.map((s) => (s === 'connecting' ? null : playCell(<PlayBtn state={s} hover />, 'desktop'))), null] },
        { label: 'desktop · фокус клавиатуры', cells: [...PLAY_STATES.map((s) => playCell(<PlayBtn state={s} focus />, 'desktop')), null] },
      ]}
    />
    <span style={SPEC_HEAD}>Нижняя панель — пилюля F5 и Play рядом, по центру вместе; на узком экране Play над панелью у правого края</span>
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-end', flexWrap: 'wrap' }}>
      <PlayBarSpecimen width={390} play="disconnected" caption="390 · не подключено" />
      <PlayBarSpecimen width={390} play="connected" caption="390 · подключено" />
      <PlayBarSpecimen width={300} height={192} play="disconnected" narrow caption="300 · узкий: ряд не влезает между полями 16" />
    </div>
    <span style={SPEC_HEAD}>Состояние и выбранный сервер вверху страницы — под шапкой, во всех состояниях с именем</span>
    <SpecGrid
      columns={['телефон · 390']}
      labelWidth={128}
      gap="12px 24px"
      rows={[
        { label: 'collecting', cells: [<PhoneCell><PlayStatusHead state="collecting" /></PhoneCell>] },
        { label: 'idle', cells: [<PhoneCell><PlayStatusHead state="disconnected" /></PhoneCell>] },
        { label: 'connecting', cells: [<PhoneCell><PlayStatusHead state="connecting" /></PhoneCell>] },
        { label: 'connected', cells: [<PhoneCell><PlayStatusHead state="connected" /></PhoneCell>] },
        { label: 'Auto, узел ещё не назван', cells: [<PhoneCell><PlayStatusHead state="connecting" balancing /></PhoneCell>] },
        { label: 'error', cells: [<PhoneCell><PlayStatusHead state="error" /></PhoneCell>] },
      ]}
    />
    <span style={SPEC_HEAD}>Desktop Standard — Play слева от двух строк, таймер в полосе K4</span>
    {playCell(<div style={{ width: 640 }}><PlayStatusHead layout="desktop" state="connected" play={{ state: 'connected' }} /></div>, 'desktop', '16px 24px')}
    <span style={SPEC_HEAD}>Страны строкой — столбец стран TV, повёрнутый для колонки телефона</span>
    <PhoneCell>
      <div style={{ padding: '12px 16px' }}>
        <CountryStrip />
      </div>
    </PhoneCell>
    <span style={SPEC_HEAD}>Строка в Settings › Interface — слова-заглушки до копирайтера</span>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <Specimen caption="телефон · выключено">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow />
          </SettingsGroup>
        </Stage>
      </Specimen>
      <Specimen caption="телефон · включено">
        <Stage width={390} padding={16}>
          <SettingsGroup>
            <PlayHomeRow on />
          </SettingsGroup>
        </Stage>
      </Specimen>
    </div>
    <SpecRules columns={3} rules={rulesFrom('cards/K42-play-home.rules.md')} />
  </Spec>
);

Object.assign(window, {
  PLAY,
  PLAY_LOOK,
  PlayBtn,
  PlayBar,
  PlayStatusHead,
  CountryStrip,
});
