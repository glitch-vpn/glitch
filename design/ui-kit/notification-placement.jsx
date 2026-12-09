// F9 — notifications: where each kind stands on each surface, and how they stack.

UIKIT.cards.F9 = () => (
  <div style={{ width: 1368, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>toast</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--muted-fg)', position: 'relative' }} />
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 27, height: 32, borderRadius: 4, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 4 }} />
          <div style={{ position: 'absolute', left: 7, top: 22, height: 5, borderLeft: '1px dashed var(--accent-blue)' }} />
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>top 64 · inset 16 · width 328</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>stack folded</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--muted-fg)', position: 'relative' }} />
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 31, height: 32, borderRadius: 4, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 4, transform: 'scale(0.95)', opacity: '0.7' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 27, height: 32, borderRadius: 4, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 4 }} />
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>2 visible · the back one +8px, scale .95</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>stack open</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--muted-fg)', position: 'relative' }} />
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 27, height: 32, borderRadius: 4, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 4 }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 66, height: 32, borderRadius: 4, background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 4 }} />
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>hover · a column, gap 12</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>panel</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--muted-fg)', position: 'relative' }} />
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--bg)', boxShadow: 'inset 3px 0 0 0 var(--accent-blue)' }}>
            <div style={{ height: 20, background: 'var(--surface)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 30, height: 36, borderRadius: 4, background: 'var(--surface2)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 72, height: 36, borderRadius: 4, background: 'var(--surface2)' }} />
            <div style={{ position: 'absolute', left: 8, right: 8, top: 114, height: 36, borderRadius: 4, background: 'var(--surface2)' }} />
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>the whole popup, over the nav</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--muted-fg)', position: 'relative' }} />
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 8 }}>
            <div style={{ position: 'relative', width: 132, height: 152, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ position: 'absolute', top: 4, right: 4, width: 12, height: 12, borderRadius: 4, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              <div style={{ height: 72, background: 'repeating-linear-gradient(135deg,var(--surface2) 0 4px,var(--surface3) 4px 8px)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>centre · max 312 · × in the corner</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>bell</span>
        <div style={{ position: 'relative', width: 152, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ height: 20, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
            <span style={{ width: 28, height: 6, borderRadius: 999, background: 'var(--fg)', opacity: '0.6' }} />
            <div style={{ display: 'flex', gap: 4, alignItems: 'center' }}>
              <span style={{ width: 8, height: 8, borderRadius: 999, boxShadow: 'inset 0 0 0 1.5px var(--accent-yellow)', position: 'relative' }}>
                <span style={{ position: 'absolute', top: -1, right: -1, width: 4, height: 4, borderRadius: 4, background: 'var(--accent-pink)' }} />
              </span>
              <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
          </div>
          <div style={{ position: 'absolute', left: '50%', top: 40, width: 72, height: 72, marginLeft: -36, borderRadius: 999, background: 'var(--surface2)' }} />
          <div style={{ position: 'absolute', left: 8, right: 8, top: 150, height: 24, borderRadius: 4, background: 'var(--surface)' }} />
          <div style={{ position: 'absolute', left: 25, right: 25, bottom: 7, height: 24, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--border)' }} />
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>top bar on the right, before status</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0, width: 'min-content' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>outside the popup</span>
        <div style={{ position: 'relative', width: 260, height: 252, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
          <div style={{ height: 24, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, padding: '0 8px' }}>
            <span style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--surface3)' }} />
            <span style={{ position: 'relative', width: 16, height: 16, borderRadius: 4, background: 'var(--surface3)', boxShadow: '0 0 0 1px var(--accent-yellow)' }}>
              <span style={{ position: 'absolute', right: -5, bottom: -4, width: 10, height: 8, borderRadius: 4, background: 'var(--accent-pink)' }} />
            </span>
          </div>
          <div style={{ position: 'absolute', right: 8, top: 32, width: 152, height: 56, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>badge on the icon · the OS places the system one</span>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Toast</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>At the top, 16 below the top bar of 48 (top 64), inset 16. As the web app’s mobile toaster (top-center, inset 16).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Above the content, a sheet and the panel (z 25). Under a banner: while a banner is open, new toasts wait in a queue.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>At most 2 are visible (PUSH_VISIBLE_MOBILE). The new one is on top; the rest wait in a queue and come out as others close.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Stack</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Folded: the front toast whole, the one behind peeking 8px below, scale .95, its content hidden.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Hover on the stack opens it into a column with gap 12, and every timer pauses. When the pointer leaves, it folds, and the timers carry on.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Panel, banner, badge</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The panel covers the whole popup, navigation included: 360px has no room for two levels. In the web app this is a drawer on the right.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The banner is centred, like a dialog (F13): an overlay scrim with no blur, a 312 card with no shadow, an × icon-btn 32 in the top right corner.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>When the popup is closed, a push goes to a system notification, and the unread count sits in the badge on the icon.</span>
      </div>
    </div>
  </div>
);
