// F8 — notifications: the push toast, the toast and the banner in their states, and their rules.

UIKIT.cards.F8 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,328px)', gap: '16px 24px', alignItems: 'start' }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push-тост · calm</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>Скидка 30% на годовой план</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>До воскресенья. Скидка применится при оплате.</span>
            <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>Смотреть тарифы</div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '60%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>title + body + cta · таймер идёт</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push-тост · hover</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>Новый сервер в Турции</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Istanbul 1 уже в списке серверов.</span>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '45%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>таймер и полоска на паузе</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push-тост · только title</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div role="status" style={{ position: 'relative', background: 'var(--surface)', border: '1px solid var(--accent-yellow)', borderLeftWidth: 8, borderRadius: 8, padding: 12, display: 'flex', flexDirection: 'column', gap: 8, overflow: 'hidden', boxShadow: '0 8px 20px var(--overlay-inv)' }}>
            <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
              <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif", color: 'var(--fg)' }}>Платёж прошёл</span>
              <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
            </div>
            <div style={{ position: 'absolute', left: 0, right: 0, bottom: 0, height: 2 }}>
              <div style={{ height: '100%', width: '20%', background: 'var(--divider)' }} />
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>body и cta — nullable, блоки не рендерим</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox-card · непрочитано</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Пробный период заканчивается</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative', flexShrink: '0' }}>
                    <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 12, background: 'var(--accent-pink)', opacity: '0.5', animation: 'nt-pulse 0.9s ease-in-out infinite' }} />
                    <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 8, background: 'var(--accent-pink)' }} />
                  </span>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Осталось 2 дня. Оформите подписку, чтобы не потерять премиум.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>2 ч назад</span>
              <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>Продлить</div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface2 + обводка border · точка accent-pink, пульс</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox-card · непрочитано, без cta</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Новый сервер в Турции</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16, display: 'flex', alignItems: 'center', justifyContent: 'center', position: 'relative', flexShrink: '0' }}>
                    <span style={{ position: 'absolute', width: 12, height: 12, borderRadius: 12, background: 'var(--accent-pink)', opacity: '0.5' }} />
                    <span style={{ position: 'relative', width: 8, height: 8, borderRadius: 8, background: 'var(--accent-pink)' }} />
                  </span>
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Istanbul 1 уже в списке серверов.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>5 ч назад</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>точка calm — после пульса</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox-card · прочитано</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--surface3)', padding: 12, display: 'flex', flexDirection: 'column', gap: 8 }}>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 8, paddingBottom: 8, borderBottom: '1px solid var(--surface3)' }}>
              <div style={{ display: 'flex', alignItems: 'flex-start', gap: 8 }}>
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Платёж прошёл</span>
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
                <span style={{ flex: '1', minWidth: 0, font: "500 14px/20px 'Tektur',sans-serif" }}>Обновление расширения</span>
                <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: '0', height: 16 }}>
                  <span style={{ width: 16, height: 16 }} />
                  <glitch-icon name="close" size="12" style={{ color: 'var(--muted-fg)' }} />
                </div>
              </div>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Добавили светлые темы и белый список сайтов.</span>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 8, minHeight: 32 }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>3 дня назад</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>surface + surface3 · слот точки пустой, без сдвига</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>колокольчик в top-bar</span>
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
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>нет новых</span>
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
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>есть новые</span>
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
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>32×32 круглая, иконка 24 · точка 8 accent-pink · перед статус-точкой</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>бейдж на иконке расширения</span>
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
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>0 — пусто</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>{'chrome.action.setBadgeText · фон accent-pink · >9 → 9+'}</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>системное уведомление</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ borderRadius: 12, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', padding: 12, display: 'flex', gap: 12 }}>
            <div style={{ width: 32, height: 32, borderRadius: 8, background: 'var(--bg)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "500 14px 'Fira Mono',monospace", flexShrink: '0' }}>G</div>
            <div style={{ display: 'flex', flexDirection: 'column', gap: 4, minWidth: 0, flex: '1' }}>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>Glitch VPN</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif" }}>Скидка 30% на годовой план</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>До воскресенья. Скидка применится при оплате.</span>
              <div style={{ marginTop: 4 }}>
                <div style={{ alignSelf: 'flex-start', height: 32, padding: '0 12px', borderRadius: 8, boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', font: "500 12px/16px 'Tektur',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>Смотреть тарифы</div>
              </div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>рендерит ОС · title, message, iconUrl, buttons[0] = cta_label</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner · с картинкой</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: '16px 8px', display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'center' }}>
          <div role="dialog" style={{ position: 'relative', width: 312, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div title="Закрыть" style={{ position: 'absolute', top: 8, right: 8, zIndex: '1', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <div style={{ aspectRatio: '16/9', background: 'repeating-linear-gradient(135deg,var(--surface2) 0 8px,var(--surface3) 8px 16px)', display: 'flex', alignItems: 'center', justifyContent: 'center', font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>image_url · 16:9</div>
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif" }}>Glitch теперь на Android TV</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>Подключите телевизор кодом из приложения — подписка общая.</span>
              <div style={{ height: 40, borderRadius: 8, background: 'var(--bg)', boxShadow: '3px 3px 0 0 var(--accent-green),0 -3px 0 0 var(--accent-blue),-3px 0 0 0 var(--accent-pink)', display: 'flex', justifyContent: 'center', alignItems: 'center', margin: '4px 4px 0', font: "500 14px/20px 'Tektur',sans-serif" }}>Как подключить</div>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>модалка 312 · radius 16 · без тени · × icon-btn 32 · image_url 16:9</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner · без картинки</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: '16px 8px', display: 'flex', flexDirection: 'column', gap: 12, alignItems: 'center' }}>
          <div role="dialog" style={{ position: 'relative', width: 312, borderRadius: 16, background: 'var(--surface)', boxShadow: 'inset 0 0 0 1px var(--border)', overflow: 'hidden', display: 'flex', flexDirection: 'column' }}>
            <div title="Закрыть" style={{ position: 'absolute', top: 8, right: 8, zIndex: '1', width: 32, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
              <glitch-icon name="close" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <div style={{ padding: 24, display: 'flex', flexDirection: 'column', gap: 12 }}>
              <span style={{ font: "400 16px/24px 'Tektur',sans-serif", paddingRight: 24 }}>Плановые работы 16 октября</span>
              <span style={{ font: "400 14px/20px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>С 03:00 до 04:00 МСК серверы в Германии могут переподключаться.</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>без cta — закрывает ×, Esc или скрим · заголовок не заходит под ×</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>что откуда в api</span>
        <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 12 }}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 0 }}>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: 'none' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>inbox</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>колокольчик + панель</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>push</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>тост в попапе / системное, если попап закрыт</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>banner</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>модалка при открытии попапа</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>telegram</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>не показываем — шлёт бот</span>
            </div>
            <div style={{ display: 'grid', gridTemplateColumns: '112px 1fr', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--warning-fg)' }}>in-app overlay/message</span>
              <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>в веб-апе не используется — пропускаем</span>
            </div>
          </div>
        </div>
        <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>Notification.presentations[] — одно уведомление может быть сразу в нескольких</span>
      </div>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>тост приложения · телефон 358, от 48, текст до 6 строк, действие под ним · desktop и TV — строка 40, по содержимому от 328, дальше перенос до 6 строк</span>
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
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>телефон: длинный текст переносится · 6 строк — предел, шестая кончается «…» (186 с действием, 146 без) · стопка из трёх: сзади два, по 8 под краем переднего</span>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexWrap: 'wrap', gap: '16px 24px', alignItems: 'flex-start' }}>
        <Toast title="Applies on next connection" action="Reconnect" />
        <Toast title="Rule removed" action="Undo" tone="success" progress={30} />
        <Toast title="Applies on next connection" action="Reconnect" remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>успех accent-green · внимание accent-yellow · ошибка danger · с действием 5s, без — 3s, на desktop и TV +2s на строку · TV (третий): действие в фокусе, без × и таймера</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>утверждено 2026-12-01 B-0608 · desktop и TV: текст целиком, перенос до 6 строк</span>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexDirection: 'column', gap: 16, alignItems: 'flex-start' }}>
        <Toast title="Применится при следующем подключении" action="Переподключить" />
        <Toast title="Системное хранилище ключей не ответило, поэтому зашифрованная база данных осталась заблокированной." tone="error" progress={40} />
        <Toast title="Применится при следующем подключении" action="Переподключить" remote />
        <Toast title="Не удалось записать локальную базу данных, поэтому изменение не сохранено." tone="error" progress={40} remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>по содержимому от 328 до 512 на desktop и 420 на TV, дальше перенос · строка 40, каждая следующая +20 · действие и × справа по центру текста · TV без действия: без ×, с таймером · время 3s / 5s и +2s на строку (телефон — без прибавки) · кадры US3–US7, TV109–TV113</span>
    </div>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 8, minWidth: 0 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox-карточка приложения · во всю колонку центра: телефон 358, дровер 504 (K30)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Glitch VPN" unread time="2 h ago" width={358} body={['Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: ', { link: 'glitchvpn.net/status', live: true }, '. Partner offer: ', { link: 'vpn-deals.example/glitch', live: false }]} />
        <InboxCard title="SecureNet VPN" time="3 days ago" width={358} body="New servers in Istanbul and Warsaw are in the list." />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>непрочитано · прочитано · живая ссылка accent-blue с подчёркиванием, прочая — текст · без cta</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>одобрено 2026-12-04 B-0651 · уведомление приложения со значком вида и действием; карточка на TV (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Glitch VPN" icon="avg_time" iconColor="var(--danger-fg)" unread time="2 h ago" width={358} body="This subscription ends in 3 days, on 4 December" action="Renew" />
        <InboxCard title="New version" icon="download" iconColor="var(--strong-muted)" remote focus time="Yesterday" width={358} body="Glitch VPN 1.4.0 is available" action="Update" />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>значок 16 перед заголовком, через 8, в тоне факта — только у уведомлений приложения, у объявления провайдера его нет никогда · TV: без ×, кольцо фокуса на краю карточки</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>одобрено 2026-12-04 B-0651 · исправление безопасности: подложка предупреждения, Update — обычная кнопка; отказ сервера: код и ответ внизу (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <InboxCard title="Security update" icon="shield_lock" iconColor="var(--warning-mark)" tone="warning" time="Today" width={358} body="Glitch VPN 1.4.1 fixes a security issue" action="Update" />
        <InboxCard title="VPN Cloud" icon="block" iconColor="var(--danger-fg)" unread time="5 min ago" width={358} body="Couldn't update the subscription" detail={<span style={{ display: 'flex', flexDirection: 'column', gap: 4 }}><span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>HTTP 403</span><span>Access denied. This subscription key was revoked by the administrator.</span></span>} />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>tone warning — accent-bg-yellow и кольцо warning-mark, прочитано или нет; действие — F1 secondary compact, как у всех: пункт выделяет подложка · detail — body-s muted-fg под текстом, над линией</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>одобрено 2026-12-04 B-0651 · push-тост приложения: пункт пришёл, пока приложение на экране (K46)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'start' }}>
        <PushToast title="SecureNet VPN" body="Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status." width={358} />
        <PushToast title="Security update" icon="shield_lock" iconColor="var(--warning-mark)" body="Glitch VPN 1.4.1 fixes a security issue" action="Update" progress={30} width={358} />
      </div>
      <div data-platform="desktop" style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'flex', flexWrap: 'wrap', gap: '16px 24px', alignItems: 'flex-start' }}>
        <PushToast title="Glitch VPN" icon="avg_time" iconColor="var(--danger-fg)" body="This subscription ends in a day, on 4 December" action="Renew" />
        <PushToast title="SecureNet VPN" body="Servers in Frankfurt restart tonight from 02:00 to 03:00 UTC. Status: securenet.example/status." remote />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>кромка warning-mark · значок вида, как в центре · текст до 2 строк, ссылки текстом · действие пункта под текстом · телефон 358, desktop по тексту от 328 до 400, TV без × и действия · 5s, на desktop и TV +2s на строку</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>предложение B-0651 · простая разметка провайдера и полный адрес ссылки (K48)</span>
      <div style={{ background: 'var(--bg)', borderRadius: 8, padding: 16, display: 'grid', gridTemplateColumns: 'repeat(2, 358px)', gap: '16px 24px', justifyContent: 'start', alignItems: 'end' }}>
        <InboxCard title="SecureNet VPN" unread time="12 min ago" width={358} body={['Servers in Frankfurt restart ', { text: 'tonight', italic: true }, ' from 02:00 to 03:00 UTC. ', { text: 'Connections drop for a few minutes.', bold: true }, ' Follow the ', { text: 'status page', href: 'https://status.securenet.example/frankfurt' }, ' for updates.']} />
        <div style={{ paddingTop: 72 }}>
          <InboxCard title="SecureNet VPN" time="12 min ago" width={358} body={['Servers in Frankfurt restart ', { text: 'tonight', italic: true }, ' from 02:00 to 03:00 UTC. ', { text: 'Connections drop for a few minutes.', bold: true }, ' Follow the ', { text: 'status page', href: 'https://status.securenet.example/frankfurt', state: 'pressed', peek: true }, ' for updates.']} peek={{ host: 'status.securenet.example', address: 'https://status.securenet.example/frankfurt' }} />
        </div>
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>полужирный — 500 в fg · курсив — Fira Sans Italic · ссылка только https и http, другая схема — её текст · долгое нажатие: подложка surface3 на ссылке, пузырь — бокс scope (bg, кольцо border, радиус 12): хост row-title fg, адрес code-s, не обрезаются · desktop и TV — пузырь под ссылкой</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Push-тост</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Фон surface, обводка 1px accent-yellow, слева 8px accent-yellow, радиус 8, тень overlay-inv. Как PushCard в веб-апе.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Title — label 14/20, body — body-s strong-muted, cta — F1 secondary compact (32, label-s). Крестик 12 muted-fg в зоне 24.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Полоска таймера 2px divider внизу, уменьшается за 5s.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Одобрено 2026-12-04, B-0651: в приложении push-тост поднимает пункт центра, пришедший, пока приложение на экране, — вместо системного уведомления. Кромка warning-mark (accent-yellow в светлых темах ниже 3:1 на surface); значок вида 16 перед заголовком, как у карточки; текст до 2 строк; действие пункта — F1 secondary compact, у исправления безопасности тоже. Нажатие открывает центр. Телефон 358, desktop по тексту от 328 до 400 под колокольчиком, TV без × и действия (K46).</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Тост приложения</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Три вида по цвету обводки и полосы слева 8, других нет: успех — accent-green, требует внимания — accent-yellow, ошибка — danger.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Без действия скрывается через 3s, с действием — через 5s; на desktop и TV ещё 2s на каждую строку после первой, на телефоне — 3s и 5s при любом числе строк. Полоска таймера идёт за это время. Копирование тоста не показывает — F1 «скопировано».</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Телефон — ширина колонки, 358; padding 12 8 12 12. Заголовок label 14/20 переносится целиком, справа на первой строке × — dense ghost icon-btn 24 с иконкой 12 в muted-fg. Действие — F1 secondary compact («Undo», «Reconnect») под текстом, через 8, слева: действие главнее закрытия. Минимум 48 — тост в одну строку без действия остаётся 48.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Предел — 6 строк текста: 146 без действия, 186 с действием, меньше четверти высоты телефона (791 dp — 23.5 %). Длиннее — шестая строка кончается «…». Бюджет сообщения — 200 знаков: Tektur 500 14 в строке 297 — латиница 7.08 px на знак, кириллица 6.68; с переносом по словам 200 латинских (220 кириллических) знаков занимают 6 строк. Китайский — около 14 px на знак, 126 знаков в 6 строках.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Стопка на телефоне — до трёх: новый спереди своей высоты, два старших за ним — высотой переднего, без содержимого, выглядывают на 8 и 16 под его нижним краем, scale .95 и .9. Стопка висит от нижнего края переднего, какой бы он ни был высоты; ушёл передний — следующий принимает свою высоту за 200ms.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Desktop — заголовок, справа действие, за ним ×; gap 8; тост по содержимому от 328 до 512, дальше заголовок переносится по словам до 6 строк, как на телефоне, и никогда не обрезается «…» в одну строку. Одна строка — 40, padding 0 8 0 12, заголовок в 8 от обводки сверху и снизу, каждая следующая строка +20 (58, 78); действие и × на центральной линии текста и высоту не прибавляют. Предел 512 держит строку около 64 знаков и тост K16 по-русски с действием в одну строку (B-0608, флоу U, шаг 5).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>TV (пульт, K35) — тост desktop до 420, ширины основной колонки, у низа безопасной зоны на её левом краю; × нет — пульт до него не достаёт. Тост с действием сразу забирает фокус D-pad на действие (кольцо F1) и стоит, пока OK не нажмёт действие или Back не закроет его: полоски таймера нет — тост не уходит сам. Тост без действия идёт по таймеру desktop и уходит сам. Padding 0 12: кольцо (на TV 2 зазора и 3 толщины) не упирается в край тоста. Стрелки фокус из тоста не уводят.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Карточка в панели</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Радиус 12, padding 12. Контент отделён от футера линией surface3.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Непрочитанная: surface2 + border и точка 8 в кольце 12 (accent-pink 50%). Прочитанная: surface + surface3, слот точки 16 остаётся — строка не прыгает.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Футер: время code-s muted-fg, справа cta — F1 secondary compact.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Одобрено 2026-12-04, B-0651: уведомление, которое пишет само приложение (версия, срок подписки), несёт значок своего вида 16 перед заголовком, через 8, в тоне факта; объявление провайдера — никогда, поэтому его текст не выдать за уведомление приложения. На TV карточка без × и с кольцом D-pad на краю (K46).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>В приложении — та же карточка (реплика InboxCard) во всю колонку центра уведомлений (K30): × — dense ghost icon-btn 24 с глифом 12 muted-fg, как у тоста приложения; ссылка в тексте — размером текста, accent-blue, подчёркнута 1px с отступом 3, как ссылка F1; футер держит строку compact-кнопки и без cta.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Колокольчик и бейдж</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Иконка notifications 24, кнопка 32 круглая. Hover — surface2, focus — кольцо F1 2px focus (strong-muted).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Есть непрочитанные — точка accent-pink с обводкой цвета top-bar и покачивание.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Бейдж на иконке в тулбаре браузера = unread_count, только когда попап закрыт.</span>
      </div>
    </div>
  </div>
);
