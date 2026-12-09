// S2 — typography, geometry and icons: the one type scale with its notes, the geometry scales
// (KitGeometry, in ui-kit/geometry.jsx), and the GlitchIcons set.

const TEK = "'Tektur',sans-serif", FIRA = "'Fira Sans',sans-serif", MONO = "'JetBrains Mono',monospace";
const T = (n, f, w, s, lh, spec, use, sample, o) => Object.assign({ n, f, w, s: s + 'px', lh: lh + 'px', spec, use, sample, ls: '0', tt: 'none', c: 'var(--fg)' }, o || {});
const types = [
  T('display', TEK, 500, 20, 28, 'Tektur 500 · 20/28', 'screen title', 'Settings'),
  T('headline', TEK, 400, 20, 28, 'Tektur 400 · 20/28', 'empty-state title, a large section title', 'No servers yet'),
  T('title', TEK, 400, 16, 24, 'Tektur 400 · 16/24', 'container title (sheet, drawer, dialog), card and top-bar; location under the mascot', 'Exit the app?'),
  T('label', TEK, 500, 14, 20, 'Tektur 500 · 14/20', 'buttons, tabs, a section card title', 'Start free trial'),
  T('row-title', FIRA, 500, 14, 20, 'Fira Sans 500 · 14/20', 'row title: settings group F19, list rows', 'Connect on launch'),
  T('label-s', TEK, 500, 12, 16, 'Tektur 500 · 12/16', 'statuses, a small segment, compact Tektur chips, the active tab label', 'Connected', { c: 'var(--accent-green)' }),
  T('overline', TEK, 500, 12, 16, 'Tektur 500 · 12/16 · +8% · caps', 'section labels, table headers, chip-group labels', 'Connection', { ls: '0.08em', tt: 'uppercase', c: 'var(--muted-fg)' }),
  T('body', FIRA, 400, 14, 20, 'Fira Sans 400 · 14/20', 'default text, text in fields', 'Get a subscription to keep using the premium features.', { c: 'var(--strong-muted)' }),
  T('body-s', FIRA, 400, 12, 16, 'Fira Sans 400 · 12/16', 'captions, meta, hints, help and the error under a field', 'Free trial until 15.10.2026', { c: 'var(--muted-fg)' }),
  T('code', MONO, 400, 14, 20, 'JetBrains Mono 400 · 14/20 · +3%', 'configs, links, codes, code and config fields', 'vless://8f3ac91e@spellbox.io:443', { ls: '0.03em' }),
  T('code-s', MONO, 400, 12, 16, 'JetBrains Mono 400 · 12/16', 'ping, chips, inline values, timers', '87ms · 01:42:17 · K7Q2M9'),
  T('micro', FIRA, 500, 10, 12, 'Fira Sans 500 · 10/12', 'badges only', '9+', { c: 'var(--accent-green)' }),
  T('code-l', MONO, 500, 20, 28, 'JetBrains Mono 500 · 20/28', 'exception: code-field digits only (F15) — its own field type, a digit needs its own 16 × 28 cell', '4829 1057'),
];

