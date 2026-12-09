// S2 — the geometry by platform: the phone's and the desktop's metrics, and the fixed widths and lines. Drawn
// inside S2's geometry (KitGeometry, ui-kit/geometry.jsx).

function KitPlatformMetrics() {
  return (
    <React.Fragment>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>BY PLATFORM · PHONE AND DESKTOP</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: 'none' }}>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>token</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>phone</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>desktop</span>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>where</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F1 primary, secondary, danger, secondary-icon; a select</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control-compact</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F1 compact: a toast and inbox CTA</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--control-pad</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F1 side padding; compact — 12 and 8 (--control-pad-compact)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>28</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>ghost icon-btn; on the phone the hit target is 48 (--icon-btn-hit)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn-dense</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>icon-btn in a table row or a field</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--icon-btn-tonal</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>tonal icon-btn: a banner’s ×, a single action</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--search</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>F2 search; compact — 32 on both (--search-compact)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--segment</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>28</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>segments (Cross-platform K14)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--round-card</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>a card, an F19 settings group, select-server-btn</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--win-header</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the window header</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--tab-strip</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the tab strip; a tab is 32 (--tab)</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px 64px 64px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--rail</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>—</span>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>56</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the rail; an item is 40 (--rail-item)</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>Platform metrics are :root tokens: the phone and the popup are the default, and desktop overrides them inside [data-platform="desktop"] — a desktop frame, the window header, the rail, a drawer and a desktop dialog open that scope. Desktop sits on a 32 grid; the phone keeps 40 and 48 hit targets.</span>
        </div>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>WIDTHS AND LINES</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>widths</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Fixed widths are multiples of 4. Popup 360 · phone 390 (the device) · a sheet panel no wider than 500 · a desktop dialog 400 · drawer 536.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>stroke</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>1px — every ring, frame and divider.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>focus</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A 2px focus ring (strong-muted in every theme), offset 2.</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '136px minmax(0,1fr)', gap: 12, padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--accent-blue)' }}>type</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>This scale does not set type sizes — those are in the typography above.</span>
          </div>
        </div>
    </React.Fragment>
  );
}

Object.assign(window, { KitPlatformMetrics });
