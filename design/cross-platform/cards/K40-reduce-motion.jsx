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
// Nothing lies under the sign: no gradient, no glow. `comet` marks the states whose contour is the running comet outside
// Reduce motion (COMET); under it the button stands still in every state. `contour` is the ring's colour and `glyph` the
// sign's, each the state's shade for a ring and a lone glyph, 3:1 or more on bg in every theme. `label` is what a screen
// reader says, the mascot's word.
const POWER_LOOK = {
  disconnected: { ring: 'track', glyph: 'var(--accent-blue-fg)', label: 'Connect' },
  connecting: { ring: 'closed', comet: true, contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Connecting' },
  connected: { ring: 'closed', contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', label: 'Disconnect' },
  reconnecting: { ring: 'closed', comet: true, contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Disconnect' },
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

// ── Power Comet: the comet (B-0620) ──

// Outside Reduce motion the comet runs round the contour while connecting and reconnecting: a lap in `lapMs` at an even
// speed, clockwise, its head round and `length` degrees of tail behind it fading out (COMET_FADE: alpha t^1.5, t from the
// tail's end to the head), the contour's width, in warning-mark, over the idle track. A lap starts with the head at
// twelve and the tail grows out of it. On Connected the comet runs on to twelve in closeMs × (the arc left) / 360 along
// `closeCurve`, whose first slope is the lap's own speed (0.125 / 0.4 = 1600 / 500 inverted: no jolt), so it speeds up
// and lands at twelve; then the state's contour and sign come in over `fadeMs` (ease) as the comet fades. On an error
// or a disconnect the comet stops where it is and fades over `fadeMs` while the new state comes in. `at` is the head's
// place in a still frame of a running lap. Under Reduce motion none of this runs: the closed yellow contour stands.
const COMET = { lapMs: 1600, length: 120, closeMs: 500, closeCurve: [0.4, 0.125, 0.2, 1], fadeMs: 200, at: 250 };
const COMET_FADE = [0, 0.25, 0.5, 0.75, 1].map((t) => [t, Math.round(t ** 1.5 * 1000) / 1000]);
const COMET_SPEED = 360 / COMET.lapMs;

// A cubic-bezier's progress at time `x` (0–1), as CSS and Flutter's Cubic read it.
function cubicAt([x1, y1, x2, y2], x) {
  const at = (a, b, s) => 3 * (1 - s) * (1 - s) * s * a + 3 * (1 - s) * s * s * b + s * s * s;
  let lo = 0;
  let hi = 1;
  for (let i = 0; i < 30; i++) {
    const s = (lo + hi) / 2;
    if (at(x1, x2, s) < x) lo = s;
    else hi = s;
  }
  return at(y1, y2, (lo + hi) / 2);
}
const EASE = [0.25, 0.1, 0.25, 1];

// Where the comet stands `ms` into connecting: the head's angle from twelve and the tail's length.
const cometLap = (ms) => ({ head: (ms * COMET_SPEED) % 360, tail: Math.min(COMET.length, ms * COMET_SPEED) });
// The closing lap after Connected came with the comet at `from` (cometLap's): its length in ms, and the comet `ms` into it.
const closingMs = (from) => (COMET.closeMs * (360 - from.head)) / 360;
function cometClosing(from, ms) {
  const run = closingMs(from);
  const travelled = (360 - from.head) * (run > 0 ? cubicAt(COMET.closeCurve, Math.min(1, ms / run)) : 1);
  return { head: from.head + travelled, tail: Math.min(COMET.length, from.tail + travelled) };
}

// The comet with its head at `head` degrees from twelve and `tail` degrees behind it, at `alpha`.
function CometArc({ disc, ring, head, tail, alpha = 1, color = 'var(--warning-mark)' }) {
  if (alpha <= 0) return null;
  const stops = COMET_FADE.map(([t, a]) => `color-mix(in srgb, ${color} ${a * 100}%, transparent) ${t * tail}deg`).join(', ');
  const radius = disc / 2 - ring / 2;
  const rad = (head * Math.PI) / 180;
  return (
    <div style={{ position: 'absolute', inset: 0, opacity: alpha }}>
      {tail > 0 && <OrbitRing width={ring} background={`conic-gradient(from ${head - tail}deg, ${stops}, transparent ${tail}deg)`} />}
      <span style={{ position: 'absolute', left: disc / 2 + radius * Math.sin(rad) - ring / 2, top: disc / 2 - radius * Math.cos(rad) - ring / 2, width: ring, height: ring, borderRadius: '50%', background: color }} />
    </div>
  );
}

// A lap running on the page (keyframes xp-comet-lap), caught at COMET.at when it is paused or shot.
function RunningComet({ disc, ring }) {
  const delay = -(COMET.at / 360) * COMET.lapMs;
  return (
    <div style={{ position: 'absolute', inset: 0, animation: `xp-comet-lap ${COMET.lapMs}ms linear ${delay}ms infinite` }}>
      <CometArc disc={disc} ring={ring} head={0} tail={COMET.length} />
    </div>
  );
}

// One moment of the comet's motion, for a still frame: the comet at `head` and `tail` at `comet` alpha, and, once the
// state has moved on from `from`, the new state's contour and sign `mix` of the way in.
const CometPose = React.createContext(null);
function CometPoseOn({ pose, children }) {
  return <CometPose.Provider value={pose}>{children}</CometPose.Provider>;
}

// `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2 on every shell), 2 clear of
// the contour (--focus-offset-round, which a TV stage's focus look sets), round as the contour is. `hover` (a pointer, pressed the same) lifts the track to `divider` and thickens
// it by 1, and widens the contour by 2 inward. `dimmed` is Home before the core's first status and with no servers:
// 60 %, not pressable.
// Outside Reduce motion connecting and reconnecting draw the comet over the track instead of the closed contour: a lap
// running on the page, or the moment a <CometPoseOn> names.
function PowerBtn({ state = 'disconnected', size = 'large', focus = false, hover = false, dimmed = false }) {
  const look = POWER_LOOK[state] || POWER_LOOK.disconnected;
  const m = POWER_SIZE[size];
  const ring = m.ring + (hover ? 2 : 0);
  const track = hover ? m.track + 1 : m.track;
  const breakFrom = ORBIT_BREAK.at - ORBIT_BREAK.width / 2;
  const moving = !useReduceMotion();
  const pose = React.useContext(CometPose);
  const runs = moving && !!look.comet;
  const posed = moving && pose;
  const mix = posed && !runs ? pose.mix || 0 : 1;
  const from = posed ? POWER_LOOK[pose.from || 'connecting'] : look;
  const glyph = mix >= 1 ? look.glyph : `color-mix(in srgb, ${look.glyph} ${mix * 100}%, ${from.glyph})`;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div role="button" aria-label={look.label} style={{ position: 'relative', width: m.disc, height: m.disc, borderRadius: '50%', ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null) }}>
        <OrbitRing inset={(m.ring - track) / 2} width={track} background={hover ? 'var(--divider)' : 'var(--border)'} />
        {!runs && mix > 0 && (
          <div style={{ position: 'absolute', inset: 0, opacity: mix }}>
            {look.ring === 'closed' && <OrbitRing width={ring} background={look.contour} />}
            {look.ring === 'broken' && (
              <OrbitRing width={ring} background={`conic-gradient(from ${breakFrom}deg, transparent 0deg ${ORBIT_BREAK.width}deg, ${look.contour} ${ORBIT_BREAK.width}deg 360deg)`} />
            )}
          </div>
        )}
        {posed && <CometArc disc={m.disc} ring={m.ring} head={pose.head} tail={pose.tail ?? COMET.length} alpha={pose.comet ?? 1} />}
        {runs && !posed && <RunningComet disc={m.disc} ring={m.ring} />}
        <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name={POWER_GLYPH} size={m.glyph} color={glyph} />
        </div>
      </div>
    </div>
  );
}

// Connect on Home, on every shell: the mascot at D `width`, standing still in Reduce motion; or, where Power Comet is the
// look, the power button of the same shell — large where the mascot is 200 or more, medium below. `reconnecting`, the
// link lost under a running session (K9), takes connecting's look in both — the yellow dog and the loader, the running
// comet (the closed yellow contour in Reduce motion) — and K9's word under it tells the two apart; a tap there
// disconnects (K9's rules).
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

// ── The comet's motion (B-0620): moments, and a live specimen ──

// The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. Before
// it, a lap; on Connected the closing lap and the fade; on an error or a disconnect the fade where the comet stands.
// Returns the state the screen shows and the pose PowerBtn draws (none once the motion is over).
function cometTimeline(ms, outcome, outcomeAt) {
  if (ms < outcomeAt) return { state: 'connecting', pose: cometLap(ms) };
  const from = cometLap(outcomeAt);
  const after = ms - outcomeAt;
  const run = outcome === 'connected' ? closingMs(from) : 0;
  if (after < run) return { state: outcome, pose: { ...cometClosing(from, after), mix: 0 } };
  const stop = outcome === 'connected' ? cometClosing(from, run) : from;
  const fade = (after - run) / COMET.fadeMs;
  if (fade >= 1) return { state: outcome, pose: null, closed: run };
  const mix = cubicAt(EASE, fade);
  return { state: outcome, pose: { ...stop, comet: 1 - mix, mix } };
}

const posedBtn = (moment, size = 'large') => (
  <CometPoseOn pose={moment.pose}>
    <PowerBtn state={moment.state} size={size} />
  </CometPoseOn>
);

// A row of moments: each a button with its time under it.
function CometStrip({ moments, size = 'large' }) {
  return (
    <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start' }}>
      {moments.map(([caption, moment], i) => (
        <div key={i} style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
          {powerCell(posedBtn(moment, size), undefined, '0 8px')}
          <span style={{ ...SPEC_CAPTION, textAlign: 'center', maxWidth: 176 }}>{caption}</span>
        </div>
      ))}
    </div>
  );
}

// The outcomes the strips and the live specimen play: Connected late in a lap, Connected early (the longest closing
// lap), an error and a disconnect mid-lap.
const COMET_SCENES = [
  { id: 'connected', label: 'Connected на 250°', outcome: 'connected', at: (250 / 360) * COMET.lapMs + COMET.lapMs },
  { id: 'early', label: 'Connected на 40°', outcome: 'connected', at: (40 / 360) * COMET.lapMs },
  { id: 'error', label: 'Error', outcome: 'error', at: (250 / 360) * COMET.lapMs + COMET.lapMs },
  { id: 'cancel', label: 'Disconnect', outcome: 'disconnected', at: (250 / 360) * COMET.lapMs },
];

const msText = (ms) => `${Math.round(ms)} ms`;

function cometStripMoments(scene) {
  const at = scene.at;
  const t = (ms) => cometTimeline(ms, scene.outcome, at);
  if (scene.outcome !== 'connected') {
    return [
      [`${scene.label}: комета стоит на ${Math.round(cometLap(at).head)}°`, t(at)],
      [`+${COMET.fadeMs / 2} ms: гаснет на месте`, t(at + COMET.fadeMs / 2)],
      [`+${COMET.fadeMs} ms`, t(at + COMET.fadeMs)],
    ];
  }
  const run = closingMs(cometLap(at));
  return [
    [`${scene.label}: голова на ${Math.round(cometLap(at).head)}°, до 12 — ${msText(run)}`, t(at)],
    [`+${msText(run * 0.25)}`, t(at + run * 0.25)],
    [`+${msText(run * 0.5)}`, t(at + run * 0.5)],
    [`+${msText(run)}: голова на 12`, t(at + run - 0.01)],
    [`+${msText(run + COMET.fadeMs / 2)}: контур входит`, t(at + run + COMET.fadeMs / 2)],
    [`+${msText(run + COMET.fadeMs)}: Connected`, t(at + run + COMET.fadeMs)],
  ];
}

const LAP_MOMENTS = [0, 150, 300, 533, 1100, 1600].map((ms) => [
  ms === 0 ? 'старт: голова на 12' : `${ms} ms: ${Math.round(cometLap(ms).head) % 360}°${ms === 533 ? ', хвост во всю длину' : ms === 1600 ? ', второй круг' : ''}`,
  { state: 'connecting', pose: cometLap(ms) },
]);

// The live specimen: a scene plays on a loop — idle, connecting, the outcome, a pause — at the large and the medium size,
// K9 under the large. It follows the page's pause pill until a scene is picked; a picked scene plays regardless.
function CometLive() {
  const [scene, setScene] = React.useState(COMET_SCENES[0]);
  const [picked, setPicked] = React.useState(false);
  const [now, setNow] = React.useState(600 + 1100);
  const clock = React.useRef({ last: 0, t: 600 + 1100 });
  React.useEffect(() => {
    let raf = 0;
    const tick = (stamp) => {
      const c = clock.current;
      const live = picked || (window.GlitchArt && !window.GlitchArt.paused);
      if (c.last && live) c.t += stamp - c.last;
      c.last = stamp;
      setNow(c.t);
      raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [picked]);
  const idle = 600;
  const close = scene.outcome === 'connected' ? closingMs(cometLap(scene.at)) : 0;
  const cycle = idle + scene.at + close + COMET.fadeMs + 1400;
  const t = now % cycle;
  const moment = t < idle ? { state: 'disconnected', pose: null } : cometTimeline(t - idle, scene.outcome, scene.at);
  const pick = (s) => {
    setScene(s);
    setPicked(true);
    clock.current.t = 0;
  };
  return (
    <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
      {powerCell(withStatus(posedBtn(moment), <ConnectionStatus layout="mobile" state={moment.state} />), undefined, '8px 16px')}
      {powerCell(posedBtn(moment, 'medium'), 'desktop', '8px 16px')}
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        {COMET_SCENES.map((s) => (
          <span key={s.id} role="button" onClick={() => pick(s)} style={{ cursor: 'pointer' }}>
            <BtnSecondary label={s.label} state={s.id === scene.id && picked ? 'hover' : 'calm'} />
          </span>
        ))}
        <span style={{ ...SPEC_CAPTION, maxWidth: 200 }}>{picked ? 'сцена идёт по кругу' : 'идёт с пилюлей «Glitch: live»; кнопка сцены запускает её и на паузе'}</span>
      </div>
    </div>
  );
}

// K40's section on the comet: the live specimen, a lap's moments, each outcome's moments, and Reduce motion beside them.
function CometMotionSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Power Comet в движении — предложение B-0620: комета бежит в подключении и переподключении и на Connected добегает круг; с «Меньше анимации» ничего не движется</span>
      <Specimen caption={`живой образец · круг ${COMET.lapMs} ms ровно, хвост ${COMET.length}°, закрывающий круг до ${COMET.closeMs} ms, cubic-bezier(${COMET.closeCurve.join(', ')}), смена состояния ${COMET.fadeMs} ms ease`}>
        <CometLive />
      </Specimen>
      <Specimen caption="подключение: круг от 12 часов, хвост вырастает из головы">
        <CometStrip moments={LAP_MOMENTS} />
      </Specimen>
      {COMET_SCENES.map((s) => (
        <Specimen key={s.id} caption={s.outcome === 'connected' ? `${s.label}: комета добегает до 12 и ускоряется, контур Connected входит за ${COMET.fadeMs} ms; K9 сменился сразу` : `${s.label} посреди круга: комета не добегает, гаснет на месте за ${COMET.fadeMs} ms, новое состояние входит`}>
          <CometStrip moments={cometStripMoments(s)} />
        </Specimen>
      ))}
      <Specimen caption="средняя кнопка (112: desktop advanced, TV) — та же комета, контур 3, хвост тот же 120°">
        <CometStrip size="medium" moments={[LAP_MOMENTS[2], LAP_MOMENTS[4], ...cometStripMoments(COMET_SCENES[0]).slice(2, 5)]} />
      </Specimen>
      <Specimen caption="с «Меньше анимации» — подключение и переподключение: закрытый жёлтый контур, ничего не движется (как одобрено)">
        <ReduceMotionOn>{powerCell(<PowerBtn state="connecting" />, undefined, '0 8px')}</ReduceMotionOn>
      </Specimen>
    </>
  );
}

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
    <span style={SPEC_HEAD}>Power Comet («Орбита») — свой вид Connect, режим её больше не включает (B-0618); выбирается настройкой (K43). Четыре состояния и статус под ней; плоский контур и знак в цвете состояния; здесь — с «Меньше анимации», где ничего не движется, а подключение — закрытый жёлтый контур; комета вне режима — ниже</span>
    <ReduceMotionOn>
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
    </ReduceMotionOn>
    <CometMotionSpecimens />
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
  COMET,
  CometPoseOn,
  cometLap,
  cometTimeline,
});
