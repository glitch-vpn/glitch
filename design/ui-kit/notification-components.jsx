// F8 — notifications: the push toast, the toast and the banner in their states, and their rules.

UIKIT.cards.F8 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,328px)', gap: '16px 24px', alignItems: 'start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push toast · calm</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>30% off the yearly plan</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Until Sunday. The discount applies at checkout.</span>
            <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>View plans</div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '60%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title + body + cta · timer running</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push toast · hover</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>New server in Turkey</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Istanbul 1 is already in the server list.</span>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '45%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>timer and bar paused</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push toast · title only</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>Payment went through</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '20%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>body and cta are nullable; those blocks are not rendered</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox card · unread</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Free trial is ending</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative', flexShrink: '0' }}>
                    <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 12, background: 'var(--accent-pink)', opacity: '0.5', animation: 'nt-pulse 0.9s ease-in-out infinite' }} />
                    <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 8, background: 'var(--accent-pink)' }} />
                  </span>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>2 days left. Subscribe so you do not lose premium.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>2 h ago</span>
              <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>Renew</div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface2 + border ring · accent-pink dot, pulse</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox card · unread, no cta</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>New server in Turkey</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative', flexShrink: '0' }}>
                    <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 12, background: 'var(--accent-pink)', opacity: '0.5' }} />
                    <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 8, background: 'var(--accent-pink)' }} />
                  </span>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Istanbul 1 is already in the server list.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>5 h ago</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>dot calm — after the pulse</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox card · read</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Payment went through</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16 }} />
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>12.10.2026</span>
            </div>
          </div>
          <div style={{ borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Extension update</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16 }} />
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Light themes and a site allow list were added.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>3 days ago</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface + surface3 · the dot slot stays empty, no shift</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>bell in the top bar</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 48, borderRadius: 8, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, padding: '0 12px' }}>
                <div style={{ width: 32, height: 32, borderRadius: 999, background: 'transparent', outline: 'none', outlineOffset: 2, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="notifications" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-green)' }} />
                </div>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>no new</span>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 48, borderRadius: 8, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, padding: '0 12px' }}>
                <div style={{ width: 32, height: 32, borderRadius: 999, background: 'transparent', outline: 'none', outlineOffset: 2, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="notifications" size="24" style={{ color: 'var(--fg)', transformOrigin: '50% 0%', animation: 'nt-bell 2.4s ease-in-out infinite' }} />
                  <span style={{ position: 'absolute', top: 4, right: 4, width: 8, height: 8, borderRadius: 999, background: 'var(--accent-pink)', boxShadow: '0 0 0 2px var(--surface)' }} />
                </div>
                <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-green)' }} />
                </div>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>new ones</span>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 48, borderRadius: 8, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, padding: '0 12px' }}>
                <div style={{ width: 32, height: 32, borderRadius: 999, background: 'var(--surface2)', outline: 'none', outlineOffset: 2, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="notifications" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-green)' }} />
                </div>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>hover</span>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 48, borderRadius: 8, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end', gap: 8, padding: '0 12px' }}>
                <div style={{ width: 32, height: 32, borderRadius: 999, background: 'transparent', outline: '2px solid var(--focus)', outlineOffset: 2, position: 'relative', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="notifications" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <span style={{ width: 8, height: 8, borderRadius: 999, background: 'var(--accent-green)' }} />
                </div>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>focus</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>32×32 round, icon 24 · 8 accent-pink dot · before the status dot</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>badge on the extension icon</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', gap: 24, alignItems: 'center' }}>
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
              <div style={{ position: 'relative', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "500 14px 'Fira Mono',monospace", letterSpacing: '-0.05em' }}>
                G
                <span style={{ position: 'absolute', right: -4, bottom: -4, minWidth: 16, height: 16, padding: '0 4px', borderRadius: 999, background: 'var(--accent-pink)', color: 'var(--bg)', font: "500 10px/12px 'Fira Sans',sans-serif", letterSpacing: '0', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>2</span>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unread 2</span>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
              <div style={{ position: 'relative', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "500 14px 'Fira Mono',monospace", letterSpacing: '-0.05em' }}>
                G
                <span style={{ position: 'absolute', right: -4, bottom: -4, minWidth: 16, height: 16, padding: '0 4px', borderRadius: 999, background: 'var(--accent-pink)', color: 'var(--bg)', font: "500 10px/12px 'Fira Sans',sans-serif", letterSpacing: '0', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>9+</span>
              </div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unread 9+</span>
            </div>
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
              <div style={{ position: 'relative', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "500 14px 'Fira Mono',monospace", letterSpacing: '-0.05em' }}>G</div>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>0 — empty</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>{'chrome.action.setBadgeText · bg accent-pink · >9 → 9+'}</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>system notification</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', gap: 12 }}>
            <div style={{ width: 32, height: 32, borderRadius: 8, background: 'var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "500 14px 'Fira Mono',monospace", flexShrink: '0' }}>G</div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0, flex: '1' }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Glitch</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif" }}>30% off the yearly plan</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Until Sunday. The discount applies at checkout.</span>
              <div style={{ marginTop: 4 }}>
                <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>View plans</div>
              </div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>the OS renders it · title, message, iconUrl, buttons[0] = cta_label</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner · with an image</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: '16px 8px', display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'center' }}>
          <div role="dialog" style={{ position: 'relative', width: 312, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div title="Close" style={{ position: 'absolute', top: 8, right: 8, zIndex: '1', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <div style={{ aspectRatio: '16/9', background: 'repeating-linear-gradient(135deg,var(--surface2) 0 8px,var(--surface3) 8px 16px)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>image_url · 16:9</div>
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif" }}>Glitch is on Android TV</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Connect the TV with a code from the app — one subscription.</span>
              <div style={{ height: 40, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', justifyContent: 'center', alignItems: 'center', margin: '4px 4px 0', font: "500 14px/20px 'Tektur',sans-serif" }}>How to connect</div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>modal 312 · radius 16 · no shadow · × icon-btn 32 · image_url 16:9</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner · no image</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: '16px 8px', display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'center' }}>
          <div role="dialog" style={{ position: 'relative', width: 312, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div title="Close" style={{ position: 'absolute', top: 8, right: 8, zIndex: '1', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", paddingRight: 24 }}>Maintenance on 16 October</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>From 03:00 to 04:00 MSK, servers in Germany may reconnect.</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>no cta — ×, Esc or the scrim closes it · the title stays clear of ×</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>what the api sends where</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 0 }}>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: 'none' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>inbox</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>bell + panel</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>push</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a toast in the popup / a system one if the popup is closed</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>banner</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>a modal when the popup opens</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>telegram</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>not shown — the bot sends it</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>in-app overlay/message</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>unused in the web app — skipped</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Notification.presentations[] — one notification can be in several at once</span>
      </div>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>app toast · phone 358, from 48, text up to 6 lines, the action under it · desktop and TV — a line of 40, from 328 by content, then wrap up to 6 lines</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <Toast title="Rule removed" action="Undo" tone="success" width={358} />
        <Toast title="Profile imported" tone="success" progress={40} width={358} />
        <Toast title="Applies on next connection" action="Reconnect" width={358} />
        <Toast title="Subscription not updated" progress={40} width={358} />
        <Toast title="Could not connect" action="Retry" tone="error" width={358} />
        <Toast title="Network error" tone="error" progress={40} width={358} />
        <Toast title="No single engine carries vless, hysteria2, tuic and awg together. This build ships Xray-Core and Mihomo" tone="error" progress={80} width={358} />
        <Toast title="Applies on next connection. Groups that route to a server you removed block their traffic until you pick another server for them" action="Reconnect" progress={70} width={358} />
        <Toast title="Your provider's routing profile could not be applied: three of its rules name geo files this build does not have, two name processes that do not exist on Android, and one names a server that is no longer in the subscription. The rest of the profile is in force" tone="error" progress={50} width={358} />
        <ToastStack width={358} toasts={[{ title: 'Rule removed', action: 'Undo', tone: 'success', progress: 30 }, { title: 'Applies on next connection', action: 'Reconnect' }, { title: 'Could not connect', tone: 'error' }]} />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>phone: long text wraps · 6 lines is the limit, the sixth ends in “…” (186 with an action, 146 without) · a stack of three: two behind, 8 under the front edge</span>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexWrap: 'wrap', gap: '16px 24px', alignItems: 'flex-start' }}>
        <Toast title="Applies on next connection" action="Reconnect" />
        <Toast title="Rule removed" action="Undo" tone="success" progress={30} />
        <Toast title="Applies on next connection" action="Reconnect" remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>success accent-green · attention accent-yellow · error danger · 5s with an action, 3s without, on desktop and TV +2s a line · TV (third): the action is focused, no × and no timer</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>approved 2026-12-01 B-0608 · desktop and TV: the text in full, wrap up to 6 lines</span>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'flex-start' }}>
        <Toast title="Applies on next connection" action="Reconnect" />
        <Toast title="The system key store did not answer, so the encrypted database stayed locked." tone="error" progress={40} />
        <Toast title="Applies on next connection" action="Reconnect" remote />
        <Toast title="The local database could not be written, so the change was not saved." tone="error" progress={40} remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>by content from 328 to 512 on desktop and 420 on TV, then wrap · a line of 40, each next +20 · the action and × on the right, centred on the text · TV with no action: no ×, with a timer · 3s / 5s and +2s a line (the phone adds none) · frames US3–US7, TV109–TV113</span>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>app inbox card · the full centre column: phone 358, drawer 504 (K30)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Example VPN" unread time="2 h ago" width={358} body={['Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ', { link: 'example.net/status', live: true }, '. Partner offer: ', { link: 'vpn-deals.example/glitch', live: false }]} />
        <InboxCard title="SecureNet VPN" time="3 days ago" width={358} body="New servers in Istanbul and Warsaw are in the list." />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unread · read · a live link is accent-blue and underlined, any other is text · no cta</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>approved 2026-12-04 B-0651 · an app notification with a kind icon and an action; the card on TV (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Example VPN" icon="avg_time" iconColor="var(--danger-fg)" unread time="2 h ago" width={358} body="This subscription ends in 3 days, on 4 December" action="Renew" />
        <InboxCard title="New version" icon="download" iconColor="var(--strong-muted)" remote focus time="Yesterday" width={358} body="Glitch 1.4.0 is available" action="Update" />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>icon 16 before the title, gap 8, in the fact’s tone — app notifications only, a provider announcement never has one · TV: no ×, the focus ring on the card’s edge</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>approved 2026-12-04 B-0651 · a security fix: a warning fill, Update is an ordinary button; a server refusal: the code and the answer below (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Security update" icon="shield_lock" iconColor="var(--warning-mark)" tone="warning" time="Today" width={358} body="Glitch 1.4.1 fixes a security issue" action="Update" />
        <InboxCard title="VPN Cloud" icon="block" iconColor="var(--danger-fg)" unread time="5 min ago" width={358} body="Couldn't update the subscription" detail={<span style={{ display: 'flex', flexDirection: 'column', gap: 4 }}><span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>HTTP 403</span><span>Access denied. This subscription key was revoked by the administrator.</span></span>} />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>tone warning — accent-bg-yellow and a warning-mark ring, read or not; the action is F1 secondary compact, as for every item: the fill marks it · detail is body-s muted-fg under the text, above the line</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>approved 2026-12-04 B-0651 · an app push toast: an item arrived while the app is on screen (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <PushToast title="SecureNet VPN" body="Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status." width={358} />
        <PushToast title="Security update" icon="shield_lock" iconColor="var(--warning-mark)" body="Glitch 1.4.1 fixes a security issue" action="Update" progress={30} width={358} />
      </div>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexWrap: 'wrap', gap: '16px 24px', alignItems: 'flex-start' }}>
        <PushToast title="Example VPN" icon="avg_time" iconColor="var(--danger-fg)" body="This subscription ends in a day, on 4 December" action="Renew" />
        <PushToast title="SecureNet VPN" body="Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status." remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>a warning-mark edge · a kind icon, as in the centre · text up to 2 lines, links as text · the item’s action under the text · phone 358, desktop by the text from 328 to 400, TV with no × and no action · 5s, on desktop and TV +2s a line</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>proposal B-0651 · plain provider markup and the link’s full address (K48)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'end' }}>
        <InboxCard title="SecureNet VPN" unread time="12 min ago" width={358} body={['Servers in Frankfurt restart ', { text: 'tonight', italic: true }, ' from 02:00 to 03:00 UTC. ', { text: 'Connections drop for a few minutes.', bold: true }, ' Follow the ', { text: 'status page', href: 'https://status.securenet.example/frankfurt' }, ' for updates.']} />
        <div style={{ paddingTop: 72 }}>
          <InboxCard title="SecureNet VPN" time="12 min ago" width={358} body={['Servers in Frankfurt restart ', { text: 'tonight', italic: true }, ' from 02:00 to 03:00 UTC. ', { text: 'Connections drop for a few minutes.', bold: true }, ' Follow the ', { text: 'status page', href: 'https://status.securenet.example/frankfurt', state: 'pressed', peek: true }, ' for updates.']} peek={{ host: 'status.securenet.example', address: 'https://status.securenet.example/frankfurt' }} />
        </div>
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>bold — 500 in fg · italic — Fira Sans Italic · a link is only https and http, another scheme stays its text · a long press: a surface3 fill on the link, the bubble a scope box (bg, a border ring, radius 12): host in row-title fg, address in code-s, neither cut · on desktop and TV the bubble sits under the link</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Push toast</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Fill surface, a 1px accent-yellow ring, 8px accent-yellow on the left, radius 8, an overlay-inv shadow. As PushCard in the web app.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Title — label 14/20, body — body-s strong-muted, cta — F1 secondary compact (32, label-s). A 12 close mark in muted-fg, in a 24 zone.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A 2px divider timer bar along the bottom, shrinking over 5s.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Approved 2026-12-04, B-0651: in the app a push toast raises a centre item that arrived while the app is on screen, in place of a system notification. A warning-mark edge (accent-yellow is under 3:1 on surface in the light themes); a kind icon 16 before the title, as on the card; text up to 2 lines; the item’s action is F1 secondary compact, and so is a security fix. A press opens the centre. Phone 358, desktop by the text from 328 to 400 under the bell, TV with no × and no action (K46).</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>App toast</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Three kinds, by the colour of the ring and the 8 bar on the left, and no others: success — accent-green, needs attention — accent-yellow, error — danger.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>With no action it hides after 3s, with an action after 5s; on desktop and TV another 2s for each line after the first, on the phone 3s and 5s however many lines. The timer bar runs for that time. A copy shows no toast — F1 “copied”.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The time counts only while the window is in front: a toast raised while the window is behind another one, minimised or in the tray waits, its timer still, until the person comes back (q175, 2026-12-10).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Desktop — no toast lies on the window's header: it stands 16 under it, even where that covers a screen's tabs. A click on the toast is the toast's, a click beside its card is not; what it covers comes back with its × or its time (B-0717, 2026-12-14).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Phone — the column width, 358; padding 12 8 12 12. The label 14/20 title wraps in full, and on the first line at the right a × — a dense ghost icon-btn 24 with a 12 icon in muted-fg. The action — F1 secondary compact (“Undo”, “Reconnect”) — sits under the text, gap 8, on the left: the action outranks closing. The minimum is 48 — a one-line toast with no action stays 48.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The limit is 6 lines of text: 146 with no action, 186 with one, under a quarter of the phone’s height (791 dp — 23.5%). Longer, and the sixth line ends in “…”. The message budget is 200 characters: Tektur 500 14 in a line of 297 — Latin 7.08 px a character, Cyrillic 6.68; with word wrap, 200 Latin characters (220 Cyrillic) take 6 lines. Chinese is about 14 px a character, 126 characters in 6 lines.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A stack on the phone holds up to three: the new one in front at its own height, the two older ones behind it at the front one’s height, with no content, peeking 8 and 16 under its bottom edge, scale .95 and .9. The stack hangs from the front one’s bottom edge, whatever its height; when the front one leaves, the next takes its own height over 200ms.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Desktop — the title, the action on the right, × after it; gap 8; the toast sizes to its content from 328 to 512, then the title wraps on words up to 6 lines, as on the phone, and is never cut to “…” on one line. One line is 40, padding 0 8 0 12, the title 8 off the ring above and below, each further line +20 (58, 78); the action and × sit on the text’s centre line and add no height. The 512 limit holds a line of about 64 characters and the K16 toast in Russian, with its action, on one line (B-0608, flow U, step 5).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>TV (a remote, K35) — the desktop toast up to 420, the main column’s width, at the bottom of the safe area on its left edge; there is no × — the remote cannot reach it. A toast with an action takes D-pad focus onto the action at once (the F1 ring) and stays until OK presses the action or Back closes it: there is no timer bar — the toast does not leave on its own. A toast with no action runs on the desktop timer and leaves on its own. Padding 0 12: the ring (on TV a gap of 2 and a thickness of 3) does not meet the toast’s edge. The arrows do not move focus out of the toast.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Card in the panel</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Radius 12, padding 12. The content is separated from the footer by a surface3 line.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Unread: surface2 + border and an 8 dot in a 12 ring (accent-pink 50%). Read: surface + surface3, and the 16 dot slot stays — the row does not jump.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Footer: the time in code-s muted-fg, the cta on the right — F1 secondary compact.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Approved 2026-12-04, B-0651: a notification the app itself writes (a version, a subscription’s expiry) carries a 16 icon of its kind before the title, gap 8, in the fact’s tone; a provider announcement never does, so its text cannot be taken for an app notification. On TV the card has no × and a D-pad ring on its edge (K46).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>In the app the same card (the InboxCard replica) fills the notification centre’s column (K30): the × is a dense ghost icon-btn 24 with a 12 glyph in muted-fg, as on the app toast; a link in the text is the text’s size, accent-blue, underlined 1px with offset 3, as an F1 link; the footer keeps the compact-button line even with no cta.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Bell and badge</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The notifications icon is 24, the button 32 and round. Hover — surface2, focus — the F1 ring, 2px focus (strong-muted).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>When something is unread — an accent-pink dot with a ring in the top-bar colour, and a sway.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The badge on the icon in the browser toolbar is unread_count, and only while the popup is closed.</span>
      </div>
    </div>
  </div>
);
