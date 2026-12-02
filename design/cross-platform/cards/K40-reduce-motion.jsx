// Area: shell | K40 · Reduce motion: the GLITCH wordmark held still on one frame of its glitch and the mascot standing still
// (F4 `still`) on every shell, in every state, with the status under it; and Power Comet, the power button that is a look of
// Connect of its own, which the mode no longer swaps in. Its rules: K40-reduce-motion.rules.md.

// Reduce motion is on for what stands inside <ReduceMotionOn>: the logo (LogoText, K1) draws the still wordmark and the
// mascot on Home (HomeConnect) its still variant. Outside it they are the glitching wordmark and the running mascot (F4).
// The mode swaps nothing: which look Connect takes is <ConnectLookOn>'s (Power Comet), not the mode's.
const ReduceMotion = React.createContext(false);
const useReduceMotion = () => React.useContext(ReduceMotion);

function ReduceMotionOn({ children }) {
  return <ReduceMotion.Provider value>{children}</ReduceMotion.Provider>;
}

// ── The still wordmark ──

// One frame of the logo's own glitch, caught on the step a burst of slices starts: glitch-art's `frame` is the effect's
// state after that many 16.67 ms steps from the seed. Seed 3 is the one the top bar's logo runs on (LogoText), so the
// still is a moment of the same wordmark. `slices` are the bands as the frame draws them — y and height as parts of
// the artwork's height, the shift in logical px at the logo's 16.4 — so the app can draw the frame from these numbers;
// the picker (design/logo-stills.html, «Копировать числа») gives them for any step.
// The app's copy of these numbers is GlitchWordmark._heldFrame in lib/app/shell/glitch_wordmark.dart.
const LOGO_STILL_SEED = 3;
const LOGO_STILL = {
  step: 2201,
  seconds: '36.69',
  slices: [[0.016, 0.1, 1.1], [0.286, 0.115, 0.38], [0.458, 0.125, 0.11], [0.782, 0.138, -2.68]],
  aberration: [-0.32, 1.19],
  dance: [-0.45, -0.06],
  glitch: [0, 0],
  split: [0, 0, 0],
};

function LogoStill({ height = 16.4 }) {
  return <glitch-art art="logo" seed={String(LOGO_STILL_SEED)} frame={String(LOGO_STILL.step)} height={String(height)} />;
}

// ── Power Comet: the power button ──

// Connect's look on Home: the mascot (F4), or Power Comet inside <ConnectLookOn look="comet">. A setting chooses it
// (B-0618, drawn in a later round); the frames of Power Comet stand inside it, with Reduce motion or without.
const ConnectLook = React.createContext('dog');
const useConnectLook = () => React.useContext(ConnectLook);

function ConnectLookOn({ look = 'comet', children }) {
  return <ConnectLook.Provider value={look}>{children}</ConnectLook.Provider>;
}

