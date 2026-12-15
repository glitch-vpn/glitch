// UI-kit — the state-grid cards F1–F5 and F7: a grid of cells, one specimen each, and the rules under
// it. A cell is a plain object — cell() with one is-flag set and the values its specimen reads — so a
// card file only lists its cells; GridCard draws every kind. An isNode cell carries a drawn element in
// `node`: F2's config rows, which the app page's F2 replica (`Field`) draws. A field specimen keeps its
// value whole; only one marked `cut` (search) ellipsises.

const NL = 'assets/images/flags/nl.png';
const ab = (n) => `${n}px ${n}px 0 0 var(--accent-green),0 -${n}px 0 0 var(--accent-blue),-${n}px 0 0 0 var(--accent-pink)`;
const cell = (o) => Object.assign({ mh: '40px', op: 1, isHead: false, isRow: false, isBtn: false, isField: false, isToggle: false, isCheck: false, isMascot: false, isCard: false, isMsg: false, isNav: false, isNode: false, hasCap: false, cap: '', text: '' }, o);
const head = (t) => cell({ isHead: true, text: t, mh: '16px' });
const rowc = (t) => cell({ isRow: true, text: t });
const card = (o) => { const c = cell(Object.assign({ isCard: true, bg: 'var(--surface)', bd: 'transparent', r: '12px', mh2: '40px', w: '320px', op2: 1, hasFlag: false, hasIcon: false, ic: 'var(--fg)', ff: "'Fira Sans',sans-serif", hasSub: false, hasLead: false, hasPing: false, hasToggle: false, hasTrail: false, hasBtn: false, ts: '12', tc: 'var(--muted-fg)', fs: '14px', lh: '20px', tg: '4px', pr: '4px', mh: '40px' }, o)); c.fw = o.fw || 500; return c; };
const fieldBase = { isField: true, h: '32px', r: '8px', bg: 'var(--bg)', ol: 'none', pr: '12px', ff: "'Fira Sans',sans-serif", fs: '14px', lh: '20px', ls: '0', tc: 'var(--muted-fg)', lead: false, caret: false, actions: false, trail: false, trailI: '', trailC: 'var(--muted-fg)', help: '', hc: 'var(--muted-fg)', hd: 'block', fw: 'auto', cut: false };

