// Area: shell | K40 · The light look: the GLITCH wordmark held still on one frame of its glitch, and the power button that
// stands for the mascot as Connect on every shell, with the status under it. Its rules: K40-light-look.rules.md.

// The light look is on for what stands inside <LightLookOn>: the logo (LogoText, K1) draws the still wordmark and Connect
// on Home (HomeConnect) the power button. Outside it they are the glitching wordmark and the mascot (F4).
const LightLook = React.createContext(false);
const useLightLook = () => React.useContext(LightLook);

function LightLookOn({ children }) {
  return <LightLook.Provider value>{children}</LightLook.Provider>;
}

// ── The still wordmark ──

// One frame of the logo's own glitch, caught on the step a burst of slices starts: glitch-art's `frame` is the effect's
// state after that many 16.67 ms steps from the seed. Seed 3 is the one the top bar's logo runs on (LogoText), so the
// still is a moment of the same wordmark. `slices` are the bands as the frame draws them — y and height as parts of
// the artwork's height, the shift in logical px at the logo's 16.4 — so the app can draw the frame from these numbers;
// the picker (design/logo-stills.html, «Копировать числа») gives them for any step.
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

// The mascot's colours per state, on a disc: the fill is the lens's accent-bg, the ring the visor frame's brand colour,
// the glyph the accent's text shade. Connecting shows the kit's loader (F1) in the glyph's place. `label` is what a
// screen reader says, the mascot's word.
const POWER_LOOK = {
  disconnected: { fill: 'var(--accent-bg-blue)', ring: 'var(--brand-blue)', glyph: 'var(--accent-blue-fg)', label: 'Connect' },
  connecting: { fill: 'var(--accent-bg-yellow)', ring: 'var(--brand-gold)', glyph: null, label: 'Connecting' },
  connected: { fill: 'var(--accent-bg-green)', ring: 'var(--brand-green)', glyph: 'var(--accent-green-fg)', label: 'Disconnect' },
  error: { fill: 'var(--accent-bg-pink)', ring: 'var(--danger)', glyph: 'var(--danger-fg)', label: 'Retry' },
};

// large: phone, desktop simple and tablet, where the mascot is D 217; medium: desktop advanced (D 151.9) and the TV
// (D 140, read 140 dp at TV_SCALE). `pad` is the room over and under the disc, enough for the focus ring; K9 stands
// the home's gap under it, 32 from the disc on the phone (a disc has no bottom of its own to carry 48 as the dog does).
const POWER_SIZE = {
  large: { disc: 160, glyph: 72, ring: 4, pad: 8 },
  medium: { disc: 112, glyph: 48, ring: 3, pad: 16 },
};
const POWER_GLYPH = 'power_settings_circle';

// `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2, the TV's 3), 2 clear of
// the disc, round as the disc is. `hover` (a pointer, pressed the same) widens the ring by 2. `dimmed` is Home before
// the core's first status and with no servers: 60 %, not pressable.
function PowerBtn({ state = 'disconnected', size = 'large', focus = false, hover = false, dimmed = false }) {
  const look = POWER_LOOK[state] || POWER_LOOK.disconnected;
  const m = POWER_SIZE[size];
  const ring = m.ring + (hover && look.glyph ? 2 : 0);
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div
        role="button"
        aria-label={look.label}
        style={{
          width: m.disc,
          height: m.disc,
          borderRadius: '50%',
          background: look.fill,
          boxShadow: `inset 0 0 0 ${ring}px ${look.ring}`,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          ...(focus ? FOCUS_OUTLINE : null),
        }}
      >
        {look.glyph ? (
          <Icon name={POWER_GLYPH} size={m.glyph} color={look.glyph} />
        ) : (
          <div style={{ transform: `scale(${m.glyph / 24})` }}>
            <Loader />
          </div>
        )}
      </div>
    </div>
  );
}

// Connect on Home, on every shell: the mascot at D `width`, or in the light look the power button of the same shell —
// large where the mascot is 200 or more, medium below.
function HomeConnect({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth, focusHover = false }) {
  if (useLightLook()) return <PowerBtn state={state} size={width >= 200 ? 'large' : 'medium'} dimmed={dimmed} focus={focus} />;
  return <ConnectBtn state={state} width={width} dimmed={dimmed} focus={focus} focusWidth={focusWidth} focusHover={focusHover} />;
}

// ── K40: the specimens ──

const LIGHT_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const LIGHT_STATE_NAMES = ['idle', 'connecting', 'connected', 'error'];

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

const lightCell = (node, platform, padding = '8px 16px') => <Stage platform={platform} padding={padding}>{node}</Stage>;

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
    <span style={SPEC_HEAD}>Кнопка питания — четыре состояния и статус под ней</span>
    <SpecGrid
      columns={LIGHT_STATE_NAMES}
      labelWidth={128}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'телефон · 160', cells: LIGHT_STATES.map((s) => lightCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus layout="mobile" state={s} />))) },
        { label: 'desktop simple · 160', cells: LIGHT_STATES.map((s) => lightCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus state={s} />), 'desktop')) },
        { label: 'desktop advanced · 112, под ней детали K5', cells: LIGHT_STATES.map((s) => lightCell(<PowerBtn state={s} size="medium" />, 'desktop')) },
        { label: 'TV · 112 × 1.25, в фокусе', cells: LIGHT_STATES.map((s) => tvCell(s, true)) },
        { label: 'TV · без фокуса', cells: LIGHT_STATES.map((s) => tvCell(s, false)) },
        { label: 'планшет · 160, статус TV', cells: LIGHT_STATES.map((s) => lightCell(withStatus(<PowerBtn state={s} />, <TvHeroStatus state={s} width={TV_LEAD} />))) },
        { label: 'desktop · курсор', cells: LIGHT_STATES.map((s) => (s === 'connecting' ? null : lightCell(<PowerBtn state={s} hover />, 'desktop'))) },
        { label: 'desktop · фокус клавиатуры', cells: LIGHT_STATES.map((s) => lightCell(<PowerBtn state={s} focus />, 'desktop')) },
      ]}
    />
    <SpecRules columns={3} rules={rulesFrom('cards/K40-light-look.rules.md')} />
  </Spec>
);

Object.assign(window, {
  LightLook,
  useLightLook,
  LightLookOn,
  LOGO_STILL,
  LogoStill,
  PowerBtn,
  HomeConnect,
});
