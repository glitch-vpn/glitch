// F19. Written by tool/design/cards/apply.py from f19.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F19 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · the phone’s INTERFACE and CONNECTION sections, Cross-platform NM1</span>
        <div style={{ position: 'relative', width: 760, height: 576, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 24, top: 24, width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
            <span style={{ display: 'block', height: 16, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Interface</span>
            <div style={{ height: 12 }} />
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="tune" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Mode</span>
                    </div>
                    <div style={{ display: 'inline-flex', flexShrink: '0', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--surface3)', overflow: 'hidden' }}>
                      <div style={{ minWidth: 88, height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--accent-bg-green)', color: 'var(--accent-green)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Standard</div>
                      <div style={{ minWidth: 88, height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Advanced</div>
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, background: 'var(--surface2)' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, minHeight: 24 }}>
                    <glitch-icon name="dark_mode" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>App theme</span>
                    </div>
                  </div>
                  <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                    <div style={{ width: 48, height: 48, borderRadius: 8, background: 'var(--main-dark-theme)', boxShadow: 'inset 0 0 0 1px var(--accent-green)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="dark_mode" size="24" style={{ color: 'var(--main-light-theme)' }} />
                    </div>
                    <div style={{ width: 48, height: 48, borderRadius: 8, background: 'var(--main-light-theme)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="light_mode" size="24" style={{ color: 'var(--main-dark-theme)' }} />
                    </div>
                    <div style={{ width: 48, height: 48, borderRadius: 8, background: 'var(--main-rose-theme)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="light_mode" size="24" style={{ color: 'var(--main-dark-theme)' }} />
                    </div>
                    <div style={{ width: 48, height: 48, borderRadius: 8, background: 'var(--main-cyan-theme)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="light_mode" size="24" style={{ color: 'var(--main-dark-theme)' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <div style={{ height: 24 }} />
            <span style={{ display: 'block', height: 16, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Connection</span>
            <div style={{ height: 12 }} />
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="person_alert" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Share HWID with providers</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Lets providers enforce device limits</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: 'var(--fg)', display: 'flex', justifyContent: 'flex-end', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--bg)' }} />
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="phone_cancel" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Disable UDP</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Breaks QUIC, DoH and WebRTC</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="112" y1="48" x2="432" y2="40" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="112" cy="48" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="397" y1="72" x2="432" y2="96" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="397" cy="72" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="92" x2="432" y2="156" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="92" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="144" x2="432" y2="232" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="144" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="172" x2="432" y2="304" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="172" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="208" x2="432" y2="368" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="208" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="392" y1="360" x2="432" y2="464" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="392" cy="360" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 32, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>section overline</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>12 above the block · blocks 24 apart</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 88, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>block</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface fill · no ring · radius 12, 8 on desktop</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 148, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>row 48</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>from 48 · padding 8 12 · icon 16 · gap 12 · row-title Fira Sans 500 14 · control or chevron on the right</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 224, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>hover · value</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>the chosen value is a second line under the label · surface2 · pressed surface3</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 296, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>line</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1px border, inset 12 from the left edge</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 360, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>tall row</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>padding 12 · label line 24 · control 12 below</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 456, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>row 56</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>second line body-s muted-fg or danger · text wraps, never cut</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Limits</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Facts are grouped into sections with a heading — an overline over one block, 12 above the block, blocks 24 apart — in the popup, on the phone and on desktop. Desktop settings tabs (simple and advanced) draw each section as one block in the tab’s column (NS, NP), rows of 40 (desktop density); the blocks also sit in the desktop drawer, see “desktop”.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>block</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A surface fill, no ring and no shadow: one cue per container — a fill or a ring, never both. Radius 12 on the phone and in the popup, 8 on desktop (--round-card).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>row</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>From 48, and from 56 with a second line (40 and 48 on desktop, padding 4 12); padding 8 12, gap 12. Icon 16, and the label is row-title — Fira Sans 500 14/20 (Tektur is for buttons, tabs and headings); 4 under it, a second line in body-s: the chosen value in muted-fg, or a description in muted-fg (danger when the row is a danger).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On the right, one of: a control (toggler F3, a checkbox, segments of 32 — 28 on desktop, F1 compact) or a chevron 12 in muted-fg at the right inset, on the row’s centre. The value does not sit on the right: it is the second line, and the label keeps the full width.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>wrap</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The label, the value and the description wrap on words and are never cut with an ellipsis: each further line of the label grows the row by 20, of the second line by 16, and the padding above and below stays 8.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>An ellipsis is only for the name of a server, a provider, a device or an app in a list row (F7), never for settings text.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>density</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>In the popup, rows are from 40; on the phone, from 48. With a second line, from 48 and 56. Padding is 4 12 in the popup and 8 12 on the phone. The rest is the same.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>trail</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>› goes to its own screen, ⌄ expands in place, ⌃ is expanded, ↗ leaves the app: to the browser or to system settings (Kill switch, NM2, NM33). There is no chevron pointing left.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>line</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A 1px border between rows, 12 in from the left edge — the row padding — out to the right edge.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>tall</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A large control — themes, scale, Mimic, an open language list — is a tall row of the same block: padding 12, a label line of 24, and the control 12 below it across the full width of the row.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>states</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>hover is surface2, pressed is surface3, and only on a row that navigates or acts (a link, a toggler — the whole row).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>focus is an F1 ring, 2px focus (strong-muted), inside the row (offset −2). disabled is 0.4, with no hover.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>found is the row an action elsewhere led to (Settings in the toast, K50): an accent-bg-blue fill, held 2s after arrival, then fading over 400 ms into calm; a touch or a hover clears it at once. Not surface3 — that is pressed, and the selected row, and it reads as a stuck press. Not a ring — that is keyboard focus. Not yellow — the row is not an error. TV has no kind of its own: the remote’s focus arrives there (proposal B-0460).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>destructive</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The icon and the label are danger (“Exit”). It is the last row of the block, and it opens dialog F13.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>card</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A separate card is only for a thing with its own content and state, never for one setting.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>desktop</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>In the desktop drawer — subscription details, confirming a link, Share — the same blocks as on the phone: one content, and only the container changes (Cross-platform AS10, AS12, AP10, AM12, AM14, AS14, SS5).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>value</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A value row is a fact read off a thing (an address, a resolver), or a setting whose control runs across the row. padding 12; the label is label-s muted-fg on a line of 16, and it wraps;</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>4 below, the value in its own role — an address in code-s fg, wrapping, never cut; or 8 below, a control of 32 across the row.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Actions (ghost icon-btn, 8 apart: show, Copy, share; 32 on the phone, 28 on desktop) sit at the right end of the label line, above the value. The label line takes their height, the label sits on its centre, and the padding on top is 8, so the 48 hit area reaches the edge of the row. The value under it takes the full width of the row.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>facts</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A summary row is several facts of one thing under one entry, when they change together in one panel (the hotspot network, K37: name, password, band). padding 12; one line per fact: the label in label-s muted-fg, in a column as wide as the longest label, then 16 to the value in body 14/20 fg (a code in code 14/20), lines 4 apart. The value wraps in its own column and is not cut.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On the right, one chevron 12 in muted-fg, on the centre of the row. The whole row is one target: hover surface2, pressed surface3, focus a ring inside. The row has no label of its own: the fact labels name it, and the panel name is for the screen reader. A fact that is absent has no line.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Row · states, 1 : 1</span>
        <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', padding: 16, borderRadius: 8, background: 'var(--bg)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>calm</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, background: 'var(--surface2)' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>hover · surface2</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, background: 'var(--surface3)' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>pressed · surface3</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, outline: '2px solid var(--focus)', outlineOffset: -2 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>focus · F1 ring inward</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, opacity: '0.4' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>disabled · 0.4</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0, background: 'var(--accent-bg-blue)' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="language" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Language</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>English</span>
                    </div>
                    <glitch-icon name="keyboard_arrow_down" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>found · accent-bg-blue, Settings in the toast, fades</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="logout" size="16" style={{ color: 'var(--danger)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Exit</span>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>destructive · danger</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 40, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="devices" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>My devices</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>popup · 40</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 48, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="dark_mode" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Theme</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Dark</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>popup · with a description, 48</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Wrap · rows 358, text is never cut</span>
        <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start', padding: 16, borderRadius: 8, background: 'var(--bg)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="person_alert" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Share HWID with providers</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Lets providers enforce device limits</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: 'var(--fg)', display: 'flex', justifyContent: 'flex-end', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--bg)' }} />
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="phone_cancel" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Disable UDP</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Breaks QUIC, DoH and WebRTC</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Xray balancer</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Least ping</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Mihomo balancer</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>URL test</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="mobiledata_arrows" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Background downloads on Wi-Fi only</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>en · the phone’s CONNECTION</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="person_alert" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Передавать HWID провайдерам</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Позволяет провайдерам ограничивать число устройств</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: 'var(--fg)', display: 'flex', justifyContent: 'flex-end', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--bg)' }} />
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="phone_cancel" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Отключить UDP</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Нарушает работу QUIC, DoH и WebRTC</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Балансировщик Xray</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Мин. задержка</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Балансировщик Mihomo</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>URL-тест</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="mobiledata_arrows" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Фоновые загрузки только по Wi-Fi</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>ru · the same rows: the description wraps, the value sits under the label</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="mobiledata_arrows" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Фоновые загрузки геофайлов и подписок только по Wi-Fi</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Загрузки, которые вы запускаете сами, идут по любой сети</span>
                    </div>
                    <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                      <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>a two-line label and a two-line description: row 96</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Value row · subscription details, Cross-platform AS12, AM12, 1 : 1</span>
        <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start', padding: 16, borderRadius: 8, background: 'var(--bg)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: '8px 12px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
                  <div style={{ minHeight: 32, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Address</span>
                    <div style={{ display: 'flex', gap: 8, flexShrink: '0' }}>
                      <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                        <glitch-icon name="visibility" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                      <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                        <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
                      </div>
                    </div>
                  </div>
                  <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)', overflowWrap: 'anywhere' }}>https://spellbox.io/sub/8f3ac91e-2b7d-4c55-9e10-6a4f0d2c7b13</span>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>address shown · actions on the label line, value full width</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Address</span>
                  </div>
                  <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)', overflowWrap: 'anywhere' }}>https://spellbox.io/routing/default.json</span>
                </div>
              </div>
              <div style={{ position: 'relative' }}>
                <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Geoip.dat</span>
                  </div>
                  <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)', overflowWrap: 'anywhere' }}>https://cdn.spellbox.io/geo/geoip.dat</span>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>facts · the value under the label</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Interval</span>
                  </div>
                  <div style={{ display: 'flex', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--surface3)', overflow: 'hidden' }}>
                    <div style={{ flex: '1 1 0', height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--accent-bg-green)', color: 'var(--accent-green)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Auto</div>
                    <div style={{ flex: '1 1 0', height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>1 h</div>
                    <div style={{ flex: '1 1 0', height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>4 h</div>
                    <div style={{ flex: '1 1 0', height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>12 h</div>
                    <div style={{ flex: '1 1 0', height: 32, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>24 h</div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>control across the row · 8 below</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Summary row · hotspot network, Cross-platform K37, HS1, 1 : 1</span>
        <div style={{ display: 'flex', gap: 24, flexWrap: 'wrap', alignItems: 'flex-start', padding: 16, borderRadius: 8, background: 'var(--bg)' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ flex: '1', minWidth: 0, display: 'grid', gridTemplateColumns: 'max-content minmax(0,1fr)', columnGap: 16, rowGap: 4, alignItems: 'baseline' }}>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Network name</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Glitch 7F3A</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Password</span>
                    <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>********</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Band</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Auto</span>
                  </div>
                  <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>three facts · calm</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0, background: 'var(--surface2)' }}>
                  <div style={{ flex: '1', minWidth: 0, display: 'grid', gridTemplateColumns: 'max-content minmax(0,1fr)', columnGap: 16, rowGap: 4, alignItems: 'baseline' }}>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Network name</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Glitch 7F3A</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Password</span>
                    <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>********</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Band</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Auto</span>
                  </div>
                  <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>hover · surface2 across the row</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ flex: '1', minWidth: 0, display: 'grid', gridTemplateColumns: 'max-content minmax(0,1fr)', columnGap: 16, rowGap: 4, alignItems: 'baseline' }}>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Network name</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Glitch hotspot, living room TV 2</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Password</span>
                    <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>********</span>
                  </div>
                  <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>one band — no Band row · the name at the 32-byte limit</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 358 }}>
            <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ flex: '1', minWidth: 0, display: 'grid', gridTemplateColumns: 'max-content minmax(0,1fr)', columnGap: 16, rowGap: 4, alignItems: 'baseline' }}>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Имя сети</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Glitch 7F3A</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Пароль</span>
                    <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>********</span>
                    <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>Диапазон</span>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>5 ГГц</span>
                  </div>
                  <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>ru · the label column follows the longest</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Kinds</span>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 260 }}>
            <div style={{ width: 195, height: 148, boxSizing: 'border-box', padding: 8, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ width: 358, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <span style={{ display: 'block', height: 16, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Connection</span>
                <div style={{ height: 12 }} />
                <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
                  <div style={{ position: 'relative' }}>
                    <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="person_alert" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Share HWID with providers</span>
                          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Lets providers enforce device limits</span>
                        </div>
                        <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, background: 'var(--fg)', display: 'flex', justifyContent: 'flex-end', flexShrink: '0' }}>
                          <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--bg)' }} />
                        </div>
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative' }}>
                    <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                    <div style={{ minHeight: 56, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="globe_2_question" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Disable IPv6</span>
                          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Prevents IPv6 leaks</span>
                        </div>
                        <div style={{ width: 36, height: 20, padding: 2, boxSizing: 'border-box', borderRadius: 999, boxShadow: 'inset 0 0 0 1px var(--muted-fg)', display: 'flex', justifyContent: 'flex-start', flexShrink: '0' }}>
                          <div style={{ width: 16, height: 16, borderRadius: 999, background: 'var(--muted-fg)' }} />
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
                <div style={{ height: 24 }} />
                <div style={{ position: 'relative', width: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
                  <div style={{ position: 'relative' }}>
                    <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="route" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Routing</span>
                        </div>
                        <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Phone Settings · the app</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform NM1, NM2, the Routing screen (NM3, NM6–NM8), Info (IM1)</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 260 }}>
            <div style={{ width: 180, height: 148, boxSizing: 'border-box', padding: 8, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ width: 328, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ position: 'relative', width: 328, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
                  <div style={{ position: 'relative' }}>
                    <div style={{ minHeight: 40, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="devices" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>My devices</span>
                        </div>
                        <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative' }}>
                    <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                    <div style={{ minHeight: 40, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="cart" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Manage subscription</span>
                        </div>
                        <glitch-icon name="arrow_outward" size="12" style={{ color: 'var(--muted-fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative' }}>
                    <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                    <div style={{ minHeight: 40, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="help_center" size="16" style={{ color: 'var(--fg)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Support</span>
                        </div>
                        <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                      </div>
                    </div>
                  </div>
                  <div style={{ position: 'relative' }}>
                    <span style={{ position: 'absolute', zIndex: '1', left: 12, right: 0, top: 0, height: 1, background: 'var(--border)' }} />
                    <div style={{ minHeight: 40, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <glitch-icon name="logout" size="16" style={{ color: 'var(--danger)' }} />
                        <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Exit</span>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Profile and settings · the extension</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E1, E4, D2, D3, D4</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 260 }}>
            <div style={{ width: 180, height: 148, boxSizing: 'border-box', padding: 8, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ width: 328, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ width: 328, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', padding: 12, display: 'flex', flexDirection: 'column', gap: 12 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Authorization code</span>
                    <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
                    </div>
                  </div>
                  <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>**** **** **** ****</span>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Not a block · its own card</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>authorization code E1, subscription summary K11, Geo files K17, rule group K16, connection card K22</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 260 }}>
            <div style={{ width: 268, height: 148, boxSizing: 'border-box', padding: 8, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ width: 504, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <span style={{ display: 'block', height: 16, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Subscription</span>
                <div style={{ height: 12 }} />
                <div style={{ position: 'relative', width: 504, boxSizing: 'border-box', borderRadius: 8, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
                  <div style={{ position: 'relative' }}>
                    <div style={{ padding: '8px 12px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
                      <div style={{ minHeight: 28, display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Address</span>
                        <div style={{ display: 'flex', gap: 8, flexShrink: '0' }}>
                          <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                            <glitch-icon name="visibility_off" size="16" style={{ color: 'var(--fg)' }} />
                          </div>
                          <div style={{ width: 28, height: 28, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                            <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
                          </div>
                        </div>
                      </div>
                      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)', overflowWrap: 'anywhere' }}>https://spellbox.io/********</span>
                    </div>
                  </div>
                </div>
                <div style={{ height: 24 }} />
                <span style={{ display: 'block', height: 16, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Updates</span>
                <div style={{ height: 12 }} />
                <div style={{ position: 'relative', width: 504, boxSizing: 'border-box', borderRadius: 8, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
                  <div style={{ position: 'relative' }}>
                    <div style={{ padding: 12, boxSizing: 'border-box', display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
                      <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                        <span style={{ flex: '1', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Interval</span>
                      </div>
                      <div style={{ display: 'flex', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--surface3)', overflow: 'hidden' }}>
                        <div style={{ flex: '1 1 0', height: 28, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'var(--accent-bg-green)', color: 'var(--accent-green)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Auto</div>
                        <div style={{ flex: '1 1 0', height: 28, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>1 h</div>
                        <div style={{ flex: '1 1 0', height: 28, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>4 h</div>
                        <div style={{ flex: '1 1 0', height: 28, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>12 h</div>
                        <div style={{ flex: '1 1 0', height: 28, padding: '0 12px', boxSizing: 'border-box', display: 'flex', alignItems: 'center', justifyContent: 'center', background: 'transparent', color: 'var(--strong-muted)', font: "500 12px/16px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>24 h</div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Desktop drawer · the app</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS12, AP10 subscription details, AS14 link confirmation, SS5 Share</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Group</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The items of one section share one block — a surface fill with no ring; the section overline stands above it, and the blocks are 24 apart. In the popup the rows are 40, on the phone 48. Rows inside are separated by a border line from the row inset, not by a gap. The row label is Fira Sans 500 14.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Its own card</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A separate card is only for a thing with its own content and state, never for one setting. For example: the authorization code in E1, a subscription summary, Geo files with a download, a rule group.</span>
      </div>
    </div>
  </div>
);