const OVERLINE = { font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' };
const CODE_S = "400 12px/16px 'JetBrains Mono',monospace";
const BODY_S = "400 12px/16px 'Fira Sans',sans-serif";
const DOG = "url('assets/images/dog.svg') center / 168px auto no-repeat";
const VISOR = "url('assets/images/vr_headset_outline.svg') center / cover no-repeat";
const LENS = "url('assets/images/vr_headset_inner.svg') center / cover no-repeat";
const bar = (height, color, delay) => (
  <div style={{ width: 4, height, borderRadius: 999, background: color, transformOrigin: 'bottom', animation: `gl-bar 0.9s ease-in-out ${delay}s infinite` }} />
);
const mascotBar = (color, delay, still = false) => <div style={{ height: 12, width: 4, background: color, animation: still ? 'none' : `gl-bar 0.5s ease-in-out ${delay}s infinite` }} />;

// F1 stop's gauge in the icon's 16 slot: a ring 16 across, stroke 2, its track in border, the arc in the text colour the
// share done from the top, the stop square 6 inside. `turn`: the arc turns a lap in 2 s, drawn a quarter lap on so a
// still render shows it moved; without it, Reduce motion's form, it stands from the top.
function StopGauge({ share, turn = true }) {
  return (
    <svg width="16" height="16" viewBox="0 0 16 16" aria-hidden="true" style={{ display: 'block', flexShrink: 0 }}>
      <circle cx="8" cy="8" r="7" fill="none" stroke="var(--border)" strokeWidth="2" />
      <g transform="rotate(-90 8 8)">
        <g style={turn ? { transformOrigin: '8px 8px', animation: 'gl-turn 2s linear -0.5s infinite' } : undefined}>
          <circle cx="8" cy="8" r="7" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" pathLength="100" strokeDasharray={`${(share * 100).toFixed(1)} 100`} />
        </g>
      </g>
      <rect x="5" y="5" width="6" height="6" rx="1" fill="currentColor" />
    </svg>
  );
}

function ButtonSpecimen({ c }) {
  return (
    <div style={{ height: c.h, width: c.w, padding: c.pad, borderRadius: c.r, background: c.bg, boxShadow: c.sh, outline: c.ol, outlineOffset: 2, color: c.col, display: 'flex', gap: c.gap, alignItems: 'center', justifyContent: 'center' }}>
      {c.isLoader && (
        <div style={{ display: 'flex', gap: 4, alignItems: 'flex-end', height: 14 }}>
          <div style={{ display: c.bar1, width: 4, height: 5, borderRadius: 999, background: 'var(--accent-yellow)', transformOrigin: 'bottom', animation: 'gl-bar 0.9s ease-in-out 0s infinite' }} />
          {bar(14, 'var(--accent-pink)', 0.15)}
          {bar(10, 'var(--accent-blue)', 0.3)}
          {bar(7, 'var(--accent-green)', 0.45)}
        </div>
      )}
      {c.gauge && <StopGauge {...c.gauge} />}
      {c.hasIcon && <glitch-icon name={c.icon} size={c.isz || '16'} style={{ color: c.ic }} />}
      {c.hasLabel && <span style={{ fontFamily: c.ff, fontWeight: c.fw, fontSize: c.fs, lineHeight: c.lh, whiteSpace: 'nowrap', textDecoration: c.td, textDecorationThickness: '1px', textUnderlineOffset: '3px' }}>{c.text}</span>}
      {c.hasTrail && <glitch-icon name="arrow_outward" size="12" />}
    </div>
  );
}

function FieldSpecimen({ c }) {
  const blink = 'gl-blink 1s step-end infinite';
  return (
    <>
      <div style={{ width: c.fw, height: c.h, borderRadius: c.r, background: c.bg, boxShadow: c.sh, outline: c.ol, outlineOffset: 2, display: 'flex', alignItems: 'center', gap: 8, padding: `0 ${c.pr} 0 12px` }}>
        {c.lead && <glitch-icon name="search" size="16" />}
        <span style={{ flex: 1, minWidth: 0, fontFamily: c.ff, fontSize: c.fs, lineHeight: c.lh, letterSpacing: c.ls, color: c.tc, whiteSpace: 'nowrap', ...(c.cut ? { overflow: 'hidden', textOverflow: 'ellipsis' } : null) }}>
          {c.text}
        </span>
        {c.caret && <span style={{ width: 1, height: 16, background: 'var(--accent-blue)', marginLeft: -8, animation: blink }} />}
        {c.actions && (
          <div style={{ display: 'flex', gap: 4 }}>
            <div style={{ width: 24, height: 24, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="check" size="12" style={{ color: 'var(--accent-green-fg)' }} />
            </div>
          </div>
        )}
        {c.trail && (
          <div style={{ width: 24, height: 24, margin: '0 -4px', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
            <glitch-icon name={c.trailI} size="12" style={{ color: c.trailC }} />
          </div>
        )}
      </div>
      <span style={{ display: c.hd, height: 16, font: BODY_S, color: c.hc, whiteSpace: 'nowrap' }}>{c.help}</span>
    </>
  );
}

// The mascot's focus: F1's ring, 2 thick and 3 clear of the frame, in the visor's own shape. An SVG filter dilates the visor's silhouette twice and keeps the band between; the
// radii are in the visor's own units, so they are divided by its scale. The silhouette is painted in the focus
// token and dilated with its colour: a filter primitive's own flood-color does not take a CSS variable.
// The ring stands in a `halo` of bg: the gap inside it and a band of `halo` outside it are painted bg over the
// dog, so the ring keeps its edge on the connected dog of the dark theme, whose live art is fg (two tones, as
// Windows draws its focus). The halo stops at the visor's silhouette; the frame paints over it.
function VisorFocus({ scale, gap = 3, width = 2, halo = 2 }) {
  const inner = gap / scale;
  const outer = (gap + width) / scale;
  const reach = (gap + width + halo) / scale;
  const id = `kit-visor-focus-${Math.round(inner * 100)}-${Math.round(outer * 100)}`;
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
      <div style={{ position: 'absolute', inset: 0, zIndex: -2, pointerEvents: 'none', filter: `url(#${id}-halo)` }}>
        <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', WebkitMask: VISOR, mask: VISOR }} />
        <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: '90%', background: 'var(--bg)', WebkitMask: LENS, mask: LENS }} />
      </div>
      <div style={{ position: 'absolute', inset: 0, zIndex: -2, pointerEvents: 'none', filter: `url(#${id})` }}>
        <div style={{ position: 'absolute', inset: 0, background: 'var(--focus)', WebkitMask: VISOR, mask: VISOR }} />
        <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: '90%', background: 'var(--focus)', WebkitMask: LENS, mask: LENS }} />
      </div>
    </>
  );
}

