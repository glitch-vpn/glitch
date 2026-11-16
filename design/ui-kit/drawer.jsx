// F12. Written by tool/design/cards/apply.py from f12.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F12 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 24, flexShrink: '0' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · Cross-platform AS2, окно simple 744 × 730, масштаб 0.5</span>
          <div style={{ position: 'relative', width: 698, height: 552, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
            <div style={{ position: 'absolute', left: 24, top: 24, width: 372, height: 365 }}>
              <div style={{ width: 744, height: 730, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ position: 'relative', width: 744, height: 730, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 48 }}>
                    <div style={{ flex: '1', minWidth: 0, padding: '0 16px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                      <div style={{ width: 72, height: 12, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                      <div style={{ display: 'flex', gap: 8 }}>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="notifications" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                      </div>
                    </div>
                    <div style={{ display: 'flex' }}>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="remove" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative', flex: '1', minHeight: 0 }}>
                    <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: 56, boxSizing: 'border-box', padding: 8, background: 'var(--surface)', boxShadow: 'inset -1px 0 0 0 var(--border)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'var(--surface2)' }}>
                        <glitch-icon name="home" size="24" style={{ color: 'var(--accent-green)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="info" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                    <div style={{ position: 'absolute', left: 64, top: 0, bottom: 0, width: 680, transform: 'translateX(-147.5px)', display: 'flex', flexDirection: 'column', alignItems: 'center', paddingTop: 80, gap: 24 }}>
                      <div style={{ width: 180, height: 180, borderRadius: 999, background: 'var(--accent-bg-blue)', boxShadow: '0 0 0 1px var(--border)' }} />
                      <div style={{ width: 120, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 361, height: 12, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 152, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ position: 'absolute', left: 56, top: 0, right: 0, bottom: 0, display: 'flex' }}>
                      <div style={{ flex: '1', minWidth: 0, background: 'var(--overlay)' }} />
                      <div style={{ width: 536, flexShrink: '0', height: '100%', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '12px 16px', display: 'flex', flexDirection: 'column' }}>
                        <div style={{ minHeight: 48, display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0' }}>
                          <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Add configuration</span>
                          <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                            <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                          </div>
                        </div>
                        <div style={{ flex: '1', minHeight: 0, position: 'relative', display: 'flex', flexDirection: 'column', gap: 12, paddingTop: 4 }}>
                          <div style={{ display: 'flex', gap: 4, flexShrink: '0' }}>
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                          </div>
                          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Paste a config or a subscription link</span>
                          <div style={{ flexShrink: '0' }}>
                            <div style={{ borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--strong-muted)', padding: '8px 12px', display: 'flex', flexDirection: 'column', font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>
                              <span>[Interface]</span>
                              <span>PrivateKey = qL9c</span>
                              <span>Address = 10.8.0.2/32</span>
                              <span>[Peer]</span>
                              <span>...</span>
                            </div>
                          </div>
                          <div style={{ height: 24, display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
                            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Supported formats</span>
                            <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--strong-muted)' }} />
                          </div>
                          <div style={{ flex: '1' }} />
                          <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                            <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                            Add
                          </div>
                          <div style={{ position: 'absolute', right: -8, top: 4, width: 4, height: 120, borderRadius: 999, background: 'var(--divider)', opacity: '0.6' }} />
                        </div>
                      </div>
                    </div>
                  </div>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 16px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 24 }}>
                      <div style={{ width: 52, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                      <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ width: 112, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 136, top: 50, width: 252, height: 24, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
            <div style={{ position: 'absolute', left: 136, top: 74, width: 252, height: 289, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
            <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
              <line x1="362" y1="34" x2="420" y2="16" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="362" cy="34" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="390" y1="100" x2="420" y2="92" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="390" cy="100" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="380" y1="62" x2="420" y2="168" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="380" cy="62" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="388" y1="74" x2="420" y2="212" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="388" cy="74" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="388" y1="220" x2="420" y2="288" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="388" cy="220" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="90" y1="290" x2="420" y2="364" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="90" cy="290" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="388" y1="349" x2="420" y2="440" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="388" cy="349" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="391" y1="379" x2="420" y2="516" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="391" cy="379" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            </svg>
            <div style={{ position: 'absolute', left: 428, top: 8, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>хром окна</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>top-bar 40 и rail 56 — вне скрима · drawer во всю высоту: от top-bar до status bar</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 84, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>panel</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>536, фиксированная · surface · слева 1 border · без радиуса и тени · padding 12 16</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 160, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>close</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F1 ghost icon-btn 28 · close</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 204, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>header</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>от 48 · title 16/24 слева, до 2 строк · ← arrow_back в заменённом контенте</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 280, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>body</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>заполняет остаток, скролл внутри · скроллбар тонкий: на hover и при скролле</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 356, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, плоский, без blur · 152 = 744 − 56 − 536 · главная под ним, сдвинута влево</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 432, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>footer</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>только при действиях кроме закрытия; в степпере — secondary во всю ширину внизу тела</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 508, width: 256, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>status bar</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>bottom-status-bar — вне скрима</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Тот же drawer в advanced · Cross-platform AP2, окно 1180 × 730, масштаб 0.4</span>
          <div style={{ position: 'relative', width: 776, height: 340, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
            <div style={{ position: 'absolute', left: 24, top: 24, width: 472, height: 292 }}>
              <div style={{ width: 1180, height: 730, transform: 'scale(0.4)', transformOrigin: '0 0' }}>
                <div style={{ position: 'relative', width: 1180, height: 730, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 48 }}>
                    <div style={{ flex: '1', minWidth: 0, padding: '0 16px', display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                      <div style={{ width: 72, height: 12, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                      <div style={{ display: 'flex', gap: 8 }}>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                        <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                          <glitch-icon name="notifications" size="16" style={{ color: 'var(--fg)' }} />
                        </div>
                      </div>
                    </div>
                    <div style={{ display: 'flex' }}>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="remove" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 48, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative', flex: '1', minHeight: 0 }}>
                    <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: 56, boxSizing: 'border-box', padding: 8, background: 'var(--surface)', boxShadow: 'inset -1px 0 0 0 var(--border)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'var(--surface2)' }}>
                        <glitch-icon name="home" size="24" style={{ color: 'var(--accent-green)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="info" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 40, height: 40, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', background: 'transparent' }}>
                        <glitch-icon name="settings" size="24" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                    <div style={{ position: 'absolute', left: 64, top: 0, right: 0, bottom: 0, display: 'flex' }}>
                      <div style={{ width: 672, flexShrink: '0', padding: 12, display: 'flex', flexDirection: 'column', gap: 16, boxShadow: 'inset -1px 0 0 0 var(--border)' }}>
                        <div style={{ height: 32, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 12px', flexShrink: '0' }}>
                          <glitch-icon name="search" size="16" style={{ color: 'var(--muted-fg)' }} />
                          <div style={{ width: 140, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                        </div>
                        <div style={{ display: 'flex', gap: 12, padding: '0 12px' }}>
                          <div style={{ width: 60, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                          <div style={{ flex: '1' }} />
                          <div style={{ width: 40, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                          <div style={{ width: 48, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                        </div>
                        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 180, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-yellow)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'var(--surface3)', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--border)', flexShrink: '0' }} />
                            <div style={{ width: 216, height: 8, borderRadius: 999, background: 'var(--border)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--border)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 252, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 288, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-yellow)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 208, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 244, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 280, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-yellow)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 196, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 236, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 272, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-yellow)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                          <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0', background: 'transparent', boxShadow: 'none' }}>
                            <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 188, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ flex: '1' }} />
                            <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                            <div style={{ width: 48, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                        </div>
                      </div>
                      <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column' }}>
                        <div style={{ flex: '1', minHeight: 0, padding: 16, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24, paddingTop: 48 }}>
                          <div style={{ width: 152, height: 152, borderRadius: 999, background: 'var(--accent-bg-blue)', boxShadow: '0 0 0 1px var(--border)' }} />
                          <div style={{ width: 120, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          <div style={{ width: 200, height: 12, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                        </div>
                        <div style={{ height: 64, flexShrink: '0', padding: '0 16px', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 12 }}>
                          <div style={{ width: 24, height: 24, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                            <div style={{ width: 120, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                            <div style={{ width: 200, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                          </div>
                        </div>
                      </div>
                    </div>
                    <div style={{ position: 'absolute', left: 56, top: 0, right: 0, bottom: 0, display: 'flex' }}>
                      <div style={{ flex: '1', minWidth: 0, background: 'var(--overlay)' }} />
                      <div style={{ width: 536, flexShrink: '0', height: '100%', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '12px 16px', display: 'flex', flexDirection: 'column' }}>
                        <div style={{ minHeight: 48, display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0' }}>
                          <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Add configuration</span>
                          <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                            <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                          </div>
                        </div>
                        <div style={{ flex: '1', minHeight: 0, position: 'relative', display: 'flex', flexDirection: 'column', gap: 12, paddingTop: 4 }}>
                          <div style={{ display: 'flex', gap: 4, flexShrink: '0' }}>
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                            <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                          </div>
                          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Paste a config or a subscription link</span>
                          <div style={{ flexShrink: '0' }}>
                            <div style={{ borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--strong-muted)', padding: '8px 12px', display: 'flex', flexDirection: 'column', font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>
                              <span>[Interface]</span>
                              <span>PrivateKey = qL9c</span>
                              <span>Address = 10.8.0.2/32</span>
                              <span>[Peer]</span>
                              <span>...</span>
                            </div>
                          </div>
                          <div style={{ height: 24, display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0' }}>
                            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Supported formats</span>
                            <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--strong-muted)' }} />
                          </div>
                          <div style={{ flex: '1' }} />
                          <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                            <glitch-icon name="add" size="16" style={{ color: 'var(--fg)' }} />
                            Add
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ position: 'absolute', left: 288, top: 64, width: 201.6, height: 244, border: '1px dashed var(--muted-fg)', borderRadius: 4, opacity: '0.7', pointerEvents: 'none' }} />
            <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
              <line x1="483" y1="55" x2="520" y2="44" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="483" cy="55" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="494" y1="140" x2="520" y2="104" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="494" cy="140" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="200" y1="200" x2="520" y2="180" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="200" cy="200" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="494" y1="290" x2="520" y2="240" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="494" cy="290" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            </svg>
            <div style={{ position: 'absolute', left: 528, top: 36, width: 236, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>header</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>тот же: title 16 слева, close 28 справа</span>
            </div>
            <div style={{ position: 'absolute', left: 528, top: 96, width: 236, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>тот же drawer 536 · бокс — тело справа от rail: left 56, top 0, right 0, bottom 0</span>
            </div>
            <div style={{ position: 'absolute', left: 528, top: 172, width: 236, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>скрим над таблицей</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay над таблицей серверов · клик по нему закрывает</span>
            </div>
            <div style={{ position: 'absolute', left: 528, top: 232, width: 236, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>после Done</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>drawer закрывается — возвращается главная advanced</span>
            </div>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '80px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Всё, что на телефоне делает шторка (F6): чтение, форма, выбор, шаги. Деструктивное → диалог (F13).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>width</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>536, максимум по ширине доступной области — с окном не растёт. В окне simple 744 скриму остаётся 152; главная не сужается — сдвигается влево вместе с дровером, что не уместилось, лежит под панелью. Центр уведомлений K30 использует этот дровер и на телефоне: ширина min(536, ширина области), в кадре 390 — во всю ширину.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>title</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Переносится, до 2 строк, никогда не обрезается; шапка от 48 — две строки по 24.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Заголовок 468 = 536 − 2 × 16 − (× 28 + зазор 8): до 48 символов в строке, до 2 строк — 96 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>С ← в заменённом контенте 432 = 468 − (← 28 + зазор 8): до 44 символов в строке, до 2 строк — 88 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Локализованные заголовки подбираются под бюджет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>close</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>×, Esc, клик по скриму. × и ← — ghost icon-btn 28: без заливки до hover, без кольца.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>После полезной незавершённой работы — ссылка вставлена и проверена, серверы получены, «Add» не нажат — любое закрытие открывает F13 «Прервать добавление?». Без такой работы drawer закрывается сразу.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>back</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>В заменённом контенте ← возвращает к предыдущему. Кнопку «Отмена» не добавляем.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>stacking</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Drawer никогда не открывает другой drawer.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Поверх может открыться диалог (F13); drawer остаётся под его скримом.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Хром окна — top-bar, rail, status bar — вне скрима drawer.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>body</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Скроллится внутри; скроллбар тонкий, виден на hover и при скролле. Шапка и футер на месте.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>touch</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Планшет в альбомной ориентации (ширина от 840 и высота от 480, Cross-platform K36): drawer заменяет каждую шторку F6 — в мобильном охвате токенов: контролы 40, ← и × — icon-btn 32 с зоной 48, строки 48. Ширина 536, от статус-бара системы до низа экрана; закрытие — ×, тап по скриму, системный back.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>advanced</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Тот же drawer, отдельного вида нет: выезжает поверх тела справа от rail, скрим — над таблицей серверов. Бокс — тело справа от rail во всю высоту: left 56, top 0, right 0, bottom 0.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>После Done drawer закрывается, и возвращается главная advanced.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>motion</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>См. F14.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Платформы</span>
        <div style={{ display: 'grid', gridTemplateColumns: '208px repeat(5,minmax(0,1fr))', borderBottom: '1px solid var(--border)' }}>
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }} />
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>попап расширения 360×600</span>
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>мобильное 390×844</span>
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>десктоп simple 744×730</span>
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>десктоп advanced 1180×730</span>
          <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>планшет, альбомный 1280×800</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>чтение, форма, шаги</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>sheet (F6)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>sheet (F6)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>drawer (F12)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>drawer (F12)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>drawer (F12) · touch</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>выбор и меню</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>sheet (F6)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>sheet (F6)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>по контенту: dropdown или drawer</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>по контенту: dropdown или drawer</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>drawer (F12) · touch; меню ⋮ и долгого нажатия — F18</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>деструктивное действие или уход из приложения</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog (F13)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog (F13)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog (F13) · top-bar вне скрима</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog (F13) · top-bar вне скрима</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog (F13), 358</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>промо при открытии</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>баннер (вид F13, G9)</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
          <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Заголовок — перенос и бюджет символов</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Заголовок переносится, до 2 строк, и никогда не обрезается. Бюджет = ширина заголовка ÷ средняя ширина знака Tektur 400 16, вниз до кратного 4. Средняя — замер пяти русских и пяти английских заголовков с пробелами: общая ширина ÷ число знаков, 9.26 px у кириллицы против 8.10 у латиницы, поэтому счёт по кириллице. Локализованные заголовки подбираются под бюджет — перефразируем строку, кегль не уменьшаем.</span>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ width: 536, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 536, borderRadius: 0, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Добавить конфигурацию из ссылки подписки, файла конфигурации или QR-кода с другого устройства</span>
              <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer 536 · × · заголовок 468</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 48 символов в строке, до 2 строк — 96 на заголовок. Пример — 93 знака, 2 строки.</span>
          </div>
          <div style={{ width: 536, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 536, borderRadius: 0, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="arrow_back" size="16" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Добавить конфигурацию из ссылки подписки, файла или QR-кода с другого устройства</span>
              <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer 536 · ← и × · заголовок 432</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 44 символов в строке, до 2 строк — 88 на заголовок. Пример — 80 знаков, 2 строки.</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Виды</span>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 240 }}>
            <div style={{ position: 'relative', width: 240, height: 196, borderRadius: 8, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 12, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', justifyContent: 'flex-end', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4, background: 'var(--surface)' }}>
                <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
              </div>
              <div style={{ position: 'absolute', left: 24, right: 0, top: 12, bottom: 12 }}>
                <div style={{ position: 'absolute', left: 12, top: 24, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
                <div style={{ position: 'absolute', left: 8, top: 84, display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'center', width: 56 }}>
                  <div style={{ width: 40, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
                <div style={{ width: 16, height: 3, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                <div style={{ width: 24, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0', minHeight: 12 }}>
                  <div style={{ width: 52, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ display: 'flex', gap: 4 }}>
                  <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--surface3)' }} />
                  <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--surface3)' }} />
                </div>
                <div style={{ height: 44, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ width: '50%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '70%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ width: '60%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ flex: '1' }} />
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 32, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Форма / степпер</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS1–AS5</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 240 }}>
            <div style={{ position: 'relative', width: 240, height: 196, borderRadius: 8, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 12, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', justifyContent: 'flex-end', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4, background: 'var(--surface)' }}>
                <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
              </div>
              <div style={{ position: 'absolute', left: 24, right: 0, top: 12, bottom: 12 }}>
                <div style={{ position: 'absolute', left: 12, top: 24, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
                <div style={{ position: 'absolute', left: 8, top: 84, display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'center', width: 56 }}>
                  <div style={{ width: 40, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
                <div style={{ width: 16, height: 3, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                <div style={{ width: 24, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0', minHeight: 12 }}>
                  <div style={{ width: 52, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4 }}>
                  <glitch-icon name="check_circle" size="12" style={{ color: 'var(--accent-green-fg)' }} />
                  <div style={{ width: '60%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ width: '80%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ height: 16, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 8, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 8, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 8, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ flex: '1' }} />
                <div style={{ height: 16, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <div style={{ width: 24, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Инфо / чтение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS6 · Subscription added</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 240 }}>
            <div style={{ position: 'relative', width: 240, height: 196, borderRadius: 8, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 12, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)', display: 'flex', justifyContent: 'flex-end', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
                <div style={{ width: 3, height: 3, borderRadius: 999, background: 'var(--fg)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, top: 12, bottom: 12, width: 20, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4, background: 'var(--surface)' }}>
                <div style={{ width: 12, height: 12, borderRadius: 4, background: 'var(--accent-blue)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--surface3)' }} />
              </div>
              <div style={{ position: 'absolute', left: 24, right: 0, top: 12, bottom: 12 }}>
                <div style={{ position: 'absolute', left: 12, top: 24, width: 48, height: 48, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
                <div style={{ position: 'absolute', left: 8, top: 84, display: 'flex', flexDirection: 'column', gap: 4, alignItems: 'center', width: 56 }}>
                  <div style={{ width: 40, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 52, height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 12, background: 'var(--surface)', boxShadow: 'inset 0 1px 0 0 var(--border)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 4px' }}>
                <div style={{ width: 16, height: 3, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                <div style={{ width: 24, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 20, top: 12, right: 0, bottom: 12, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', top: 12, right: 0, bottom: 12, width: 144, boxSizing: 'border-box', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0', minHeight: 12 }}>
                  <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="arrow_back" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                  <div style={{ width: 52, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ height: 16, borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '46%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, background: 'var(--surface3)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--border)', flexShrink: '0' }} />
                  <div style={{ width: '46%', height: 3, borderRadius: 999, background: 'var(--border)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '46%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '46%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 16, borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '46%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Заменённый контент · ← назад</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform SS4, SS5, AS12</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 240 }}>
            <div style={{ position: 'relative', width: 240, height: 148, borderRadius: 8, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 8, background: 'var(--surface)', boxShadow: 'inset 0 -1px 0 0 var(--border)' }} />
              <div style={{ position: 'absolute', left: 0, top: 8, bottom: 0, width: 16, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 4 }}>
                <div style={{ width: 8, height: 8, borderRadius: 4, background: 'var(--accent-blue)' }} />
                <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 6, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 20, top: 8, bottom: 0, width: 136, boxShadow: 'inset -1px 0 0 0 var(--border)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
                <div style={{ height: 8, borderRadius: 4, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'var(--surface3)' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
                <div style={{ height: 8, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', background: 'transparent' }} />
              </div>
              <div style={{ position: 'absolute', left: 156, right: 0, top: 8, bottom: 0, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4, paddingTop: 12 }}>
                <div style={{ width: 32, height: 32, borderRadius: 999, background: 'var(--accent-bg-blue)' }} />
                <div style={{ width: 40, height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', left: 16, top: 8, right: 0, bottom: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', top: 8, right: 0, bottom: 0, display: 'flex' }}>
                <div style={{ width: 108, flexShrink: '0', background: 'var(--surface)', boxShadow: 'inset 1px 0 0 0 var(--border)', padding: '4px 8px', display: 'flex', flexDirection: 'column', gap: 4 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 4, flexShrink: '0', minHeight: 12 }}>
                    <div style={{ width: 52, height: 6, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    <div style={{ flex: '1' }} />
                    <div style={{ width: 12, height: 12, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                    </div>
                  </div>
                  <div style={{ display: 'flex', gap: 4 }}>
                    <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--accent-blue)' }} />
                    <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--accent-blue)' }} />
                    <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--surface3)' }} />
                    <div style={{ flex: '1', height: 2, borderRadius: 999, background: 'var(--surface3)' }} />
                  </div>
                  <div style={{ height: 32, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 4, display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '60%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '80%', height: 3, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ flex: '1' }} />
                  <div style={{ height: 12, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                    <div style={{ width: 24, height: 3, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Тот же drawer в advanced</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AP1–AP6 · скрим над таблицей</span>
          </div>
        </div>
      </div>
    </div>
  </div>
);
