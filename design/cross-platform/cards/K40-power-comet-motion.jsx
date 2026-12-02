// Area: shell | K40 · Power Comet's comet in motion (B-0620, proposal): its timeline, the live specimens and the strips of
// key moments K40 shows — a lap, each outcome, and Connected's variants (q75). The button and the comet are drawn in
// K40-reduce-motion.jsx; the rules in K40-reduce-motion.rules.md.

// ── The comet's motion (B-0620): moments, and a live specimen ──

// The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. Before
// it, a lap; on Connected the closing lap and the fade; on an error or a disconnect the fade where the comet stands.
// Returns the state the screen shows and the pose PowerBtn draws (none once the motion is over).
function cometTimeline(ms, outcome, outcomeAt, variant = 'fade') {
  if (ms < outcomeAt) return { state: 'connecting', pose: cometLap(ms) };
  const from = cometLap(outcomeAt);
  const after = ms - outcomeAt;
  if (outcome === 'connected') return { state: outcome, pose: CONNECTED_LOOKS[variant].moment(from, after) };
  const fade = after / COMET.fadeMs;
  if (fade >= 1) return { state: outcome, pose: null };
  const mix = cubicAt(EASE, fade);
  return { state: outcome, pose: { ...from, comet: 1 - mix, mix } };
}

// ── Connected's variants side by side (q75) ──

// A variant live: connecting from idle, Connected with the head at 250° in the second lap, then Connected held. It plays
// once on «Replay» and holds; with the pause pill live it plays on a loop.
const VARIANT_AT = (250 / 360) * COMET.lapMs + COMET.lapMs;
function VariantLive({ variant }) {
  const look = CONNECTED_LOOKS[variant];
  const idle = 400;
  const end = idle + VARIANT_AT + look.total(cometLap(VARIANT_AT));
  const cycle = end + 1200;
  const [now, setNow] = React.useState(idle + VARIANT_AT - 300);
  const clock = React.useRef({ last: 0, t: idle + VARIANT_AT - 300, once: false });
  React.useEffect(() => {
    let raf = 0;
    const tick = (stamp) => {
      const c = clock.current;
      const looping = window.GlitchArt && !window.GlitchArt.paused;
      if (c.last && (looping || (c.once && c.t < cycle))) c.t += stamp - c.last;
      if (looping && c.t >= cycle) c.t %= cycle;
      c.last = stamp;
      setNow(c.t);
      raf = requestAnimationFrame(tick);
    };
    raf = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(raf);
  }, [cycle]);
  const t = Math.min(now, cycle - 1);
  const moment = t < idle ? { state: 'disconnected', pose: null } : cometTimeline(t - idle, 'connected', VARIANT_AT, variant);
  const replay = () => {
    clock.current.t = idle + VARIANT_AT - 500;
    clock.current.once = true;
  };
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
      {powerCell(withStatus(posedBtn(moment), <ConnectionStatus layout="mobile" state={moment.state} />), undefined, '16px 24px')}
      <span role="button" onClick={replay} style={{ cursor: 'pointer' }}>
        <BtnSecondary label="Replay" />
      </span>
    </div>
  );
}

// A variant's key moments after Connected came with the head at 250° (Connected at VARIANT_AT).
function variantMoments(variant) {
  const look = CONNECTED_LOOKS[variant];
  const from = cometLap(VARIANT_AT);
  const at = (ms) => cometTimeline(VARIANT_AT + ms, 'connected', VARIANT_AT, variant);
  const total = look.total(from);
  const run = variant === 'drawIn' ? 0 : closingMs(from, look.closeMs);
  const marks = {
    fade: [0, run / 2, run - 0.01, run + 100, total],
    seal: [0, run - 0.01, run + 60, run + 120, run + 200, total],
    glitch: [0, run - 0.01, run + 1, run + 61, run + 121, total],
    pulse: [0, run - 0.01, run + 60, run + 160, run + 280, total],
    drawIn: [0, total * 0.25, total * 0.5, total * 0.75, total * 0.9, total],
  }[variant];
  return marks.map((ms) => [ms === 0 ? 'Connected: голова на 250°' : ms >= total ? `+${msText(total)}: покой` : `+${msText(ms)}`, at(ms)]);
}

const VARIANT_NOTES = {
  fade: (f) => `комета добегает до 12 за ${msText(closingMs(f))} (до 500), контур и знак проявляются за 200 ms; всего до 700 ms`,
  seal: (f) => `комета добегает до 12 за ${msText(closingMs(f, 350))} (до 350) и садится; из этой точки зелёный обегает контур за 300 ms ease-out, знак зеленеет вместе с ним; всего до 650 ms`,
  glitch: (f) => `комета добегает до 12 за ${msText(closingMs(f))} (до 500); на 12 она пропадает, контур и знак встают зелёными одним глитчем — 3 шага по 60 ms: срезы со сдвигом 5, 3, 1 px и каналы brand-pink и brand-blue на 3, 2, 1 px; всего до 680 ms`,
  pulse: (f) => `комета добегает до 12 за ${msText(closingMs(f, 300))} (до 300); контур и знак входят за 100 ms, и одно кольцо 2 px уходит от контура на 12 px, гаснет с 80 % за 400 ms ease-out; всего до 700 ms`,
  drawIn: (f) => `конец хвоста встаёт на месте, голова бежит к нему, хвост наливается до полной силы и зеленеет — кольцо замыкается там, где был конец хвоста; ${msText(CONNECTED_LOOKS.drawIn.total(f))} (до 500); знак зеленеет в последние 200 ms`,
};
const VARIANT_ORDER = ['seal', 'glitch', 'pulse', 'drawIn', 'fade'];

function ConnectedVariants() {
  const from = cometLap(VARIANT_AT);
  return (
    <>
      <span style={SPEC_HEAD}>Connected в движении — варианты для q75 (B-0620, предложение): что происходит, когда комета дошла и связь есть; K9 говорит Connected сразу, в покое ничего не тикает</span>
      <div style={{ display: 'flex', gap: 16, flexWrap: 'wrap' }}>
        {VARIANT_ORDER.map((v) => (
          <Specimen key={v} caption={CONNECTED_LOOKS[v].name}>
            <VariantLive variant={v} />
          </Specimen>
        ))}
      </div>
      {VARIANT_ORDER.map((v) => (
        <Specimen key={v} caption={`${CONNECTED_LOOKS[v].name}: ${VARIANT_NOTES[v](from)}`}>
          <CometStrip moments={variantMoments(v)} />
        </Specimen>
      ))}
    </>
  );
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

Object.assign(window, {
  cometTimeline,
  CometMotionSpecimens,
  ConnectedVariants,
});
