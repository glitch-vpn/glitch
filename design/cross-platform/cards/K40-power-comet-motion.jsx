// Area: shell | K40 · Power Comet's comet in motion (B-0620, proposal): its timeline, the live specimens and the strips of
// key moments K40 shows — a lap, each outcome with Arrival on Connected, and Connected at rest, Orbit with a glitch (q77).
// The button and the comet are drawn in K40-reduce-motion.jsx; the rules in K40-reduce-motion.rules.md.

// ── The comet's motion (B-0620): moments, and a live specimen ──

// The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. Before
// it, a lap; on Connected the closing lap and Arrival (ARRIVAL), then CONNECTED_IDLE at rest when `idle`, or nothing;
// on an error or a disconnect the fade where the comet stands. Returns the state the screen shows and the pose PowerBtn
// draws (none once the motion is over).
function cometTimeline(ms, outcome, outcomeAt, idle = false) {
  if (ms < outcomeAt) return { state: 'connecting', pose: cometLap(ms) };
  const from = cometLap(outcomeAt);
  const after = ms - outcomeAt;
  if (outcome === 'connected') {
    const arrival = ARRIVAL.total(from);
    if (after < arrival) return { state: outcome, pose: ARRIVAL.moment(from, after) };
    return { state: outcome, pose: idle ? CONNECTED_IDLE.pose(after - arrival) : null };
  }
  const fade = after / COMET.fadeMs;
  if (fade >= 1) return { state: outcome, pose: null };
  const mix = cubicAt(EASE, fade);
  return { state: outcome, pose: { ...from, comet: 1 - mix, mix } };
}

const posedBtn = (moment, size = 'large') => (
  <CometPoseOn pose={moment.pose}>
    <PowerBtn state={moment.state} size={size} />
  </CometPoseOn>
);

// A row of moments: each a button with its time under it, in a cell that holds Arrival's ring at its widest (12 px out).
function CometStrip({ moments, size = 'large' }) {
  return (
    <div style={{ display: 'flex', gap: 16, alignItems: 'flex-start' }}>
      {moments.map(([caption, moment], i) => (
        <div key={i} style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
          {powerCell(posedBtn(moment, size), undefined, '8px 16px')}
          <span style={{ ...SPEC_CAPTION, textAlign: 'center', maxWidth: 192 }}>{caption}</span>
        </div>
      ))}
    </div>
  );
}

// The outcomes the strips and the live specimen play: Connected late in a lap, Connected early (the longest closing
// lap), an error and a disconnect mid-lap.
const COMET_SCENES = [
  { id: 'connected', label: 'Connected at 250°', outcome: 'connected', at: (250 / 360) * COMET.lapMs + COMET.lapMs },
  { id: 'early', label: 'Connected at 40°', outcome: 'connected', at: (40 / 360) * COMET.lapMs },
  { id: 'error', label: 'Error', outcome: 'error', at: (250 / 360) * COMET.lapMs + COMET.lapMs },
  { id: 'cancel', label: 'Disconnect', outcome: 'disconnected', at: (250 / 360) * COMET.lapMs },
];

const msText = (ms) => `${Math.round(ms)} ms`;

function cometStripMoments(scene) {
  const at = scene.at;
  const t = (ms) => cometTimeline(ms, scene.outcome, at);
  if (scene.outcome !== 'connected') {
    return [
      [`${scene.label}: comet stops at ${Math.round(cometLap(at).head)}°`, t(at)],
      [`+${COMET.fadeMs / 2} ms: fades in place`, t(at + COMET.fadeMs / 2)],
      [`+${COMET.fadeMs} ms`, t(at + COMET.fadeMs)],
    ];
  }
  const run = closingMs(cometLap(at));
  return [
    [`${scene.label}: head at ${Math.round(cometLap(at).head)}°, to 12 — ${msText(run)}`, t(at)],
    [`+${msText(run * 0.5)}`, t(at + run * 0.5)],
    [`+${msText(run)}: head at 12`, t(at + run - 0.01)],
    [`+${msText(run + 50)}: contour in, ring out`, t(at + run + 50)],
    [`+${msText(run + 200)}: ring at 8 px`, t(at + run + 200)],
    [`+${msText(run + ARRIVAL.pulseMs)}: Connected`, t(at + run + ARRIVAL.pulseMs)],
  ];
}

const LAP_MOMENTS = [0, 150, 300, 533, 1100, 1600].map((ms) => [
  ms === 0 ? 'start: head at 12' : `${ms} ms: ${Math.round(cometLap(ms).head) % 360}°${ms === 533 ? ', tail full length' : ms === 1600 ? ', second lap' : ''}`,
  { state: 'connecting', pose: cometLap(ms) },
]);

