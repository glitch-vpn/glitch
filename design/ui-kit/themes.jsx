// S3 — one screen in the four themes: the extension popup's Home, connected. Each frame carries its theme; its
// caption stands outside it, in the view's theme, so it reads on the view's canvas.

// The bottom navigation's tabs; ui-kit/cards.jsx draws the same bar for F5.
function tabs(active) {
  return [['home', 'home', 'Главная'], ['servers', 'hard_drive', 'Серверы'], ['settings', 'settings', 'Настройки'], ['profile', 'account_circle', 'Профиль']].map(([k, icon, label]) => ({ icon, label, active: k === active, bg: k === active ? 'var(--accent-blue)' : 'transparent', ic: k === active ? 'var(--bg)' : 'var(--fg)' }));
}

const themeFrames = [['dark', 'Dark'], ['light-neutral', 'Light Neutral'], ['light-cyan', 'Light Cyan'], ['light-rose', 'Light Rose']].map(([theme, label]) => ({ theme, label }));

UIKIT.cards.S3 = () => (
  <div style={{ display: 'flex', gap: 24 }}>
    {themeFrames.map((f, index) => (
      <React.Fragment key={index}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <span style={{ font: '600 10.5px ui-monospace,Menlo,monospace', color: 'var(--muted-fg)' }}>{f.label}</span>
          <div data-theme={f.theme} style={{ width: 360, height: 600, position: 'relative', overflow: 'hidden', background: 'var(--bg)', color: 'var(--fg)', fontFamily: "'Tektur',sans-serif", borderRadius: 16, boxShadow: '0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
            <div style={{ height: 48, flexShrink: '0', background: 'var(--surface)', display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '0 16px' }}>
              <glitch-art art="logo" width="100" seed="3" />
              <div title="Защищено" style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-green)' }} />
              </div>
            </div>
            <div style={{ flex: '1', display: 'flex', flexDirection: 'column', alignItems: 'center', padding: '8px 16px 88px', gap: 12 }}>
              <div style={{ flex: '1', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 4 }}>
                <div style={{ width: 224, height: 224, padding: '0 20px', display: 'flex', flexDirection: 'column', alignItems: 'center', position: 'relative' }}>
                  <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center', pointerEvents: 'none' }}>
                    <glitch-art art="dog" width="168" color="--strong-muted" />
                  </div>
                  <div style={{ marginTop: 64.4, width: 168, height: 84, transform: 'translateY(10px) scale(1.2)', position: 'relative', isolation: 'isolate', display: 'flex', justifyContent: 'center', flexShrink: '0' }}>
                    <div style={{ position: 'absolute', inset: 0, zIndex: '-1', pointerEvents: 'none', filter: 'drop-shadow(1px 0 0 var(--accent-green)) drop-shadow(-1px 0 0 var(--accent-green)) drop-shadow(0 1px 0 var(--accent-green)) drop-shadow(0 -1px 0 var(--accent-green))' }}>
                      <div style={{ position: 'absolute', inset: 0, background: 'var(--brand-green)', WebkitMask: "url('assets/images/vr_headset_outline.svg') center / cover no-repeat", mask: "url('assets/images/vr_headset_outline.svg') center / cover no-repeat" }} />
                    </div>
                    <div style={{ position: 'absolute', left: 0, right: 0, top: 0, height: '90%', zIndex: '-1', pointerEvents: 'none', background: 'var(--accent-bg-green)', WebkitMask: "url('assets/images/vr_headset_inner.svg') center / cover no-repeat", mask: "url('assets/images/vr_headset_inner.svg') center / cover no-repeat" }} />
                    <span style={{ paddingTop: '10%', width: '100%', textAlign: 'center', textTransform: 'uppercase', font: "500 15.5px/24px 'JetBrains Mono',monospace", letterSpacing: '-0.02em', color: 'var(--strong-muted)' }}>отключить</span>
                  </div>
                </div>
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--accent-green)' }}>Подключено</span>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--strong-muted)' }}>Amsterdam, Netherlands</span>
              </div>
              <div style={{ alignSelf: 'stretch', borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', padding: '8px 4px 8px 12px', display: 'flex', alignItems: 'center', gap: 12, minHeight: 56 }}>
                <img src="assets/images/flags/nl.png" alt="" style={{ width: 24, height: 16, objectFit: 'cover', borderRadius: 4 }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif" }}>Нидерланды</span>
                  <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Amsterdam 2</span>
                </div>
                <div style={{ display: 'flex', alignItems: 'flex-end', gap: 2, height: 12, flexShrink: '0' }}>
                  <div style={{ width: 3, height: 3, borderRadius: 1, background: 'var(--accent-green)' }} />
                  <div style={{ width: 3, height: 6, borderRadius: 1, background: 'var(--accent-green)' }} />
                  <div style={{ width: 3, height: 9, borderRadius: 1, background: 'var(--accent-green)' }} />
                  <div style={{ width: 3, height: 12, borderRadius: 1, background: 'var(--accent-green)' }} />
                </div>
                <span style={{ width: 32, display: 'inline-flex', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                </span>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, display: 'flex', justifyContent: 'center', padding: '12px 16px 16px' }}>
              <div style={{ height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                {tabs('home').map((t, index) => (
                  <React.Fragment key={index}>
                    <div style={{ height: 40, minWidth: 40, borderRadius: 999, background: t.bg, display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center' }}>
                      <glitch-icon name={t.icon} size="24" style={{ color: t.ic }} />
                      {t.active && (
                        <React.Fragment>
                          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--bg)' }}>{t.label}</span>
                        </React.Fragment>
                      )}
                    </div>
                  </React.Fragment>
                ))}
              </div>
            </div>
          </div>
        </div>
      </React.Fragment>
    ))}
  </div>
);
