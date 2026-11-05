// F11 — notifications: their motion, on the gl- and nt- keyframes in the page's <style>.

UIKIT.cards.F11 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,240px)', gap: '16px 24px' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>тост · вход, таймер, выход</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 12, right: 12, top: 16, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: '8px 12px', display: 'flex', flexDirection: 'column', gap: 4, overflow: 'hidden', animation: 'nt-d-toast 7s ease infinite' }}>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif" }}>Новый сервер в Турции</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Istanbul 1 уже в списке серверов.</span>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', background: 'var(--divider)', transformOrigin: '0 50%', animation: 'nt-d-prog 7s linear infinite' }} />
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>стек · раскрытие на hover</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 12, right: 12, top: 16, height: 48, borderRadius: 8, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, transformOrigin: '50% 100%', animation: 'nt-d-stack 4s ease infinite' }} />
          <div style={{ position: 'absolute', left: 12, right: 12, top: 16, height: 48, borderRadius: 8, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8 }} />
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>колокольчик</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ transform: 'scale(2)' }}>
              <div style={{ width: 32, height: 32, borderRadius: 999, background: 'transparent', outline: 'none', outlineOffset: 2, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="notifications" size="24" style={{ color: 'var(--fg)', transformOrigin: '50% 0%', animation: 'nt-bell 2.4s ease-in-out infinite' }} />
                <span style={{ position: 'absolute', top: 4, right: 4, width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)', boxShadow: '0 0 0 2px var(--surface)' }} />
              </div>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>точка · пульс</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', inset: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ transform: 'scale(3)' }}>
              <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative', flexShrink: '0' }}>
                <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 12, background: 'var(--accent-pink)', opacity: '0.5', animation: 'nt-pulse 0.9s ease-in-out infinite' }} />
                <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 8, background: 'var(--accent-pink)' }} />
              </span>
            </div>
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>панель · выезд справа</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--surface)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', animation: 'nt-d-panel 6s cubic-bezier(0.32,0.72,0,1) infinite', boxShadow: '-1px 0 0 var(--border)' }}>
            <div style={{ height: 24, background: 'var(--surface)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 74, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 116, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>карточка · скрытие ×</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 10, right: 10, top: 12, display: 'flex', flexDirection: 'column' }}>
            <div style={{ overflow: 'hidden', animation: 'nt-d-dismiss 4s ease-out infinite' }}>
              <div style={{ height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', marginBottom: 8 }} />
            </div>
            <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', marginBottom: 8 }} />
            <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)' }} />
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>баннер · появление</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--surface2)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', animation: 'nt-d-fade 5s ease-out infinite' }} />
          <div style={{ position: 'absolute', left: '50%', top: '50%', width: 140, height: 112, margin: '-56px 0 0 -70px', borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', animation: 'nt-d-banner 5s ease-out infinite' }}>
            <div style={{ height: 56, background: 'repeating-linear-gradient(135deg,var(--surface2) 0 5px,var(--surface3) 5px 10px)' }} />
          </div>
        </div>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>скелет · загрузка</span>
        <div style={{ position: 'relative', width: 240, height: 152, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden' }}>
          <div style={{ position: 'absolute', left: 10, right: 10, top: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', padding: 8, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ height: 7, width: '70%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
              <div style={{ height: 6, width: '35%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
            </div>
            <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', padding: 8, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ height: 7, width: '70%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
              <div style={{ height: 6, width: '35%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
            </div>
            <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', padding: 8, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <div style={{ height: 7, width: '70%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
              <div style={{ height: 6, width: '35%', borderRadius: 999, background: 'var(--surface3)', animation: 'nt-skel 2s cubic-bezier(0.4,0,0.6,1) infinite' }} />
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: '112px 1.5fr 96px 1.1fr 1fr 168px', borderTop: '1px solid var(--surface3)' }}>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>элемент</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>что меняется</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>время</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>кривая</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>когда</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase', paddingTop: 16 }}>источник</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>тост · вход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY −100% → 0, opacity 0 → 1</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>новый push</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб · sonner · расширение: TOAST_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>тост · таймер</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>полоска scaleX 1 → 0</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>5000ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>linear, пауза на hover</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>показ</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>тост · выход</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateY → −100%, opacity → 0, стек сдвигается</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>таймер, ×, драг</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб · sonner · расширение: TOAST_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>стек</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>задний: translateY 12 → 0, scale .95 → 1 (--notif-stack-gap 12, --notif-stack-scale .05)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>hover по стеку</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб · sonner · расширение: TOAST_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>колокольчик</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>rotate 14° → −12° … → 0, ось — верх</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>2.4s, по кругу</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>{'unread_count > 0'}</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>точка</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>кольцо scale 1 → 1.6, opacity .5 → .15</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>0.9s × 2</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-in-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>открыли панель</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>панель</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>translateX 100% → 0 и обратно</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.32,.72,0,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>колокольчик / ×, Esc</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб · vaul · расширение: PANEL_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>карточка · ×</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity → 0, высота → 0, соседи подтягиваются</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>×</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-yellow)' }}>новое</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>баннер</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>скрим opacity 0 → 1, карточка scale .96 → 1 + opacity</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>200ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>ease-out</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>открыли попап</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-yellow)' }}>новое · расширение: BANNER_MOTION_MS = 200</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>скелет</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>opacity 1 → .5</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>2s, по кругу</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>cubic-bezier(.4,0,.6,1)</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>загрузка</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>reduced motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>колокольчик и пульс выключены, сдвиги заменены на opacity 150ms</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>—</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>prefers-reduced-motion</span>
      <span style={{ padding: '8px 8px 8px 0', borderBottom: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>веб</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Демо</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Петли в демо идут по кругу, чтобы было видно движение. В продукте пульс — 2 раза, тост — один проход.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Новое относительно веб-апа</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Скрытие карточки и появление баннера в вебе без анимации — добавили, чтобы список не прыгал и модалка не возникала резко. Можно перенести и в веб.</span>
      </div>
    </div>
  </div>
);
