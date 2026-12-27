// F14. Written by tool/design/cards/apply.py from f14.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F14 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,240px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · open / close</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · swipe down</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>sheet · step change</span>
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
          <div style={{ position: 'absolute', inset: 0, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4 }}>
            <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 20, right: 0, top: 12, bottom: 12, borderRadius: '4px 0 0 4px', background: 'var(--bg)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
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
          <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, borderRadius: '4px 0 0 4px', background: 'var(--overlay)', animation: 'ct-d-drawer-scrim 4s cubic-bezier(0.32,0.72,0,1) infinite' }} />
          <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, display: 'flex' }}>
            <div style={{ flex: '1', minWidth: 0, background: 'var(--surface)', boxShadow: 'inset 1px 1px 0 0 var(--border),inset 0 -1px 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 4, animation: 'ct-d-drawer 4s cubic-bezier(0.32,0.72,0,1) infinite' }}>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>dialog over a drawer</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4 }}>
            <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            <div style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
          </div>
          <div style={{ position: 'absolute', left: 20, right: 0, top: 12, bottom: 12, borderRadius: '4px 0 0 4px', background: 'var(--bg)' }} />
          <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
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
          <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, borderRadius: '4px 0 0 4px', background: 'var(--overlay)' }} />
          <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, display: 'flex' }}>
            <div style={{ flex: '1', minWidth: 0, background: 'var(--surface)', boxShadow: 'inset 1px 1px 0 0 var(--border),inset 0 -1px 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 4 }}>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>dialog · open / close</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>scrim · opacity only</span>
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
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · opacity only</span>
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
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>element</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>what changes</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>time</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>curve</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>when</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>source</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY 100% → 0, scrim opacity 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the sheet opened</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F6</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY → 100%, scrim → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×, scrim, Esc</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · swipe</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>follows the finger 1:1; release past 30% or a fast flick → out, else back</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>back 200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>drag on the handle</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F6 + new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>sheet · step</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>content crossfades by opacity, height eases to the new content</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the stepper’s next step</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX 100% → 0, scrim 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the drawer opened</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>extension: PANEL_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX → 100%, scrim → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×, Esc, a click on the scrim</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>extension: PANEL_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>scrim opacity 0 → 1, card scale .96 → 1 + opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a destructive action; the same over a sheet or a drawer</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F11 banner · BANNER_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog · out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>scrim → 0, card opacity → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Cancel, the verb, Esc</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity only, no blur</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as the container</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as the container</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>any sheet, drawer, dialog</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>blur is costly on the CPU</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>any shift and any scale becomes opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F11</span>
    </div>
    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>drawer · proposal #1254</span>
    <div style={{ display: 'grid', gridTemplateColumns: '120px 1.6fr 96px 1.2fr 1.2fr 160px', borderTop: '1px solid var(--surface3)' }}>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>element</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>what changes</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>time</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>curve</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>when</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>source</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX 100% → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>90% at 245ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring, ω 16, no bounce</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the drawer opened; at rest within 1 px</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>stiffness 256, damping 32</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer · out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX → 100%, aimed 10% past the edge</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>180ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring, ω 22, no bounce</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×, Esc, a click on the scrim; over once it crosses the edge</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity on a spring of its own, not the panel’s</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>90% at 280, out 215ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>springs, ω 14 in, ω 18 out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>with the panel, and a little after it</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>page beside</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the panel’s share of its own shift</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as the panel</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as the panel</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Standard’s Home (K3)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>K3</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>turned midway</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the panel and the scrim go on from their place and speed</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as above</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>× before it rests; a drawer opened while one leaves takes over from it</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>from another</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the new one comes over the first, which stays until covered; the scrim and the page stand still</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as drawer · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>as drawer · in</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the bell or + over an open drawer</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity only; the page changes place at the press</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>F11</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Demo</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The loops run in a circle so the motion stays visible. In the product each motion is one pass on an event. The “Glitch: pause” pill does not stop these CSS loops — the same as the F11 loops.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>New</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A source of “new” is motion that is in neither F6 nor F11: the sheet leaving, the swipe, the step change, the dialog leaving.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Proposal #1254</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>For every F12 drawer, the tablet’s and the notification centre too; the sheet, the dialog, the menu and the shared curve of F16 and F17 stay. Rejected: today’s 200ms, 78% of the way in 50ms and still for 100ms on closing; the panel fading in 48 beside its place, its words over the page’s. Live: design/explorations/1254-drawer-motion.html.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Scrim</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A flat overlay; only opacity changes. There is no blur anywhere — not on the scrim, not on the containers.</span>
      </div>
    </div>
  </div>
);
