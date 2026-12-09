// F20. Written by tool/design/cards/apply.py from f20.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F20 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · the “Scan QR code” sheet, Cross-platform AM8, AM32</span>
        <div style={{ position: 'relative', width: 760, height: 520, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 24, top: 24 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ width: 240, height: 240, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--accent-blue)' }} />
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }}>Not a Glitch code</span>
              </div>
            </div>
          </div>
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="200" y1="56" x2="432" y2="48" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="200" cy="56" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="397" y1="110" x2="432" y2="128" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="397" cy="110" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="338" y1="200" x2="432" y2="216" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="338" cy="200" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="290" y1="458" x2="432" y2="440" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="290" cy="458" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 40, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>header</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F6 sheet, no × · qr_scan and “Scan QR code”; from a form, ← in the icon’s place</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 120, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>camera</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>a square across the column · radius 12 · border ring · bg fill</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 208, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>framing</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>240 · 1px accent-blue ring · radius 12 · centred</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 432, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>line</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>gap 8 · body-s centred · reserved · “Not a Glitch code” in danger-fg</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Limits</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Phone only. One scanner for everything the phone reads: an F6 sheet with no ×, “Scan QR code” (icon qr_scan). The top-bar QR opens it (K1, AM8), and the QR beside Paste in K7 and the “Scan QR code” link in Send to TV and Receive from TV open it one step deeper, with ← back (AM34). Desktop and the extension have no scanner.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>view</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A square across the sheet’s column (358), radius 12, a 1px border ring, bg fill; the camera image fills the square.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>framing</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A framing square of 240, centred: a 1px accent-blue ring, radius 12. Nothing else is drawn over the image.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>message</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Gap 8 under the camera, one body-s line, centred, always reserved: empty while the camera is reading. A code that is not the app’s is “Not a Glitch code” in danger-fg, and the camera keeps reading (AM32); the line leaves with an app code and when the sheet closes. It stays reserved so the sheet does not jump when the camera sees other QR codes in a row.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>read</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>What was read goes through the same parse as a link from outside, and the destination’s container replaces the sheet: a config or a subscription is confirmation K7 (AM10, AM16; a raw config is step 2.1 or 2.2), a TV code is Send to TV or Receive from TV with the link up (AM25, DM7), a routing profile is import (AM11).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>There is no footer and there are no buttons: the scanner stores nothing and sends nothing, and each destination has its own button.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>in place</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>What the read caused takes the camera’s place, laid out like denied: opening the link with the TV, and its failure, with an F1 secondary “Scan again” that brings the camera back (K38: AM33, AM27, AM28). The square keeps its size — the sheet does not move.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>denied</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>With no camera access there is no image: like the empty state K3 — qr_scan 32 muted-fg, then 12 to “Camera access is off” in body strong-muted, then 24 to an F1 secondary “Allow access”.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>“Allow access” asks for access again; access denied for good opens system settings for the app with the same button (AM9).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>unavailable</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>There is no camera, or another app holds it: the same as denied, without “Allow access” — qr_scan 32 muted-fg and, 12 below, “Camera is unavailable” in body strong-muted (AM19). The way out is a swipe, back, the scrim, and ← from a form.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>States · 1 : 1</span>
        <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ width: 240, height: 240, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--accent-blue)' }} />
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>scanning · framing, AM8</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ width: 240, height: 240, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--accent-blue)' }} />
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }}>Not a Glitch code</span>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>not an app code · the camera keeps reading, AM32</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24, textAlign: 'center' }}>
                    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
                      <glitch-icon name="timer_off" size="32" style={{ color: 'var(--muted-fg)' }} />
                      <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 4 }}>
                        <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Code expired</span>
                        <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Press New code on the TV</span>
                      </div>
                    </div>
                    <div style={{ height: 40, width: 'auto', padding: '0 16px', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                      Scan again
                    </div>
                  </div>
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>in the camera’s place · a failure after the scan, AM27</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24 }}>
                    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
                      <glitch-icon name="qr_scan" size="32" style={{ color: 'var(--muted-fg)' }} />
                      <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Camera access is off</span>
                    </div>
                    <div style={{ height: 40, width: 'auto', padding: '0 16px', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Allow access</div>
                  </div>
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>denied · no camera access, AM9</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="qr_scan" size="16" style={{ color: 'var(--fg)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Scan QR code</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
                    <glitch-icon name="qr_scan" size="32" style={{ color: 'var(--muted-fg)' }} />
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Camera is unavailable</span>
                  </div>
                </div>
                <span style={{ height: 16, font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger-fg)', textAlign: 'center', whiteSpace: 'nowrap' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unavailable · no camera, or it is busy, AM19</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>One camera</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The QR itself says what it is: one sheet reads everything and goes where the code leads, as the system camera does with a link. Rejected: a camera in each flow — three cameras for one code, and a refusal of a code from the wrong flow.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>No buttons</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Under the camera, only the message line. Typing by hand lives in the destinations: the K7 field, and the Address and Code fields. Rejected: “Enter manually” and Paste under the camera — the scanner opened from the top bar does not know what to type.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>No access</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Instead of an image, an empty state with “Allow access”: it asks for access again, and after a permanent refusal it opens system settings. A camera that is unavailable is the same state, with no button.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Where</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Phone only. The components are CameraView (children are what stands in the camera’s place), QrScanner and QrScanSheet in design/cross-platform/system/F20-camera.jsx.</span>
      </div>
    </div>
  </div>
);
