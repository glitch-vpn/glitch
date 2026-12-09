// F16. Written by tool/design/cards/apply.py from f16.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F16 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,240px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>click · off → on → off</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 102, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-track 3.6s linear infinite' }} />
            <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 16px 0px 0px round 999px)', background: 'var(--muted-fg)', animation: 'ct-t-a-knob 3.6s linear infinite' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0', animation: 'ct-t-track 3.6s linear infinite' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: 88, top: 76, width: 16, height: 16, margin: '-8px 0 0 -8px', borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-a-finger-off 3.6s linear infinite' }} />
          <div style={{ position: 'absolute', left: 152, top: 76, width: 16, height: 16, margin: '-8px 0 0 -8px', borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-a-finger-on 3.6s linear infinite' }} />
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>press and cancel</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 102, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0' }} />
            <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 16px 0px 0px round 999px)', background: 'var(--muted-fg)', animation: 'ct-t-b-knob 2.4s linear infinite' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: 88, top: 76, width: 16, height: 16, margin: '-8px 0 0 -8px', borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-b-finger 2.4s linear infinite' }} />
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>change from code · no press</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 102, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-track 3.6s linear infinite' }} />
            <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 16px 0px 0px round 999px)', background: 'var(--muted-fg)', animation: 'ct-t-c-knob 3.6s linear infinite' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0', animation: 'ct-t-track 3.6s linear infinite' }} />
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · opacity only</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 102, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
            <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-t-d-track 3s linear infinite' }} />
            <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 16px 0px 0px round 999px)', background: 'var(--muted-fg)', animation: 'ct-t-d-off 3s linear infinite' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0' }} />
            </div>
            <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 0px 0px 16px round 999px)', background: 'var(--muted-fg)', opacity: '0', animation: 'ct-t-d-on 3s linear infinite' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)' }} />
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · ×4</span>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5,200px)', gap: 16 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 200, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 82, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0' }} />
              <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 16px 0px 0px round 999px)', background: 'var(--muted-fg)' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 36, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 99, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>rest · 16×16 · L 2 R 18</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 200, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 82, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0' }} />
              <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 11px 0px 0px round 999px)', background: 'var(--muted-fg)' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 36, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 119, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>press · pill 21×16 · L 2 R 23</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 200, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 82, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '0.967' }} />
              <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 0px 0px 11px round 999px)', background: 'var(--muted-fg)' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '0.967' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 80, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 163, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>switch · leading edge has hit · L 13 R 34</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 200, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 82, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '1' }} />
              <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 0px 0px 17.516px round 999px)', background: 'var(--muted-fg)' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '1' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 106.066, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 163, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>bounce · ≈14.5×16 · L 19.5 R 34</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 200, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 82, top: 66, width: 36, height: 20, transform: 'scale(4)' }}>
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)' }} />
              <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--fg)', opacity: '1' }} />
              <div style={{ position: 'absolute', left: 2, top: 2, width: 32, height: 16, clipPath: 'inset(0px 0px 0px 16px round 999px)', background: 'var(--muted-fg)' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--bg)', opacity: '1' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 100, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 163, top: 20, height: 112, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>rest · 16×16 · L 18 R 34</span>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: '120px 1.6fr 96px 1.2fr 1.2fr 160px', borderTop: '1px solid var(--surface3)' }}>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>element</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>what changes</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>time</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>curve</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>when</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>source</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>press</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>circle 16×16 → pill 21×16, held to its own edge: off — R 18 → 23, on — L 18 → 13</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>pointerdown on the toggler or on its settings row; keydown Space</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>hold</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the pill stays while the press lasts</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the finger or the key is still down</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>switch</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the trailing edge travels all 16, the leading edge goes to the end of the track and stays: the track squeezes the circle back into a circle. off → on: L = 2 + 16·p, R = min(R₀ + 16·p, 34), R₀ is the leading edge on release (23 after a full press); on → off is the mirror. p is progress along the curve; the spring overshoot hits the end of the track — the circle squeezes to ≈14.5×16 for a moment and returns</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>released over the toggler; keyup Space</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>color</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>off — track with no fill, 1px muted-fg stroke, muted-fg circle; on — fg track, bg circle; crossfade by opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>together with the switch</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>cancel</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>pill → circle in place, the value does not change</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the pointer left the toggler before release</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>from code</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the circle travels with no press stretch; at the end, the same bounce off the track’s edge</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>sync, a settings reset: there was no press</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>interrupt</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a new press starts from the current shape and position</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>pressed again mid-switch</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>hover</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>one step, up to strong-muted: off — the stroke and the circle, on — the track</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>as F1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>no stretch and no travel: the circle crossfades from the old edge to the new, and the color crossfades</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion, as F14</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Demo</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The loops run in a circle so the motion stays visible. In the product each motion is one pass on an event. The “Glitch: pause” pill does not stop these CSS loops — the same as the F11 and F14 loops.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Shape</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>border-radius: 999px — the same shape as the track, as on iOS: a circle at rest, a pill while stretched. One property, the width, with no jump between shapes. A press stretches the circle by a third. The squeeze on the spring overshoot, ≈14.5×16, is the only moment the circle is narrower than its height.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Implementation</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>{'The circle is two edges, L and R, from the left edge of the track: inset 2, travel 16. On a switch L = 2 + 16·p and R = min(R₀ + 16·p, 34); on → off is the mirror. p is a decaying spring, ζ 0.6, ω 16: p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), ω_d = ω·√(1−ζ²) = 12.8. In Flutter, SpringDescription(mass: 1, stiffness: 256, damping: 19.2). A short tap is released before the press ends: R₀ < 23, the pill is shorter, and the motion stays continuous.'}</span>
      </div>
    </div>
  </div>
);
