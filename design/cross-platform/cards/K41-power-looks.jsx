// Area: shell | K41 · The power button's six looks for the light look (B-0579): Prism, Orbit, Slice, Visor, Screen and
// Signal, each in the four states, sized for the shells, with its focus. The card that lays them side by side is
// K41-power-concepts.jsx; its rules and each look's pitch, motion and cost: K41-power-concepts.rules.md.

// The state's colours, as the mascot takes them (F4): `brand` the visor frame's, `bg` the lens's, `fg` the accent's
// text shade for a glyph.
const PC_TONE = {
  disconnected: { brand: 'var(--brand-blue)', bg: 'var(--accent-bg-blue)', fg: 'var(--accent-blue-fg)' },
  connecting: { brand: 'var(--brand-gold)', bg: 'var(--accent-bg-yellow)', fg: 'var(--warning-fg)' },
  connected: { brand: 'var(--brand-green)', bg: 'var(--accent-bg-green)', fg: 'var(--accent-green-fg)' },
  error: { brand: 'var(--danger)', bg: 'var(--accent-bg-pink)', fg: 'var(--danger-fg)' },
};

// large: phone, desktop simple, tablet (where the mascot is D 217); medium: desktop advanced and the TV. `box` is the
// button's outer size, `glyph` the power sign's (K40's exception to the icon scale), `split` the chromatic offset.
const PC_SIZE = {
  large: { box: 160, glyph: 72, split: 3, pad: 8 },
  medium: { box: 112, glyph: 48, split: 2, pad: 16 },
};

// The bare power sign: GlitchIcons has only power_settings_circle (the sign cut out of a disc), so the page draws
// Material's power_settings_new, marked data-missing, until icons-sync adds a vector. Signal uses the font's disc.
const PC_POWER = 'power_settings_new';
const PC_POWER_DISC = 'power_settings_circle';

