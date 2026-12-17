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
// the picker (design/logo-stills.html, «Copy numbers») gives them for any step.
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
// reader says, the mascot's word. `keep` (switching, K9 #840): the connection is up while another server is asked, so the
// contour stays, as the track's line, in the state's green and the comet of connecting runs over it in the same green, a
// lap in COMET.lapMs; under Reduce motion the closed green contour stands, as Connected's.
const POWER_LOOK = {
  disconnected: { ring: 'track', glyph: 'var(--accent-blue-fg)', label: 'Connect' },
  connecting: { ring: 'closed', comet: true, contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Connecting' },
  connected: { ring: 'closed', contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', label: 'Disconnect' },
  reconnecting: { ring: 'closed', comet: true, contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', label: 'Disconnect' },
  switching: { ring: 'closed', comet: true, keep: true, contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', label: 'Cancel switching' },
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
// How much of its colour the kept contour of switching keeps under the running comet, so the comet stands out of it.
const KEPT_CONTOUR = 0.45;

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
// `closeCurve`, whose first slope is the lap's own speed (0.075 / 0.4 = 300 / 1600: no jolt), so it speeds up and lands
// at twelve; there Arrival (ARRIVAL) plays. On an error or a disconnect the comet stops where it is and fades over
// `fadeMs` while the new state comes in. `at` is the head's place in a still frame of a running lap. Under Reduce motion
// none of this runs: the closed yellow contour stands.
const COMET = { lapMs: 1600, length: 120, closeMs: 300, closeCurve: [0.4, 0.075, 0.2, 1], fadeMs: 200, at: 250 };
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

const EASE_OUT = [0, 0, 0.58, 1];
const clamp01 = (v) => Math.max(0, Math.min(1, v));

// Where the comet stands `ms` into connecting: the head's angle from twelve and the tail's length.
const cometLap = (ms) => ({ head: (ms * COMET_SPEED) % 360, tail: Math.min(COMET.length, ms * COMET_SPEED) });
// The closing run after Connected came with the comet at `from` (cometLap's): the arc left to twelve in closeMs × arc / 360.
const closingMs = (from) => (COMET.closeMs * (360 - from.head)) / 360;
function cometClosing(from, ms) {
  const arc = 360 - from.head;
  const run = closingMs(from);
  const travelled = arc * (run > 0 ? cubicAt(COMET.closeCurve, Math.min(1, ms / run)) : 1);
  return { head: from.head + travelled, tail: Math.min(COMET.length, from.tail + travelled) };
}

// Arrival, the moment of Connected (the person, 2026-12-02, q76): the comet lands at twelve, the green contour and sign
// come in over `inMs` (ease) as it fades, and one flat 2 px ring in the contour's colour moves `grow` px out from the
// contour, fading from `alpha` to 0 over `pulseMs` (ease-out). `moment(from, after)` is the pose `after` ms past
// Connected, null once it is over; `total(from)` its length, at most 700 ms.
const ARRIVAL = {
  inMs: 100,
  pulseMs: 400,
  grow: 12,
  alpha: 0.8,
  total(from) {
    return closingMs(from) + this.pulseMs;
  },
  moment(from, after) {
    const run = closingMs(from);
    if (after < run) return { ...cometClosing(from, after), mix: 0 };
    const s = after - run;
    if (s >= this.pulseMs) return null;
    const mix = cubicAt(EASE, clamp01(s / this.inMs));
    const p = s / this.pulseMs;
    return { ...cometClosing(from, run), comet: 1 - mix, mix, pulse: { grow: this.grow * cubicAt(EASE_OUT, p), alpha: this.alpha * (1 - p) } };
  },
};

// ── Connected at rest, outside Reduce motion: Orbit with a glitch (B-0620, the person, 2026-12-02, q77: «Orbit», with
// «I'd join the orbit and the glitch») ──
// The comet that landed at twelve runs on in the contour's green, a lap in `lapMs`, its tail `length` degrees, while the
// contour under it narrows over `inMs` (ease) to the track's line — 2 px down the middle of the band, still in full
// accent-green-fg, so it holds the state's own contrast on bg in every theme and the 4 px comet stands out of it by width
// and its round head. Every 6–9 s the whole face — contour, sign and comet together — plays the brand's glitch for three steps of
// `stepMs` (GLITCH_STEPS: slices and the brand-pink and brand-blue channels), and the comet keeps running through it.
// The app draws each gap at random between 6 and 9 s; the card plays `gaps` in turn so a still frame is repeatable.
// `pose(ms)` is the pose `ms` into the state at rest, from where Arrival ended; under Reduce motion it never runs: the
// plain green contour stands. `narrow` (0–1) takes the contour from its width to the track's; `green` paints the comet in
// the state's contour colour.
const GLITCH_STEPS = [
  { split: 3, bands: [[0, 22, 0], [22, 38, -5], [38, 62, 0], [62, 76, 4], [76, 100, 0]] },
  { split: 2, bands: [[0, 46, 0], [46, 60, 3], [60, 100, 0]] },
  { split: 1, bands: [[0, 70, 0], [70, 80, -1], [80, 100, 0]] },
];
const CONNECTED_IDLE = {
  name: 'Orbit with a glitch',
  lapMs: 12000,
  length: 180,
  inMs: 1200,
  stepMs: 60,
  gaps: [6500, 8000, 7000],
  // The bursts' starts, ms from the start of rest, through `until`.
  bursts(until) {
    const starts = [];
    for (let at = 0, i = 0; at <= until; i++) {
      at += this.gaps[i % this.gaps.length];
      starts.push(at);
    }
    return starts;
  },
  pose(ms) {
    const k = cubicAt(EASE, clamp01(ms / this.inMs));
    const orbit = { mix: 1, narrow: k, head: (ms * 360) / this.lapMs, tail: this.length * k, comet: k, green: true };
    const burst = this.bursts(ms).find((at) => ms >= at && ms < at + this.stepMs * GLITCH_STEPS.length);
    return burst == null ? orbit : { ...orbit, glitch: GLITCH_STEPS[Math.floor((ms - burst) / this.stepMs)] };
  },
};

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
function RunningComet({ disc, ring, color }) {
  const delay = -(COMET.at / 360) * COMET.lapMs;
  return (
    <div style={{ position: 'absolute', inset: 0, animation: `xp-comet-lap ${COMET.lapMs}ms linear ${delay}ms infinite` }}>
      <CometArc disc={disc} ring={ring} head={0} tail={COMET.length} color={color} />
    </div>
  );
}

// One moment of the comet's motion, for a still frame: the comet at `head` and `tail` at `comet` alpha, and, once the
// state has moved on from `from`, the new state's contour and sign `mix` of the way in; past Connected, Arrival's ring
// (`pulse`) and a moment of the idle at rest (CONNECTED_IDLE: `narrow`, `green`, `glitch`).
const CometPose = React.createContext(null);
function CometPoseOn({ pose, children }) {
  return <CometPose.Provider value={pose}>{children}</CometPose.Provider>;
}

// `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2 on every shell), 2 clear of
// the contour (--focus-offset-round, which a TV stage's focus look sets), round as the contour is. `hover` (a pointer, pressed the same) lifts the track to `divider` and thickens
// it by 1, and widens the contour by 2 inward. `dimmed` is Home before the core's first status and with no servers:
// 60 %, not pressable.
// Outside Reduce motion connecting and reconnecting draw the comet over the track instead of the closed contour (switching
// keeps the contour, in green, under it): a lap running on the page, or the moment a <CometPoseOn> names; under Reduce motion every pose is ignored.
function PowerBtn({ state = 'disconnected', size = 'large', focus = false, hover = false, dimmed = false }) {
  const look = POWER_LOOK[state] || POWER_LOOK.disconnected;
  const m = POWER_SIZE[size];
  const moving = !useReduceMotion();
  const pose = React.useContext(CometPose);
  const runs = moving && !!look.comet;
  const posed = moving && pose;
  const ring = m.ring + (hover ? 2 : 0);
  const track = hover ? m.track + 1 : m.track;
  const breakFrom = ORBIT_BREAK.at - ORBIT_BREAK.width / 2;
  const mix = posed && !runs ? pose.mix || 0 : 1;
  const contourWidth = posed && pose.narrow ? ring - (ring - m.track) * pose.narrow : ring;
  const from = posed ? POWER_LOOK[pose.from || 'connecting'] : look;
  const glyph = mix >= 1 ? look.glyph : `color-mix(in srgb, ${look.glyph} ${mix * 100}%, ${from.glyph})`;
  const cometColor = posed && pose.green ? look.contour : undefined;
  // The state's contour, the sign and the comet of a pose; `tint` paints all three one colour, for a glitch's channel
  // copies, so a glitch slices and splits the comet with the contour.
  const face = (tint) => {
    const contour = tint || look.contour;
    const background = look.ring === 'broken'
      ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${ORBIT_BREAK.width}deg, ${contour} ${ORBIT_BREAK.width}deg 360deg)`
      : runs && look.keep
        ? `color-mix(in srgb, ${contour} ${KEPT_CONTOUR * 100}%, transparent)`
        : contour;
    return (
      <>
        {(!runs || look.keep) && mix > 0 && look.ring !== 'track' && (
          <div style={{ position: 'absolute', inset: 0, opacity: mix }}>
            <OrbitRing inset={(ring - (runs ? m.track : contourWidth)) / 2} width={runs ? m.track : contourWidth} background={background} />
          </div>
        )}
        <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <Icon name={POWER_GLYPH} size={m.glyph} color={tint || glyph} />
        </div>
        {posed && pose.head != null && <CometArc disc={m.disc} ring={m.ring} head={pose.head} tail={pose.tail ?? COMET.length} alpha={pose.comet ?? 1} color={tint || cometColor} />}
      </>
    );
  };
  const glitch = posed && pose.glitch;
  const layer = (style, node, key) => <div key={key} style={{ position: 'absolute', inset: 0, ...style }}>{node}</div>;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div role="button" aria-label={look.label} style={{ position: 'relative', width: m.disc, height: m.disc, borderRadius: '50%', ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null) }}>
        <OrbitRing inset={(m.ring - track) / 2} width={track} background={hover ? 'var(--divider)' : 'var(--border)'} />
        {posed && pose.pulse && layer({ opacity: pose.pulse.alpha }, <OrbitRing inset={-pose.pulse.grow} width={2} background={look.contour} />)}
        {glitch ? (
          <>
            {layer({ transform: `translateX(${-glitch.split}px)` }, face('var(--brand-pink)'))}
            {layer({ transform: `translateX(${glitch.split}px)` }, face('var(--brand-blue)'))}
            {glitch.bands.map(([top, bottom, dx], i) => layer({ clipPath: `inset(${top}% -8px ${100 - bottom}% -8px)`, transform: `translateX(${dx}px)` }, face(), i))}
          </>
        ) : (
          face()
        )}
        {runs && !posed && <RunningComet disc={m.disc} ring={m.ring} color={look.contour} />}
      </div>
    </div>
  );
}

// Connect on Home, on every shell: the mascot at D `width`, standing still in Reduce motion; or, where Power Comet is the
// look, the power button of the same shell — large where the mascot is 200 or more, medium below. `reconnecting`, the
// link lost under a running session (K9), takes connecting's look in both — the yellow dog and the loader, the running
// comet (the closed yellow contour in Reduce motion) — and K9's word under it tells the two apart; a tap there
// disconnects (K9's rules). `hover` is the pointer's, a press drawn the same.
function HomeConnect({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth, focusHover = false, hover = false }) {
  const still = useReduceMotion();
  if (useConnectLook() === 'comet') return <PowerBtn state={state} size={width >= 200 ? 'large' : 'medium'} dimmed={dimmed} focus={focus} hover={hover} />;
  return <ConnectBtn state={state} width={width} dimmed={dimmed} focus={focus} focusWidth={focusWidth} focusHover={focusHover} hover={hover} still={still} />;
}

// ── K40: the specimens ──

const POWER_STATES = ['disconnected', 'connecting', 'connected', 'error'];
const POWER_STATE_NAMES = ['idle', 'connecting', 'connected', 'error'];

// The still wordmark at 1:1 on the top bar's surface, and four times larger to read its slices.
function LogoStillSpecimen() {
  return (
    <Specimen caption={`seed ${LOGO_STILL_SEED}, step ${LOGO_STILL.step} (${LOGO_STILL.seconds} s in) · 1× and 4×`}>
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
const STILL_STATE_NAMES = [...POWER_STATE_NAMES, 'no servers'];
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
    <span style={SPEC_HEAD}>Still wordmark — one glitch frame of the same logo, seed 3; pick it on «Still wordmark»</span>
    <LogoStillSpecimen />
    <span style={SPEC_HEAD}>Still mascot — F4 still on every shell, every state; the state is a word in the visor or four bars, no motion, no colour</span>
    <SpecGrid
      columns={STILL_STATE_NAMES}
      labelWidth={128}
      align="start"
      gap="16px 16px"
      rows={[
        { label: 'phone · D 217', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <ConnectionStatus layout="mobile" state={s} />)), undefined, STILL_PAD)) },
        { label: 'desktop simple · D 217', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <ConnectionStatus state={s} />)), 'desktop', STILL_PAD)) },
        { label: 'desktop advanced · D 151.9, K5 under it', cells: STILL_STATES.map((s) => powerCell(stillMascot(s, 151.9), 'desktop', STILL_PAD)) },
        { label: 'TV · D 140 × 1.25, in focus', cells: STILL_STATES.map((s) => tvStillCell(s, true)) },
        { label: 'TV · no focus', cells: STILL_STATES.map((s) => tvStillCell(s, false)) },
        { label: 'tablet · D 217, TV status', cells: STILL_STATES.map((s) => powerCell(withStatus(stillMascot(s), stillStatus(s, <TvHeroStatus state={s} width={TV_LEAD} />)), undefined, STILL_PAD)) },
        { label: 'desktop · cursor', cells: STILL_STATES.map((s) => (s === 'connecting' || s === 'empty' ? null : powerCell(stillMascot(s, 217, { hover: true }), 'desktop', STILL_PAD))) },
        { label: 'desktop · keyboard focus', cells: STILL_STATES.map((s) => (s === 'empty' ? null : powerCell(stillMascot(s, 217, { focus: true }), 'desktop', STILL_PAD))) },
      ]}
    />
    <span style={SPEC_HEAD}>Power Comet («Orbit») — a Connect look of its own; the mode no longer enables it (B-0618), a setting does (K43). Four states, status under it; flat contour and sign in the state colour; here on Reduce motion: nothing moves, connecting is a closed yellow contour; comet off-mode is below</span>
    <ReduceMotionOn>
    <SpecGrid
      columns={POWER_STATE_NAMES}
      labelWidth={128}
      align="start"
      gap="16px 24px"
      rows={[
        { label: 'phone · 160', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus layout="mobile" state={s} />))) },
        { label: 'desktop simple · 160', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <ConnectionStatus state={s} />), 'desktop')) },
        { label: 'desktop advanced · 112, K5 under it', cells: POWER_STATES.map((s) => powerCell(<PowerBtn state={s} size="medium" />, 'desktop')) },
        { label: 'TV · 112 × 1.25, in focus', cells: POWER_STATES.map((s) => tvCell(s, true)) },
        { label: 'TV · no focus', cells: POWER_STATES.map((s) => tvCell(s, false)) },
        { label: 'tablet · 160, TV status', cells: POWER_STATES.map((s) => powerCell(withStatus(<PowerBtn state={s} />, <TvHeroStatus state={s} width={TV_LEAD} />))) },
        { label: 'desktop · cursor', cells: POWER_STATES.map((s) => (s === 'connecting' ? null : powerCell(<PowerBtn state={s} hover />, 'desktop'))) },
        { label: 'desktop · keyboard focus', cells: POWER_STATES.map((s) => powerCell(<PowerBtn state={s} focus />, 'desktop')) },
      ]}
    />
    </ReduceMotionOn>
    <CometMotionSpecimens />
    <ConnectedIdle />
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
  cubicAt,
  EASE,
  closingMs,
  ARRIVAL,
  CONNECTED_IDLE,
  powerCell,
  withStatus,
});
