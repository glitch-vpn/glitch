// F17. Written by tool/design/cards/apply.py from f17.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F17 = () => (
  <div style={{ width: 1440, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,680px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>the next tab</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-a-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-a-w-servers 3.2s linear infinite' }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
              </div>
              <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40, animation: 'ct-n-a-ind 3.2s linear infinite' }}>
                <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8, animation: 'ct-n-a-copy 3.2s linear infinite' }}>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-a-w-home 3.2s linear infinite' }}>
                    <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1', animation: 'ct-n-a-l-home 3.2s linear infinite' }}>Home</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-a-w-servers 3.2s linear infinite' }}>
                    <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0', animation: 'ct-n-a-l-servers 3.2s linear infinite' }}>Servers</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>across a tab</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-b-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-b-w-settings 3.2s linear infinite' }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
              </div>
              <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40, animation: 'ct-n-b-ind 3.2s linear infinite' }}>
                <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8, animation: 'ct-n-b-copy 3.2s linear infinite' }}>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-b-w-home 3.2s linear infinite' }}>
                    <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1', animation: 'ct-n-b-l-home 3.2s linear infinite' }}>Home</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-b-w-settings 3.2s linear infinite' }}>
                    <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0', animation: 'ct-n-b-l-settings 3.2s linear infinite' }}>Settings</span>
                  </div>
                  <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                    <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>reduced motion · opacity only</span>
        <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
            <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031, animation: 'ct-n-c-w-home 3.2s linear infinite' }}>
                <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48, animation: 'ct-n-c-w-servers 3.2s linear infinite' }}>
                <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
              </div>
              <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
              </div>
            </div>
            <div style={{ position: 'absolute', left: -143.016, top: -20, width: 106.031, height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', opacity: '1', animation: 'ct-n-c-pill-home 3.2s linear infinite' }}>
              <div style={{ position: 'absolute', left: 0, top: 0, height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', transform: 'translate(-8px,-8px)' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: -84.586, top: -20, width: 109.172, height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', opacity: '0', animation: 'ct-n-c-pill-servers 3.2s linear infinite' }}>
              <div style={{ position: 'absolute', left: 0, top: 0, height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', transform: 'translate(-68px,-8px)' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 109.172 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · ×2 · Home → Settings</span>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,680px)', gap: '16px 24px' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 8, top: 8, width: 106.031, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -8, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Home</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 53.969, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 265.031, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>rest · pill A · L 8 R 114 · H 40</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 11.674, top: 8, width: 45.387, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -11.674, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0.215' }}>Home</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 61.316, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 151.091, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>circle on icon A · narrowest, +60ms · L 11.7 R 57.1 · H 40</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 11.982, top: 12, width: 179.014, height: 32 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -11.982, top: -12 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 106.031 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Home</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 61.932, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 418.96, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>flow · the drop is longest · +120ms · L 12 R 191 · H 32</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 98.791 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 57.249 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 182.005, top: 8.068, width: 41.132, height: 39.864 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -182.005, top: -8.068 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 98.791 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Home</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 57.249 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Settings</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 399.97, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 481.234, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>circle on icon B · narrowest, +315ms · L 182 R 223.1 · H 39.9</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
          <div style={{ position: 'relative', width: 680, height: 208, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
            <div style={{ position: 'absolute', left: 340, top: 96, width: 0, height: 0, transform: 'scale(2)', transformOrigin: '0 0' }}>
              <div style={{ position: 'absolute', left: 0, top: -28, transform: 'translateX(-50%)', width: 'max-content', height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48.219 }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Home</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Servers</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 121.845 }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Settings</span>
                </div>
                <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)', flexShrink: '0' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--fg)', opacity: '0' }}>Profile</span>
                </div>
                <div style={{ position: 'absolute', borderRadius: 999, background: 'var(--accent-blue-fg)', overflow: 'hidden', left: 127.84, top: 8, width: 129.602, height: 40 }}>
                  <div style={{ position: 'absolute', height: 56, display: 'flex', gap: 12, padding: 8, alignItems: 'center', width: 'max-content', left: -127.84, top: -8 }}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48.219 }}>
                      <glitch-icon name="home" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Home</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Servers</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 121.845 }}>
                      <glitch-icon name="settings" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '1' }}>Settings</span>
                    </div>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center', overflow: 'hidden', flexShrink: '0', width: 48 }}>
                      <glitch-icon name="account_circle" size="24" style={{ color: 'var(--bg)', flexShrink: '0' }} />
                      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap', flexShrink: '0', color: 'var(--bg)', opacity: '0' }}>Profile</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 277.616, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
            <div style={{ position: 'absolute', left: 535.82, top: 28, height: 136, borderLeft: '1px dashed var(--accent-blue)' }} />
          </div>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>pill B · spring overshoot · +545ms · L 127.8 R 257.4 · H 40</span>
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
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>label A</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity 1 → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>0–100ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a tap on tab B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>layout</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the widths of A and B change together: A from active down to 48, B from 48 up to active; while the drop flows, the layout holds — only label A’s slot is freed; the bar changes only by the difference of the labels</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300–600ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the drop has reached B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>pill → circle</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the indicator closes into a 40×40 circle on icon A, and label A’s slot empties</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>0–150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a tap on tab B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>leading edge</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>from the edge of circle A to the same edge of circle B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>60–300ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>60ms after the tap</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>trailing edge</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>from the edge of circle A to the edge of circle B; it lags by 60ms — that lag is the flow</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>120–360ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>120ms after the tap</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>neck</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the drop thins while it is stretched: H = 40 − 8·min(1, s/40), where s is the stretch past the circle (R − L − 40 during the flow); 40 at rest, 32 once the stretch reaches 40, centred</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>while the leading edge is ahead</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>circle → pill</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the indicator opens from circle B out to the edges of tab B and follows the tab as it grows and shifts: the edges are lerp(circle, pill, p) on the live layout; on the spring overshoot the indicator is briefly wider than the tab, and the label stays inside</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>300–≈670ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>spring ζ 0.6 · ω 16</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>after the flow</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>label B</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>320–470ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>while the pill opens</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>icon color</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>under the indicator the icon is bg, outside it the icon is fg, and the boundary sits exactly on the indicator; a drop under the middle tab inverts that icon as it passes</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>always</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>bar</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the width is the sum of the tabs, and the bar is centred: both of its edges move</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>always</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>interrupt</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a new tap retargets from the current L, R, H and layout</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a tap mid-animation</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>no flow and no neck: the old pill fades out, the new one fades in, the labels crossfade, and the widths jump</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>new</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Demo</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The loops run in a circle so the motion stays visible. The “Glitch: pause” pill does not stop these CSS loops.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Model</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>One indicator: two edges and a height. In the product the screen switches at the tap — the animation only shows where you went. The widths of A and B change together, so the bar does not breathe: it changes only by the difference of the labels. The drop flows toward a still target, and the layout settles as the pill opens.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Implementation</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Flutter: one AnimationController for the flow, SpringSimulation(SpringDescription(mass: 1, stiffness: 256, damping: 19.2)) for the opening, ClipRRect for the inverted icons. The extension does the same in CSS and JS.</span>
      </div>
    </div>
  </div>
);
