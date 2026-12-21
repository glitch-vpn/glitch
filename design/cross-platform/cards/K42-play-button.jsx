// Area: servers | K42 · the Play/Stop button of Home with Play: its states in its look «Lens», hover, press, keyboard
// focus and disabled, the glyph's morph between play and stop (B-0619), what a screen reader says, and where it stands — beside the bar's pill, floating over
// a narrow screen, at the head of the desktop's Standard window. Its rules: K42-play-button.rules.md. The bar and the page
// built round it are K42-play-home.jsx and K42-play-home-pages.jsx.

// ── K42: the button ──

// A round button 56 across, the navigation pill's height, on the pill's own plate: its 1px border ring and its shadow, the
// one other element allowed it, since it is a part of the bar. The glyph says what a tap does — play_arrow connects or
// retries, stop ends the session — and the contour says the state, as K40's Orbit does: the neutral ring at rest, closed
// and yellow while the state is moving, closed and green while connected, danger with one break at the top right after an
// error. The glyph takes the contour's colour, so the two never disagree; at rest, with no state to show, it is the
// Orbit's idle blue. Under Reduce motion nothing in it moves; outside it the glyph morphs between play and stop and the
// colours follow (PLAY_MORPH, B-0619).
const PLAY = 56;
const PLAY_CONTOUR = 2;
// The error's break is wider than the Orbit's 32°: on a circle of 56 that arc is 16 px of a 2 px line, which reads as a
// flaw rather than a break; 56° is 27 px.
const PLAY_BREAK = 56;
// The play triangle's centre of mass sits a third of its width from its flat side, 3 px left of the box's centre at 24:
// it is set 2 px right, so it reads centred in the circle. The stop square is 16, a step under the triangle's 24, so the
// two hold about the same ink (16 × 16 against half of 20 × 24) and the glyph does not swell when it turns into Stop.
const PLAY_GLYPH = { play_arrow: { size: 24, shift: 2 }, stop: { size: 16, shift: 0 } };

// The morph between play and stop (B-0619): both glyphs as four points, the triangle's tip doubled, so each
// point travels in a straight line from one shape to the other; the corners stay round, `r` going from the triangle's 2
// to the square's 2.67 (its 4 at 24, drawn at 16). The points are the glyph's outer edge less `r`, in px from the
// circle's centre: the triangle 19.68 × 24 (assets/icons_src/play_arrow.svg at 24), set 2 right; the square 16. A
// painter fills the four points and strokes them 2r wide with a round join in the same colour, so the shape keeps its
// outer size at every step. The time and curve are the motion tokens of a control's change of state:
// GlitchMotion.stateDuration (200 ms) on GlitchMotion.stateCurve (ease, 0.25, 0.1, 0.25, 1) — the same as Power Comet's
// crossfades into error and out of a lap (K40), so the two looks change state in one tempo. The colours of the glyph, the
// contour and the lens follow on the same time and curve, so the glyph and the contour never disagree on the way either;
// a contour that appears, goes or breaks (error) crossfades, since a break has no shape to morph from. Under Reduce
// motion every change is at once.
const PLAY_MORPH = { ms: 200, curve: [0.25, 0.1, 0.25, 1] };
const PLAY_SHAPE = {
  play_arrow: { r: 2, points: [[-7.84 + 2, -12 + 2], [11.84 - 2, 0], [11.84 - 2, 0], [-7.84 + 2, 12 - 2]] },
  stop: { r: 8 / 3, points: [[-8 + 8 / 3, -8 + 8 / 3], [8 - 8 / 3, -8 + 8 / 3], [8 - 8 / 3, 8 - 8 / 3], [-8 + 8 / 3, 8 - 8 / 3]] },
};
const mixColour = (from, to, e) => (e <= 0 ? from : e >= 1 ? to : `color-mix(in srgb, ${to} ${(e * 100).toFixed(1)}%, ${from})`);

