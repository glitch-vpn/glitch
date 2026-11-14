// F17. Written by tool/design/cards/apply.py from f17.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F17 = () => (
  <div style={{ width: 1440, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,680px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>соседняя вкладка</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-a-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-a-w-servers 3.2s linear infinite' }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
              </div>
              <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40, animation: 'ct-n-a-ind 3.2s linear infinite' }}>
                <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8, animation: 'ct-n-a-copy 3.2s linear infinite' }}>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-a-w-home 3.2s linear infinite' }}>
                    <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1', animation: 'ct-n-a-l-home 3.2s linear infinite' }}>Главная</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-a-w-servers 3.2s linear infinite' }}>
                    <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0', animation: 'ct-n-a-l-servers 3.2s linear infinite' }}>Серверы</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>через вкладку</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-b-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-b-w-settings 3.2s linear infinite' }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
              </div>
              <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40, animation: 'ct-n-b-ind 3.2s linear infinite' }}>
                <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8, animation: 'ct-n-b-copy 3.2s linear infinite' }}>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-b-w-home 3.2s linear infinite' }}>
                    <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1', animation: 'ct-n-b-l-home 3.2s linear infinite' }}>Главная</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-b-w-settings 3.2s linear infinite' }}>
                    <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0', animation: 'ct-n-b-l-settings 3.2s linear infinite' }}>Настройки</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · только opacity</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-c-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-c-w-servers 3.2s linear infinite' }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
              </div>
            </div>
            <div style={{ position: 'absolute', left: -143.016, top: -20, width: 106.031, height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', opacity: '1', animation: 'ct-n-c-pill-home 3.2s linear infinite' }}>
              <div style={{ position: 'absolute', left: 0, top: 0, height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', transform: 'translate(-8px,-8px)' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: -84.586, top: -20, width: 109.172, height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', opacity: '0', animation: 'ct-n-c-pill-servers 3.2s linear infinite' }}>
              <div style={{ position: 'absolute', left: 0, top: 0, height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', transform: 'translate(-68px,-8px)' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 109.172 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · ×2 · Главная → Настройки</span>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,680px)', gap: '16px 24px' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Главная</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 53.969, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 265.031, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>покой · пилюля A · L 8 R 114 · H 40</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 11.674, top: 8, width: 45.387, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -11.674, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0.215' }}>Главная</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 61.316, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 151.091, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>круг на иконке A · самый узкий, +60ms · L 11.7 R 57.1 · H 40</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 11.982, top: 12, width: 179.014, height: 32 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -11.982, top: -12 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Главная</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 61.932, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 418.96, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>перетекание · капля длиннее всего · +120ms · L 12 R 191 · H 32</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 98.791 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 57.249 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 182.005, top: 8.068, width: 41.132, height: 39.864 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -182.005, top: -8.068 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 98.791 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Главная</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 57.249 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Настройки</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 399.97, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 481.234, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>круг на иконке B · самый узкий, +315ms · L 182 R 223.1 · H 39.9</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48.219 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Главная</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Серверы</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 121.845 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Настройки</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Профиль</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 127.84, top: 8, width: 129.602, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -127.84, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48.219 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Главная</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Серверы</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 121.845 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Настройки</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Профиль</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 277.616, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 535.82, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>пилюля B · перелёт пружины · +545ms · L 127.8 R 257.4 · H 40</span>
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
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>подпись A</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity 1 → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>0–100ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>тап по вкладке B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>раскладка</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>ширины A и B меняются одновременно: A от активной до 48, B от 48 до активной; пока капля течёт, раскладка стоит — освобождается только слот подписи A; панель меняется только на разницу подписей</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300–600ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>капля дошла до B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>пилюля → круг</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>индикатор смыкается в круг 40×40 на иконке A, слот подписи A пустеет</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>0–150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>тап по вкладке B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>передний край</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>от края круга A до того же края круга B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>60–300ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>через 60ms после тапа</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>задний край</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>от края круга A до края круга B; отстаёт на 60ms — это и даёт перетекание</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>120–360ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>через 120ms после тапа</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>перешеек</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>капля тонеет, пока растянута: H = 40 − 8·min(1, s/40), s — растяжение сверх круга (R − L − 40 на перетекании); 40 в покое, 32 при растяжении от 40, по центру</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>пока передний край впереди</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>круг → пилюля</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>индикатор раскрывается из круга B к краям вкладки B и следит за ней, пока она растёт и сдвигается: края = lerp(круг, пилюля, p) на живой раскладке; на перелёте пружины индикатор на миг шире вкладки, подпись остаётся внутри</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300–≈670ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>пружина ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>после перетекания</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>подпись B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>320–470ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>пока раскрывается пилюля</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>цвет иконки</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>под индикатором иконка bg, вне его fg, граница точно по индикатору; капля под средней вкладкой инвертирует её иконку на ходу</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>всегда</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>панель</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>ширина — сумма вкладок, панель по центру: двигаются оба её края</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>всегда</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>прерывание</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новый тап перенацеливает от текущих L / R / H и раскладки</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>тап посреди анимации</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>без перетекания и перешейка: старая пилюля гаснет, новая проявляется, подписи crossfade, ширины прыгают</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новое</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Демо</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Петли идут по кругу, чтобы движение было видно. Пилюля «Glitch: пауза» эти CSS-петли не останавливает.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Модель</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Один индикатор: два края и высота. В продукте экран переключается в момент тапа — анимация лишь показывает, куда вы перешли. Ширины A и B меняются одновременно, поэтому панель не «дышит»: она меняется только на разницу подписей. Капля течёт к неподвижной цели, а раскладка садится вместе с раскрытием.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Реализация</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Flutter: один AnimationController на перетекание, SpringSimulation(SpringDescription(mass: 1, stiffness: 256, damping: 19.2)) на раскрытие, ClipRRect для инвертированных иконок. Расширение — то же в CSS/JS.</span>
      </div>
    </div>
  </div>
);
