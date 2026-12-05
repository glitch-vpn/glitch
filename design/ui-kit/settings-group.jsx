// F19. Written by tool/design/cards/apply.py from f19.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F19 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · секции INTERFACE и CONNECTION телефона, Cross-platform NM1</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>overline секции</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>до блока 12 · блоки через 24</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 88, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>блок</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>заливка surface · без кольца · радиус 12, на десктопе 8</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 148, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>строка 48</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>от 48 · padding 8 12 · иконка 16 · gap 12 · row-title Fira Sans 500 14 · справа контрол или шеврон</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 224, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>hover · значение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>выбранное значение — второй строкой под подписью · surface2 · pressed surface3</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 296, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>линия</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>1px border, от левого края на 12</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 360, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>высокая строка</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>padding 12 · строка подписи 24 · контрол через 12</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 456, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>строка 56</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>вторая строка body-s muted-fg или danger · текст переносится, не обрезается</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Сведения группируются в секции с заголовком — overline над одним блоком, до блока 12, блоки через 24 — в попапе, на телефоне и на desktop. Вкладки настроек desktop (simple и advanced) рисуют каждую секцию одним блоком в колонке вкладки (NS, NP), строки по 40 (density desktop); блоки стоят и в дровере desktop, см. «desktop».</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>block</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Заливка surface без кольца и тени: один признак на контейнер — заливка или кольцо, никогда оба. Радиус 12 на телефоне и в попапе, 8 на десктопе (--round-card).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>row</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>От 48, со второй строкой от 56 (на десктопе 40 и 48, padding 4 12); padding 8 12, gap 12. Иконка 16, подпись row-title — Fira Sans 500 14/20 (Tektur — у кнопок, вкладок и заголовков); через 4 под ней вторая строка body-s: выбранное значение muted-fg или описание muted-fg (danger у опасности).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Справа одно из: контрол (тоглер F3, чекбокс, сегменты 32 — на десктопе 28, F1 compact) или шеврон 12 muted-fg у правого отступа — по центру строки. Значение справа не стоит: оно второй строкой, и подпись держит всю ширину.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>wrap</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Подпись, значение и описание переносятся по словам и никогда не обрезаются многоточием: каждая следующая строка подписи растит строку на 20, второй строки — на 16, padding сверху и снизу остаётся 8.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Многоточие — только у имени сервера, провайдера, устройства или приложения в строке списка (F7), не у текста настроек.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>density</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>В попапе строки от 40, на телефоне от 48; со второй строкой — от 48 и 56; padding 4 12 в попапе, 8 12 на телефоне. Остальное одинаково.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>trail</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>› — переход на свой экран, ⌄ — раскрывается на месте, ⌃ — раскрыто, ↗ — уводит из приложения: в браузер или в системные настройки (Kill switch, NM2, NM33). Шеврона влево нет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>line</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>1px border между строками, от левого края на 12 — padding строки, до правого края.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>tall</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Крупный контрол — темы, масштаб, Mimic, раскрытый список языков — высокая строка того же блока: padding 12, строка подписи 24, контрол через 12 под ней во всю ширину строки.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>states</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>hover — surface2, pressed — surface3, только у строки, что ведёт или действует (переход, тоглер — по всей строке).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>focus — кольцо F1 2px focus (strong-muted) внутрь строки (offset −2). disabled — 0.4, без hover.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>found — строка, к которой привело действие из другого места (Change в тосте, K50): заливка accent-bg-blue, 2 с после прихода, затем тает за 400 мс в calm; касание или наведение снимают её сразу. Не surface3 — то pressed и выбранная строка, читается как залипшее нажатие; не кольцо — то фокус клавиатуры; не жёлтый — строка не ошибка. На TV своего вида нет: туда приходит фокус пульта (proposal B-0460).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>destructive</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Иконка и подпись danger («Выйти»). Последняя строка блока; открывает диалог F13.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>card</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Отдельная карточка — только у вещи со своим содержимым и состоянием, никогда у одной настройки.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>desktop</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>В дровере desktop — детали подписки, подтверждение ссылки, Share — те же блоки, что на телефоне: одно содержимое, меняется только контейнер (Cross-platform AS10, AS12, AP10, AM12, AM14, AS14, SS5).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>value</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Строка-значение — факт, прочитанный у вещи (адрес, резолвер), или настройка с контролом во всю строку. padding 12; подпись label-s muted-fg в строке 16, переносится;</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>через 4 значение в своей роли — адрес code-s fg, с переносом, без обрезки; или через 8 контрол 32 во всю строку.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Действия (ghost icon-btn через 8: показать, копировать, поделиться; 32 на телефоне, 28 на десктопе) — в правом конце строки подписи, над значением: строка подписи берёт их высоту, подпись по её центру, padding сверху 8 — зона касания 48 доходит до края строки. Значение под ней занимает всю ширину строки.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>facts</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Строка-сводка — несколько фактов одной вещи под одним входом, когда они меняются вместе в одной панели (сеть точки доступа K37: имя, пароль, диапазон). padding 12; строка на факт: подпись label-s muted-fg в колонке по самой длинной подписи, через 16 значение body 14/20 fg (код — code 14/20), строки через 4; значение переносится в своей колонке, не обрезается.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Справа один шеврон 12 muted-fg по центру строки; вся строка — одна цель: hover surface2, pressed surface3, focus — кольцо внутрь. Своей подписи у строки нет: её называют подписи фактов, имя панели — для экранного диктора. Отсутствующий факт — нет и его строки.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Строка · состояния, 1 : 1</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>focus · кольцо F1 внутрь</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>found · accent-bg-blue, тает</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 48, padding: '8px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="logout" size="16" style={{ color: 'var(--danger)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Выйти</span>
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
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Мои устройства</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>попап · 40</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 264 }}>
            <div style={{ position: 'relative', width: 264, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', overflow: 'hidden', display: 'flex', flexDirection: 'column', flexShrink: '0' }}>
              <div style={{ position: 'relative' }}>
                <div style={{ minHeight: 48, padding: '4px 12px', boxSizing: 'border-box', display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: 12, minWidth: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 12, minWidth: 0 }}>
                    <glitch-icon name="dark_mode" size="16" style={{ color: 'var(--fg)' }} />
                    <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 4 }}>
                      <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Тема</span>
                      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', overflowWrap: 'break-word', minWidth: 0 }}>Dark</span>
                    </div>
                    <glitch-icon name="arrow_forward_ios" size="12" style={{ color: 'var(--muted-fg)' }} />
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>попап · с описанием 48</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Перенос · строки 358, текст не обрезается</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>en · CONNECTION телефона</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>ru · те же строки: описание переносится, значение под подписью</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>подпись в две строки и описание в две: строка 96</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Строка-значение · детали подписки, Cross-platform AS12, AM12, 1 : 1</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>адрес показан · действия в строке подписи, значение во всю ширину</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>факты · значение под подписью</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>контрол во всю строку · через 8</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Строка-сводка · сеть точки доступа, Cross-platform K37, HS1, 1 : 1</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>три факта · calm</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>hover · surface2 на всю строку</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>один диапазон — строки Band нет · имя у предела 32 байт</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>ru · колонка подписей по самой длинной</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Виды</span>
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Настройки телефона · приложение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform NM1, NM2, экран Routing (NM3, NM6–NM8), Info (IM1)</span>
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
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Мои устройства</span>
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
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Управление подпиской</span>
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
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)', overflowWrap: 'break-word', minWidth: 0 }}>Поддержка</span>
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
                          <span style={{ font: "500 14px/20px 'Fira Sans',sans-serif", color: 'var(--danger)', overflowWrap: 'break-word', minWidth: 0 }}>Выйти</span>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Профиль и настройки · расширение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New E1, E4, D2, D3, D4</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8, width: 260 }}>
            <div style={{ width: 180, height: 148, boxSizing: 'border-box', padding: 8, borderRadius: 8, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden' }}>
              <div style={{ width: 328, transform: 'scale(0.5)', transformOrigin: '0 0' }}>
                <div style={{ width: 328, boxSizing: 'border-box', borderRadius: 12, background: 'var(--surface)', padding: 12, display: 'flex', flexDirection: 'column', gap: 12 }}>
                  <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                    <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Код авторизации</span>
                    <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                      <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
                    </div>
                  </div>
                  <span style={{ font: "400 14px/20px 'JetBrains Mono',monospace", letterSpacing: '0.03em', color: 'var(--fg)' }}>**** **** **** ****</span>
                </div>
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Не блок · своя карточка</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>код авторизации E1, сводка подписки K11, Geo files K17, группа правил K16, карточка подключения K22</span>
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Дровер desktop · приложение</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Cross-platform AS12, AP10 детали подписки, AS14 подтверждение ссылки, SS5 Share</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Группа</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Пункты одной секции делят один блок — заливку surface без кольца; overline секции стоит над ним, блоки — через 24. В попапе строки 40, на телефоне 48. Строки внутри разделены линией border от отступа строки, а не промежутком. Подпись строки — Fira Sans 500 14.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Своя карточка</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Отдельная карточка — только для вещи со своим содержимым и состоянием, никогда для одной настройки. Например: код авторизации в E1, сводка подписки, Geo files с загрузкой, группа правил.</span>
      </div>
    </div>
  </div>
);