function PlayMorphGlyph({ from, to, e, color }) {
  const a = PLAY_SHAPE[from];
  const b = PLAY_SHAPE[to];
  const r = a.r + (b.r - a.r) * e;
  const points = a.points.map(([x, y], i) => `${(x + (b.points[i][0] - x) * e).toFixed(2)},${(y + (b.points[i][1] - y) * e).toFixed(2)}`).join(' ');
  return (
    <svg width={PLAY} height={PLAY} viewBox={`${-PLAY / 2} ${-PLAY / 2} ${PLAY} ${PLAY}`} style={{ position: 'absolute', inset: 0 }} aria-hidden="true">
      <polygon points={points} fill={color} stroke={color} strokeWidth={2 * r} strokeLinejoin="round" />
    </svg>
  );
}

// The colour each tone gives the contour, the glyph and the lens: the tokens' «ring and lone glyph» shades, 3:1 or
// more on bg and on their own accent-bg in every theme (K40). The lens is the mascot visor's own lens tint (F4).
const PLAY_TONE = {
  idle: { glyph: 'var(--accent-blue-fg)', lens: 'var(--accent-bg-blue)' },
  moving: { contour: 'var(--warning-mark)', glyph: 'var(--warning-mark)', lens: 'var(--accent-bg-yellow)' },
  connected: { contour: 'var(--accent-green-fg)', glyph: 'var(--accent-green-fg)', lens: 'var(--accent-bg-green)' },
  error: { contour: 'var(--danger)', glyph: 'var(--danger-fg)', lens: 'var(--accent-bg-pink)', broken: true },
};

// Each state: its glyph, its tone, whether a tap is taken, and what a screen reader says — the button's label (its action,
// the word a desktop tooltip shows too) and the status line's live announcement, which says the state. `status` is the
// word of the status line at the top of the page (K9's, and one of its own: Disconnecting).
const PLAY_STATE = {
  disconnected: { glyph: 'play_arrow', tone: 'idle', label: 'Connect', status: 'Not connected' },
  connecting: { glyph: 'stop', tone: 'moving', label: 'Cancel connection', status: 'Connecting' },
  connected: { glyph: 'stop', tone: 'connected', label: 'Disconnect', status: 'Connected' },
  switching: { glyph: 'stop', tone: 'connected', label: 'Disconnect', status: 'Switching' },
  disconnecting: { glyph: 'play_arrow', tone: 'moving', label: 'Disconnecting', status: 'Disconnecting', blocked: true },
  error: { glyph: 'play_arrow', tone: 'error', label: 'Retry', status: 'Error' },
  reconnecting: { glyph: 'stop', tone: 'moving', label: 'Disconnect', status: 'Reconnecting' },
};

