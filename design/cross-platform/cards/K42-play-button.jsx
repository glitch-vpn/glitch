// Area: servers | K42 · the Play/Stop button of Home with Play: its states, its two looks (A «Orbit», B «Lens»), hover,
// press, keyboard focus and disabled, what a screen reader says, and where it stands — beside the bar's pill, floating over
// a narrow screen, at the head of the desktop's Standard window. Its rules: K42-play-button.rules.md. The bar and the page
// built round it are K42-play-home.jsx and K42-play-home-pages.jsx.

// ── K42: the button ──

// A round button 56 across, the navigation pill's height, on the pill's own plate: its 1px border ring and its shadow, the
// one other element allowed it, since it is a part of the bar. The glyph says what a tap does — play_arrow connects or
// retries, stop ends the session — and the contour says the state, as K40's Orbit does: the neutral ring at rest, closed
// and yellow while the state is moving, closed and green while connected, danger with one break at the top right after an
// error. The glyph takes the contour's colour, so the two never disagree; at rest, with no state to show, it is the
// Orbit's idle blue. Nothing in it moves in any state, with or without Reduce motion.
const PLAY = 56;
const PLAY_CONTOUR = 2;
// The error's break is wider than the Orbit's 32°: on a circle of 56 that arc is 16 px of a 2 px line, which reads as a
// flaw rather than a break; 56° is 27 px.
const PLAY_BREAK = 56;
// The play triangle's centre of mass sits a third of its width from its flat side, 3 px left of the box's centre at 24:
// it is set 2 px right, so it reads centred in the circle. The stop square is 16, a step under the triangle's 24, so the
// two hold about the same ink (16 × 16 against half of 20 × 24) and the glyph does not swell when it turns into Stop.
const PLAY_GLYPH = { play_arrow: { size: 24, shift: 2 }, stop: { size: 16, shift: 0 } };

