// F10 — notifications: interactions and behaviour.

UIKIT.cards.F10 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/poll · since</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>новый push</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--warning-mark)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--warning-fg)', whiteSpace: 'nowrap' }}>тост · 5s</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>таймер / драг вверх → остаётся в панели непрочитанным</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-pink)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-pink-fg)', whiteSpace: 'nowrap' }}>× → dismiss на сервере, пропадает везде</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>cta → cta_url в новой вкладке, попап закрывается</span>
          </div>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>клик по колокольчику</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-blue)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' }}>панель · точки пульсируют ×2</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>через 10s → mark-read на сервере</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>визуально непрочитаны до закрытия</span>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>открыли попап</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/banners</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-blue)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' }}>модалка</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>×, Esc, скрим → dismiss</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>cta → dismiss + открыть ссылку</span>
          </div>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>фон</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>попап закрыт</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>chrome.alarms · 5 мин</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/poll</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--warning-mark)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--warning-fg)', whiteSpace: 'nowrap' }}>системное уведомление + бейдж</span>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Тост</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Автоскрытие через 5s. Наведение ставит на паузу все тосты в стеке вместе с полоской.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× — dismiss на сервере: уведомление исчезает и из панели, и из баннера.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Автоскрытие и драг вверх больше 45px — не dismiss: уведомление остаётся в панели непрочитанным.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>cta: https — новая вкладка, попап закрывается. glitchvpn://, tg://, mailto: — тоже через новую вкладку, без пустой вкладки после.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Клик по телу тоста ничего не делает, как в веб-апе.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Колокольчик и панель</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>{'Точка и покачивание — пока unread_count > 0.'}</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Клик — открыть панель. Закрыть: ×, Esc.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>При открытии точки пульсируют 2 раза. Через 10s — mark-read всех на сервере, но карточки остаются непрочитанными до закрытия панели.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>done_all — прочитать всё сразу: карточки переключаются на прочитанные.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× на карточке — убираем сразу, при ошибке возвращаем на место.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Состояния панели</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Загрузка — 3 скелета. Ошибка — текст accent-pink по левому краю и повтор — F1 secondary-icon 40 (reset). Пусто — «У вас нет уведомлений. Загляните попозже».</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Время — относительное до 7 дней, дальше дата 12.10.2026.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Пагинации в API нет: если total больше, внизу «Ещё N уведомлений не показано».</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Баннер и опрос</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Один баннер за раз. Закрытые id не показываем снова до перезапуска браузера (storage.session).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Попап открыт: /poll сразу и раз в 45s, /list и /banners — при открытии.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Попап закрыт: service worker раз в 5 мин (как 300s для скрытой вкладки в вебе). since — в storage.local, по умолчанию 24 часа назад.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Клик по системному уведомлению или его кнопке — cta_url в новой вкладке.</span>
      </div>
    </div>
  </div>
);