// The look is «Lens» (the person, q52): the contour and the glyph on the state's accent-bg, the mascot visor's lens tint.
// `disabled` is Home with no servers and before the core's first status: F1's disabled, 0.4, not pressable, the idle look.
// `hover` (a pointer) widens the contour by 1 inward and, at rest, lifts the plate's ring to divider at 2; `pressed` (touch
// and pointer) by 2, the ring at 3 — K40's grammar, the plate itself unchanged. `focus` is the keyboard's ring, F1's, 2
// clear of the round edge as on the power button (K40). `morph` ({ from, to, ms }) draws the button `ms` into the change
// from one state to another (PLAY_MORPH); under Reduce motion any `ms` past 0 is the new state.
function PlayBtn({ state = 'disconnected', disabled = false, hover = false, pressed = false, focus = false, morph = null }) {
  const still = useReduceMotion();
  if (morph) return <PlayMorphBtn {...morph} still={still} focus={focus} />;
  const s = disabled ? PLAY_STATE.disconnected : PLAY_STATE[state] || PLAY_STATE.disconnected;
  const tone = PLAY_TONE[s.tone];
  const glyph = PLAY_GLYPH[s.glyph];
  const lift = disabled || s.blocked ? 0 : pressed ? 2 : hover ? 1 : 0;
  const track = lift ? { width: 1 + lift, color: 'var(--divider)' } : { width: 1, color: 'var(--border)' };
  const contour = PLAY_CONTOUR + lift;
  const breakFrom = ORBIT_BREAK.at - PLAY_BREAK / 2;
  return (
    <div
      role="button"
      aria-label={s.label}
      aria-disabled={disabled || s.blocked || undefined}
      style={{
        position: 'relative',
        width: PLAY,
        height: PLAY,
        borderRadius: '50%',
        flexShrink: 0,
        background: tone.lens,
        boxShadow: '0 10px 14px 0 var(--overlay-inv)',
        opacity: disabled ? 0.4 : 1,
        ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null),
      }}
    >
      <OrbitRing width={track.width} background={track.color} />
      {tone.contour && (
        <OrbitRing
          width={contour}
          background={tone.broken ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${PLAY_BREAK}deg, ${tone.contour} ${PLAY_BREAK}deg 360deg)` : tone.contour}
        />
      )}
      <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', paddingLeft: glyph.shift * 2, boxSizing: 'border-box' }}>
        <Icon name={s.glyph} size={glyph.size} color={tone.glyph} />
      </div>
    </div>
  );
}

// The button part-way through a change of state: the glyph morphs, the colours follow, a contour that appears, goes or
// breaks crossfades. A closed contour that only changes colour (connecting to connected) takes the mixed colour, so it
// does not dim half-way as two crossfading layers would.
function PlayMorphBtn({ from, to, ms, still = false, focus = false }) {
  const a = PLAY_STATE[from];
  const b = PLAY_STATE[to];
  const ta = PLAY_TONE[a.tone];
  const tb = PLAY_TONE[b.tone];
  const e = still ? (ms > 0 ? 1 : 0) : cubicAt(PLAY_MORPH.curve, Math.max(0, Math.min(1, ms / PLAY_MORPH.ms)));
  const breakFrom = ORBIT_BREAK.at - PLAY_BREAK / 2;
  const contourOf = (tone) => (tone.broken ? `conic-gradient(from ${breakFrom}deg, transparent 0deg ${PLAY_BREAK}deg, ${tone.contour} ${PLAY_BREAK}deg 360deg)` : tone.contour);
  const blend = ta.contour && tb.contour && !ta.broken && !tb.broken;
  const layer = (tone, alpha) => (tone.contour && alpha > 0 ? <div style={{ position: 'absolute', inset: 0, opacity: alpha }}><OrbitRing width={PLAY_CONTOUR} background={contourOf(tone)} /></div> : null);
  return (
    <div
      role="button"
      aria-label={b.label}
      style={{
        position: 'relative',
        width: PLAY,
        height: PLAY,
        borderRadius: '50%',
        flexShrink: 0,
        background: mixColour(ta.lens, tb.lens, e),
        boxShadow: '0 10px 14px 0 var(--overlay-inv)',
        ...(focus ? { ...FOCUS_OUTLINE, outlineOffset: 'var(--focus-offset-round, 2px)' } : null),
      }}
    >
      <OrbitRing width={1} background="var(--border)" />
      {blend ? (
        <OrbitRing width={PLAY_CONTOUR} background={mixColour(ta.contour, tb.contour, e)} />
      ) : (
        <>
          {layer(ta, 1 - e)}
          {layer(tb, e)}
        </>
      )}
      <PlayMorphGlyph from={a.glyph} to={b.glyph} e={e} color={mixColour(ta.glyph, tb.glyph, e)} />
    </div>
  );
}

// ── K42: the button's specimens ──

const PLAY_THEMES = [
  { id: 'dark', name: 'Dark' },
  { id: 'light-neutral', name: 'Light Neutral' },
  { id: 'light-rose', name: 'Light Rose' },
  { id: 'light-cyan', name: 'Light Cyan' },
];
// The columns of the state grid: every state, and Home with no servers (the same drawing as before the core's first status).
const PLAY_COLUMNS = [
  { id: 'disconnected', head: 'idle' },
  { id: 'none', head: 'no servers', disabled: true },
  { id: 'connecting', head: 'connecting' },
  { id: 'connected', head: 'connected' },
  { id: 'switching', head: 'switching' },
  { id: 'disconnecting', head: 'disconnecting' },
  { id: 'error', head: 'error' },
  { id: 'reconnecting', head: 'reconnecting' },
];

// A cell in one theme: the theme scope is the page's own [data-theme] block, so every token below it takes that theme.
function ThemeCell({ theme, platform, padding = 12, children }) {
  return (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage platform={platform} padding={padding} width="100%">
        <div style={{ display: 'flex', gap: 16, alignItems: 'center', justifyContent: 'center' }}>{children}</div>
      </Stage>
    </div>
  );
}

function PlayStateGrid() {
  return (
    <SpecGrid
      columns={PLAY_COLUMNS.map((c) => c.head)}
      labelWidth={128}
      gap="12px 16px"
      rows={PLAY_THEMES.map((t) => ({
        label: t.name,
        cells: PLAY_COLUMNS.map((c) => (
          <ThemeCell theme={t.id}>
            <PlayBtn state={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// Hover, press and focus on the three states a tap is taken in most, and disabled, in every theme.
const PLAY_INTERACTIONS = [
  { head: 'idle · hover', state: 'disconnected', hover: true, platform: 'desktop' },
  { head: 'idle · press', state: 'disconnected', pressed: true },
  { head: 'idle · focus', state: 'disconnected', focus: true, platform: 'desktop' },
  { head: 'connected · hover', state: 'connected', hover: true, platform: 'desktop' },
  { head: 'connected · press', state: 'connected', pressed: true },
  { head: 'connected · focus', state: 'connected', focus: true, platform: 'desktop' },
  { head: 'error · hover', state: 'error', hover: true, platform: 'desktop' },
  { head: 'error · focus', state: 'error', focus: true, platform: 'desktop' },
  { head: 'disabled', state: 'disconnected', disabled: true },
];

function PlayInteractionGrid() {
  return (
    <SpecGrid
      columns={PLAY_INTERACTIONS.map((c) => c.head)}
      labelWidth={128}
      gap="12px 16px"
      rows={PLAY_THEMES.map((t) => ({
        label: t.name,
        cells: PLAY_INTERACTIONS.map(({ head, platform, ...props }) => (
          <ThemeCell theme={t.id} platform={platform}>
            <PlayBtn {...props} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// Connecting and reconnecting take the pointer, a press and the focus as the other states do (B-0610): a tap
// there stops the attempt, and the stop glyph already says so.
const PLAY_STOP_INTERACTIONS = [
  { head: 'connecting', state: 'connecting' },
  { head: 'connecting · hover', state: 'connecting', hover: true, platform: 'desktop' },
  { head: 'connecting · press', state: 'connecting', pressed: true },
  { head: 'connecting · focus', state: 'connecting', focus: true, platform: 'desktop' },
  { head: 'reconnecting · hover', state: 'reconnecting', hover: true, platform: 'desktop' },
  { head: 'reconnecting · press', state: 'reconnecting', pressed: true },
  { head: 'reconnecting · focus', state: 'reconnecting', focus: true, platform: 'desktop' },
];

function PlayStopGrid() {
  return (
    <SpecGrid
      columns={PLAY_STOP_INTERACTIONS.map((c) => c.head)}
      labelWidth={128}
      gap="12px 16px"
      rows={PLAY_THEMES.map((t) => ({
        label: t.name,
        cells: PLAY_STOP_INTERACTIONS.map(({ head, platform, ...props }) => (
          <ThemeCell theme={t.id} platform={platform}>
            <PlayBtn {...props} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// The morph, step by step (B-0619): each change of state that moves the glyph or its colour, drawn every 40 ms
// of PLAY_MORPH's 200, with how far the curve has gone at that moment.
const PLAY_MORPHS = [
  { from: 'disconnected', to: 'connecting', head: 'idle → connecting · tap Connect: play → stop, blue → yellow, contour in' },
  { from: 'connecting', to: 'connected', head: 'connecting → connected: sign stays, yellow → green' },
  { from: 'connecting', to: 'disconnected', head: 'connecting → idle · tap while connecting (B-0610): stop → play, contour out' },
  { from: 'connected', to: 'disconnecting', head: 'connected → disconnecting · tap Stop: stop → play, green → yellow' },
  { from: 'disconnecting', to: 'disconnected', head: 'disconnecting → idle: sign stays, contour out' },
  { from: 'connecting', to: 'error', head: 'connecting → error: stop → play, broken danger contour dissolves in' },
  { from: 'error', to: 'connecting', head: 'error → connecting · Retry: play → stop, break fades out, contour closes yellow' },
  { from: 'connected', to: 'reconnecting', head: 'connected → reconnecting: sign stays, green → yellow' },
];
const PLAY_MORPH_STEPS = [0, 40, 80, 120, 160, 200];

function PlayMorphGrid({ theme }) {
  return (
    <SpecGrid
      columns={PLAY_MORPH_STEPS.map((ms) => `${ms} ms · ${Math.round(cubicAt(PLAY_MORPH.curve, ms / PLAY_MORPH.ms) * 100)} %`)}
      labelWidth={248}
      gap="8px 16px"
      rows={PLAY_MORPHS.map((m) => ({
        label: m.head,
        cells: PLAY_MORPH_STEPS.map((ms) => (
          <ThemeCell theme={theme}>
            <PlayBtn morph={{ from: m.from, to: m.to, ms }} />
          </ThemeCell>
        )),
      }))}
    />
  );
}

// What a screen reader says, state by state: the button's label and whether it is available, and the status line's live
// announcement.
function PlaySpeechTable() {
  const cell = { font: "400 12px/16px 'Fira Sans', sans-serif", color: 'var(--strong-muted)' };
  const word = { font: "400 12px/16px 'JetBrains Mono', monospace", color: 'var(--fg)' };
  const rows = [
    ['idle', 'Connect, button', 'Not connected', 'connects to the status server'],
    ['no servers', 'Connect, button, unavailable', 'no line', 'not pressable; Add configuration centred'],
    ['before the first status', 'Connect, button, unavailable', 'Collecting information', 'not pressable'],
    ['connecting', 'Cancel connection, button', 'Connecting', 'cancels connecting'],
    ['connected', 'Disconnect, button', 'Connected', 'stops it'],
    ['switching', 'Disconnect, button', 'Switching', 'disconnects'],
    ['disconnecting', 'Disconnecting, button, unavailable', 'Disconnecting', 'not pressable, often <1 s'],
    ['error', 'Retry, button', 'Error', 'retries the same server'],
    ['reconnecting', 'Disconnect, button', 'Reconnecting', 'stops retries and disconnects'],
  ];
  return (
    <div style={{ display: 'grid', gridTemplateColumns: '176px 248px 184px 1fr', gap: '8px 24px', alignItems: 'baseline', maxWidth: 1000 }}>
      {['state', 'button (label, role, available)', 'status line (live)', 'tap'].map((h) => (
        <span key={h} style={SPEC_HEAD}>
          {h}
        </span>
      ))}
      {rows.map((r) => (
        <React.Fragment key={r[0]}>
          <span style={SPEC_ROW}>{r[0]}</span>
          <span style={word}>{r[1]}</span>
          <span style={word}>{r[2]}</span>
          <span style={cell}>{r[3]}</span>
        </React.Fragment>
      ))}
    </div>
  );
}

// The button where it stands, in one theme: beside the pill at 390, floating over a narrow 300, and at the head
// of the desktop's Standard window.
const PLACE_STATES = PLAY_COLUMNS;

function PlayPlacementGrid({ theme }) {
  const bar = (c, width, narrow) => (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage width={width} height={narrow ? 192 : MOBILE_NAV_AREA}>
        <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
          <PlayBar play={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} narrow={narrow} />
        </div>
      </Stage>
    </div>
  );
  const head = (c) => (
    <div data-theme={theme} style={{ borderRadius: 'var(--round-control)' }}>
      <Stage platform="desktop" padding="16px 24px">
        <div style={{ width: 448 }}>
          {c.disabled ? (
            <PlayStatusHead layout="desktop" state="collecting" play={{ disabled: true }} />
          ) : (
            <PlayStatusHead layout="desktop" state={c.id} play={{ state: c.id }} />
          )}
        </div>
      </Stage>
    </div>
  );
  return (
    <SpecGrid
      columns={['phone 390 · beside the pill', 'narrow 300 · above bar', 'desktop Standard · page head']}
      labelWidth={128}
      align="end"
      gap="16px 24px"
      rows={PLACE_STATES.map((c) => ({ label: c.disabled ? 'no servers / pre-status' : c.head, cells: [bar(c, 390, false), bar(c, 300, true), head(c)] }))}
    />
  );
}

function PlayButtonSpecimens() {
  return (
    <>
      <span style={SPEC_HEAD}>Play/Stop, «Lens» — all states, four themes: sign says the action; contour, sign and lens, one tone, say the state; at rest nothing moves</span>
      <PlayStateGrid />
      <span style={SPEC_HEAD}>Cursor, press, keyboard focus and disabled — four themes</span>
      <PlayInteractionGrid />
      <span style={SPEC_HEAD}>Connecting and reconnecting take cursor, press and focus — tap stops the try (B-0610, approved 2026-12-03); label — Cancel connection while connecting, Disconnect while reconnecting</span>
      <PlayStopGrid />
      <span style={SPEC_HEAD}>Morph play ↔ stop outside Reduce motion (B-0619, approved 2026-12-03): 200 ms, GlitchMotion.stateDuration, on stateCurve (ease); sign, contour and lens colour follow it; error break — fade — Dark</span>
      <PlayMorphGrid theme="dark" />
      <span style={SPEC_HEAD}>Morph: Light Neutral</span>
      <PlayMorphGrid theme="light-neutral" />
      <span style={SPEC_HEAD}>Morph on Reduce motion: instant change, no in-between frames</span>
      <ReduceMotionOn>
        <SpecGrid
          columns={['0 ms', '1 ms and on']}
          labelWidth={248}
          gap="8px 16px"
          rows={PLAY_MORPHS.slice(0, 3).map((m) => ({
            label: m.head,
            cells: [0, 1].map((ms) => (
              <ThemeCell theme="dark">
                <PlayBtn morph={{ from: m.from, to: m.to, ms }} />
              </ThemeCell>
            )),
          }))}
        />
      </ReduceMotionOn>
      <span style={SPEC_HEAD}>Reduce motion — the same button in every state: nothing in it moves</span>
      <ReduceMotionOn>
        <SpecGrid
          columns={PLAY_COLUMNS.map((c) => c.head)}
          labelWidth={128}
          gap="12px 16px"
          rows={['dark', 'light-neutral'].map((theme) => ({
            label: `${theme === 'dark' ? 'Dark' : 'Light Neutral'} · Reduce motion`,
            cells: PLAY_COLUMNS.map((c) => (
              <ThemeCell theme={theme}>
                <PlayBtn state={c.disabled ? 'disconnected' : c.id} disabled={c.disabled} />
              </ThemeCell>
            )),
          }))}
        />
      </ReduceMotionOn>
      <span style={SPEC_HEAD}>Screen reader speech</span>
      <PlaySpeechTable />
      <span style={SPEC_HEAD}>Placement — Dark</span>
      <PlayPlacementGrid theme="dark" />
      <span style={SPEC_HEAD}>Placement — Light Neutral</span>
      <PlayPlacementGrid theme="light-neutral" />
      <SpecRules columns={3} rules={rulesFrom('cards/K42-play-button.rules.md')} />
    </>
  );
}

Object.assign(window, {
  PLAY,
  PLAY_STATE,
  PlayBtn,
  PLAY_MORPH,
  PlayButtonSpecimens,
});
