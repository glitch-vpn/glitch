// Area: shell | K40 · Power Comet's comet in motion (B-0620, proposal): its timeline, the live specimens and the strips of
// key moments K40 shows — a lap, each outcome with Импульс on Connected, and Connected at rest, Орбита со сбоем (q77).
// The button and the comet are drawn in K40-reduce-motion.jsx; the rules in K40-reduce-motion.rules.md.

// ── The comet's motion (B-0620): moments, and a live specimen ──

// The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. Before
// it, a lap; on Connected the closing lap and Импульс (ARRIVAL), then CONNECTED_IDLE at rest when `idle`, or nothing;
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

// A row of moments: each a button with its time under it, in a cell that holds Импульс's ring at its widest (12 px out).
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
    [`+${msText(run * 0.5)}`, t(at + run * 0.5)],
    [`+${msText(run)}: голова на 12`, t(at + run - 0.01)],
    [`+${msText(run + 50)}: контур входит, кольцо уходит`, t(at + run + 50)],
    [`+${msText(run + 200)}: кольцо на 8 px`, t(at + run + 200)],
    [`+${msText(run + ARRIVAL.pulseMs)}: Connected`, t(at + run + ARRIVAL.pulseMs)],
  ];
}

const LAP_MOMENTS = [0, 150, 300, 533, 1100, 1600].map((ms) => [
  ms === 0 ? 'старт: голова на 12' : `${ms} ms: ${Math.round(cometLap(ms).head) % 360}°${ms === 533 ? ', хвост во всю длину' : ms === 1600 ? ', второй круг' : ''}`,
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
        <span style={{ ...SPEC_CAPTION, maxWidth: 200 }}>{picked ? 'сцена идёт по кругу' : 'идёт с пилюлей «Glitch: live»; кнопка сцены запускает её и на паузе'}</span>
      </div>
    </div>
  );
}

// K40's section on the comet: the live specimen, a lap's moments, each outcome's moments, and Reduce motion beside them.
function CometMotionSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Power Comet в движении — предложение B-0620: комета бежит в подключении и переподключении, на Connected добегает круг и играет Импульс (выбран, q76); с «Меньше анимации» ничего не движется</span>
      <Specimen caption={`живой образец · круг ${COMET.lapMs} ms ровно, хвост ${COMET.length}°, закрывающий круг до ${COMET.closeMs} ms, cubic-bezier(${COMET.closeCurve.join(', ')}); Импульс: контур за ${ARRIVAL.inMs} ms, кольцо 2 px на ${ARRIVAL.grow} px за ${ARRIVAL.pulseMs} ms; ошибка и отключение ${COMET.fadeMs} ms ease`}>
        <CometLive />
      </Specimen>
      <Specimen caption="подключение: круг от 12 часов, хвост вырастает из головы">
        <CometStrip moments={LAP_MOMENTS} />
      </Specimen>
      {COMET_SCENES.map((s) => (
        <Specimen key={s.id} caption={s.outcome === 'connected' ? `${s.label}: комета добегает до 12 и ускоряется; Импульс — контур входит за ${ARRIVAL.inMs} ms, одно кольцо 2 px уходит на ${ARRIVAL.grow} px и гаснет; K9 сменился сразу` : `${s.label} посреди круга: комета не добегает, гаснет на месте за ${COMET.fadeMs} ms, новое состояние входит`}>
          <CometStrip moments={cometStripMoments(s)} />
        </Specimen>
      ))}
      <Specimen caption="средняя кнопка (112: desktop advanced, TV) — та же комета, контур 3, хвост тот же 120°, кольцо Импульса то же 2 px на 12 px">
        <CometStrip size="medium" moments={[LAP_MOMENTS[2], LAP_MOMENTS[4], ...cometStripMoments(COMET_SCENES[0]).slice(2, 5)]} />
      </Specimen>
      <Specimen caption="с «Меньше анимации» — подключение и переподключение: закрытый жёлтый контур, ничего не движется (как одобрено)">
        <ReduceMotionOn>{powerCell(<PowerBtn state="connecting" />, undefined, '0 8px')}</ReduceMotionOn>
      </Specimen>
    </>
  );
}

// ── Connected at rest: Орбита со сбоем (q77) ──

// The idle live: idle, connecting, Connected with the head at 250° in the second lap and Импульс, then Connected at rest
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

// The idle's moments at rest, `ms` from the end of Импульс: the comet coming in, a lap under way, a burst step by step.
const IDLE_MOMENTS = [
  [0, 'покой: голова на 12, контур 4 px'],
  [600, '0.6 s: комета проявляется'],
  [1200, '1.2 s: контур 2 px, по линии дорожки'],
  [6000, '6 s: 180°'],
  [IDLE_BURST, `${IDLE_BURST / 1000} s: сбой, срезы 5 px, каналы 3 px`],
  [IDLE_BURST + 60, '+60 ms: 3 px, 2 px'],
  [IDLE_BURST + 120, '+120 ms: 1 px, 1 px'],
  [IDLE_BURST + 180, '+180 ms: покой, комета бежит дальше'],
];
const idleMoment = (ms) => ({ state: 'connected', pose: CONNECTED_IDLE.pose(ms) });

function ConnectedIdle() {
  const i = CONNECTED_IDLE;
  return (
    <>
      <span style={SPEC_HEAD}>Connected в покое — {i.name} (выбрана, q77; предложение B-0620): комета, что села на 12, бежит дальше зелёной, и раз в 6–9 s кнопка даёт фирменный сбой; с «Меньше анимации» ничего не движется</span>
      <div style={{ display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'flex-start' }}>
        <Specimen caption={`живой образец · подключение, Импульс, ${IDLE_HOLD / 1000} s покоя по кругу; на паузе — первый сбой`}>
          <IdleLive />
        </Specimen>
        <Specimen caption="112 (desktop advanced, TV)">
          <IdleLive size="medium" />
        </Specimen>
        <Specimen caption="с «Меньше анимации»: простой зелёный контур, ничего не движется">
          <ReduceMotionOn>{powerCell(withStatus(<PowerBtn state="connected" />, <ConnectionStatus layout="mobile" state="connected" />), undefined, '16px 24px')}</ReduceMotionOn>
        </Specimen>
      </div>
      <Specimen caption={`орбита: круг ${i.lapMs / 1000} s по часовой, хвост ${i.length}° (спад t^1.5), голова и хвост в accent-green-fg; контур под ней за ${i.inMs / 1000} s ease сужается до линии дорожки (2 px посередине полосы) в полном accent-green-fg — контраст состояния на bg в каждой теме, а комета 4 px выделяется толщиной и круглой головой. Сбой: раз в 6–9 s (здесь ${i.gaps.map((g) => g / 1000).join(', ')} s по очереди) 3 шага по ${i.stepMs} ms — срезы 5, 3, 1 px и каналы brand-pink и brand-blue 3, 2, 1 px; комета режется и двоится вместе с контуром и знаком и не останавливается`}>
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
