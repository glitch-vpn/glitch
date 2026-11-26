// F20. Written by tool/design/cards/apply.py from f20.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F20 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · шторка «Scan QR code», Cross-platform AM8, AM32</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>шапка</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>шторка F6 без × · qr_scan и «Scan QR code»; из формы — ← на месте иконки</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 120, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>камера</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>квадрат во всю колонку · радиус 12 · кольцо border · фон bg</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 208, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>рамка наведения</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>240 · кольцо 1px accent-blue · радиус 12 · по центру</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 432, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>строка</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>через 8 · body-s по центру · зарезервирована · «Not a Glitch code» в danger-fg</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Только телефон. Один сканер на всё, что телефон читает: шторка F6 без × «Scan QR code» (иконка qr_scan). Её открывают QR верхней панели (K1, AM8), а QR рядом с Paste в K7 и ссылка «Scan QR code» в Send to TV и Receive from TV — шагом глубже, с ← обратно (AM34). На desktop и в расширении сканера нет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>view</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Квадрат во всю колонку шторки (358), радиус 12, кольцо 1px border, фон bg; изображение камеры заполняет квадрат.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>framing</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Рамка наведения 240 по центру: кольцо 1px accent-blue, радиус 12. Поверх изображения больше ничего не рисуется.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>message</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Через 8 под камерой одна строка body-s по центру, всегда зарезервирована: пустая, пока камера читает. Код, который не принадлежит приложению, — «Not a Glitch code» в danger-fg, камера читает дальше (AM32); строка уходит с кодом приложения и с закрытием шторки. Зарезервирована, чтобы шторка не прыгала, когда камера видит чужие QR подряд.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>read</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Прочитанное идёт через тот же разбор, что ссылка извне, и шторку сменяет контейнер назначения: конфиг или подписка — подтверждение K7 (AM10, AM16; сырой конфиг — шаг 2.1 или 2.2), код ТВ — Send to TV или Receive from TV со связью (AM25, DM7), профиль маршрутизации — импорт (AM11).</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Футера и кнопок нет: сканер ничего не хранит и не отправляет, у каждого места назначения своя кнопка.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>in place</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Что прочитанное вызвало, встаёт на место камеры, разложенное как denied: открытие связи с ТВ и её сбой с F1 secondary «Scan again», который возвращает камеру (K38: AM33, AM27, AM28). Квадрат держит размер — шторка не двигается.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>denied</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Без доступа к камере изображения нет: как пустое состояние K3 — qr_scan 32 muted-fg, через 12 «Camera access is off» body strong-muted, через 24 F1 secondary «Allow access».</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>«Allow access» запрашивает доступ снова; доступ, запрещённый навсегда, — открывает системные настройки приложения той же кнопкой (AM9).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>unavailable</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Камеры нет или её держит другое приложение: то же, что denied, без «Allow access» — qr_scan 32 muted-fg и через 12 «Camera is unavailable» body strong-muted (AM19). Выход — свайп, «назад», скрим, а из формы — ←.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Состояния · 1 : 1</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>scanning · рамка наведения, AM8</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>не код приложения · камера читает, AM32</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>на месте камеры · сбой после скана, AM27</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>denied · нет доступа к камере, AM9</span>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unavailable · камеры нет или она занята, AM19</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Одна камера</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>QR сам говорит, что он такое: одна шторка читает всё и ведёт туда, куда ведёт код, — как системная камера по ссылке. Отвергнуто: камера в каждом потоке — три камеры для одного кода и отказ коду «не того» потока.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Без кнопок</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Под камерой только строка сообщения. Ввод руками — в самих местах назначения: поле K7, поля Address и Code. Отвергнуто: «Enter manually» и Paste под камерой — сканер с верхней панели не знает, что вводить.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Без доступа</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Вместо изображения — пустое состояние с «Allow access»: оно спрашивает доступ снова, а после отказа навсегда ведёт в системные настройки. Камера недоступна — то же без кнопки.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Где</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Только телефон. Компоненты — CameraView (children — то, что на месте камеры), QrScanner и QrScanSheet в design/cross-platform/system/F20-camera.jsx.</span>
      </div>
    </div>
  </div>
);
