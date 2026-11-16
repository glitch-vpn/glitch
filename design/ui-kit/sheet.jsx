// F6. Written by tool/design/cards/apply.py from f6.py: change the generator and run it,
// never this file, which the next run overwrites.

UIKIT.cards.F6 = () => (
  <div style={{ width: 1240, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', gap: 32, alignItems: 'flex-start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Анатомия · Extension New C3, попап 360 × 600</span>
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
                  <span style={{ font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--bg)' }}>Главная</span>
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
                  <glitch-icon name="timer_off" size="16" style={{ color: 'var(--warning-mark)' }} />
                </div>
                <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)' }}>Пробный период закончился</span>
                <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                  <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
                </div>
              </div>
              <div style={{ flex: '1', minHeight: 0, position: 'relative', overflow: 'hidden' }}>
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
                  <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Оформите подписку, чтобы продолжить пользоваться премиум-функциями: все серверы, белый список, до 5 устройств.</span>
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
              <div style={{ height: 40, width: '100%', borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0', color: 'var(--fg)', font: "500 14px/20px 'Tektur',sans-serif", whiteSpace: 'nowrap' }}>Смотреть тарифные планы</div>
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
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>overlay, плоский, без blur · нижняя навигация уходит под него</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 96, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>handle</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>48×4 · радиус full · divider 80% · 8 от верха, по центру</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 156, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>title</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title 16/24 · fg · переносится, до 2 строк, не обрезается</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 216, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>close</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>F1 ghost icon-btn 32 · close · без заливки и кольца · в браузере и на десктопе всегда, на телефоне нет</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 292, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>header</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>min-height 32 · иконка 16 в боксе 32, цвет по смыслу</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 352, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>panel</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface · радиус 24 сверху · ring 1 border + inset 1 divider сверху · без тени · padding 8 16 16 · gap 12 · max 80%: 480 из 600</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 444, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>body</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>по контенту; больше max — скролл внутри, шапка на месте, снизу fade 36 в surface</span>
          </div>
          <div style={{ position: 'absolute', left: 440, top: 572, width: 264, display: 'flex', flexDirection: 'column', gap: 4 }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>footer</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>действия — последнее в контенте; при скролле закреплены внизу · ширина = внутренняя ширина панели</span>
          </div>
        </div>
      </div>
      <div style={{ flex: '1', minWidth: 0, display: 'flex', flexDirection: 'column', gap: 24 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Ограничения</span>
          <div style={{ display: 'grid', gridTemplateColumns: '88px minmax(0,1fr)', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>when</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Всё, кроме подтверждений: чтение, форма, выбор, шаги. Деструктивное действие или подтверждение ухода из приложения → диалог (F13, нейтральный вариант).</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>height</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>По контенту. Максимум 80% экрана: попап 480 из 600, телефон 675 из 844.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>width</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Во всю ширину колонки приложения: 360 в попапе, 390 на телефоне. Панель не шире 500.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>title</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Переносится, до 2 строк, никогда не обрезается.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Попап 360, шапка с иконкой и ×, заголовок 248 = 360 − 2 × 16 − иконка 40 − × 40: до 24 символов в строке, до 2 строк — 48 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Телефон 390, шапка с иконкой без ×, заголовок 318 = 390 − 2 × 16 − иконка 40: до 32 символов в строке, до 2 строк — 64 на заголовок.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Локализованные заголовки подбираются под бюджет.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>close</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Тап по скриму, Esc, свайп вниз за ручку больше 30% высоты.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× — по платформе: в браузере и на десктопе шторка всегда с ×, поэтому попап расширения его держит. На телефоне × нет — свайп, back или скрим. Мобильный UI, запущенный на десктопе, тоже получает ×.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>exit</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Закрытие после полезной незавершённой работы — ссылка вставлена и проверена, серверы получены, «Add» не нажат — любым способом открывает F13 «Прервать добавление?». Без такой работы шторка закрывается сразу.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>stacking</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Одна шторка за раз; новая заменяет текущую.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Степпер меняет контент внутри той же шторки; высота анимируется.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Шаг вглубь (провайдер → его серверы, Cross-platform K11) тоже меняет контент той же шторки: перед заголовком встаёт ← — F1 icon-btn arrow_back, как в F12, на месте иконки, если она была; ← возвращает прежний контент.</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Поверх шторки может открыться диалог (F13); шторка остаётся под его скримом.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>focus</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>На первое поле, иначе на главную кнопку. Tab не выходит за шторку.</span>
            </div>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue-fg)' }}>motion</span>
            <div style={{ padding: '8px 0', borderTop: '1px solid var(--border)', display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0 }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>См. F14.</span>
            </div>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Платформы</span>
          <div style={{ display: 'grid', gridTemplateColumns: '152px minmax(0,1fr) 96px 56px', borderBottom: '1px solid var(--border)' }}>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>где</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>ширина</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>максимум</span>
            <span style={{ padding: '0 12px 8px 0', font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>×</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>попап 360×600</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>360</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>480 (80%)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>есть</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>мобильное 390×844</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>390</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>675 (80%)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>нет</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>десктоп 744 / 1180</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>шторки нет → drawer (F12)</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>планшет, альбомный</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>шторки нет → drawer (F12) touch</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>—</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>планшет, портрет</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>500, по центру экрана</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>80%</span>
            <span style={{ padding: '8px 12px 8px 0', borderTop: '1px solid var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>нет</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Заголовок — перенос и бюджет символов</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Заголовок переносится, до 2 строк, и никогда не обрезается. Бюджет = ширина заголовка ÷ средняя ширина знака Tektur 400 16, вниз до кратного 4. Средняя — замер пяти русских и пяти английских заголовков с пробелами: общая ширина ÷ число знаков, 9.26 px у кириллицы против 8.10 у латиницы, поэтому счёт по кириллице. Локализованные заголовки подбираются под бюджет — перефразируем строку, кегль не уменьшаем.</span>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-start', flexWrap: 'wrap' }}>
          <div style={{ width: 360, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 360, borderRadius: '24px 24px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="timer_off" size="16" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Пробный период закончился — оформите подписку</span>
              <div style={{ width: 32, height: 32, borderRadius: 8, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
              </div>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>попап 360 · шторка с иконкой и × · заголовок 248</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 24 символов в строке, до 2 строк — 48 на заголовок. Пример — 45 знаков, 2 строки.</span>
          </div>
          <div style={{ width: 390, display: 'flex', flexDirection: 'column', gap: 8, flexShrink: '0' }}>
            <div style={{ width: 390, borderRadius: '24px 24px 0 0', background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: '12px 16px', display: 'flex', alignItems: 'flex-start', gap: 8, flexShrink: '0' }}>
              <div style={{ width: 32, height: 32, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)' }} />
              </div>
              <span style={{ flex: '1', minWidth: 0, font: "400 16px/24px 'Tektur',sans-serif", color: 'var(--fg)', padding: '4px 0' }}>Подписка добавлена: серверы появятся в списке после обновления</span>
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>телефон 390 · шторка с иконкой без × · заголовок 318</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>до 32 символов в строке, до 2 строк — 64 на заголовок. Пример — 62 знака, 2 строки.</span>
          </div>
        </div>
      </div>
    </div>
    <div style={{ borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 12, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Виды</span>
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
                  <glitch-icon name="timer_off" size="12" style={{ color: 'var(--accent-yellow)' }} />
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Инфо / промо</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New C1, C2, C3, C4</span>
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Выбор</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New D6 · тема</span>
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
                  <glitch-icon name="shield_lock" size="12" style={{ color: 'var(--fg)' }} />
                  <div style={{ width: 72, height: 8, borderRadius: 999, background: 'var(--divider)', flexShrink: '0' }} />
                  <div style={{ flex: '1' }} />
                  <div style={{ width: 20, height: 20, borderRadius: 4, display: 'flex', alignItems: 'center', justifyContent: 'center', flexShrink: '0' }}>
                    <glitch-icon name="close" size="12" style={{ color: 'var(--fg)' }} />
                  </div>
                </div>
                <div style={{ height: 24, borderRadius: 8, background: 'var(--accent-bg-yellow)', boxShadow: 'inset 0 0 0 1px var(--warning-mark)', display: 'flex', alignItems: 'center', gap: 8, padding: '0 8px' }}>
                  <glitch-icon name="warning" size="12" style={{ color: 'var(--warning-mark)' }} />
                  <div style={{ width: '70%', height: 5, borderRadius: 999, background: 'var(--accent-yellow)', flexShrink: '0', opacity: '0.5' }} />
                </div>
                <div style={{ width: '46%', height: 5, borderRadius: 999, background: 'var(--surface3)', flexShrink: '0' }} />
                <div style={{ display: 'flex', gap: 4 }}>
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--fg)', outline: '2px solid var(--accent-blue-fg)', outlineOffset: 2 }} />
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                  <div style={{ width: 24, height: 28, borderRadius: 4, background: 'var(--bg)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
                </div>
                <div style={{ width: '62%', height: 5, borderRadius: 999, background: 'var(--accent-blue)', flexShrink: '0', opacity: '0.6' }} />
              </div>
            </div>
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Форма</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New D5 · отключение 2FA</span>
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Степпер · телефон, без ×</span>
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
            <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--fg)' }}>Отзыв</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Extension New C5 · звёзды и магазины</span>
          </div>
        </div>
      </div>
    </div>
  </div>
);
