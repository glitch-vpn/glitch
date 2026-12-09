// S2 — the geometry scales: spacing, radius, control heights and icon sizes, with where each step is used; the
// platforms' metrics and the widths are KitPlatformMetrics, in ui-kit/geometry-platforms.jsx. Drawn inside S2
// (ui-kit/type.jsx).

function KitGeometry() {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 16, borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>GEOMETRY — ONE GRID FOR THE EXTENSION AND THE APP</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', maxWidth: 760, textWrap: 'pretty' }}>Every padding, gap, margin, radius, control height, icon size and fixed width comes only from these scales. The same elements take the same values on all three pages.</span>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px 32px' }}>
        <div style={{ display: 'flex', flexDirection: 'column', minWidth: 0 }}>
          <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>SPACING · padding, gap, margin, offsets</span>
          <div style={{ height: 12 }} />
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>4</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-2xs)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-2xs</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>gap in a chip and a chip row, a badge</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-xs)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-xs</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>icon ↔ text in a button and a row, between list rows</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-sm)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-sm</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>row padding; card padding — popup and phone; gap in a card and inside a container</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-md)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-md</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>card padding — desktop; sheet and popup padding, screen edges, dialog gap</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-lg)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-lg</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>dialog and banner padding, between groups and sections</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-xl)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-xl</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>between large blocks</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>48</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ height: 8, width: 'var(--spacing-2xl)', background: 'var(--accent-blue)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>--spacing-2xl</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>large empty states</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>An odd value goes to the nearest step: 6 → 4 or 8, 10 → 8 or 12, 14 → 12 or 16, 18 and 20 → 16 or 24, 22 → 24. Context chooses; the same elements always share one step.</span>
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
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>badges, chips, the checkbox, small tags</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>8</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 8 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>control</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>buttons, fields, search, icon-btn, segment items, tabs and the rail, the theme switch; an F19 card and group on desktop</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>12</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 12 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>card</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>cards and the F19 group on the phone (8 on desktop: --round-card), list rows, menus, panels inside a container</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 16 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>dialog</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the dialog card, the desktop window frame</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: '24px 24px 0 0' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>sheet</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the sheet’s top corners</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>full</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 32, height: 32, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)', borderRadius: 999 }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>pill</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the bottom-nav pill and its active item, the toggler’s track and knob, dots</span>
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
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>text buttons in a row, chips; F1 compact on desktop; icon-btn in a table or a field</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 32, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>compact</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>desktop: F1, search, a select, a tab; phone: icon-btn, F1 compact, search compact, segments; one-line F2 fields everywhere</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>40</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 40, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>control</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>phone and popup: F1 buttons, secondary-icon included, search, a select; desktop: the window header, the tab strip, a rail item</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>48</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 48, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>header</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the drawer header, the popup top bar; the phone icon-btn’s hit target</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>56</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <div style={{ width: 56, height: 56, borderRadius: 8, background: 'var(--surface2)', boxShadow: 'inset 0 0 0 1px var(--border)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>bar</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the nav pill, cards with a caption, the rail’s width</span>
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
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>inline meta beside body-s and code-s</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>16</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="copy" size="16" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>default</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>the default — inside controls and rows</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>24</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="home" size="24" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>nav</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>navigation: the rail, bottom nav, the phone top bar</span>
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: '40px 64px 96px minmax(0,1fr)', gap: 12, alignItems: 'center', minHeight: 32, padding: '4px 0', borderTop: '1px solid var(--surface3)' }}>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>32</span>
            <div style={{ display: 'flex', alignItems: 'center' }}>
              <glitch-icon name="globe_2_question" size="32" style={{ color: 'var(--fg)' }} />
            </div>
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>state</span>
            <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>large states: empty, error</span>
          </div>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)', textWrap: 'pretty', paddingTop: 8 }}>Nothing at 8, 14, 18 or 20.</span>
        </div>
      </div>
      <KitPlatformMetrics />
    </div>
  );
}

Object.assign(window, { KitGeometry });