// F4's hover, which the TV's focus takes too (K32): the frame cycles brand-blue → gold → pink → green over 3s
// (`gl-visor-frame`, started part-way so a still shows it moving off the idle blue; connecting's further on, moving
// off its gold), and the label's glitch shadow
// — the brand's own, as the extension's logo wears it — drawn here as one still of its 0.3s.
const LABEL_GLITCH = '1px 0 0 var(--brand-pink), -1px -1px 0 var(--brand-blue), -1px 1px 0 var(--brand-green)';

// The still mascot (`still`, the app's Reduce motion, K40): the connected dog on one frame of its own glitch — seed 3,
// step 595, between bursts of slices, the channels a halo of about 3 px apart — the loader's bars at full height, and the
// hover with the frame in its state's colour and the label's glitch shadow held still. The app replica's MASCOT_STILL
// holds the same frame and its numbers.
const MASCOT_STILL_SEED = '3';
const MASCOT_STILL_STEP = '595';

function MascotSpecimen({ c }) {
  return (
    <div style={{ width: 224, height: 224, padding: '0 20px', display: 'flex', flexDirection: 'column', alignItems: 'center', position: 'relative' }}>
      {c.notLive && (
        <div style={{ position: 'absolute', inset: 0, pointerEvents: 'none', background: c.dogFill, WebkitMask: DOG, mask: DOG }} />
      )}
      {c.live && (
        <>
          <div style={{ position: 'absolute', inset: 0, pointerEvents: 'none', background: 'var(--mascot-connected-fill)', WebkitMask: DOG, mask: DOG }} />
          <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', pointerEvents: 'none' }}>
            {c.still ? <glitch-art art="dog" width="168" seed={MASCOT_STILL_SEED} frame={MASCOT_STILL_STEP} color="--mascot-connected-art" /> : <glitch-art art="dog" width="168" color="--mascot-connected-art" />}
          </div>
        </>
      )}
      <div style={{ marginTop: 64.4, width: 168, height: 84, transform: 'translateY(10px) scale(1.2)', position: 'relative', isolation: 'isolate', display: 'flex', justifyContent: 'center', flexShrink: 0 }}>
        {c.focus && <VisorFocus scale={1.2} />}
        <div style={{ position: 'absolute', inset: 0, zIndex: -1, pointerEvents: 'none', background: c.frame, WebkitMask: VISOR, mask: VISOR, ...(c.hoverLook && !c.still ? { animation: `gl-visor-frame 3s linear ${c.loading ? '-1.2s' : '-0.6s'} infinite` } : null) }} />
        <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: '90%', zIndex: -1, pointerEvents: 'none', background: c.lens, WebkitMask: LENS, mask: LENS }} />
        {c.notLoading && <span style={{ paddingTop: '10%', width: '100%', textAlign: 'center', textTransform: 'uppercase', font: "500 15.5px/24px 'JetBrains Mono',monospace", letterSpacing: '-0.02em', color: 'var(--strong-muted)', textShadow: c.hoverLook ? LABEL_GLITCH : 'none' }}>{c.text}</span>}
        {c.loading && (
          <div style={{ paddingTop: '10%', width: '100%', display: 'flex', gap: 8, justifyContent: 'center' }}>
            {mascotBar('var(--brand-gold)', 0, c.still)}
            {mascotBar('var(--brand-pink)', 0.15, c.still)}
            {mascotBar('var(--brand-blue)', 0.3, c.still)}
            {mascotBar('var(--brand-green)', 0.45, c.still)}
          </div>
        )}
      </div>
    </div>
  );
}