// The colour each tone gives the contour, the glyph and look B's lens: the tokens' «ring and lone glyph» shades, 3:1 or
// more on bg and on their own accent-bg in every theme (K40). The lens is the mascot visor's own lens tint (F4).
const PLAY_TONE = {
  idle: { glyph: 'var(--accent-blue-fg)', lens: 'var(--accent-bg-blue)' },
  moving: { contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', lens: 'var(--accent-bg-yellow)' },
  connected: { contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', lens: 'var(--accent-bg-green)' },
  error: { contour: 'var(--danger)', glyph: 'var(--danger-fg)', lens: 'var(--accent-bg-pink)', broken: true },
};

// Each state: its glyph, its tone, whether a tap is taken, and what a screen reader says — the button's label (its action,
// the word a desktop tooltip shows too) and the status line's live announcement, which says the state. `status` is the
// word of the status line at the top of the page (K9's, and two new ones: Disconnecting, Reconnecting).
const PLAY_STATE = {
  disconnected: { glyph: 'play_arrow', tone: 'idle', label: 'Connect', status: 'Not connected' },
  connecting: { glyph: 'stop', tone: 'moving', label: 'Disconnect', status: 'Connecting' },
  connected: { glyph: 'stop', tone: 'connected', label: 'Disconnect', status: 'Connected' },
  disconnecting: { glyph: 'play_arrow', tone: 'moving', label: 'Disconnecting', status: 'Disconnecting', blocked: true },
  error: { glyph: 'play_arrow', tone: 'error', label: 'Retry', status: 'Error' },
  reconnecting: { glyph: 'stop', tone: 'moving', label: 'Disconnect', status: 'Reconnecting' },
};

// A: «Orbit» — K40's contour on the bar's plate, bg inside. B: «Lens» — the same contour and glyph on the state's
// accent-bg, the mascot's lens tint. The frames draw PLAY_LOOK_DEFAULT, the recommended one.
const PLAY_LOOKS = ['orbit', 'lens'];
const PLAY_LOOK_DEFAULT = 'lens';

// `disabled` is Home with no servers and before the core's first status: F1's disabled, 0.4, not pressable, the idle look.
// `hover` (a pointer) widens the contour by 1 inward and, at rest, lifts the plate's ring to divider at 2; `pressed` (touch
// and pointer) by 2, the ring at 3 — K40's grammar, the plate itself unchanged. `focus` is the keyboard's ring, F1's, 2
// clear of the round edge as on the power button (K40).
function PlayBtn({ state = 'disconnected', look = PLAY_LOOK_DEFAULT, disabled = false, hover = false, pressed = false, focus = false }) {
  const s = disabled ? PLAY_STATE.disconnected : PLAY_STATE[state] || PLAY_STATE.disconnected;
  const tone = PLAY_TONE[s.tone];
  const glyph = PLAY_GLYPH[s.glyph];
  const lift = disabled || s.blocked ? 0 : pressed ? 2 : hover ? 1 : 0;
  const track = lift ? { width: 1 + lift, color: 'var(--divider)' } : { width: 1, color: 'var(--border)' };
  const contour = PLAY_CONTOUR + lift;
  const breakFrom = ORBIT_BREAK.at - PLAY_BREAK / 2;
  return (
    <div
      role="button"
      aria-label={s.label}
      aria-disabled={disabled || s.blocked || undefined}
      style={{
        position: 'relative',
        width: PLAY,
        height: PLAY,
        borderRadius: '50%',
        flexShrink: 0,
        background: look === 'lens' ? tone.lens : 'var(--bg)',
        boxShadow: '0 10px 14px 0 var(--overlay-inv)',
        opacity: disabled ? 0.4 : 1,
        ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null),
      }}
    >
      <OrbitRing width={track.width} background={track.color} />
      {tone.contour && (
        <OrbitRing
          width={contour}
          background={tone.broken ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${PLAY_BREAK}deg, ${tone.contour} ${PLAY_BREAK}deg 360deg)` : tone.contour}
        />
      )}
      <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', paddingLeft: glyph.shift * 2, boxSizing: 'border-box' }}>
        <Icon name={s.glyph} size={glyph.size} color={tone.glyph} />
      </div>
    </div>
  );
}

// ── K42: the button's specimens ──

const PLAY_THEMES = [
  { id: 'dark', name: 'Dark' },
  { id: 'light-neutral', name: 'Light Neutral' },
  { id: 'light-rose', name: 'Light Rose' },
  { id: 'light-cyan', name: 'Light Cyan' },
];
// The columns of the state grid: every state, and Home with no servers (the same drawing as before the core's first status).
const PLAY_COLUMNS = [
  { id: 'disconnected', head: 'idle' },
  { id: 'none', head: 'no servers', disabled: true },
  { id: 'connecting', head: 'connecting' },
  { id: 'connected', head: 'connected' },
  { id: 'disconnecting', head: 'disconnecting' },
  { id: 'error', head: 'error' },
  { id: 'reconnecting', head: 'reconnecting' },
];
const PLAY_LOOK_NAME = { orbit: 'A · Орбита', lens: 'B · Линза' };

// A cell in one theme: the theme scope is the page's own [data-theme] block, so every token below it takes that theme.
function ThemeCell({ theme, platform, padding = 12, children }) {
  return (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage platform={platform} padding={padding} width="100%">
        <div style={{ display: 'flex', gap: 16, alignItems: 'center', justifyContent: 'center' }}>{children}</div>
      </Stage>
    </div>
  );
}

function PlayStateGrid({ look }) {
  return (
    <SpecGrid
      columns={PLAY_COLUMNS.map((c) => c.head)}
      labelWidth={128}
      gap="12px 16px"
      rows={PLAY_THEMES.map((t) => ({
        label: `${PLAY_LOOK_NAME[look]} · ${t.name}`,
        cells: PLAY_COLUMNS.map((c) => (
          <ThemeCell theme={t.id}>
            <PlayBtn look={look} state={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// Hover, press and focus on the three states a tap is taken in most, and disabled, for one look in every theme.
const PLAY_INTERACTIONS = [
  { head: 'idle · hover', state: 'disconnected', hover: true, platform: 'desktop' },
  { head: 'idle · press', state: 'disconnected', pressed: true },
  { head: 'idle · focus', state: 'disconnected', focus: true, platform: 'desktop' },
  { head: 'connected · hover', state: 'connected', hover: true, platform: 'desktop' },
  { head: 'connected · press', state: 'connected', pressed: true },
  { head: 'connected · focus', state: 'connected', focus: true, platform: 'desktop' },
  { head: 'error · hover', state: 'error', hover: true, platform: 'desktop' },
  { head: 'error · focus', state: 'error', focus: true, platform: 'desktop' },
  { head: 'disabled', state: 'disconnected', disabled: true },
];

function PlayInteractionGrid({ look }) {
  return (
    <SpecGrid
      columns={PLAY_INTERACTIONS.map((c) => c.head)}
      labelWidth={128}
      gap="12px 16px"
      rows={PLAY_THEMES.map((t) => ({
        label: `${PLAY_LOOK_NAME[look]} · ${t.name}`,
        cells: PLAY_INTERACTIONS.map(({ head, platform, ...props }) => (
          <ThemeCell theme={t.id} platform={platform}>
            <PlayBtn look={look} {...props} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// What a screen reader says, state by state: the button's label and whether it is available, and the status line's live
// announcement.
function PlaySpeechTable() {
  const cell = { font: "400 12px/16px 'Fira Sans', sans-serif", color: 'var(--strong-muted)' };
  const word = { font: "400 12px/16px 'JetBrains Mono', monospace", color: 'var(--fg)' };
  const rows = [
    ['idle', 'Connect, button', 'Not connected', 'подключает к серверу из статуса'],
    ['no servers', 'Connect, button, unavailable', 'нет строки', 'не нажимается; Add configuration в центре'],
    ['before the first status', 'Connect, button, unavailable', 'Collecting information', 'не нажимается'],
    ['connecting', 'Disconnect, button', 'Connecting', 'отменяет подключение'],
    ['connected', 'Disconnect, button', 'Connected', 'отключает'],
    ['disconnecting', 'Disconnecting, button, unavailable', 'Disconnecting', 'не нажимается, обычно доли секунды'],
    ['error', 'Retry, button', 'Error', 'повторяет к тому же серверу'],
    ['reconnecting', 'Disconnect, button', 'Reconnecting', 'прекращает попытки и отключает'],
  ];
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '176px 248px 184px 1fr', gap: '8px 24px', alignItems: 'baseline', maxWidth: 1000 }}>
      {['состояние', 'кнопка (label, роль, доступность)', 'строка статуса (live)', 'тап'].map((h) => (
        <span key={h} style={SPEC_HEAD}>
          {h}
        </span>
      ))}
      {rows.map((r) => (
        <React.Fragment key={r[0]}>
          <span style={SPEC_ROW}>{r[0]}</span>
          <span style={word}>{r[1]}</span>
          <span style={word}>{r[2]}</span>
          <span style={cell}>{r[3]}</span>
        </React.Fragment>
      ))}
    </div>
  );
}

// The recommended look where it stands, in one theme: beside the pill at 390, floating over a narrow 300, and at the head
// of the desktop's Standard window.
const PLACE_STATES = PLAY_COLUMNS;

function PlayPlacementGrid({ theme }) {
  const bar = (c, width, narrow) => (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage width={width} height={narrow ? 192 : MOBILE_NAV_AREA}>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
          <PlayBar play={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} narrow={narrow} />
        </div>
      </Stage>
    </div>
  );
  const head = (c) => (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage platform="desktop" padding="16px 24px">
        <div style={{ width: 448 }}>
          {c.disabled ? (
            <PlayStatusHead layout="desktop" state="collecting" play={{ disabled: true }} />
          ) : (
            <PlayStatusHead layout="desktop" state={c.id} play={{ state: c.id }} />
          )}
        </div>
      </Stage>
    </div>
  );
  return (
    <SpecGrid
      columns={['телефон 390 · рядом с пилюлей', 'узкий 300 · над панелью', 'desktop Standard · голова страницы']}
      labelWidth={128}
      align="end"
      gap="16px 24px"
      rows={PLACE_STATES.map((c) => ({ label: c.disabled ? 'no servers / до статуса' : c.head, cells: [bar(c, 390, false), bar(c, 300, true), head(c)] }))}
    />
  );
}

function PlayButtonSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Play/Stop — все состояния, два вида, четыре темы: знак говорит действие, контур и знак одного цвета говорят состояние; ничего не движется</span>
      <PlayStateGrid look="orbit" />
      <PlayStateGrid look="lens" />
      <span style={SPEC_HEAD}>Курсор, нажатие, фокус клавиатуры и disabled — вид B (рекомендую), четыре темы; вид A — в конце карточки</span>
      <PlayInteractionGrid look="lens" />
      <span style={SPEC_HEAD}>Меньше анимации — та же кнопка в каждом состоянии: в ней нечему двигаться</span>
      <ReduceMotionOn>
        <SpecGrid
          columns={PLAY_COLUMNS.map((c) => c.head)}
          labelWidth={128}
          gap="12px 16px"
          rows={['dark', 'light-neutral'].map((theme) => ({
            label: `B · ${theme === 'dark' ? 'Dark' : 'Light Neutral'} · Reduce motion`,
            cells: PLAY_COLUMNS.map((c) => (
              <ThemeCell theme={theme}>
                <PlayBtn state={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} />
              </ThemeCell>
            )),
          }))}
        />
      </ReduceMotionOn>
      <span style={SPEC_HEAD}>Что говорит скринридер</span>
      <PlaySpeechTable />
      <span style={SPEC_HEAD}>Где стоит — вид B, Dark</span>
      <PlayPlacementGrid theme="dark" />
      <span style={SPEC_HEAD}>Где стоит — вид B, Light Neutral</span>
      <PlayPlacementGrid theme="light-neutral" />
      <span style={SPEC_HEAD}>Вид A — курсор, нажатие, фокус и disabled</span>
      <PlayInteractionGrid look="orbit" />
      <SpecRules columns={3} rules={rulesFrom('cards/K42-play-button.rules.md')} />
    </>
  );
}

Object.assign(window, {
  PLAY,
  PLAY_STATE,
  PLAY_LOOK_DEFAULT,
  PlayBtn,
  PlayButtonSpecimens,
});
