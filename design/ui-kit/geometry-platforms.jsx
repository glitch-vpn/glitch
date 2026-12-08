// S2 — the geometry by platform: the phone's and the desktop's metrics, and the fixed widths and lines. Drawn
// inside S2's geometry (KitGeometry, ui-kit/geometry.jsx).

function KitPlatformMetrics() {
  return (
    <React.Fragment>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>ПО ПЛАТФОРМЕ · ТЕЛЕФОН И ДЕСКТОП</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: 'none' }}>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>токен</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>телефон</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>десктоп</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>где</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F1 primary, secondary, danger, secondary-icon; селект</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control-compact</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F1 compact: CTA тоста и инбокса</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control-pad</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>боковой padding F1; compact — 12 и 8 (--control-pad-compact)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>28</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>ghost icon-btn; на телефоне зона нажатия 48 (--icon-btn-hit)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn-dense</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>icon-btn в строке таблицы или в поле</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn-tonal</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>tonal icon-btn: × баннера, одиночное действие</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--search</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>поиск F2; compact — 32 на обеих (--search-compact)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--segment</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>28</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>сегменты (Cross-platform K14)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--round-card</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>карточка, группа настроек F19, select-server-btn</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--win-header</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>шапка окна</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--tab-strip</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>полоса вкладок; вкладка 32 (--tab)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--rail</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>56</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>rail; пункт 40 (--rail-item)</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>Метрики по платформе — токены блока :root: значение телефона и попапа по умолчанию, десктоп переопределяет их в области [data-platform="desktop"] — её открывают кадр десктопа, шапка окна, rail, drawer и диалог десктопа. Десктоп стоит на сетке 32, телефон держит 40 и цели нажатия 48.</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>ШИРИНЫ И ЛИНИИ</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>ширины</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Фиксированные — кратны 4. Попап 360 · телефон 390 (устройство) · панель шторки не шире 500 · диалог на десктопе 400 · drawer 536.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>обводка</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>1px — у всех колец, рамок и разделителей.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>фокус</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Кольцо 2px focus (значение strong-muted в каждой теме), offset 2.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>шрифт</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Кегли этой шкалой не правятся — они в типографике выше.</span>
          </div>
        </div>
    </React.Fragment>
  );
}

Object.assign(window, { KitPlatformMetrics });
