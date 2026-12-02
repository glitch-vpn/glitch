// Area: shell | K40 · Power Comet's comet in motion (B-0620, proposal): its timeline, the live specimens and the strips of
// key moments K40 shows — a lap, each outcome with Импульс on Connected, and the idle variants of Connected at rest (q76).
// The button and the comet are drawn in K40-reduce-motion.jsx; the rules in K40-reduce-motion.rules.md.

// ── The comet's motion (B-0620): moments, and a live specimen ──

// The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. Before
// it, a lap; on Connected the closing lap and Импульс (ARRIVAL), then `idle` (a CONNECTED_IDLES key) at rest, or nothing;
// on an error or a disconnect the fade where the comet stands. Returns the state the screen shows and the pose PowerBtn
// draws (none once the motion is over).
function cometTimeline(ms, outcome, outcomeAt, idle = null) {
  if (ms < outcomeAt) return { state: 'connecting', pose: cometLap(ms) };
  const from = cometLap(outcomeAt);
  const after = ms - outcomeAt;
  if (outcome === 'connected') {
    const arrival = ARRIVAL.total(from);
    if (after < arrival) return { state: outcome, pose: ARRIVAL.moment(from, after) };
    return { state: outcome, pose: idle ? CONNECTED_IDLES[idle].pose(after - arrival) : null };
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

// ── Connected at rest: the idle variants side by side (q76) ──

// A variant live: idle, connecting, Connected with the head at 250° in the second lap and Импульс, then the variant at
// rest for IDLE_HOLD ms, on a loop while the pause pill is live. Paused or shot, it holds at the variant's `show` moment;
// «Replay» plays the cycle once from connecting.
const IDLE_AT = (250 / 360) * COMET.lapMs + COMET.lapMs;
const IDLE_LEAD = 400;
const IDLE_HOLD = 10000;
const IDLE_REST = IDLE_LEAD + IDLE_AT + ARRIVAL.total(cometLap(IDLE_AT));
function IdleLive({ idle }) {
  const [t, replay] = useSpecimenClock(IDLE_REST + IDLE_HOLD, IDLE_REST + CONNECTED_IDLES[idle].show);
  const moment = t < IDLE_LEAD ? { state: 'disconnected', pose: null } : cometTimeline(t - IDLE_LEAD, 'connected', IDLE_AT, idle);
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
      {powerCell(withStatus(posedBtn(moment), <ConnectionStatus layout="mobile" state={moment.state} />), undefined, '16px 24px')}
      <span role="button" onClick={() => replay(IDLE_LEAD)} style={{ cursor: 'pointer' }}>
        <BtnSecondary label="Replay" />
      </span>
    </div>
  );
}

// A variant's moments at rest, `ms` from the end of Импульс, each with its caption.
const IDLE_MOMENTS = {
  breath: [[0, 'покой: контур 4'], [1200, '1.2 s'], [2400, '2.4 s: контур 7, вдох'], [3600, '3.6 s'], [4800, '4.8 s: снова 4']],
  orbit: [[0, 'покой: голова на 12'], [600, '0.6 s: комета проявляется'], [1200, '1.2 s: контур 40 %'], [4000, '4 s: 120°'], [9000, '9 s: 270°']],
  glitch: [[6819, 'покой, до сбоя'], [6820, '+0: срезы 5 px, каналы 3 px'], [6880, '+60 ms: 3 px, 2 px'], [6940, '+120 ms: 1 px, 1 px'], [7000, '+180 ms: снова покой']],
  echo: [[3799, 'покой, до эха'], [3800, '+0: кольцо у контура'], [4100, '+300 ms'], [4400, '+600 ms'], [5000, '+1.2 s: погасло']],
};
const idleMoments = (idle, rows = IDLE_MOMENTS[idle]) => rows.map(([ms, caption]) => [caption, { state: 'connected', pose: CONNECTED_IDLES[idle].pose(ms) }]);

const IDLE_NOTES = {
  breath: 'контур дышит внутрь: 4 → 7 → 4 px (на 112: 3 → 5.25), синус, вдох-выдох за 4.8 s — частота спокойного дыхания; цвет и знак не меняются. Цена: одна обводка круга за тик, в своей RepaintBoundary; край идёт не быстрее 2 px/с — тик 20 Hz (каждый третий vsync) без видимых ступеней',
  orbit: 'комета, что села на 12, бежит дальше зелёной: круг 12 s, хвост 180°, контур под ней стихает до 40 % за 1.2 s. Цена: комета растрирована один раз, тик — только поворот слоя (композитор, без растра); 30°/с, на 160 ≈ 41 px/с — нужен тик 30 Hz (каждый второй vsync), на 20 Hz шаг 2 px заметен',
  glitch: 'раз в 6–9 s (здесь ровно 7) контур и знак дают сбой фирменного глитча — 3 кадра по 60 ms: срезы со сдвигом 5, 3, 1 px и каналы brand-pink и brand-blue на 3, 2, 1 px, как у логотипа и пса; между сбоями — простой зелёный контур. Цена: 3 кадра за 6–9 s (≈ 0.4 кадра/с), между ними ни одного тика — таймер, не тикер',
  echo: 'кольцо Импульса повторяется тише: раз в 5 s одно кольцо 2 px уходит от контура на 12 px и гаснет с 40 % за 1.2 s ease-out — пульс связи. Цена: тики только 1.2 s из 5 (24 %), кольцо — готовый слой, тик — масштаб и прозрачность (композитор); 10 px/с — тик 30 Hz хватает; остальные 3.8 s — 0',
};
const IDLE_ORDER = ['echo', 'breath', 'glitch', 'orbit'];

function ConnectedIdles() {
  return (
    <>
      <span style={SPEC_HEAD}>Connected в покое — варианты idle для q76 (B-0620, предложение): что кнопка делает, пока связь держится, вне «Меньше анимации»; каждый играет подключение, Импульс и 10 s покоя</span>
      <div style={{ display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'flex-start' }}>
        {IDLE_ORDER.map((v) => (
          <Specimen key={v} caption={CONNECTED_IDLES[v].name}>
            <IdleLive idle={v} />
          </Specimen>
        ))}
        <Specimen caption="с «Меньше анимации»: простой зелёный контур, ничего не движется">
          <ReduceMotionOn>{powerCell(withStatus(<PowerBtn state="connected" />, <ConnectionStatus layout="mobile" state="connected" />), undefined, '16px 24px')}</ReduceMotionOn>
        </Specimen>
      </div>
      {IDLE_ORDER.map((v) => (
        <Specimen key={v} caption={`${CONNECTED_IDLES[v].name}: ${IDLE_NOTES[v]}`}>
          <CometStrip moments={idleMoments(v)} />
        </Specimen>
      ))}
      <Specimen caption="средняя кнопка (112: desktop advanced, TV) — каждый вариант в своём самом заметном моменте, в том же порядке">
        <CometStrip size="medium" moments={IDLE_ORDER.map((v) => [CONNECTED_IDLES[v].name, { state: 'connected', pose: CONNECTED_IDLES[v].pose(CONNECTED_IDLES[v].show) }])} />
      </Specimen>
    </>
  );
}

Object.assign(window, {
  cometTimeline,
  CometMotionSpecimens,
  ConnectedIdles,
});