const typeNotes = [
  { t: 'Old sizes, mapped', items: ['24 → display (20/28). 22 and 20 → headline. 18 → title, or headline when it is a real title.', 'Tektur: 16 and 15 → title; 14 → label, 14 in caps → overline; 12 → label-s; 11 and 10.5 in caps → overline.', 'Fira Sans: 13 and 14 → body; 12 → body-s; 11 and 10 → body-s, in badges → micro.', 'JetBrains Mono: 14 → code; 12, 11 and 10 → code-s.', 'Line height comes only from the table. The one exception on the scale is code-l, the digits of code field F15. A cut of its own, off the scale, belongs only to the logo and the mascot label.'] },
  { t: 'Fields — one style per field', items: ['Placeholder and value share one style: a field never has two sizes.', 'app-input, search, rename — body 14/20, Fira Sans. Search is no longer Tektur 12.', 'code and config — code 14/20, JetBrains Mono, the placeholder too: “Paste config or subscription link” is monospaced.', 'The message under a field is body-s, one line in the reserved 16 line; no status is written inside the field. A multiline config grows in 20px lines.'] },
  { t: 'Separators', items: ['The product has no separator marks: no “•”, no “·”, no “|”, no “ — ” between data.', 'Different data sits in different slots. Ping has its own column or slot, traffic is a scale and its value, status is a colour or one phrase.', 'One value made of parts is split by colour or weight, with a normal space or a gap: “vless xhttp”.', 'A phrase is written in words: “Search by name, protocol or country”, “Least ping across all providers”.'] },
  { t: 'Weight, caps, minimum', items: ['400 — all default text: headline, title, body, code.', '500 — interactive, status and the screen title: display, label, label-s, overline, row-title, micro; and code-l in the code field.', '600 is not on the scale: the screen title is display 500 20/28.', 'Caps — only overline and the mascot label; emphasis is colour, not weight.', 'Minimum — 12px; 10 — only micro in badges. Text contrast 4.5:1 (WCAG 2.2), a click target from 24×24 — 48 on the phone (icon-btn 32 with a 48 zone, buttons 40), 28 and 32 on desktop.'] },
  { t: 'Wrapping', items: ['Sheet, drawer and dialog titles wrap, up to 2 lines, and are not cut; the character budget is in F6, F12, F13.', 'Server, country, device and model names — one line, an ellipsis (F7).', 'The location under the mascot — up to 2 lines.', 'Message and sheet text wraps freely. Numbers and codes are monospaced and do not wrap.'] },
];

const iconSet = ['account_circle', 'action_key', 'add', 'add_card', 'android', 'arrow_back', 'arrow_back_ios', 'arrow_downward', 'arrow_forward', 'arrow_forward_ios', 'arrow_outward', 'arrow_upward', 'attach_money', 'avg_time', 'bitcoin', 'block', 'bolt', 'bookmark', 'box', 'build', 'burger', 'cart', 'category_search', 'celebration', 'chart', 'check', 'check_circle', 'clarify', 'close', 'content_paste', 'copy', 'credit_card', 'credit_card_heart', 'currency_exchange', 'currency_ruble', 'dark_mode', 'data_object', 'delete_forever', 'description', 'design_services', 'devices', 'dns', 'download', 'drag_indicator', 'edit_note', 'extension', 'favorite', 'flag', 'gift', 'glitch_icon', 'globe', 'globe_2_question', 'grid_view', 'group', 'group_add', 'group_remove', 'groups', 'hard_drive', 'help_center', 'home', 'info', 'keep', 'key', 'keyboard_arrow_down', 'keyboard_arrow_up', 'lan', 'language', 'light_mode', 'lock', 'logout', 'loyalty', 'mail', 'mark_all_as_read', 'mobiledata_arrows', 'more_vert', 'notifications', 'notifications_unread', 'palette', 'pause', 'pencil', 'person_alert', 'phone_cancel', 'play_arrow', 'playlist_add_check', 'playlist_remove', 'power_settings_circle', 'power_settings_new', 'public', 'pulse', 'qr_code', 'qr_scan', 'queue_play_next', 'receipt_long', 'redeem', 'remove', 'reset', 'reviews', 'route', 'rows_view', 'search', 'send', 'settings', 'share', 'shield_lock', 'smartphone', 'speed', 'star', 'star_outline', 'stop', 'support_agent', 'telegram', 'timer_off', 'tune', 'upload', 'visibility', 'visibility_off', 'vpn_lock', 'warning', 'wifi_off', 'wifi_tethering', 'workspace_premium', 'zoom_out'];

