// F4 · connect-btn, the mascot with its visor, the visor's focus ring and hover — the replica of the UI-kit's F4.

// ── F4 ──

const EXT_ART = './assets/images/';
const DOG_ASPECT = 535.69 / 608.94;

function maskOf(file, size = 'contain') {
  const url = `url("${EXT_ART}${file}")`;
  return {
    WebkitMaskImage: url,
    maskImage: url,
    WebkitMaskSize: size,
    maskSize: size,
    WebkitMaskPosition: 'center',
    maskPosition: 'center',
    WebkitMaskRepeat: 'no-repeat',
    maskRepeat: 'no-repeat',
  };
}

// CSS applies `filter` before `mask` on one element, so a 1px outline of masked art sits on a wrapper.
const outline = (color) =>
  `drop-shadow(1px 0 0 ${color}) drop-shadow(-1px 0 0 ${color}) drop-shadow(0 1px 0 ${color}) drop-shadow(0 -1px 0 ${color})`;

// Figma's colour bindings per state: dog fill, visor frame, the hairline outside it, lens.
// Connected draws its dog from the page's --mascot-connected-* variables, which the theme sets.
const CONNECT_LOOK = {
  disconnected: { dog: 'var(--accent-bg-blue)', frame: 'var(--brand-blue)', hairline: 'var(--accent-blue)', lens: 'var(--accent-bg-blue)', label: 'CONNECT' },
  connecting: { dog: 'var(--accent-bg-yellow)', frame: 'var(--brand-gold)', hairline: 'var(--accent-yellow)', lens: 'var(--accent-bg-yellow)', label: null },
  connected: { dog: null, frame: 'var(--brand-green)', hairline: 'var(--accent-green)', lens: 'var(--accent-bg-green)', label: 'DISCONNECT' },
  error: { dog: 'var(--accent-bg-pink)', frame: 'var(--danger)', hairline: 'var(--accent-pink)', lens: 'var(--accent-bg-pink)', label: 'RETRY' },
};

const VISOR_LOADER = ['var(--brand-gold)', 'var(--brand-pink)', 'var(--brand-blue)', 'var(--brand-green)'];

// ConnectBtn scales the visor by 1.2 · D / 168, and the label must land at 24 · D / 217 (Figma's
// 24 at D 217), so inside the unscaled visor it is one constant size for every D.
const VISOR_SCALE_PER_D = 1.2 / 168;
const VISOR_LABEL_SIZE = 24 / 217 / VISOR_SCALE_PER_D;

// The keyboard and D-pad focus of the mascot (F4): the F1 ring in the visor's own shape, not a box round
// the dog. It stands `gap` clear of the hairline, which is 1 outside the frame, and is `width` thick —
// 2 and 2 as F1's ring, 2 and --focus-width on the TV (K32). `scale` is the visor's own scale on the dog,
// so the ring keeps its size at every D. An SVG filter dilates the visor's silhouette (frame and lens)
// twice and keeps the band between: a chain of drop-shadows would add their offsets up unevenly. The silhouette
// is painted in the focus token and dilated with its colour, since a filter primitive's flood-color set inline
// is not applied and the band would be black.
// The ring stands in a `halo` of bg, two tones as Windows draws its focus: the gap inside the ring and a band of
// `halo` outside it are painted bg over whatever lies under the visor, so the ring keeps both its edges on the
// connected dog of the dark theme, whose live glitch art is fg as the ring is. The halo stops at the visor's
// silhouette, and the hairline and the frame paint over it. Only the mascot has it: F1's ring elsewhere stands on a
// container's surface, never on fg art.
function VisorFocusRing({ scale, gap = 2, width = 2, halo = 2 }) {
  const inner = (1 + gap) / scale;
  const outer = (1 + gap + width) / scale;
  const reach = (1 + gap + width + halo) / scale;
  const id = `visor-focus-${Math.round(inner * 100)}-${Math.round(outer * 100)}`;
  return (
    <>
      <svg aria-hidden="true" width="0" height="0" style={{ position: 'absolute' }}>
        <filter id={`${id}-halo`} x="-20%" y="-30%" width="140%" height="160%">
          <feMorphology in="SourceGraphic" operator="dilate" radius={reach} result="reach" />
          <feComposite in="reach" in2="SourceAlpha" operator="out" />
        </filter>
        <filter id={id} x="-20%" y="-30%" width="140%" height="160%">
          <feMorphology in="SourceGraphic" operator="dilate" radius={outer} result="outer" />
          <feMorphology in="SourceAlpha" operator="dilate" radius={inner} result="inner" />
          <feComposite in="outer" in2="inner" operator="out" />
        </filter>
      </svg>
      <span aria-hidden="true" style={{ position: 'absolute', inset: 0, filter: `url(#${id}-halo)` }}>
        <span style={{ position: 'absolute', inset: 0, background: 'var(--bg)', ...maskOf('vr_headset_outline.svg', 'cover') }} />
        <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: 'var(--bg)', ...maskOf('vr_headset_inner.svg', 'cover') }} />
      </span>
      <span aria-hidden="true" style={{ position: 'absolute', inset: 0, filter: `url(#${id})` }}>
        <span style={{ position: 'absolute', inset: 0, background: 'var(--focus)', ...maskOf('vr_headset_outline.svg', 'cover') }} />
        <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: 'var(--focus)', ...maskOf('vr_headset_inner.svg', 'cover') }} />
      </span>
    </>
  );
}

