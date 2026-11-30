// Area: shell | K40 · Reduce motion: the GLITCH wordmark held still on one frame of its glitch, and the power button that
// stands for the mascot as Connect on every shell, with the status under it. Its rules: K40-reduce-motion.rules.md.

// Reduce motion is on for what stands inside <ReduceMotionOn>: the logo (LogoText, K1) draws the still wordmark and Connect
// on Home (HomeConnect) the power button. Outside it they are the glitching wordmark and the mascot (F4).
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

// ── The power button ──

// Orbit: an orbit round the bare power sign, and the orbit's shape says the state — empty while idle, a comet that
// turns smoothly while connecting, one turn in 1.6 s, closed in the four brand colours when connected, closed and broken once on an error.
// The comet stands only while something happens, and it is the only thing that moves: the power sign stays in the
// centre in every state. `brand` is the state's visor-frame colour, the ring's; `glow` the lens's accent-bg, the
// centre's; `glyph` the accent's shade for a glyph: its -fg, and for connecting's yellow warning-mark. `label` is what
// a screen reader says, the mascot's word.
const POWER_LOOK = {
  disconnected: { ring: 'empty', glow: 'var(--accent-bg-blue)', glyph: 'var(--accent-blue-fg)', label: 'Connect' },
  connecting: { ring: 'comet', brand: 'var(--brand-gold)', glow: 'var(--accent-bg-yellow)', glyph: 'var(--warning-mark)', label: 'Connecting' },
  connected: { ring: 'closed', glow: 'var(--accent-bg-green)', glyph: 'var(--accent-green-fg)', label: 'Disconnect' },
  error: { ring: 'broken', brand: 'var(--danger)', glow: 'var(--accent-bg-pink)', glyph: 'var(--danger-fg)', label: 'Retry' },
};

// large: phone, desktop simple and tablet, where the mascot is D 217; medium: desktop advanced (D 151.9) and the TV
// (D 140, read 140 dp at TV_SCALE). `band` is the ring's width, `track` the empty orbit's line at the band's middle,
// `gap` the bg between the band and the glowing centre. `pad` is the room over and under the button, enough for the
// focus ring; K9 stands the home's gap under it, 32 from the ring on the phone (a circle has no bottom of its own to
// carry 48 as the dog does).
const POWER_SIZE = {
  large: { disc: 160, glyph: 72, band: 8, track: 2, gap: 8, pad: 8 },
  medium: { disc: 112, glyph: 48, band: 6, track: 2, gap: 6, pad: 16 },
};
const POWER_GLYPH = 'power_settings_new';

// The comet while connecting: its tail fades in from `from` and its head stands at from + sweep, degrees clockwise from
// twelve; the error's one break, `at` its middle and `width` its arc.
const ORBIT_COMET = { from: 200, sweep: 180 };
const ORBIT_BREAK = { at: 42, width: 32 };
const ORBIT_SPECTRUM = 'conic-gradient(from 0deg, var(--brand-blue), var(--brand-green) 25%, var(--brand-gold) 50%, var(--brand-pink) 75%, var(--brand-blue))';

// A ring `width` thick standing `inset` inside the button's edge, its fill `background`.
function OrbitRing({ inset = 0, width, background }) {
  const mask = `radial-gradient(farthest-side, transparent calc(100% - ${width}px), #000 calc(100% - ${width - 0.5}px))`;
  return <div style={{ position: 'absolute', inset, borderRadius: '50%', WebkitMaskImage: mask, maskImage: mask, background }} />;
}

function OrbitComet({ look, m, band }) {
  const radius = m.disc / 2 - band / 2;
  const head = ((ORBIT_COMET.from + ORBIT_COMET.sweep) * Math.PI) / 180;
  const dot = band + 6;
  const tail = `conic-gradient(from ${ORBIT_COMET.from}deg, transparent 0deg, color-mix(in srgb, ${look.brand} 30%, transparent) ${ORBIT_COMET.sweep * 0.35}deg, ${look.brand} ${ORBIT_COMET.sweep}deg, transparent ${ORBIT_COMET.sweep + 0.5}deg)`;
  return (
    <div style={{ position: 'absolute', inset: 0, animation: 'power-orbit 1.6s linear -0.4s infinite' }}>
      <OrbitRing width={band} background={tail} />
      <span
        style={{
          position: 'absolute',
          left: m.disc / 2 + radius * Math.sin(head) - dot / 2,
          top: m.disc / 2 - radius * Math.cos(head) - dot / 2,
          width: dot,
          height: dot,
          borderRadius: '50%',
          background: look.brand,
          boxShadow: '0 0 0 3px var(--bg)',
        }}
      />
    </div>
  );
}

// `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2, the TV's 3), 2 clear of
// the orbit, round as the orbit is. `hover` (a pointer, pressed the same) lifts the track to `divider` and widens the
// band by 2. `dimmed` is Home before the core's first status and with no servers: 60 %, not pressable.
function PowerBtn({ state = 'disconnected', size = 'large', focus = false, hover = false, dimmed = false }) {
  const look = POWER_LOOK[state] || POWER_LOOK.disconnected;
  const m = POWER_SIZE[size];
  const band = m.band + (hover ? 2 : 0);
  const track = hover ? m.track + 1 : m.track;
  const breakFrom = ORBIT_BREAK.at - ORBIT_BREAK.width / 2;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div role="button" aria-label={look.label} style={{ position: 'relative', width: m.disc, height: m.disc, borderRadius: '50%', ...(focus ? FOCUS_OUTLINE : null) }}>
        <OrbitRing inset={(m.band - track) / 2} width={track} background={hover ? 'var(--divider)' : 'var(--border)'} />
        {look.ring === 'comet' && <OrbitComet look={look} m={m} band={band} />}
        {look.ring === 'closed' && <OrbitRing width={band} background={ORBIT_SPECTRUM} />}
        {look.ring === 'broken' && (
          <OrbitRing width={band} background={`conic-gradient(from ${breakFrom}deg, transparent 0deg ${ORBIT_BREAK.width}deg, ${look.brand} ${ORBIT_BREAK.width}deg 360deg)`} />
        )}
        <div style={{ position: 'absolute', inset: m.band + m.gap, borderRadius: '50%', background: `radial-gradient(circle, ${look.glow} 0%, ${look.glow} 40%, var(--bg) 100%)` }} />
        <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name={POWER_GLYPH} size={m.glyph} color={look.glyph} />
        </div>
      </div>
    </div>
  );
}

// Connect on Home, on every shell: the mascot at D `width`, or in Reduce motion the power button of the same shell —
// large where the mascot is 200 or more, medium below.
function HomeConnect({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth, focusHover = false }) {
  if (useReduceMotion()) return <PowerBtn state={state} size={width >= 200 ? 'large' : 'medium'} dimmed={dimmed} focus={focus} />;
  return <ConnectBtn state={state} width={width} dimmed={dimmed} focus={focus} focusWidth={focusWidth} focusHover={focusHover} />;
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
    <span style={SPEC_HEAD}>Кнопка питания «Орбита» — четыре состояния и статус под ней; в подключении плавно движется одна комета</span>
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
  HomeConnect,
});
