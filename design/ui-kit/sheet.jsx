// F6. Written by tool/design/cards/apply.py from f6.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F6 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · popup 360 × 600</span>
        <div style={{ position: 'relative', width: 720, height: 648, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 32, top: 24, width: 360, height: 600, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
            <div style={{ height: 48, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 16px' }}>
              <div style={{ width: 96, height: 12, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
            </div>
            <div style={{ position: 'absolute', left: 110, top: 96, width: 140, height: 140, borderRadius: 999, background: 'var(--accent-bg-blue)', boxShadow: '0 0 0 1px var(--border)' }} />
            <div style={{ position: 'absolute', left: 0, right: 0, top: 260, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
              <div style={{ width: 80, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ width: 160, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ position: 'absolute', left: 16, right: 16, top: 328, height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
              <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
            </div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 16, display: 'flex', justifyContent: 'center' }}>
              <div style={{ height: 56, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border),0 10px 14px 0 var(--overlay-inv)', display: 'flex', gap: 12, padding: 8, alignItems: 'center' }}>
                <div style={{ height: 40, borderRadius: 999, background: 'var(--accent-blue-fg)', display: 'flex', gap: 8, padding: '0 12px', alignItems: 'center' }}>
                  <glitch-icon name="home" size="24" style={{ color: 'var(--bg)' }} />
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--bg)' }}>Home</span>
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="hard_drive" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)' }} />
                </div>
                <div style={{ height: 40, padding: '0 12px', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="account_circle" size="24" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 480, borderRadius: '24px 24px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '8px 16px 16px', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ width: 48, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
              <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0' }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="info" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Subscription added</span>
                <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
              <div style={{ flex: '1', minHeight: 0, position: 'relative', overflow: 'hidden' }}>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Servers show in the list after Update.</span>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="public" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="dns" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '48%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="devices" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '55%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="playlist_add_check" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '40%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="support_agent" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '58%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ minHeight: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                    <glitch-icon name="speed" size="16" style={{ color: 'var(--strong-muted)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                      <div style={{ width: '44%', height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '30%', height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
                <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 36, background: 'linear-gradient(to top,var(--surface),transparent)' }} />
              </div>
              <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Update</div>
            </div>
          </div>
          <div style={{ position: 'absolute', left: 45, top: 166, width: 334, height: 38, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
          <div style={{ position: 'absolute', left: 45, top: 210, width: 334, height: 349, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
          <div style={{ position: 'absolute', left: 45, top: 565, width: 334, height: 46, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="328" y1="54" x2="432" y2="44" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="328" cy="54" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="236" y1="154" x2="432" y2="104" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="236" cy="154" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="212" y1="176" x2="432" y2="164" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="212" cy="176" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="376" y1="185" x2="432" y2="224" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="376" cy="185" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="379" y1="204" x2="432" y2="300" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="379" cy="204" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="290" x2="432" y2="360" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="290" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="379" y1="384" x2="432" y2="452" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="379" cy="384" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="379" y1="588" x2="432" y2="580" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="379" cy="588" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 36, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, flat, no blur · bottom nav goes under it</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 96, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>handle</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>48×4 · radius full · divider 80% · 8 from the top, centred</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 156, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>title</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title 16/24 · fg · wraps, up to 2 lines, never cut</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 216, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>close</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F1 ghost icon-btn 32 · close · no fill or ring · browser and desktop always, phone never</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 292, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>header</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>min-height 32 · icon 16 in a 32 box, color by role</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 352, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>panel</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface · radius 24 on top · ring 1 border + inset 1 divider on top · no shadow · padding 8 16 16 · gap 12 · max 80%: 480 of 600</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 444, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>body</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>by content; past max, scroll inside, header stays, fade 36 to surface below</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 572, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>footer</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>actions last in content; pinned below while scrolling · width = panel inner width</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 24 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Limits</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Everything but confirmations: reading, a form, a choice, steps. A destructive action, or confirming that you are leaving the app, → dialog (F13, the neutral kind).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>height</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>By content. At most 80% of the screen: popup 480 of 600, phone 675 of 844.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A short sheet (approved 2026-12-22, #909): where the pinned header would leave the body less than 144, three rows of 48 — a small phone with the keyboard up — the header scrolls away with the body and the handle alone stays; there is no fade. A field that takes the caret scrolls up to the handle (Cross-platform AM35). A pinned footer takes at most 40% of the height the keyboard leaves, then scrolls.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Rejected: one line for the title (it is never cut), a smaller title, the handle going too (it is the way to close).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>width</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The full width of the app column: 360 in the popup, 390 on the phone. The panel is never wider than 500.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>title</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Wraps, up to 2 lines, never cut.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Popup 360, header with an icon and ×, title 248 = 360 − 2 × 16 − icon 40 − × 40: up to 24 characters a line, up to 2 lines — 48 for the title.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Phone 390, header with an icon and no ×, title 318 = 390 − 2 × 16 − icon 40: up to 32 characters a line, up to 2 lines — 64 for the title.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Localized titles are written to the budget. At a large text size the title takes the lines it needs (approved 2026-12-22, #909).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>close</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A tap on the scrim, Esc, a swipe down on the handle past 30% of the height. They and × close the whole from any step.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× follows the platform: in the browser and on desktop a sheet always has ×, so the extension popup keeps it. The phone has no × — swipe, the scrim, or the system’s Back from the first step. Mobile UI running on desktop gets × too.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>back</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On a later step the system’s Back returns to the step before, where it was left, as ← does; from the first step it closes the sheet (the person, 2026-12-27, #1287). A sheet opened at a later step has no step before it and no ←, so Back closes it.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>exit</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Closing after useful unfinished work — the link is in and checked, the servers are in, “Add” was not pressed — opens F13 “Stop adding?” whichever way it closes. With no such work the sheet closes at once.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>stacking</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>One sheet at a time; a new one replaces the current one.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A stepper changes the content inside the same sheet; the height animates.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A step inward (a provider → its servers, Cross-platform K11) also changes that sheet’s content: ← goes in front of the title — an F1 icon-btn arrow_back, as in F12, in the icon’s place when there was one; ← brings the previous content back.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A dialog (F13) can open over the sheet; the sheet stays under its scrim.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>focus</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On the first field, otherwise on the primary button. Tab does not leave the sheet.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>motion</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>See F14.</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Platforms</span>
          <div style={{ display: 'grid', gridTemplateColumns: '152px minmax(0,1fr) 96px 56px', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>where</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>width</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>max</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>×</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>popup 360×600</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>360</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>480 (80%)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>yes</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>phone 390×844</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>390</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>675 (80%)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>no</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>desktop 744 / 1180</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>no sheet → drawer (F12)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>tablet, landscape</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>no sheet → drawer (F12) touch</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>tablet, portrait</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>500, centred on the screen</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>80%</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>no</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Title — wrap and character budget</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>The title wraps, up to 2 lines, and is never cut. The budget is the title width ÷ the average advance of Tektur 400 16, floored to a multiple of 4. The average is a measurement of five Russian titles and five English ones, spaces included: total width ÷ glyph count, 9.26 px for Cyrillic against 8.10 for Latin, so the count uses Cyrillic. Localized titles are written to the budget — rephrase the line, do not shrink the type size.</span>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ width: 360, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 360, borderRadius: '24px 24px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="info" size="16" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Subscription moved: use the new address?</span>
              <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>popup 360 · sheet with an icon and × · title 248</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>up to 24 characters a line, up to 2 lines — 48 for the title. Specimen — 40 characters, 2 lines.</span>
          </div>
          <div style={{ width: 390, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 390, borderRadius: '24px 24px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Subscription added: servers show in the list after Update</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>phone 390 · sheet with an icon, no × · title 318</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>up to 32 characters a line, up to 2 lines — 64 for the title. Specimen — 57 characters, 2 lines.</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Kinds</span>
        <div style={{ display: 'flex', justifyContent: 'space-between' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 220 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 76, top: 48, width: 68, height: 68, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
              <div style={{ position: 'absolute', left: 8, right: 8, top: 128, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 112, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 176, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', minHeight: 20 }}>
                  <glitch-icon name="info" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 96, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 20, height: 20, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '92%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '60%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '50%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '50%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ flex: '1' }} />
                <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 72, height: 5, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Info</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform K10 · a provider’s details</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 220 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 76, top: 48, width: 68, height: 68, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
              <div style={{ position: 'absolute', left: 8, right: 8, top: 128, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 112, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 176, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', minHeight: 20 }}>
                  <glitch-icon name="palette" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 40, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 20, height: 20, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ height: 24, borderRadius: 8, background: 'var(--surface3)', boxShadow: 'none', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                    <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--main-dark-theme)', boxShadow: '0 0 0 1px var(--border)' }} />
                    <div style={{ width: '44%', height: 5, borderRadius: 999, background: 'var(--border)', flexShrink: '0' }} />
                    <div style={{ flex: '1' }} />
                    <glitch-icon name="check_circle" size="12" style={{ color: 'var(--accent-green-fg)' }} />
                  </div>
                  <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                    <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--main-light-theme)', boxShadow: '0 0 0 1px var(--border)' }} />
                    <div style={{ width: '44%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ flex: '1' }} />
                  </div>
                  <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                    <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--main-light-theme)', boxShadow: '0 0 0 1px var(--border)' }} />
                    <div style={{ width: '44%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ flex: '1' }} />
                  </div>
                  <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                    <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--main-light-theme)', boxShadow: '0 0 0 1px var(--border)' }} />
                    <div style={{ width: '44%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ flex: '1' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Choice</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New D6 · theme</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 220 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 76, top: 48, width: 68, height: 68, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
              <div style={{ position: 'absolute', left: 8, right: 8, top: 128, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 112, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 176, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', minHeight: 20 }}>
                  <glitch-icon name="send" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 20, height: 20, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ width: '46%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ height: 24, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', padding: '0 8px' }}>
                  <div style={{ width: '56%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ width: '30%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ height: 24, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', padding: '0 8px' }}>
                  <div style={{ width: '56%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ flex: '1' }} />
                <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 52, height: 5, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Form</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform K38 · address and code</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 220 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 24, display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 12px' }}>
                <div style={{ width: 20, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 28, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 72, top: 76, width: 76, height: 76, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 168, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 236, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', minHeight: 20 }}>
                  <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 80, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                </div>
                <div style={{ display: 'flex', gap: 4 }}>
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                </div>
                <div style={{ height: 64, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 8, display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ width: '60%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '80%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '44%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ display: 'flex', gap: 8 }}>
                  <div style={{ width: '30%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '24%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ flex: '1' }} />
                <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 52, height: 5, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Stepper · phone, no ×</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AM1–AM6</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 220 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 76, top: 48, width: 68, height: 68, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
              <div style={{ position: 'absolute', left: 8, right: 8, top: 128, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 112, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 208, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center', flexShrink: '0' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', minHeight: 20 }}>
                  <glitch-icon name="reviews" size="12" style={{ color: 'var(--accent-yellow)' }} />
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 20, height: 20, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ display: 'flex', gap: 4, justifyContent: 'center' }}>
                  <glitch-icon name="star" size="16" style={{ color: 'var(--warning-mark)' }} />
                  <glitch-icon name="star" size="16" style={{ color: 'var(--warning-mark)' }} />
                  <glitch-icon name="star" size="16" style={{ color: 'var(--warning-mark)' }} />
                  <glitch-icon name="star" size="16" style={{ color: 'var(--warning-mark)' }} />
                  <glitch-icon name="star" size="16" style={{ color: 'var(--warning-mark)' }} />
                </div>
                <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                  <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--surface3)' }} />
                  <div style={{ width: '46%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 24, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                  <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--surface3)' }} />
                  <div style={{ width: '46%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ display: 'flex', justifyContent: 'center' }}>
                  <div style={{ width: '40%', height: 5, borderRadius: 999, background: 'var(--muted-fg)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Review</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New C5 · stars and stores</span>
          </div>
        </div>
      </div>
    </div>
  </div>
);
