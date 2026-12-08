// S2 — the geometry scales: spacing, radius, control heights and icon sizes, with where each step is used; the
// platforms' metrics and the widths are KitPlatformMetrics, in ui-kit/geometry-platforms.jsx. Drawn inside S2
// (ui-kit/type.jsx).

function KitGeometry() {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 16, borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>ГЕОМЕТРИЯ — ОДНА СЕТКА ДЛЯ РАСШИРЕНИЯ И ПРИЛОЖЕНИЯ</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', maxWidth: 760, textWrap: 'pretty' }}>Каждый padding, gap, margin, радиус, высота контрола, размер иконки и фиксированная ширина берутся только из этих шкал. Одинаковые элементы — одинаковые значения на всех трёх страницах.</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px 32px' }}>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>SPACING · padding, gap, margin, сдвиги</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>4</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-2xs)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-2xs</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>зазор в чипе и в ряду чипов, бейдж</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-xs)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-xs</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>иконка ↔ текст в кнопке и строке, между строками списка</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-sm)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-sm</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>padding строки; padding карточки — попап и телефон; gap в карточке и внутри контейнера</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-md)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-md</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>padding карточки — десктоп; padding шторки и попапа, края экрана, gap диалога</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-lg)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-lg</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>padding диалога и баннера, между группами и секциями</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-xl)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-xl</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>между крупными блоками</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>48</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-2xl)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-2xl</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>большие пустые состояния</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>Нечётное — к ближайшему шагу: 6 → 4 или 8, 10 → 8 или 12, 14 → 12 или 16, 18 и 20 → 16 или 24, 22 → 24. Выбор по контексту; одинаковые элементы — всегда на одном шаге.</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>RADIUS</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>4</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 4 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>xs</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>бейджи, чипы, чекбокс, мелкие теги</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 8 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>control</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>кнопки, поля, поиск, icon-btn, пункты сегмента, вкладки и rail, переключатель темы; карточка и группа F19 на десктопе</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 12 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>card</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>карточки и группа F19 на телефоне (на десктопе 8: --round-card), строки списков, меню, панели внутри контейнера</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 16 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>dialog</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>карточка диалога, рамка окна десктопа</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: '24px 24px 0 0' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>sheet</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>верхние углы шторки</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>full</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>pill</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>пилюля нижней навигации и её активный пункт, трек и ручка тоглера, точки</span>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>CONTROL HEIGHTS</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 24, borderRadius: 4, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>inline</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>текстовые кнопки в строке, чипы; F1 compact на десктопе; icon-btn в таблице или поле</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>compact</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>десктоп: F1, поиск, селект, вкладка; телефон: icon-btn, F1 compact, поиск compact, сегменты; поля F2 в одну строку везде</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 40, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>control</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>телефон и попап: кнопки F1, включая secondary-icon, поиск, селект; десктоп: шапка окна, полоса вкладок, пункт rail</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>48</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 48, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>header</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>шапка drawer, top-bar попапа; зона нажатия icon-btn телефона</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>56</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 56, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>bar</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>пилюля навигации, карточки с подписью, ширина rail</span>
          </div>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>ICONS</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="avg_time" size="12" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>meta</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>инлайн-мета рядом с body-s и code-s</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>default</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>по умолчанию — внутри контролов и строк</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="home" size="24" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>nav</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>навигация: rail, нижняя навигация, top-bar телефона</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="globe_2_question" size="32" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>state</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>крупные состояния: пусто, ошибка</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>Ничего на 8, 14, 18 и 20.</span>
        </div>
      </div>
      <KitPlatformMetrics />
    </div>
  );
}

Object.assign(window, { KitGeometry });
