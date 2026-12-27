// F10 — notifications: interactions and behaviour.

UIKIT.cards.F10 = () => (
  <div style={{ width: 1120, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 16, color: 'var(--fg)', fontFamily: "'Tektur',sans-serif" }}>
    <div style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>push</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/poll · since</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>a new push</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-blue-fg)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' }}>toast · 5s</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>timer / drag up → stays unread in the panel</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-pink)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-pink-fg)', whiteSpace: 'nowrap' }}>× → dismiss on the server, gone everywhere</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>cta → cta_url in a new tab, the popup closes</span>
          </div>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>inbox</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>click the bell</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-blue)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' }}>panel · dots pulse ×2</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>after 10s → mark-read on the server</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>they look unread until close</span>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>banner</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>popup opened</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/banners</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--accent-blue)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--accent-blue-fg)', whiteSpace: 'nowrap' }}>modal</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>×, Esc, scrim → dismiss</span>
            <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>cta → dismiss + open the link</span>
          </div>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: '110px minmax(0,1fr)', gap: 12, alignItems: 'center' }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>background</span>
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>popup closed</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>chrome.alarms · 5 min</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--border)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--fg)', whiteSpace: 'nowrap' }}>/poll</span>
          <glitch-icon name="arrow_forward" size="16" style={{ color: 'var(--muted-fg)' }} />
          <span style={{ padding: '4px 8px', borderRadius: 4, boxShadow: 'inset 0 0 0 1px var(--warning-mark)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--warning-fg)', whiteSpace: 'nowrap' }}>system notification + badge</span>
        </div>
      </div>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4,1fr)', gap: '16px 24px', borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Toast</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Auto-hide after 5s. Hover pauses every toast in the stack, and the bar with them.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× is dismiss on the server: the notification leaves the panel and the banner.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Auto-hide, and a drag up of more than 45px, are not dismiss: the notification stays unread in the panel.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>cta: https opens a new tab and the popup closes. glitch://, tg:// and mailto: go through a new tab too, with no empty tab left after.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A click on the toast body does nothing, as in the web app.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Bell and panel</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>{'The dot and the swing stay while unread_count > 0.'}</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A click opens the panel. Close: ×, Esc.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>On open the dots pulse twice. After 10s, mark-read of all of them on the server, but the cards stay unread until the panel closes.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>done_all reads everything at once: the cards switch to read.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>× on a card removes it at once; on an error it goes back.</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Panel states</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Loading — 3 skeletons. Error — accent-pink text on the left, and retry — F1 secondary-icon 40 (reset). Empty — “You have no notifications. Check back later.”</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Time is relative up to 7 days, then a date, 12.10.2026.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>The API has no pagination: when total is larger, the bottom reads “N more notifications are not shown.”</span>
      </div>
      <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', color: 'var(--muted-fg)', textTransform: 'uppercase' }}>Banner and polling</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>One banner at a time. A closed id is not shown again until the browser restarts (storage.session).</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Popup open: /poll at once and every 45s; /list and /banners on open.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Popup closed: the service worker every 5 min (as 300s for a hidden tab on the web). since lives in storage.local, 24 hours ago by default.</span>
        <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A click on the system notification, or its button, opens cta_url in a new tab.</span>
      </div>
    </div>
  </div>
);