function CardSpecimen({ c }) {
  return (
    <div style={{ borderRadius: c.r, background: c.bg, boxShadow: `inset 0 0 0 1px ${c.bd}`, padding: `8px ${c.pr} 8px 12px`, display: 'flex', alignItems: 'center', gap: 12, minHeight: c.mh2, width: c.w, opacity: c.op2 }}>
      {c.hasFlag && <img src={c.flag} alt="" style={{ width: 24, height: 16, objectFit: 'cover', borderRadius: 4, flexShrink: 0 }} />}
      {c.hasIcon && (
        <span style={{ width: 24, display: 'inline-flex', justifyContent: 'center', flexShrink: 0 }}>
          <glitch-icon name={c.icon} size="16" style={{ color: c.ic }} />
        </span>
      )}
      <div style={{ flex: 1, minWidth: 0, display: 'flex', flexDirection: 'column', gap: c.tg }}>
        <span style={{ fontFamily: c.ff, fontWeight: c.fw, fontSize: c.fs, lineHeight: c.lh, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.text}</span>
        {c.hasSub && (
          <span style={{ font: BODY_S, color: 'var(--muted-fg)', whiteSpace: 'nowrap', display: 'flex', alignItems: 'center', gap: 4, minWidth: 0 }}>
            {c.hasLead && <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--muted-fg)', flexShrink: 0 }} />}
            <span style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>{c.sub}</span>
          </span>
        )}
      </div>
      {c.hasPing && (
        <span style={{ font: CODE_S, color: c.pc, whiteSpace: 'nowrap', flexShrink: 0 }}>
          {c.ping}
          <span style={{ color: 'var(--muted-fg)' }}>ms</span>
        </span>
      )}
      {c.hasToggle && (
        <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: 'var(--fg)', display: 'flex', justifyContent: 'flex-end', flexShrink: 0, marginRight: 8 }}>
          <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--bg)' }} />
        </div>
      )}
      {c.hasTrail && (
        <span style={{ width: 32, display: 'inline-flex', justifyContent: 'center', flexShrink: 0 }}>
          <glitch-icon name={c.trail} size={c.ts} style={{ color: c.tc }} />
        </span>
      )}
      {c.hasBtn && <div style={{ height: 32, padding: '0 12px', boxSizing: 'border-box', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', flexShrink: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>{c.btn}</div>}
    </div>
  );
}

// The pill's two sizes: regular is the phone's and the desktop's, compact the TV's, under the mascot's visor (K32).
// The Cross-platform replica holds the same numbers in NAV_SIZE (design/cross-platform/system/F5-cards.jsx).
const NAV_PILL = {
  regular: { height: 56, padding: 8, gap: 12, item: 40, icon: 24 },
  compact: { height: 40, padding: 4, gap: 8, item: 32, icon: 20 },
};

function NavSpecimen({ c }) {
  const size = c.compact ? NAV_PILL.compact : NAV_PILL.regular;
  return (
    <div style={{ width: c.bare ? 'max-content' : 328, borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column', gap: 12, padding: c.bare ? 12 : '0 0 12px' }}>
      {!c.bare && <div style={{ height: 48, background: 'var(--surface)', display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '0 16px' }}>
        <glitch-art art="logo" width="100" seed="3" />
        <div title="Protected" style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: 0 }}>
          <span style={{ width: 8, height: 8, borderRadius: 8, background: 'var(--accent-green)' }} />
        </div>
      </div>}
      <div style={{ height: size.height, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: size.gap, padding: size.padding, alignItems: 'center', alignSelf: 'center' }}>
        {c.tabs.map((t) => (
          <div key={t.icon} style={{ height: size.item, minWidth: size.item, borderRadius: 999, background: t.bg, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', outline: t.focus ? '2px solid var(--focus)' : 'none', outlineOffset: 2 }}>
            <span style={{ position: 'relative', display: 'inline-flex' }}>
              <glitch-icon name={t.icon} size={String(size.icon)} style={{ color: t.ic }} />
              {t.dot && <span aria-hidden="true" style={{ position: 'absolute', top: -2, right: -2, width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)', boxShadow: `0 0 0 2px ${t.bg === 'transparent' ? 'var(--bg)' : t.bg}` }} />}
            </span>
            {t.named && <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: t.active ? 'var(--bg)' : 'var(--fg)' }}>{t.label}</span>}
          </div>
        ))}
      </div>
    </div>
  );
}

function GridCell({ c }) {
  return (
    <div style={{ minHeight: c.mh, display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 4, opacity: c.op }}>
      {c.isHead && <span style={OVERLINE}>{c.text}</span>}
      {c.isRow && <span style={{ font: CODE_S }}>{c.text}</span>}
      {c.isBtn && <ButtonSpecimen c={c} />}
      {c.isField && <FieldSpecimen c={c} />}
      {c.isToggle && (
        <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: c.track, boxShadow: c.ring ? `inset 0 0 0 1px ${c.ring}` : 'none', outline: c.ol, outlineOffset: 2, display: 'flex', justifyContent: c.j }}>
          <div style={{ width: 16, height: 16, borderRadius: 999, background: c.knob }} />
        </div>
      )}
      {c.isCheck && (
        <div style={{ width: 16, height: 16, borderRadius: 4, background: c.bg, boxShadow: `inset 0 0 0 1px ${c.ring}`, outline: c.ol, outlineOffset: 2, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <glitch-icon name={c.icon} size="12" style={{ color: c.ic }} />
        </div>
      )}
      {c.isMascot && <MascotSpecimen c={c} />}
      {c.isCard && <CardSpecimen c={c} />}
      {c.isMsg && (
        <div style={{ borderRadius: 12, background: c.bg, boxShadow: `inset 0 0 0 1px ${c.col}`, padding: 12, display: 'flex', gap: 8, font: BODY_S, color: c.tc }}>
          <glitch-icon name={c.icon} size="16" style={{ color: c.col }} />
          {c.text}
        </div>
      )}
      {c.isNav && <NavSpecimen c={c} />}
      {c.isNode && c.node}
      {c.hasCap && <span style={{ font: CODE_S, color: 'var(--muted-fg)' }}>{c.cap}</span>}
    </div>
  );
}

// w: the card's width; cols: the grid's columns; rcols: the rules' columns; rules: [{ t, items }].
// grids: several grids of { cols, cells } in place of one, stacked 16 apart. stage: the grids stand on the
// app's bg, for specimens that are a surface fill with no ring (cards, groups) and would vanish on the card.
const STAGE = { background: 'var(--bg)', padding: 16, borderRadius: 8 };

function GridCard({ w, cols, cells, grids = [{ cols, cells }], rcols, rules, stage = false }) {
  return (
    <div style={{ width: w, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
      {grids.map((g, k) => (
        <div key={k} style={{ display: 'grid', gridTemplateColumns: g.cols, gap: '8px 16px', alignItems: 'center', ...(stage ? STAGE : null) }}>
          {g.cells.map((c, i) => <GridCell key={i} c={c} />)}
        </div>
      ))}
      <div style={{ display: 'grid', gridTemplateColumns: rcols, gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
        {rules.map((r) => (
          <div key={r.t} style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={OVERLINE}>{r.t}</span>
            {r.items.map((item, i) => <span key={i} style={{ font: BODY_S, color: 'var(--strong-muted)' }}>{item}</span>)}
          </div>
        ))}
      </div>
    </div>
  );
}

UIKIT.grid = { NL, ab, cell, head, rowc, card, fieldBase, GridCard };