// Orbit: a contour round the bare power sign, flat, in the state's one colour — the dim neutral track while idle, a
// closed yellow contour while connecting, a closed green one when connected, a pink one broken once on an error.
// Nothing in the button moves in any state, and nothing lies under the sign: no comet, no gradient, no glow. `contour`
// is the ring's colour and `glyph` the sign's, each the state's shade for a ring and a lone glyph, 3:1 or more on bg in
// every theme. `label` is what a screen reader says, the mascot's word.
const POWER_LOOK = {
  disconnected: { ring: 'track', glyph: 'var(--accent-blue-fg)', label: 'Connect' },
  connecting: { ring: 'closed', contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Connecting' },
  connected: { ring: 'closed', contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', label: 'Disconnect' },
  reconnecting: { ring: 'closed', contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Disconnect' },
  error: { ring: 'broken', contour: 'var(--danger)', glyph: 'var(--danger-fg)', label: 'Retry' },
};

// large: phone, desktop simple and tablet, where the mascot is D 217; medium: desktop advanced (D 151.9) and the TV
// (D 140, read 140 dp at TV_SCALE). `ring` is the contour's width at the button's edge, `track` the idle line in the
// middle of it. `pad` is the room over and under the button, enough for the focus ring; K9 stands the home's gap under
// it, 32 from the ring on the phone (a circle has no bottom of its own to carry 48 as the dog does).
const POWER_SIZE = {
  large: { disc: 160, glyph: 72, ring: 4, track: 2, pad: 8 },
  medium: { disc: 112, glyph: 48, ring: 3, track: 2, pad: 16 },
};
const POWER_GLYPH = 'power_settings_new';

// The error's one break: `at` its middle, degrees clockwise from twelve, and `width` its arc.
const ORBIT_BREAK = { at: 42, width: 32 };

// A ring `width` thick standing `inset` inside the button's edge, its fill `background`.
function OrbitRing({ inset = 0, width, background }) {
  const mask = `radial-gradient(farthest-side, transparent calc(100% - ${width}px), #000 calc(100% - ${width - 0.5}px))`;
  return <div style={{ position: 'absolute', inset, borderRadius: '50%', WebkitMaskImage: mask, maskImage: mask, background }} />;
}

// `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2 on every shell), 2 clear of
// the contour (--focus-offset-round, which a TV stage's focus look sets), round as the contour is. `hover` (a pointer, pressed the same) lifts the track to `divider` and thickens
// it by 1, and widens the contour by 2 inward. `dimmed` is Home before the core's first status and with no servers:
// 60 %, not pressable.
function PowerBtn({ state = 'disconnected', size = 'large', focus = false, hover = false, dimmed = false }) {
  const look = POWER_LOOK[state] || POWER_LOOK.disconnected;
  const m = POWER_SIZE[size];
  const ring = m.ring + (hover ? 2 : 0);
  const track = hover ? m.track + 1 : m.track;
  const breakFrom = ORBIT_BREAK.at - ORBIT_BREAK.width / 2;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div role="button" aria-label={look.label} style={{ position: 'relative', width: m.disc, height: m.disc, borderRadius: '50%', ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null) }}>
        <OrbitRing inset={(m.ring - track) / 2} width={track} background={hover ? 'var(--divider)' : 'var(--border)'} />
        {look.ring === 'closed' && <OrbitRing width={ring} background={look.contour} />}
        {look.ring === 'broken' && (
          <OrbitRing width={ring} background={`conic-gradient(from ${breakFrom}deg, transparent 0deg ${ORBIT_BREAK.width}deg, ${look.contour} ${ORBIT_BREAK.width}deg 360deg)`} />
        )}
        <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name={POWER_GLYPH} size={m.glyph} color={look.glyph} />
        </div>
      </div>
    </div>
  );
}

// Connect on Home, on every shell: the mascot at D `width`, standing still in Reduce motion; or, where Power Comet is the
// look, the power button of the same shell — large where the mascot is 200 or more, medium below. `reconnecting`, the
// link lost under a running session (K9), takes connecting's look in both — the yellow dog and the loader, the closed
// yellow contour — and K9's word under it tells the two apart; a tap there disconnects (K9's rules).
function HomeConnect({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth, focusHover = false }) {
  const still = useReduceMotion();
  if (useConnectLook() === 'comet') return <PowerBtn state={state} size={width >= 200 ? 'large' : 'medium'} dimmed={dimmed} focus={focus} />;
  return <ConnectBtn state={state === 'reconnecting' ? 'connecting' : state} width={width} dimmed={dimmed} focus={focus} focusWidth={focusWidth} focusHover={focusHover} still={still} />;
}

// ── K40: the specimens ──

const POWER_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const POWER_STATE_NAMES = ['idle', 'connecting', 'connected', 'error'];

// The still wordmark at 1:1 on the top bar's surface, and four times larger to read its slices.
function LogoStillSpecimen() {
  return (
    <Specimen caption={`seed ${LOGO_STILL_SEED}, шаг ${LOGO_STILL.step} (${LOGO_STILL.seconds} s от старта) · 1× и 4×`}>
      <div style={{ display: 'flex', alignItems: 'center', gap: 32, padding: '8px 16px', background: 'var(--surface)', borderRadius: 'var(--round-control)' }}>
        <div style={{ height: 40, display: 'flex', alignItems: 'center', padding: '0 4px' }}>
          <LogoStill />
        </div>
        <div style={{ zoom: 4, lineHeight: 0, padding: '4px 6px' }}>
          <LogoStill />
        </div>
      </div>
    </Specimen>
  );
}

const powerCell = (node, platform, padding = '8px 16px') => <Stage platform={platform} padding={padding}>{node}</Stage>;

const withStatus = (button, status, gap = 'var(--spacing-lg)') => (
  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap }}>
    {button}
    {status}
  </div>
);

// The still mascot's columns: the four states and Home with no servers, where the mascot stands at rest at 60 % and is
// not pressable (and on the TV takes no focus).
const STILL_STATES = [...POWER_STATES, 'empty'];
const STILL_STATE_NAMES = [...POWER_STATE_NAMES, 'серверов нет'];
const mascotState = (s) => (s === 'empty' ? 'disconnected' : s);

const stillMascot = (s, width = 217, extra = null) => <ConnectBtn state={mascotState(s)} width={width} dimmed={s === 'empty'} still {...extra} />;
const stillStatus = (s, node) => (s === 'empty' ? null : node);
const STILL_PAD = '8px';