// A clock for a live specimen: `cycle` ms on a loop while the page's pause pill is live (or `always`), else held at
// `start`; `replay()` plays one cycle from `from` and holds at its end.
function useSpecimenClock(cycle, start, always = false) {
  const [now, setNow] = React.useState(start);
  const clock = React.useRef({ last: 0, t: start, once: false });
  React.useEffect(() => {
    let raf = 0;
    const tick = (stamp) => {
      const c = clock.current;
      const looping = always || (window.GlitchArt && !window.GlitchArt.paused);
      if (c.last && (looping || (c.once && c.t < cycle))) c.t += stamp - c.last;
      if (looping && c.t >= cycle) c.t %= cycle;
      c.last = stamp;
      setNow(c.t);
      raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [cycle, always]);
  const replay = (from = 0) => {
    clock.current.t = from;
    clock.current.once = true;
  };
  return [Math.min(now, cycle - 1), replay];
}

// The live specimen: a scene plays on a loop — idle, connecting, the outcome, a pause — at the large and the medium size,
// K9 under the large. It follows the page's pause pill until a scene is picked; a picked scene plays regardless.
function CometLive() {
  const [scene, setScene] = React.useState(COMET_SCENES[0]);
  const [picked, setPicked] = React.useState(false);
  const idle = 600;
  const close = scene.outcome === 'connected' ? ARRIVAL.total(cometLap(scene.at)) : COMET.fadeMs;
  const cycle = idle + scene.at + close + 1400;
  const [t, replay] = useSpecimenClock(cycle, idle + 1100, picked);
  const moment = t < idle ? { state: 'disconnected', pose: null } : cometTimeline(t - idle, scene.outcome, scene.at);
  const pick = (s) => {
    setScene(s);
    setPicked(true);
    replay(0);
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
        <span style={{ ...SPEC_CAPTION, maxWidth: 200 }}>{picked ? 'scene loops' : 'runs with «Glitch: live»; scene button starts it while paused'}</span>
      </div>
    </div>
  );
}

// K40's section on the comet: the live specimen, a lap's moments, each outcome's moments, and Reduce motion beside them.
function CometMotionSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Power Comet in motion — proposal B-0620: comet runs while connecting and reconnecting, on Connected it finishes the lap and plays Arrival (picked, q76); with Reduce motion nothing moves</span>
      <Specimen caption={`live sample · lap ${COMET.lapMs} ms even, tail ${COMET.length}°, closing lap to ${COMET.closeMs} ms, cubic-bezier(${COMET.closeCurve.join(', ')}); Arrival: contour in ${ARRIVAL.inMs} ms, ring 2 px to ${ARRIVAL.grow} px in ${ARRIVAL.pulseMs} ms; error, disconnect ${COMET.fadeMs} ms ease`}>
        <CometLive />
      </Specimen>
      <Specimen caption="connecting: lap from 12, tail grows out of the head">
        <CometStrip moments={LAP_MOMENTS} />
      </Specimen>
      {COMET_SCENES.map((s) => (
        <Specimen key={s.id} caption={s.outcome === 'connected' ? `${s.label}: comet runs to 12 and speeds up; Arrival — contour in ${ARRIVAL.inMs} ms, one 2 px ring out to ${ARRIVAL.grow} px and fades; K9 updates now` : `${s.label} mid-lap: comet stops short, fades in place over ${COMET.fadeMs} ms, new state comes in`}>
          <CometStrip moments={cometStripMoments(s)} />
        </Specimen>
      ))}
      <Specimen caption="medium button (112: desktop advanced, TV) — same comet, contour 3, same tail 120°, Arrival ring still 2 px to 12 px">
        <CometStrip size="medium" moments={[LAP_MOMENTS[2], LAP_MOMENTS[4], ...cometStripMoments(COMET_SCENES[0]).slice(2, 5)]} />
      </Specimen>
      <Specimen caption="switching to another server under a connection that stays up (#840, proposal after the approved Switching): the sign and the contour stay green, the contour as the track's line at 45 %, the comet of connecting in full green over it — 160 and 112; with Reduce motion the closed green contour stands, as Connected's">
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
          {powerCell(<PowerBtn state="switching" />, undefined, '8px 16px')}
          {powerCell(<PowerBtn state="switching" size="medium" />, 'desktop', '8px 16px')}
          <ReduceMotionOn>{powerCell(<PowerBtn state="switching" />, undefined, '8px 16px')}</ReduceMotionOn>
        </div>
      </Specimen>
      <Specimen caption="with Reduce motion — connecting and reconnecting: closed yellow contour, nothing moves (as approved)">
        <ReduceMotionOn>{powerCell(<PowerBtn state="connecting" />, undefined, '0 8px')}</ReduceMotionOn>
      </Specimen>
    </>
  );
}

