// F16. Written by tool/design/cards/apply.py from f16.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F16 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,240px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>клик · off → on → off</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>press и отмена</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>смена из кода · без нажатия</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · только opacity</span>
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
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · ×4</span>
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
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>покой · 16×16 · L 2 R 18</span>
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
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>press · пилюля 21×16 · L 2 R 23</span>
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
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>переключение · передний край упёрся · L 13 R 34</span>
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
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>отскок · ≈14.5×16 · L 19.5 R 34</span>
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
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>покой · 16×16 · L 18 R 34</span>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: '120px 1.6fr 96px 1.2fr 1.2fr 160px', borderTop: '1px solid var(--surface3)' }}>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>элемент</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>что меняется</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>время</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>кривая</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>когда</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>источник</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>нажатие</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>кружок 16×16 → пилюля 21×16, прижат к своему краю: off — R 18 → 23, on — L 18 → 13</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>pointerdown на тоглере или на его строке настройки; keydown Space</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>удержание</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>пилюля держится, пока длится нажатие</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>палец или кнопка ещё нажаты</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>переключение</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>задний край проходит все 16, передний — до конца трека и там встаёт: трек сжимает кружок обратно в круг. off → on: L = 2 + 16·p, R = min(R₀ + 16·p, 34), R₀ — передний край при отпускании (23 после полного нажатия); on → off — зеркально. p — прогресс по кривой; перелёт пружины упирается в край трека — кружок на миг сжимается до ≈14.5×16 и возвращается</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>пружина ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>отпустили над тоглером; keyup Space</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>цвет</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>off — трек без заливки, обводка 1px muted-fg, кружок muted-fg; on — трек fg, кружок bg; crossfade по opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>вместе с переключением</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>отмена</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>пилюля → кружок на месте, значение не меняется</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>пружина ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>указатель ушёл с тоглера до отпускания</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>из кода</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>кружок едет без растяжения нажатия; в конце — тот же отскок о край трека</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>≈370ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>пружина ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>синхронизация, сброс настроек: нажатия не было</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>прерывание</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое нажатие начинается с текущей формы и положения</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>нажали снова посреди переключения</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>hover</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>на шаг, до strong-muted: off — обводка и кружок, on — трек</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>как F1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>ни растяжения, ни движения: кружок crossfade со старого края на новый, цвет — crossfade</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion, как F14</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Демо</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Петли идут по кругу, чтобы движение было видно. В продукте каждое движение — один проход по событию. Пилюля «Glitch: пауза» эти CSS-петли не останавливает — так же, как петли F11 и F14.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Форма</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>border-radius: 999px — та же форма, что у трека, как в iOS: в покое кружок, в растяжении пилюля. Одно свойство — ширина, без скачка между формами. Нажатие растягивает кружок на треть. Сжатие на перелёте пружины, ≈14.5×16, — единственный миг, когда кружок уже своей высоты.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Реализация</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>{'Кружок — это два края, L и R от левого края трека: отступ 2, ход 16. При переключении L = 2 + 16·p и R = min(R₀ + 16·p, 34); on → off — зеркально. p — затухающая пружина, ζ 0.6, ω 16: p(t) = 1 − e^(−ζωt)·(cos ω_d·t + ζ/√(1−ζ²)·sin ω_d·t), ω_d = ω·√(1−ζ²) = 12.8. Во Flutter — SpringDescription(mass: 1, stiffness: 256, damping: 19.2). Короткий тап отпускают раньше, чем кончается нажатие: R₀ < 23, пилюля короче, движение всё равно непрерывно.'}</span>
      </div>
    </div>
  </div>
);