const PC_CENTRE = { position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' };
const pcMix = (color, percent) => `color-mix(in srgb, ${color} ${percent}%, transparent)`;
const pcFocus = (offset) => ({ outline: 'var(--focus-width, 2px) solid var(--focus)', outlineOffset: offset });
const pcRing = (width) => {
  const mask = `radial-gradient(farthest-side, transparent calc(100% - ${width}px), #000 calc(100% - ${width - 0.5}px))`;
  return { position: 'absolute', inset: 0, borderRadius: '50%', WebkitMaskImage: mask, maskImage: mask };
};

// The F1 loader with three bars, scaled with the glyph it stands in for.
function PcLoader({ m }) {
  return (
    <div style={{ transform: `scale(${m.glyph / 24})`, display: 'flex' }}>
      <Loader bars={3} />
    </div>
  );
}

// The glyph with the brand's chromatic split behind it, as F1's primary carries its aberration: pink to the left, blue
// up, green down-right (`axis` x: pink left and blue right, a CRT's convergence). Zero-blur copies, no filter.
function SplitGlyph({ name = PC_POWER, size, color, split = 0, axis = 'diagonal' }) {
  const copies =
    axis === 'x'
      ? [['var(--accent-pink)', -split, 0], ['var(--accent-blue)', split, 0]]
      : [['var(--accent-pink)', -split, 0], ['var(--accent-blue)', 0, -split], ['var(--accent-green)', split, split]];
  return (
    <span style={{ position: 'relative', display: 'block', width: size, height: size, flexShrink: 0 }}>
      {split
        ? copies.map(([channel, x, y]) => <Icon key={channel} name={name} size={size} color={channel} style={{ position: 'absolute', left: x, top: y }} />)
        : null}
      <Icon name={name} size={size} color={color} style={{ position: 'absolute', left: 0, top: 0 }} />
    </span>
  );
}

const pcCentreOf = (state, m, glyph) => (state === 'connecting' ? <PcLoader m={m} /> : glyph);

// ── A · Prism: the primary button's aberration, made round ──

function PrismLook({ state, tone, m, focus, hover }) {
  const split = hover ? m.split + 2 : m.split;
  const ring = m.box >= 160 ? 5 : 4;
  const shadow = `${split}px ${split}px 0 0 var(--accent-green), 0 ${-split}px 0 0 var(--accent-blue), ${-split}px 0 0 0 var(--accent-pink)`;
  return (
    <div
      style={{
        position: 'relative',
        width: m.box,
        height: m.box,
        boxSizing: 'border-box',
        borderRadius: '50%',
        border: `${ring}px solid ${tone.brand}`,
        background: tone.bg,
        boxShadow: shadow,
        ...(focus ? pcFocus(split + 2) : null),
      }}
    >
      <div style={PC_CENTRE}>{pcCentreOf(state, m, <SplitGlyph size={m.glyph} color={tone.fg} split={split - 1} />)}</div>
    </div>
  );
}

// ── B · Orbit: a comet on a conic ring; it turns only while connecting ──

// `from` and `sweep` place the comet: its tail fades in from `from` and its head stands at from + sweep, clockwise
// from twelve o'clock. Connected closes the ring in the four brand colours.
const ORBIT = {
  disconnected: { from: 20, sweep: 280 },
  connecting: { from: 200, sweep: 180 },
  connected: { full: true },
  error: { from: 300, sweep: 150, broken: true },
};
const ORBIT_SPECTRUM = 'conic-gradient(from 0deg, var(--brand-blue), var(--brand-green) 25%, var(--brand-gold) 50%, var(--brand-pink) 75%, var(--brand-blue))';

function OrbitLook({ state, tone, m, focus, hover }) {
  const orbit = ORBIT[state];
  const ring = m.box >= 160 ? 8 : 6;
  const radius = m.box / 2 - ring / 2;
  const head = ((orbit.from + orbit.sweep) * Math.PI) / 180;
  const dot = ring + 6;
  const comet = orbit.full
    ? ORBIT_SPECTRUM
    : `conic-gradient(from ${orbit.from}deg, transparent 0deg, ${pcMix(tone.brand, 30)} ${orbit.sweep * 0.35}deg, ${tone.brand} ${orbit.sweep}deg, transparent ${orbit.sweep + 0.5}deg)`;
  const inset = ring + (m.box >= 160 ? 8 : 6);
  return (
    <div style={{ position: 'relative', width: m.box, height: m.box, borderRadius: '50%', ...(focus ? pcFocus(2) : null) }}>
      <div style={{ ...pcRing(ring), background: hover ? 'var(--border)' : 'var(--surface3)' }} />
      <div style={{ position: 'absolute', inset: 0, ...(state === 'connecting' ? { animation: 'pc-orbit 1.6s steps(16) -0.4s infinite' } : null) }}>
        <div style={{ ...pcRing(ring), background: comet }} />
        {!orbit.full && (
          <span
            style={{
              position: 'absolute',
              left: m.box / 2 + radius * Math.sin(head) - dot / 2,
              top: m.box / 2 - radius * Math.cos(head) - dot / 2,
              width: dot,
              height: dot,
              borderRadius: '50%',
              background: orbit.broken ? 'var(--bg)' : tone.brand,
              boxShadow: orbit.broken ? `inset 0 0 0 2px ${tone.brand}` : '0 0 0 3px var(--bg)',
            }}
          />
        )}
      </div>
      <div style={{ position: 'absolute', inset, borderRadius: '50%', background: `radial-gradient(circle, ${tone.bg} 0%, ${tone.bg} 40%, var(--bg) 100%)` }} />
      <div style={PC_CENTRE}>{pcCentreOf(state, m, <SplitGlyph size={m.glyph} color={tone.fg} />)}</div>
    </div>
  );
}

// ── C · Slice: the disc caught on one frame of the wordmark's glitch ──

// Each state's frame: the shifted bands, [top %, height %, shift px at 160]; the rest of the disc stands in place.
// Connected is the calmest, error the most broken: the glitch says how well the link holds.
const SLICES = {
  disconnected: [[22, 12, -14], [58, 8, 10]],
  connecting: [[38, 9, -9]],
  connected: [[61, 5, 7]],
  error: [[12, 12, 16], [30, 9, -8], [52, 14, -18], [74, 8, 9]],
};

function SliceDisc({ state, tone, m, ring }) {
  return (
    <div style={{ position: 'absolute', inset: 0, borderRadius: '50%', background: tone.bg, boxShadow: `inset 0 0 0 ${ring}px ${tone.brand}` }}>
      <div style={PC_CENTRE}>{pcCentreOf(state, m, <SplitGlyph size={m.glyph} color={tone.fg} />)}</div>
    </div>
  );
}

// A band as glitch-art cuts one: its place in the disc left empty (bg), then the band redrawn `x` aside, with the pink
// and blue channels peeking out at its ends.
function SliceBand({ box, top, height, x, split, children }) {
  // On whole pixels, so on the phone and the desktop no edge splits a pixel row.
  const from = Math.round((box * top) / 100);
  const to = Math.round((box * (top + height)) / 100);
  const clip = { position: 'absolute', inset: 0, clipPath: `inset(${from}px -32px ${box - to}px -32px)` };
  // The emptied place and the channels stop a pixel short of the band's edges: under the TV's zoom an edge falls inside a
  // pixel row, and a full-height layer under the band would show there as a seam across the disc.
  const underBand = { ...clip, clipPath: `inset(${from + 1}px -32px ${box - to + 1}px -32px)` };
  const silhouette = (color, dx) => <div style={{ position: 'absolute', inset: 0, borderRadius: '50%', background: color, transform: `translateX(${dx}px)` }} />;
  return (
    <>
      <div style={underBand}>{silhouette('var(--bg)', 0)}</div>
      <div style={underBand}>{silhouette('var(--accent-pink)', x - split)}</div>
      <div style={underBand}>{silhouette('var(--accent-blue)', x + split)}</div>
      <div style={clip}>
        <div style={{ position: 'absolute', inset: 0, transform: `translateX(${x}px)` }}>{children}</div>
      </div>
    </>
  );
}

function SliceLook({ state, tone, m, focus, hover }) {
  const ring = (m.box >= 160 ? 4 : 3) + (hover ? 2 : 0);
  const scale = m.box / 160;
  const disc = <SliceDisc state={state} tone={tone} m={m} ring={ring} />;
  return (
    <div style={{ position: 'relative', width: m.box, height: m.box }}>
      {disc}
      {SLICES[state].map(([top, height, shift], i) => (
        <SliceBand key={i} box={m.box} top={top} height={height} x={Math.round(shift * scale)} split={m.split}>
          {disc}
        </SliceBand>
      ))}
      {focus && <div style={{ position: 'absolute', inset: 0, borderRadius: '50%', ...pcFocus(2) }} />}
    </div>
  );
}

// ── D · Visor: the mascot's visor without the dog ──

// The visor at the extension's own 168 × 84 (F4), scaled. The drawn visor is about 74 % of that box's width and 90 % of
// its height, so 1.75 shows it 212 wide where the mascot is D 217, and 1.25 151 wide on the TV and in advanced. The
// frame carries the brand's split, pink left and blue right, as the wordmark's channels part; the glyph stands in the
// lens above the nose's notch.
const VISOR_DRAWN = { width: 0.74, height: 0.9 };

function VisorLook({ state, tone, m, focus, hover, focusWidth }) {
  const scale = m.box >= 160 ? 1.75 : 1.25;
  const split = (hover ? 4 : 2) / scale;
  const frame = (color, x) => (
    <span style={{ position: 'absolute', inset: 0, background: color, transform: `translateX(${x}px)`, ...maskOf('vr_headset_outline.svg', 'cover') }} />
  );
  return (
    <div style={{ position: 'relative', width: 168 * scale * VISOR_DRAWN.width, height: 84 * scale * VISOR_DRAWN.height, margin: `${m.box >= 160 ? 16 : 12}px 0` }}>
      <div style={{ position: 'absolute', left: '50%', top: 0, width: 168, height: 84, transform: `translateX(-50%) scale(${scale})`, transformOrigin: 'top center', isolation: 'isolate' }}>
        {focus && <VisorFocusRing scale={scale} width={focusWidth} />}
        {frame('var(--accent-pink)', -split)}
        {frame('var(--accent-blue)', split)}
        {frame(tone.brand, 0)}
        <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: tone.bg, ...maskOf('vr_headset_inner.svg', 'cover') }} />
        <div style={{ position: 'absolute', left: 0, top: '8%', width: '100%', height: '58%', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          {state === 'connecting' ? (
            <div style={{ transform: 'scale(1.2)', display: 'flex' }}>
              <Loader bars={3} />
            </div>
          ) : (
            <SplitGlyph size={32} color={tone.fg} split={1} />
          )}
        </div>
      </div>
    </div>
  );
}


// ── E · Screen: a little CRT showing the power sign ──

function ScreenLook({ state, tone, m, focus, hover }) {
  const bezel = m.box >= 160 ? 6 : 4;
  const scan = `repeating-linear-gradient(to bottom, ${pcMix(tone.brand, hover ? 34 : 24)} 0 1px, transparent 1px 3px)`;
  const vignette = `radial-gradient(circle, transparent 50%, ${pcMix('var(--bg)', 75)} 100%)`;
  const split = state === 'error' ? m.split * 2 : m.split;
  return (
    <div
      style={{
        position: 'relative',
        width: m.box,
        height: m.box,
        borderRadius: '50%',
        overflow: 'hidden',
        background: `${vignette}, ${scan}, ${tone.bg}`,
        boxShadow: `inset 0 0 0 ${bezel}px var(--surface2), inset 0 0 0 ${bezel + 1}px ${tone.brand}`,
        ...(focus ? pcFocus(2) : null),
      }}
    >
      {state === 'connecting' && (
        <div
          style={{
            position: 'absolute',
            left: 0,
            right: 0,
            top: 0,
            height: '30%',
            background: `linear-gradient(to bottom, transparent, ${pcMix(tone.brand, 30)}, transparent)`,
            animation: 'pc-roll 1.6s steps(12) -0.6s infinite',
          }}
        />
      )}
      <div style={PC_CENTRE}>{pcCentreOf(state, m, <SplitGlyph size={m.glyph} color={tone.fg} split={split} axis="x" />)}</div>
    </div>
  );
}

// ── F · Signal: the font's power disc in rings that light with the link ──

// How lit each ring is, inner then outer: 0 unlit, a part lit, 1 lit with its neon edge. Error breaks both; while
// connecting the rings light outward one after the other over their unlit tracks (SignalLook). The disc is the accent's
// text shade, so the sign cut out of it reads on the light themes too, where brand-green under a white sign does not.
const SIGNAL = {
  disconnected: [0.45, 0],
  connecting: [0, 0],
  connected: [1, 1],
  error: ['broken', 'broken'],
};

function SignalRing({ size, lit, tone, step }) {
  const look =
    lit === 'broken'
      ? { border: `2px dashed ${tone.brand}` }
      : lit === 0
        ? { boxShadow: 'inset 0 0 0 2px var(--surface3)' }
        : lit < 1
          ? { boxShadow: `inset 0 0 0 2px ${pcMix(tone.brand, lit * 100)}` }
          : { boxShadow: `inset 0 0 0 2px ${tone.brand}, inset 0 0 0 5px ${pcMix(tone.brand, 22)}, 0 0 0 3px ${pcMix(tone.brand, 22)}` };
  return (
    <div
      style={{
        position: 'absolute',
        left: '50%',
        top: '50%',
        width: size,
        height: size,
        margin: -size / 2,
        boxSizing: 'border-box',
        borderRadius: '50%',
        ...look,
        ...(step ? { animation: `${step} 1.2s steps(1) -0.35s infinite` } : null),
      }}
    />
  );
}

function SignalLook({ state, tone, m, focus, hover }) {
  const large = m.box >= 160;
  const disc = large ? 96 : 64;
  const inner = large ? 128 : 88;
  const outer = m.box - 6;
  const [innerLit, outerLit] = SIGNAL[state];
  const connecting = state === 'connecting';
  return (
    <div style={{ position: 'relative', width: m.box, height: m.box, borderRadius: '50%', ...(focus ? pcFocus(2) : null) }}>
      {connecting ? (
        <>
          <SignalRing size={outer} lit={0} tone={tone} />
          <SignalRing size={inner} lit={0} tone={tone} />
          <SignalRing size={outer} lit={1} tone={tone} step="st-dot2" />
          <SignalRing size={inner} lit={1} tone={tone} step="st-dot1" />
        </>
      ) : (
        <>
          <SignalRing size={outer} lit={hover && outerLit === 0 ? 0.45 : outerLit} tone={tone} />
          <SignalRing size={inner} lit={innerLit} tone={tone} />
        </>
      )}
      <div style={PC_CENTRE}>
        {connecting ? (
          <div style={{ width: disc, height: disc, borderRadius: '50%', background: tone.bg, boxShadow: `inset 0 0 0 3px ${tone.brand}`, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ transform: `scale(${disc / 40})`, display: 'flex' }}>
              <Loader bars={3} />
            </div>
          </div>
        ) : (
          <Icon name={PC_POWER_DISC} size={disc} color={tone.fg} />
        )}
      </div>
    </div>
  );
}

// ── One entry for every look ──

// What a screen reader says: the mascot's words.
const PC_SPOKEN = { disconnected: 'Connect', connecting: 'Connecting', connected: 'Disconnect', error: 'Retry' };

const PC_LOOKS = { A: PrismLook, B: OrbitLook, C: SliceLook, D: VisorLook, E: ScreenLook, F: SignalLook };

// Connect as a power button in look `concept` (A–F). `focus` is the keyboard's and the D-pad's ring, in the shape of the
// look; `focusWidth` its width for the visor's shaped ring (2, the TV's 3); `hover` a pointer over it on the desktop.
function PowerConcept({ concept, state = 'disconnected', size = 'large', focus = false, hover = false, focusWidth = 2 }) {
  const Look = PC_LOOKS[concept];
  const m = PC_SIZE[size];
  return (
    <div role="button" aria-label={PC_SPOKEN[state]} style={{ display: 'flex', justifyContent: 'center', padding: `${m.pad}px 0`, flexShrink: 0 }}>
      <Look state={state} tone={PC_TONE[state]} m={m} focus={focus} hover={hover} focusWidth={focusWidth} />
    </div>
  );
}

Object.assign(window, {
  PC_LOOKS,
  PowerConcept,
});
