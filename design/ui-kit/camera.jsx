// F20. Written by tool/design/cards/apply.py from f20.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F20 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · шаг 1 добавления со сканером, Cross-platform AM8</span>
        <div style={{ position: 'relative', width: 760, height: 520, borderRadius: 8, background: 'var(--bg)', overflow: 'hidden', flexShrink: '0' }}>
          <div style={{ position: 'absolute', left: 24, top: 24 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <div style={{ width: 240, height: 240, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--accent-blue)' }} />
              </div>
              <div style={{ width: 358, boxSizing: 'border-box', paddingLeft: 3, display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ height: 40, width: 303, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Enter manually</div>
                <div style={{ height: 40, width: 40, borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <glitch-icon name="content_paste" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
          </div>
          <svg width="100%" height="100%" style={{ position: 'absolute', left: 0, top: 0, overflow: 'visible', pointerEvents: 'none' }}>
            <line x1="397" y1="64" x2="432" y2="48" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="397" cy="64" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="338" y1="140" x2="432" y2="136" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="338" cy="140" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="300" y1="434" x2="432" y2="360" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="300" cy="434" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
            <line x1="397" y1="434" x2="432" y2="456" style={{ stroke: 'var(--muted-fg)', strokeWidth: '1' }} />
            <circle cx="397" cy="434" r="2.5" style={{ fill: 'var(--muted-fg)' }} />
          </svg>
          <div style={{ position: 'absolute', left: 440, top: 40, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>камера</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>квадрат во всю колонку · радиус 12 · кольцо border · фон bg</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 128, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>рамка наведения</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>240 · кольцо 1px accent-blue · радиус 12 · по центру</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 352, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>Enter manually</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F1 primary на всю оставшуюся ширину · строка отступает на 3 слева под аберрацию</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 448, width: 296, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>Paste</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F1 secondary-icon 40 · content_paste · через 12</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Сканер QR — только на телефоне: QR рядом с Paste меняет поле шага 1 (K7) на камеру в той же шторке (Cross-platform AM8, AM9, AM19). На desktop и в расширении сканера нет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>view</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Квадрат во всю колонку шторки (358), радиус 12, кольцо 1px border, фон bg; изображение камеры заполняет квадрат.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>framing</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Рамка наведения 240 по центру: кольцо 1px accent-blue, радиус 12. Поверх изображения больше ничего не рисуется.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>actions</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Через 16 под камерой одна строка: F1 primary «Enter manually» на всю оставшуюся ширину — возвращает поле шага 1; через 12 Paste — F1 secondary-icon 40 с content_paste, берёт буфер.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Строка отступает на 3 слева: аберрация primary остаётся в колонке. Add нет — добавлять нечего, пока код не прочитан.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>read</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Прочитанный код уходит в те же парсеры, что вставка, и шторка возвращается на шаг 2.2 с полем (AM3).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>denied</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Без доступа к камере изображения нет: как пустое состояние K3 — qr_scan 32 muted-fg, через 12 «Camera access is off» body strong-muted, через 24 F1 secondary «Allow access».</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>«Allow access» запрашивает доступ снова; доступ, запрещённый навсегда, — открывает системные настройки приложения той же кнопкой. Строка под камерой остаётся.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>unavailable</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Камеры нет или её держит другое приложение: то же, что denied, без «Allow access» — qr_scan 32 muted-fg и через 12 «Camera is unavailable» body strong-muted. Строка под камерой остаётся, «Enter manually» — единственный выход (AM19).</span>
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
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <div style={{ width: 240, height: 240, borderRadius: 12, boxShadow: 'inset 0 0 0 1px var(--accent-blue)' }} />
              </div>
              <div style={{ width: 358, boxSizing: 'border-box', paddingLeft: 3, display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ height: 40, width: 303, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Enter manually</div>
                <div style={{ height: 40, width: 40, borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <glitch-icon name="content_paste" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>scanning · рамка наведения</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 24 }}>
                  <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
                    <glitch-icon name="qr_scan" size="32" style={{ color: 'var(--muted-fg)' }} />
                    <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Camera access is off</span>
                  </div>
                  <div style={{ height: 40, width: 'auto', padding: '0 16px', borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Allow access</div>
                </div>
              </div>
              <div style={{ width: 358, boxSizing: 'border-box', paddingLeft: 3, display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ height: 40, width: 303, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Enter manually</div>
                <div style={{ height: 40, width: 40, borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <glitch-icon name="content_paste" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>denied · нет доступа к камере, AM9</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ width: 390, boxSizing: 'border-box', padding: 16, borderRadius: 8, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', flexDirection: 'column', gap: 16 }}>
              <div style={{ width: 358, height: 358, boxSizing: 'border-box', borderRadius: 12, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12 }}>
                  <glitch-icon name="qr_scan" size="32" style={{ color: 'var(--muted-fg)' }} />
                  <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Camera is unavailable</span>
                </div>
              </div>
              <div style={{ width: 358, boxSizing: 'border-box', paddingLeft: 3, display: 'flex', alignItems: 'center', gap: 12 }}>
                <div style={{ height: 40, width: 303, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Enter manually</div>
                <div style={{ height: 40, width: 40, borderRadius: 8, background: 'transparent', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', gap: 8, alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>
                  <glitch-icon name="content_paste" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>unavailable · камеры нет или она занята, AM19</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Камера</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Квадрат во всю колонку на месте поля, рамка наведения по центру. Главное действие под ней — «Enter manually», рядом Paste иконкой.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Без доступа</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Вместо изображения — пустое состояние с «Allow access»: оно спрашивает доступ снова, а после отказа навсегда ведёт в системные настройки.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Камера недоступна</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Нет камеры или её держит другое приложение: пустое состояние без кнопки, «Enter manually» под камерой остаётся.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Где</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Только телефон, внутри шторки добавления (K7). Компонент — CameraView в design/cross-platform/system.jsx.</span>
      </div>
    </div>
  </div>
);