const tvStillCell = (s, focus) => (
  <TvZoom>
    <div style={{ width: TV_LEAD, padding: '0 0 12px', background: 'var(--bg)', borderRadius: 8 }}>
      {withStatus(stillMascot(s, 140, focus && s !== 'empty' ? { focus: true, focusWidth: TV_FOCUS_PX, focusHover: true } : null), stillStatus(s, <TvHeroStatus state={s} />), 4)}
    </div>
  </TvZoom>
);

const tvCell = (state, focus) => (
  <TvZoom>
    <div style={{ width: TV_LEAD, padding: '0 0 12px', background: 'var(--bg)', borderRadius: 8 }}>
      {withStatus(<PowerBtn state={state} size="medium" focus={focus} />, <TvHeroStatus state={state} />, 4)}
    </div>
  </TvZoom>
);

XP.specs.K40 = () => (
  <Spec>
    <span style={SPEC_HEAD}>Неподвижный логотип — кадр глитча того же логотипа, seed 3; выбор кадра — страница «Неподвижный логотип»</span>
    <LogoStillSpecimen />
    <span style={SPEC_HEAD}>Неподвижный маскот — F4 still на каждой оболочке, в каждом состоянии; состояние читается словом в визоре или четырьмя полосами, без движения и без цвета</span>
    <SpecGrid
      columns={STILL_STATE_NAMES}
      labelWidth={128}
      align="start"
      gap="16px 16px"
      rows={[
        { label: 'телефон · D 217', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <ConnectionStatus layout="mobile" state={s} />)), undefined, STILL_PAD)) },
        { label: 'desktop simple · D 217', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <ConnectionStatus state={s} />)), 'desktop', STILL_PAD)) },
        { label: 'desktop advanced · D 151.9, под ним детали K5', cells: STILL_STATES.map((s) => powerCell(stillMascot(s, 151.9), 'desktop', STILL_PAD)) },
        { label: 'TV · D 140 × 1.25, в фокусе', cells: STILL_STATES.map((s) => tvStillCell(s, true)) },
        { label: 'TV · без фокуса', cells: STILL_STATES.map((s) => tvStillCell(s, false)) },
        { label: 'планшет · D 217, статус TV', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <TvHeroStatus state={s} width={TV_LEAD} />)), undefined, STILL_PAD)) },
        { label: 'desktop · курсор', cells: STILL_STATES.map((s) => (s === 'connecting' || s === 'empty' ? null : powerCell(stillMascot(s, 217, { hover: true }), 'desktop', STILL_PAD))) },
        { label: 'desktop · фокус клавиатуры', cells: STILL_STATES.map((s) => (s === 'empty' ? null : powerCell(stillMascot(s, 217, { focus: true }), 'desktop', STILL_PAD))) },
      ]}
    />
    <span style={SPEC_HEAD}>Power Comet («Орбита») — свой вид Connect, режим её больше не включает (B-0618); выбирается настройкой в следующем раунде. Четыре состояния и статус под ней; плоский контур и знак в цвете состояния, ничего не движется</span>
    <SpecGrid
      columns={POWER_STATE_NAMES}
      labelWidth={128}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'телефон · 160', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus layout="mobile" state={s} />))) },
        { label: 'desktop simple · 160', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus state={s} />), 'desktop')) },
        { label: 'desktop advanced · 112, под ней детали K5', cells: POWER_STATES.map((s) => powerCell(<PowerBtn state={s} size="medium" />, 'desktop')) },
        { label: 'TV · 112 × 1.25, в фокусе', cells: POWER_STATES.map((s) => tvCell(s, true)) },
        { label: 'TV · без фокуса', cells: POWER_STATES.map((s) => tvCell(s, false)) },
        { label: 'планшет · 160, статус TV', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <TvHeroStatus state={s} width={TV_LEAD} />))) },
        { label: 'desktop · курсор', cells: POWER_STATES.map((s) => (s === 'connecting' ? null : powerCell(<PowerBtn state={s} hover />, 'desktop'))) },
        { label: 'desktop · фокус клавиатуры', cells: POWER_STATES.map((s) => powerCell(<PowerBtn state={s} focus />, 'desktop')) },
      ]}
    />
    <SpecRules columns={3} rules={rulesFrom('cards/K40-reduce-motion.rules.md')} />
  </Spec>
);

Object.assign(window, {
  ReduceMotion,
  useReduceMotion,
  ReduceMotionOn,
  LOGO_STILL,
  LogoStill,
  PowerBtn,
  ConnectLook,
  useConnectLook,
  ConnectLookOn,
  HomeConnect,
  OrbitRing,
  ORBIT_BREAK,
});
