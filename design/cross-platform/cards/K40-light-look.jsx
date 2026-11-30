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
// the artwork's height, the shift in logical px at the logo's 16.4 — so the app can draw the frame from these numbers.
const LOGO_STILL_SEED = 3;
const LOGO_STILLS = {
  A: { step: 2954, seconds: '49.24', slices: [[0.016, 0.125, -5.42], [0.153, 0.15, 4.71], [0.392, 0.093, 4.22], [0.607, 0.09, -0.29]], aberration: [-0.42, -1.13], dance: [0.47, 0.03], glitch: [-0.32, 0.07] },
  B: { step: 6837, seconds: '113.97', slices: [[0.076, 0.115, -2.81], [0.48, 0.115, 4.46], [0.736, 0.15, -5.33]], aberration: [0.29, -0.89], dance: [0.27, 0.24], glitch: [0, 0] },
  C: { step: 3831, seconds: '63.86', slices: [[0.126, 0.078, 0.49], [0.249, 0.093, -4.35], [0.505, 0.085, 2.99], [0.775, 0.085, 5.86]], aberration: [1.28, -0.07], dance: [-0.06, 0.55], glitch: [1.6, -0.5] },
};
// The candidate the light look's frames draw until the person chooses.
const LOGO_STILL = 'B';

function LogoStill({ still = LOGO_STILL, height = 16.4 }) {
  return <glitch-art art="logo" seed={String(LOGO_STILL_SEED)} frame={String(LOGO_STILLS[still].step)} height={String(height)} />;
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

// A candidate wordmark at 1:1 on the top bar's surface, and four times larger to read its slices.
function LogoStillSpecimen({ id }) {
  const still = LOGO_STILLS[id];
  return (
    <Specimen caption={`${id} · seed ${LOGO_STILL_SEED}, шаг ${still.step} (${still.seconds} s от старта)${id === LOGO_STILL ? ' · в кадрах' : ''}`}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, padding: 16, background: 'var(--surface)', borderRadius: 'var(--round-control)' }}>
        <div style={{ height: 40, display: 'flex', alignItems: 'center', padding: '0 4px' }}>
          <LogoStill still={id} />
        </div>
        <div style={{ zoom: 4, lineHeight: 0, padding: '4px 6px' }}>
          <LogoStill still={id} />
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
    <span style={SPEC_HEAD}>Неподвижный логотип — кандидаты: кадр глитча того же логотипа, seed 3</span>
    <div style={{ display: 'flex', gap: 32, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      {Object.keys(LOGO_STILLS).map((id) => (
        <LogoStillSpecimen key={id} id={id} />
      ))}
    </div>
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
  LOGO_STILLS,
  LogoStill,
  PowerBtn,
  HomeConnect,
});