// F4's hover: the frame cycles brand-blue → gold → pink → green over 3s, and the label glitches once, 0.3s, in
// the brand's own shadow. A still starts the cycle part-way, so it shows the frame moving off the idle blue.
const VISOR_HOVER_FRAME = { animation: 'gl-visor-frame 3s linear -0.6s infinite' };
const VISOR_HOVER_LABEL = { animation: 'gl-visor-label 0.3s steps(1) 1' };

// The visor at the extension's own 168 × 84, scaled onto the dog by ConnectBtn. `focus` carries the
// ring's scale and width (VisorFocusRing); `hoverLook` plays F4's hover.
function Visor({ look, focus = null, hoverLook = false }) {
  return (
    <div style={{ position: 'relative', width: 168, height: 84, isolation: 'isolate' }}>
      {focus && <VisorFocusRing {...focus} />}
      <span style={{ position: 'absolute', inset: 0, filter: outline(look.hairline) }}>
        <span style={{ position: 'absolute', inset: 0, background: look.frame, ...maskOf('vr_headset_outline.svg', 'cover'), ...(hoverLook ? VISOR_HOVER_FRAME : null) }} />
      </span>
      <span style={{ position: 'absolute', left: 0, top: 0, width: '100%', height: '90%', background: look.lens, ...maskOf('vr_headset_inner.svg', 'cover') }} />
      {look.label ? (
        <div
          style={{
            position: 'relative',
            width: '100%',
            paddingTop: '10%',
            textAlign: 'center',
            fontFamily: FONT.mono,
            fontSize: VISOR_LABEL_SIZE,
            fontWeight: 500,
            lineHeight: '24px',
            letterSpacing: '-0.02em',
            textTransform: 'uppercase',
            color: 'var(--strong-muted)',
            whiteSpace: 'nowrap',
            ...(hoverLook ? VISOR_HOVER_LABEL : null),
          }}
        >
          {look.label}
        </div>
      ) : (
        <div style={{ position: 'relative', width: '100%', paddingTop: '10%', display: 'flex', justifyContent: 'center', gap: 8 }}>
          {VISOR_LOADER.map((color, i) => (
            <span key={color} style={{ width: 4, height: 12, background: color, animation: `gl-bar 0.5s ease-in-out ${i * 0.15}s infinite` }} />
          ))}
        </div>
      )}
    </div>
  );
}

// UI-kit F4 — connect-btn, the extension's mascot. state: disconnected | connecting | connected | error.
// `width` is the dog's width D (217 on simple and mobile, 151.9 on advanced); the visor and its
// label scale from it, the padding takes the spacing step: 24 at 217, 16 below. `dimmed` is the
// no-servers home: 60 %. `focus` draws the keyboard and D-pad focus, the ring in the visor's shape;
// `focusWidth` is its thickness, 2 as F1's and 3 on the TV (K32). `focusHover` adds F4's hover to the focus —
// the TV's, since a remote has no hover (K32). Connecting keeps its loader and its gold: OK is blocked there, so
// there is nothing to hover.
function ConnectBtn({ state = 'disconnected', width = 217, dimmed = false, focus = false, focusWidth = 2, focusHover = false }) {
  const look = CONNECT_LOOK[state] || CONNECT_LOOK.disconnected;
  const visorScale = VISOR_SCALE_PER_D * width;
  return (
    <div style={{ display: 'flex', justifyContent: 'center', padding: `${width >= 217 ? 24 : 16}px 0`, opacity: dimmed ? 0.6 : 1, flexShrink: 0 }}>
      <div style={{ position: 'relative', width, height: width / DOG_ASPECT }}>
        {look.dog ? (
          <span style={{ position: 'absolute', inset: 0, filter: outline('var(--border)') }}>
            <span style={{ position: 'absolute', inset: 0, background: look.dog, ...maskOf('dog.svg') }} />
          </span>
        ) : (
          <>
            <span style={{ position: 'absolute', inset: 0, filter: outline('var(--mascot-connected-ring)') }}>
              <span style={{ position: 'absolute', inset: 0, background: 'var(--mascot-connected-fill)', ...maskOf('dog.svg') }} />
            </span>
            <glitch-art art="dog" width={String(width)} color="--mascot-connected-art" style={{ position: 'absolute', left: 0, top: 0 }} />
          </>
        )}
        <div
          style={{
            position: 'absolute',
            left: '50%',
            top: 0.2946 * width,
            transformOrigin: 'top center',
            transform: `translateX(-50%) scale(${visorScale})`,
          }}
        >
          <Visor look={look} focus={focus ? { scale: visorScale, width: focusWidth } : null} hoverLook={focus && focusHover && Boolean(look.label)} />
        </div>
      </div>
    </div>
  );
}

Object.assign(window, {
  ConnectBtn,
});