// ── Connected at rest: Orbit with a glitch (q77) ──

// The idle live: idle, connecting, Connected with the head at 250° in the second lap and Arrival, then Connected at rest
// for IDLE_HOLD ms — long enough for two bursts — on a loop while the pause pill is live. Paused or shot, it holds in the
// first burst; «Replay» plays the cycle once from connecting.
const IDLE_AT = (250 / 360) * COMET.lapMs + COMET.lapMs;
const IDLE_LEAD = 400;
const IDLE_HOLD = 15000;
const IDLE_REST = IDLE_LEAD + IDLE_AT + ARRIVAL.total(cometLap(IDLE_AT));
const IDLE_BURST = CONNECTED_IDLE.gaps[0];
function IdleLive({ size = 'large' }) {
  const [t, replay] = useSpecimenClock(IDLE_REST + IDLE_HOLD, IDLE_REST + IDLE_BURST + 30);
  const moment = t < IDLE_LEAD ? { state: 'disconnected', pose: null } : cometTimeline(t - IDLE_LEAD, 'connected', IDLE_AT, true);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
      {powerCell(withStatus(posedBtn(moment, size), <ConnectionStatus layout="mobile" state={moment.state} />), undefined, '16px 24px')}
      <span role="button" onClick={() => replay(IDLE_LEAD)} style={{ cursor: 'pointer' }}>
        <BtnSecondary label="Replay" />
      </span>
    </div>
  );
}

// The idle's moments at rest, `ms` from the end of Arrival: the comet coming in, a lap under way, a burst step by step.
const IDLE_MOMENTS = [
  [0, 'rest: head at 12, contour 4 px'],
  [600, '0.6 s: comet appears'],
  [1200, '1.2 s: contour 2 px, on track line'],
  [6000, '6 s: 180°'],
  [IDLE_BURST, `${IDLE_BURST / 1000} s: glitch, slices 5 px, ch 3 px`],
  [IDLE_BURST + 60, '+60 ms: 3 px, 2 px'],
  [IDLE_BURST + 120, '+120 ms: 1 px, 1 px'],
  [IDLE_BURST + 180, '+180 ms: rest, comet runs on'],
];
const idleMoment = (ms) => ({ state: 'connected', pose: CONNECTED_IDLE.pose(ms) });

function ConnectedIdle() {
  const i = CONNECTED_IDLE;
  return (
    <>
      <span style={SPEC_HEAD}>Connected at rest — {i.name} (picked, q77; proposal B-0620): comet lands at 12, runs on green, and every 6–9 s button plays its glitch; with Reduce motion nothing moves</span>
      <div style={{ display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'flex-start' }}>
        <Specimen caption={`live sample · connect, Arrival, ${IDLE_HOLD / 1000} s of rest on a loop; paused — first glitch`}>
          <IdleLive />
        </Specimen>
        <Specimen caption="112 (desktop advanced, TV)">
          <IdleLive size="medium" />
        </Specimen>
        <Specimen caption="with Reduce motion: plain green contour, nothing moves">
          <ReduceMotionOn>{powerCell(withStatus(<PowerBtn state="connected" />, <ConnectionStatus layout="mobile" state="connected" />), undefined, '16px 24px')}</ReduceMotionOn>
        </Specimen>
      </div>
      <Specimen caption={`orbit: lap ${i.lapMs / 1000} s clockwise, tail ${i.length}° (fade t^1.5), head and tail in accent-green-fg; contour under it eases to the track line in ${i.inMs / 1000} s (2 px down the band) in full accent-green-fg — state contrast on bg every theme, and the 4 px comet stands out by width and round head. Glitch: every 6–9 s (here ${i.gaps.map((g) => g / 1000).join(', ')} s in turn) 3 steps of ${i.stepMs} ms — slices 5, 3, 1 px and channels brand-pink and brand-blue 3, 2, 1 px; comet sliced and doubled with contour and sign, and keeps running`}>
        <CometStrip moments={IDLE_MOMENTS.map(([ms, caption]) => [caption, idleMoment(ms)])} />
      </Specimen>
    </>
  );
}

Object.assign(window, {
  cometTimeline,
  CometMotionSpecimens,
  ConnectedIdle,
});