UIKIT.cards.S2 = () => (
  <div style={{ width: 1000, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)' }}>
    <div style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Type — one scale for the extension and the app · Tektur · Fira Sans · JetBrains Mono</div>
    <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr) 88px 232px 248px', gap: '12px 24px', alignItems: 'baseline' }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Sample</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Role</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Font · size/line</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Where</span>
      {types.map((t, index) => (
        <React.Fragment key={index}>
          <span style={{ fontFamily: t.f, fontWeight: t.w, fontSize: t.s, lineHeight: t.lh, letterSpacing: t.ls, textTransform: t.tt, color: t.c }}>{t.sample}</span>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>{t.n}</span>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>{t.spec}</span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>{t.use}</span>
        </React.Fragment>
      ))}
      <div style={{ gridColumn: '1/-1', height: 1, background: 'var(--surface3)' }} />
      <div style={{ alignSelf: 'center' }}>
        <glitch-art art="logo" width="100" seed="3" />
      </div>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>logo</span>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>glitch-art · its own cut</span>
      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the logo only: popup top-bar, window header</span>
      <span style={{ font: "500 18.6px/24px 'JetBrains Mono',monospace", letterSpacing: '-0.02em', textTransform: 'uppercase', color: 'var(--strong-muted)' }}>Connect</span>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>mascot</span>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>JetBrains Mono 500 · caps · −2% · 24·D/217</span>
      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>the label in the mascot visor; D is the dog’s width: 18.6 at 168, 24 at 217, 16.8 at 151.9 (F4)</span>
    </div>
    <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2,1fr)', gap: 24, borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      {typeNotes.map((b, index) => (
        <React.Fragment key={index}>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
            <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>{b.t}</span>
            {b.items.map((i, index) => (
              <React.Fragment key={index}>
                <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>{i}</span>
              </React.Fragment>
            ))}
          </div>
        </React.Fragment>
      ))}
    </div>
    <KitGeometry />
    <div style={{ display: 'flex', flexDirection: 'column', gap: 16, borderTop: '1px solid var(--surface3)', paddingTop: 16 }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Icons — the GlitchIcons font · 122 glyphs · 12 / 16 / 24 / 32</span>
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr) 232px', gap: 24, alignItems: 'center' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>
            {'Every icon is '}
            <code style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>{'<glitch-icon name size>'}</code>
            {' from glitch-icons.js: the app font GlitchIcons.otf, built from the icon vectors. The name is the vector file’s name in snake_case.'}
          </span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>size is the longest side of the drawing, as the design measures it: a 16 icon is exactly 16 on its long side. The font fits that side into part of the em box, so the glyph is set at size × 240/169 — the app’s GlitchMetrics.iconEmScale. The element box is size × size, the glyph centred.</span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>So the icons are larger than they were with Material Symbols, and that is intended. Sizes are only 12 / 16 / 24 / 32 (geometry below); the dashed line on the right is the size × size box.</span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>A name missing from the set is drawn as Material Symbols Rounded and gets data-missing: the gap shows on the page and does not break it.</span>
        </div>
        <div style={{ display: 'flex', gap: 24, alignItems: 'flex-end', justifyContent: 'flex-end' }}>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
            <glitch-icon name="vpn_lock" size="12" style={{ color: 'var(--fg)', outline: '1px dashed var(--divider)' }} />
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>12</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
            <glitch-icon name="vpn_lock" size="16" style={{ color: 'var(--fg)', outline: '1px dashed var(--divider)' }} />
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>16</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
            <glitch-icon name="vpn_lock" size="24" style={{ color: 'var(--fg)', outline: '1px dashed var(--divider)' }} />
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>24</span>
          </div>
          <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 8 }}>
            <glitch-icon name="vpn_lock" size="32" style={{ color: 'var(--fg)', outline: '1px dashed var(--divider)' }} />
            <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>32</span>
          </div>
        </div>
      </div>
      <div style={{ display: 'grid', gridTemplateColumns: 'repeat(5,minmax(0,1fr))', gap: '4px 0' }}>
        {iconSet.map((i, index) => (
          <React.Fragment key={index}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8, minHeight: 24, minWidth: 0 }}>
              <glitch-icon name={i} size="16" style={{ color: 'var(--fg)' }} />
              <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--strong-muted)', whiteSpace: 'nowrap' }}>{i}</span>
            </div>
          </React.Fragment>
        ))}
      </div>
    </div>
  </div>
);
