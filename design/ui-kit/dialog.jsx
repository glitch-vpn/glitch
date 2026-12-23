// F13. Written by tool/design/cards/apply.py from f13.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F13 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Anatomy · Extension New E3b, popup 360 × 600</span>
        <div style={{ position: 'relative', width: 720, height: 648, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 32, top: 24, width: 360, height: 600, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)' }}>
            <div style={{ height: 48, background: 'var(--surface)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 16px' }}>
              <glitch-icon name="arrow_back" size="24" style={{ color: 'var(--fg)' }} />
              <div style={{ width: 112, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              <div style={{ flex: '1' }} />
              <div style={{ width: 28, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
            </div>
            <div style={{ position: 'absolute', left: 16, right: 16, top: 64, display: 'flex', flexDirection: 'column', gap: 8 }}>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="extension" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
              </div>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="smartphone" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
              </div>
              <div style={{ height: 56, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px' }}>
                <glitch-icon name="send" size="16" style={{ color: 'var(--strong-muted)' }} />
                <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: 152, height: 6, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <glitch-icon name="more_vert" size="16" style={{ color: 'var(--muted-fg)' }} />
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
            <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center', padding: 16 }}>
              <div style={{ width: '100%', borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="delete_forever" size="24" style={{ color: 'var(--accent-pink)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Delete device?</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>The device leaves the account and its slot is freed.</span>
                <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8, padding: 12, borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', minWidth: 0 }}>
                  <glitch-icon name="smartphone" size="16" style={{ color: 'var(--muted-fg)', marginTop: 2 }} />
                  <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>Mom’s phone</span>
                    <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: '2', overflow: 'hidden' }}>Samsung Galaxy S24 Ultra Enterprise Edition, Android 14</span>
                  </div>
                </div>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                  <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                    <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                  </div>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Delete</div>
                </div>
              </div>
            </div>
          </div>
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="332" y1="84" x2="432" y2="60" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="332" cy="84" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="376" y1="168" x2="432" y2="132" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="376" cy="168" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="112" y1="196" x2="432" y2="208" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="112" cy="196" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="240" y1="248" x2="432" y2="284" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="240" cy="248" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="362" y1="286" x2="432" y2="344" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="362" cy="286" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="364" y1="360" x2="432" y2="404" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="364" cy="360" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="364" y1="440" x2="432" y2="496" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="364" cy="440" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="137" y1="462" x2="432" y2="572" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="137" cy="462" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 52, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, flat, no blur · a tap does nothing</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 124, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>card</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>centred · radius 16 · surface · ring 1 border · no shadow · padding 24 · gap 16 · column width − 16 each side</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 200, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>icon</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>box 40 r8 · glyph 24 · destructive: accent-bg-pink + accent-pink · neutral: surface2 + fg</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 276, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>title</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title 16/24 · a question with a verb · up to 2 lines, never cut</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 336, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>body</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>body 14/20 · muted-fg · the consequence, never “Are you sure?”</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 396, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scope</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>optional · name in fg, one line; model below in muted-fg, up to 2 lines · icon 16 · bg, ring border, radius 12, padding 12</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 488, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>actions</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>two equal F1 buttons, gap 12 · Cancel on the left, the verb on the right (danger; neutral uses primary)</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 564, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>focus</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>on Cancel: Enter presses Cancel · Tab and arrows stay in dialog</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 24 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Limits</span>
          <div style={{ display: 'grid', gridTemplateColumns: '80px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Destructive: an irreversible action, or losing work already done — icon accent-pink on accent-bg-pink, the verb is a danger button.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Neutral confirmation: the action does not destroy anything, but the person accepts the consequence first — changing the look closes the app (NM35). The icon has no color — fg on surface2, the verb is F1 primary. The rest matches the destructive kind.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>App news with an outbound link (approved 2026-12-04 B-0149, Cross-platform K47): a new version has arrived. Icon download — fg on surface2; a security fix uses the warning tone: shield_lock in warning-mark on accent-bg-yellow, and an F5 warning first in the content. The title is what arrived, not a question (“Glitch VPN 1.4.0”); under it the installed version, release notes up to 400 characters, and a line saying where the verb goes (body-s muted-fg). The verb Update is F1 secondary and opens Google Play or the release page: no heavier than “Later”, primary is not used (B-0654). A GitHub build on Android (approved 2026-12-04 B-0149) downloads the release itself: the line above the buttons is the state: while loading, a K17 bar with megabytes, “Later” becomes “Cancel”, and the verb stays disabled until the end; a failure is that line in danger-fg and Try again.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Everything else is a sheet (F6) or a drawer (F12).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>title</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A question with a verb: “Sign out?”, “Delete device?”, “Stop adding?”.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The body names the consequence — never “Are you sure?”.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Wraps, up to 2 lines, never cut.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Dialog in the popup, title 280 = 328 − 2 × 24: up to 28 characters a line, up to 2 lines — 56 for the title.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Dialog on the phone, title 310 = 358 − 2 × 24: up to 32 characters a line, up to 2 lines — 64 for the title.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Dialog on desktop, title 352 = 400 − 2 × 24: up to 36 characters a line, up to 2 lines — 72 for the title.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Localized titles are written to the budget. At a large text size the title takes the lines it needs (approved 2026-12-22, #909).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>exit</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Closing a sheet or a drawer — ×, Esc, the scrim, a swipe — after useful unfinished work (the link is in and checked, the servers are in, “Add” was not pressed) opens “Stop adding?”. With no such work the close is instant.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>EN: “Stop adding?” · “Nothing will be saved.” · Cancel · Stop (danger).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>address</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>An outbound link (approved 2026-12-04 B-0651, Cross-platform K48): a neutral “Open this link?” before opening a link from a provider’s text — icon arrow_outward; the scope is the host on its own line, row-title fg, wrapping on the dots and never cut, with the full address in code-s strong-muted under it.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On every shell the address wraps by token — 1 line, 2, then 2.5 lines with a scroll downward and a 4 divider thumb. The address scrolls, not the dialog.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Open is F1 secondary, like Update on the news: it leaves the app and is no heavier than “Cancel”. http — the unencrypted mark K8 after the host. TV is not a dialog: its own screen with a QR (K48).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>steps</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A confirmation that takes two steps (approved 2026-12-10 B-0701, Cross-platform K15): the step indicator stands over the icon, the first run’s (K44) — one 4 bar per step, gap 8, sharing the width, the steps reached in accent-green, the rest surface3.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The second step replaces the first in the same card, never a dialog over a dialog: the bars fill, the title, body and buttons change, the card stays centred.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A keep (a change that undoes itself unless kept, as Windows asks after a display change): the title asks to keep it, the body counts the seconds down in words, the number in fg with tabular figures, once a second with no motion, so Reduce motion draws it as it is. Cancel’s place holds the undo («Turn off»), the verb is «Keep»; Esc and the focus’s Enter undo, and the time running out undoes too.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>actions</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Two buttons of equal width: “Cancel” on the left, the verb on the right — on every OS; the verb is danger, and on a neutral dialog it is primary; a verb that leaves the app (news, an outbound link) is secondary. No third button and no ×.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A label that does not fit its half (approved 2026-12-22, #909): the two stand one above the other, the verb on top, “Cancel” under it, 8 apart (F1, “A label that does not fit”; Cross-platform NM66).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>dismiss</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>“Cancel”, Esc, system back. A tap on the scrim does nothing.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>focus</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On “Cancel”: Enter presses Cancel. Tab and the arrows stay inside the dialog.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>size</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Popup and phone: the column width minus 16 on each side.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Desktop: 400 at any window width. The window top-bar sits outside the scrim: add and notices are disabled at 0.4, the window buttons stay live. The rail, the body, the status bar and an open drawer sit under the scrim.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Height follows the content, with no inner scroll; only a short screen or a large text size scrolls what the card says, and its buttons stay (approved 2026-12-22, #909). If it does not fit at the ordinary size, it is not a dialog. The notes of a new version therefore stay inside a budget of 400 characters.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>look</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The scrim is a flat overlay, with no blur. The card has no shadow: the ring is enough.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>stacking</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A dialog never opens over a dialog. Over a sheet or a drawer, it can.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>after</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Focus returns to the element that opened the dialog.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>motion</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>See F14.</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Platforms</span>
          <div style={{ display: 'grid', gridTemplateColumns: '152px minmax(0,1fr) 136px', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>where</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>width</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>centred in</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>popup 360×600</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>328 = 360 − 2 × 16</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the popup</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>phone 390×844</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>358 = 390 − 2 × 16</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the screen</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>desktop 744 / 1180</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>400</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the area under the top-bar</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>tablet, both orientations</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>358, as on the phone</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the screen</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Desktop · Cross-platform AS7, simple window 744 × 730, scale 0.5</span>
          <div style={{ position: 'relative', width: 642, height: 416, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
            <div style={{ position: 'absolute', left: 24, top: 24, width: 372, height: 365 }}>
              <div style={{ width: 744, height: 730, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ position: 'relative', width: 744, height: 730, borderRadius: 16, overflow: 'hidden', background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column' }}>
                  <div style={{ position: 'relative', height: 40, flexShrink: '0', background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'flex-end' }}>
                    <div style={{ position: 'absolute', left: 56, right: 0, top: 0, bottom: 0, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      <div style={{ width: 72, height: 12, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                    </div>
                    <div style={{ display: 'flex', gap: 8, marginRight: 24, opacity: '0.4' }}>
                      <div style={{ width: 28, height: 28, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="add" size="16" style={{ color: 'var(--strong-muted)' }} />
                      </div>
                      <div style={{ width: 28, height: 28, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="notifications" size="16" style={{ color: 'var(--strong-muted)' }} />
                      </div>
                    </div>
                    <div style={{ width: 46, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      <svg width="10" height="10" viewBox="0 0 10 10" style={{ display: 'block', color: 'var(--fg)' }}>
                        <path d="M0 4.5h10" stroke="currentColor" fill="none" />
                      </svg>
                    </div>
                    <div style={{ width: 46, height: 40, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                      <svg width="10" height="10" viewBox="0 0 10 10" style={{ display: 'block', color: 'var(--fg)' }}>
                        <path d="M.5 .5l9 9M9.5 .5l-9 9" stroke="currentColor" fill="none" />
                      </svg>
                    </div>
                  </div>
                  <div style={{ position: 'relative', flex: '1', minHeight: 0, background: 'var(--surface)' }}>
                    <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: 56, boxSizing: 'border-box', padding: 8, background: 'var(--surface)', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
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
                    <div style={{ position: 'absolute', left: 56, top: 0, right: 0, bottom: 0, overflow: 'hidden', background: 'var(--bg)', borderRadius: '16px 0 0 16px' }}>
                      <div style={{ position: 'absolute', left: 0, top: 0, bottom: 0, width: 688, transform: 'translateX(-147.5px)', display: 'flex', flexDirection: 'column', alignItems: 'center', paddingTop: 80, gap: 24 }}>
                        <div style={{ width: 180, height: 180, borderRadius: 999, background: 'var(--accent-bg-blue)', boxShadow: '0 0 0 1px var(--border)' }} />
                        <div style={{ width: 120, height: 10, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                        <div style={{ width: 361, height: 12, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                        <div style={{ width: 152, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      </div>
                      <div style={{ position: 'absolute', inset: 0, display: 'flex' }}>
                        <div style={{ flex: '1', minWidth: 0, background: 'var(--overlay)' }} />
                        <div style={{ width: 536, flexShrink: '0', height: '100%', background: 'var(--surface)', boxShadow: 'inset 1px 1px 0 0 var(--border),inset 0 -1px 0 0 var(--border)', padding: '12px 16px', display: 'flex', flexDirection: 'column' }}>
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
                              <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                              <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                            </div>
                            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Subscription checked, 24 servers ready to add</span>
                            <div style={{ flexShrink: '0' }}>
                              <div style={{ minHeight: 32, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--strong-muted)', padding: '8px 12px', display: 'flex', alignItems: 'center', font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>
                                <span>https://spellbox.io/sub/8f3ac91e</span>
                              </div>
                            </div>
                            <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                              <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                                <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ width: 140, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ flex: '1' }} />
                                <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                              </div>
                              <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                                <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ width: 176, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ flex: '1' }} />
                                <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                              </div>
                              <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                                <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ width: 212, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ flex: '1' }} />
                                <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                              </div>
                              <div style={{ height: 40, borderRadius: 12, display: 'flex', alignItems: 'center', gap: 12, padding: '0 12px', flexShrink: '0' }}>
                                <div style={{ width: 24, height: 16, borderRadius: 4, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ width: 160, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                                <div style={{ flex: '1' }} />
                                <div style={{ width: 32, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                              </div>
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
                  </div>
                  <div style={{ height: 40, flexShrink: '0', background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 16px' }}>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 24 }}>
                      <div style={{ width: 52, height: 8, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0' }} />
                      <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: 88, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ width: 112, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ position: 'absolute', left: 0, right: 0, top: 40, bottom: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                      <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                        <glitch-icon name="playlist_remove" size="24" style={{ color: 'var(--accent-pink)' }} />
                      </div>
                      <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Stop adding?</span>
                      <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Nothing will be saved.</span>
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                        <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                          <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                        </div>
                        <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Stop</div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
              <line x1="340" y1="34" x2="420" y2="36" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="340" cy="34" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="370" y1="120" x2="420" y2="112" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="370" cy="120" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="310" y1="214" x2="420" y2="176" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="310" cy="214" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
              <line x1="48" y1="300" x2="420" y2="260" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
              <circle cx="48" cy="300" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            </svg>
            <div style={{ position: 'absolute', left: 428, top: 28, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>top-bar outside scrim</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>add and notices blocked — 0.4 · window buttons stay live</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 104, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>drawer under scrim</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F12 after useful work · stays open</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 168, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog 400</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>centred in the area under the top-bar · at any window width</span>
            </div>
            <div style={{ position: 'absolute', left: 428, top: 252, width: 200, display: 'flex', flexDirection: 'column', gap: 4 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>scrim</span>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, flat · rail, body, status bar and drawer — under it</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Stop adding? · dismiss after useful work</span>
          <div style={{ position: 'relative', width: 448, height: 416, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
            <div style={{ position: 'relative' }}>
              <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
                <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                  <glitch-icon name="playlist_remove" size="24" style={{ color: 'var(--accent-pink)' }} />
                </div>
                <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Stop adding?</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Nothing will be saved.</span>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                  <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                    <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                  </div>
                  <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Stop</div>
                </div>
              </div>
            </div>
            <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 400</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Neutral confirmation · Cross-platform NM35, change of look</span>
        <div style={{ position: 'relative', width: 406, height: 360, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="visibility_off" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Switch to Fast Weather?</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>The app closes. The VPN stays on.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Switch</div>
              </div>
            </div>
          </div>
          <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 358</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>News with an outbound link · Cross-platform K47, a new version and a security fix · approved 2026-12-04 B-0149</span>
        <div style={{ position: 'relative', width: 812, height: 440, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="download" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Glitch VPN 1.4.0</span>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)' }}>Installed</span>
                <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>1.0.1</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Auto picks the fastest server sooner after a network change.</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>A slow subscription no longer holds up the update of the others.</span>
              </div>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Opens Google Play.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Later</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Update</div>
              </div>
            </div>
          </div>
          <div style={{ position: 'relative' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--accent-bg-yellow)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="shield_lock" size="24" style={{ color: 'var(--warning-mark)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Glitch VPN 1.4.1</span>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, padding: 12, borderRadius: 12, background: 'var(--accent-bg-yellow)', boxShadow: 'inset 0 0 0 1px var(--warning-mark)' }}>
                <glitch-icon name="warning" size="16" style={{ color: 'var(--warning-mark)' }} />
                <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--warning-fg)' }}>This version fixes a security issue.</span>
              </div>
              <div style={{ display: 'flex', alignItems: 'baseline', gap: 8 }}>
                <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--muted-fg)' }}>Installed</span>
                <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)' }}>1.0.1</span>
              </div>
              <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Auto picks the fastest server sooner after a network change.</span>
                <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>A slow subscription no longer holds up the update of the others.</span>
              </div>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Opens the release on GitHub.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Later</div>
                </div>
                <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Update</div>
              </div>
            </div>
          </div>
          <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 358</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Two steps, the second a keep with a countdown · Cross-platform K15, NS25 and NS28 · approved 2026-12-10 B-0701</span>
        <div style={{ position: 'relative', width: 928, height: 440, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 32 }}>
          <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
          <div style={{ position: 'relative' }}>
            <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ display: 'flex', gap: 8 }}>
                <div style={{ width: 'auto', height: 4, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0', flex: '1 1 0' }} />
                <div style={{ width: 'auto', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0', flex: '1 1 0' }} />
              </div>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="block" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Turn on kill switch?</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Apps reach the internet only through the VPN, even after you disconnect or restart. Glitch also launches at sign-in. If the app does not open, search the Start menu for Kill switch.</span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Cancel</div>
                </div>
                <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Turn on</div>
              </div>
            </div>
          </div>
          <div style={{ position: 'relative' }}>
            <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, textAlign: 'left' }}>
              <div style={{ display: 'flex', gap: 8 }}>
                <div style={{ width: 'auto', height: 4, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0', flex: '1 1 0' }} />
                <div style={{ width: 'auto', height: 4, borderRadius: 999, background: 'var(--accent-green)', flexShrink: '0', flex: '1 1 0' }} />
              </div>
              <div style={{ width: 40, height: 40, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <glitch-icon name="block" size="24" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Keep kill switch on?</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>
                {'Turns off in '}
                <span style={{ color: 'var(--fg)', fontVariantNumeric: 'tabular-nums' }}>12 seconds</span>
                {' unless you keep it.'}
              </span>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
                <div style={{ borderRadius: 8, outline: '2px solid var(--focus)', outlineOffset: 2 }}>
                  <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Turn off</div>
                </div>
                <div style={{ height: 32, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Keep</div>
              </div>
            </div>
          </div>
          <span style={{ position: 'absolute', left: 16, top: 16, font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1 : 1 · 400</span>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Title — wrap and character budget</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>The title wraps, up to 2 lines, and is never cut. The budget is the title width ÷ the average advance of Tektur 400 16, floored to a multiple of 4. The average is a measurement of five Russian titles and five English ones, spaces included: total width ÷ glyph count, 9.26 px for Cyrillic against 8.10 for Latin, so the count uses Cyrillic. Localized titles are written to the budget — rephrase the line, do not shrink the type size.</span>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ width: 328, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 328, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Delete the device “Mom’s phone” from this account now?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog in the popup, 328 · title 280</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>up to 28 characters a line, up to 2 lines — 56 for the title. Specimen — 54 characters, 2 lines.</span>
          </div>
          <div style={{ width: 358, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 358, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Delete the “Spellbox Premium” subscription and all its servers?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog on the phone, 358 · title 310</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>up to 32 characters a line, up to 2 lines — 64 for the title. Specimen — 63 characters, 2 lines.</span>
          </div>
          <div style={{ width: 400, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 400, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 24px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Close without adding the subscription and the servers it checked?</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>dialog on desktop, 400 · title 352</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>up to 36 characters a line, up to 2 lines — 72 for the title. Specimen — 65 characters, 2 lines.</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Kinds</span>
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="logout" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Destructive</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E2 · sign out</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="delete_forever" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'flex-start', gap: 4, padding: 8 }}>
                    <glitch-icon name="smartphone" size="12" style={{ color: 'var(--muted-fg)' }} />
                    <div style={{ flex: '1', display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <div style={{ width: '44%', height: 4, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                      <div style={{ width: '90%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '60%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Destructive + scope</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E3b · delete a device</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 24, display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 12px' }}>
                <div style={{ width: 20, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 28, height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)' }} />
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 232, borderRadius: '16px 16px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border),inset 0 1px 0 0 var(--divider)', padding: '4px 8px 8px', display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ width: 32, height: 4, borderRadius: 999, background: 'var(--divider)', opacity: '0.8', alignSelf: 'center' }} />
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, minHeight: 20 }}>
                  <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 80, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                </div>
                <div style={{ display: 'flex', gap: 4 }}>
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--accent-blue)' }} />
                  <div style={{ flex: '1', height: 4, borderRadius: 999, background: 'var(--surface3)' }} />
                </div>
                <div style={{ height: 24, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', padding: '0 8px' }}>
                  <div style={{ width: '70%', height: 4, borderRadius: 999, background: 'var(--strong-muted)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
                <div style={{ height: 20, borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--surface3)', display: 'flex', alignItems: 'center', gap: 4, padding: '0 4px' }}>
                  <div style={{ width: 12, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  <div style={{ width: '40%', height: 4, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                </div>
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--accent-bg-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="playlist_remove" size="16" style={{ color: 'var(--accent-pink)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--surface)', boxShadow: '0 0 0 1px var(--accent-pink)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--accent-pink-fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--accent-pink)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Dismiss after useful work</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS7 (drawer), AM7 (sheet) · “Stop adding?”</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 196, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <div style={{ width: 24, height: 24, borderRadius: 8, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                    <glitch-icon name="visibility_off" size="16" style={{ color: 'var(--fg)' }} />
                  </div>
                  <div style={{ width: '62%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                    <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                  </div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                    <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                      <div style={{ width: 28, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Neutral confirmation</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform NM35 · change of look · icon with no color, verb primary</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 224 }}>
            <div style={{ position: 'relative', width: 220, height: 300, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', boxShadow: '0 0 0 1px var(--border)' }}>
              <div style={{ height: 32, background: 'var(--surface)', display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '0 8px' }}>
                <div style={{ width: 56, height: 8, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ width: 12, height: 12, borderRadius: 999, background: 'var(--accent-bg-green)' }} />
              </div>
              <div style={{ position: 'absolute', left: 8, right: 8, top: 40, display: 'flex', flexDirection: 'column', gap: 8 }}>
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                <div style={{ height: 32, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', left: 0, right: 0, bottom: 8, display: 'flex', justifyContent: 'center' }}>
                <div style={{ height: 32, width: 152, borderRadius: 999, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
              </div>
              <div style={{ position: 'absolute', inset: 0, background: 'var(--overlay)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <div style={{ width: 188, borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column', position: 'relative' }}>
                  <div style={{ aspectRatio: '16/9', background: 'repeating-linear-gradient(135deg,var(--surface2) 0 4px,var(--surface3) 4px 8px)' }} />
                  <div style={{ position: 'absolute', top: 8, right: 8 }}>
                    <div style={{ width: 20, height: 20, borderRadius: 4, background: 'var(--surface2)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                    </div>
                  </div>
                  <div style={{ padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
                    <div style={{ width: '74%', height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                    <div style={{ display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <div style={{ width: '100%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                      <div style={{ width: '64%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                    </div>
                    <div style={{ margin: '4px 4px 0' }}>
                      <div style={{ height: 24, width: '100%', borderRadius: 4, background: 'var(--bg)', boxShadow: '2px 2px 0 0 var(--accent-green),0 -2px 0 0 var(--accent-blue),-2px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                        <div style={{ width: 60, height: 4, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Banner · promo, the exception</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New G9 · × tonal icon-btn 32 in the corner — a plate over the picture, Esc and a click on the scrim · picture on top · no shadow</span>
          </div>
        </div>
      </div>
    </div>
  </div>
);
