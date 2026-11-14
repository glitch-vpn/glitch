// F14. Written by tool/design/cards/apply.py from f14.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F14 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,240px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · открытие / закрытие</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 16, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <div style={{ width: 40, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
          </div>
          <div style={{ position: 'absolute', left: 96, top: 28, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 84, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
            <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 88, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 8, right: 8, top: 108, height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'ct-d-sheet-scrim 4s linear infinite' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 96, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 12px 8px', display: 'flex', flexDirection: 'column', gap: 8, animation: 'ct-d-sheet 4s linear infinite' }}>
            <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
            <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
              <glitch-icon name="timer_off" size="12" style={{ color: 'var(--warning-mark)' }} />
              <div style={{ width: 72, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 16, height: 16, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ width: '100%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ width: '72%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ flex: '1' }} />
            <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
              <div style={{ width: 60, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · свайп вниз</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 16, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <div style={{ width: 40, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
          </div>
          <div style={{ position: 'absolute', left: 96, top: 28, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 84, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
            <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 88, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 8, right: 8, top: 108, height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'ct-d-swipe-scrim 6s linear infinite' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 100, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 12px 8px', display: 'flex', flexDirection: 'column', gap: 8, animation: 'ct-d-swipe 6s linear infinite' }}>
            <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
            <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
              <glitch-icon name="timer_off" size="12" style={{ color: 'var(--warning-mark)' }} />
              <div style={{ width: 72, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 16, height: 16, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ width: '100%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ width: '72%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ flex: '1' }} />
            <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
              <div style={{ width: 60, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
            </div>
            <div style={{ position: 'absolute', left: '50%', top: -4, width: 16, height: 16, marginLeft: -8, borderRadius: 999, background: 'var(--fg)', opacity: '0', animation: 'ct-d-finger 6s linear infinite' }} />
          </div>
          <div style={{ position: 'absolute', left: 0, right: 0, top: 80, borderTop: '1px dashed var(--accent-blue)' }} />
          <div style={{ position: 'absolute', right: 4, top: 50, height: 30, borderLeft: '1px dashed var(--accent-blue)' }} />
          <span style={{ position: 'absolute', right: 8, top: 52, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>30%</span>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · смена шага</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 16, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <div style={{ width: 40, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
          </div>
          <div style={{ position: 'absolute', left: 96, top: 28, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 84, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
            <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 88, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 8, right: 8, top: 108, height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 80, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 12px 8px', display: 'flex', flexDirection: 'column', gap: 4, animation: 'ct-d-step-h 4s linear infinite' }}>
            <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
            <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
              <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--fg)' }} />
              <div style={{ width: 64, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 16, height: 16, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <div style={{ display: 'flex', gap: 4, flexShrink: '0' }}>
              <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
              <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)', position: 'relative' }}>
                <div style={{ position: 'absolute', inset: 0, borderRadius: 999, background: 'var(--accent-blue)', animation: 'ct-d-step-b 4s linear infinite' }} />
              </div>
            </div>
            <div style={{ position: 'relative', flex: '1', minHeight: 0 }}>
              <div style={{ position: 'absolute', left: 0, right: 0, top: 0, bottom: 0, display: 'flex', flexDirection: 'column', gap: 4, animation: 'ct-d-step-a 4s linear infinite' }}>
                <div style={{ width: '80%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ flex: '1' }} />
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 40, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, top: 0, bottom: 0, display: 'flex', flexDirection: 'column', gap: 4, opacity: '0', animation: 'ct-d-step-b 4s linear infinite' }}>
                <div style={{ height: 32, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ width: '60%', height: 3, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                  <div style={{ width: '80%', height: 3, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                </div>
                <div style={{ width: '50%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ flex: '1' }} />
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 40, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>drawer · 200 / 200ms</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 12, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)' }} />
          <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4 }}>
            <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
            <div style={{ width: 16, height: 3, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
            <div style={{ width: 28, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 44, top: 28, width: 44, height: 44, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 34, top: 84, display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'center', width: 64 }}>
            <div style={{ width: 44, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 60, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 128, top: 40, width: 92, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: '80%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: '60%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, background: 'var(--overlay)', animation: 'ct-d-drawer-scrim 4s cubic-bezier(0.32,0.72,0,1) infinite' }} />
          <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, display: 'flex' }}>
            <div style={{ flex: '1', minWidth: 0, background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 4, animation: 'ct-d-drawer 4s cubic-bezier(0.32,0.72,0,1) infinite' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                <div style={{ width: 56, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                <div style={{ flex: '1' }} />
                <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
              <div style={{ height: 40, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              <div style={{ width: '70%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                <div style={{ width: 32, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>диалог поверх drawer</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 12, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)' }} />
          <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4 }}>
            <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
            <div style={{ width: 16, height: 3, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
            <div style={{ width: 28, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 44, top: 28, width: 44, height: 44, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 34, top: 84, display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'center', width: 64 }}>
            <div style={{ width: 44, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 60, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 128, top: 40, width: 92, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: '80%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: '60%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, background: 'var(--overlay)' }} />
          <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, display: 'flex' }}>
            <div style={{ flex: '1', minWidth: 0, background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                <div style={{ width: 56, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                <div style={{ flex: '1' }} />
                <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
              <div style={{ height: 40, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              <div style={{ width: '70%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                <div style={{ width: 32, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              </div>
            </div>
          </div>
          <div style={{ position: 'absolute', left: 0, right: 0, top: 12, bottom: 0, background: 'var(--overlay)', animation: 'ct-d-dialog-scrim 4s linear infinite' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 12, bottom: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ width: 136, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8, animation: 'ct-d-dialog 4s linear infinite' }}>
              <div style={{ width: 16, height: 16, borderRadius: 4, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="playlist_remove" size="12" style={{ color: 'var(--accent-pink)' }} />
              </div>
              <div style={{ width: '60%', height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ width: '100%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 20, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 20, height: 3, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>диалог · открытие / закрытие</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 16, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <div style={{ width: 40, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
          </div>
          <div style={{ position: 'absolute', left: 96, top: 28, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 84, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
            <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 88, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 8, right: 8, top: 108, height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'ct-d-dialog-scrim 4s linear infinite' }} />
          <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ width: 152, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8, animation: 'ct-d-dialog 4s linear infinite' }}>
              <div style={{ width: 16, height: 16, borderRadius: 4, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="logout" size="12" style={{ color: 'var(--accent-pink)' }} />
              </div>
              <div style={{ width: '60%', height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ width: '100%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 20, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 20, height: 3, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>скрим · только opacity</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 16, top: 24, display: 'flex', gap: 24, alignItems: 'center' }}>
            <glitch-icon name="public" size="32" style={{ color: 'var(--accent-blue-fg)' }} />
            <glitch-icon name="bolt" size="32" style={{ color: 'var(--warning-mark)' }} />
            <glitch-icon name="favorite" size="32" style={{ color: 'var(--accent-pink)' }} />
            <glitch-icon name="check_circle" size="32" style={{ color: 'var(--accent-green-fg)' }} />
          </div>
          <div style={{ position: 'absolute', left: 16, right: 16, top: 80, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Amsterdam, Netherlands</span>
            <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
            <div style={{ width: '50%', height: 5, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'ct-d-scrim 3s linear infinite' }} />
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · только opacity</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ height: 16, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <div style={{ width: 40, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
          </div>
          <div style={{ position: 'absolute', left: 96, top: 28, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, top: 84, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
            <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 88, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 8, right: 8, top: 108, height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'ct-d-reduced 4s linear infinite' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 96, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 12px 8px', display: 'flex', flexDirection: 'column', gap: 8, animation: 'ct-d-reduced 4s linear infinite' }}>
            <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
            <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
              <glitch-icon name="timer_off" size="12" style={{ color: 'var(--warning-mark)' }} />
              <div style={{ width: 72, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 16, height: 16, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ width: '100%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ width: '72%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ flex: '1' }} />
            <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
              <div style={{ width: 60, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
            </div>
          </div>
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
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · вход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY 100% → 0, скрим opacity 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>открыли шторку</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F6</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · выход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY → 100%, скрим → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×, скрим, Esc</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · свайп</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>идёт за пальцем 1:1; отпустили дальше 30% или быстрый флик → выход, иначе назад</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>назад 200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>драг за ручку</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F6 + новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · шаг</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>контент — crossfade по opacity, высота плавно к новому контенту</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>следующий шаг степпера</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · вход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX 100% → 0, скрим 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>открыли drawer</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>расширение: PANEL_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · выход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX → 100%, скрим → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×, Esc, клик по скриму</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>расширение: PANEL_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>диалог · вход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>скрим opacity 0 → 1, карточка scale .96 → 1 + opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>деструктивное действие; поверх sheet или drawer — так же</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F11 баннер · BANNER_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>диалог · выход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>скрим → 0, карточка opacity → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>«Отмена», глагол, Esc</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>скрим</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>только opacity, без blur</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>как контейнер</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>как контейнер</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>любой sheet, drawer, диалог</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>blur дорогой по CPU</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>любой сдвиг и scale становится opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F11</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Демо</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Петли идут по кругу, чтобы движение было видно. В продукте каждое движение — один проход по событию. Пилюля «Glitch: пауза» эти CSS-петли не останавливает — так же, как петли F11.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Новое</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Источник «новое» — движения, которых нет ни в F6, ни в F11: выход шторки, свайп, смена шага, выход диалога.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Скрим</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Плоский overlay, меняется только opacity. Blur нет нигде — ни в скриме, ни в контейнерах.</span>
      </div>
    </div>
  </div>
);
