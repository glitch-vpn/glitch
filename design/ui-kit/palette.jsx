// S1 — the palette: every colour role's value in the four themes, and where the role is used.

const P = (role, vals, use) => ({ role, vals, use });
const palette = [
  P('bg', ['rgb(0,0,0)', 'rgb(255,255,255)', 'rgb(249,252,254)', 'rgb(255,250,250)'], 'popup fill, primary button, text on accent'),
  P('surface', ['rgb(28,28,28)', 'rgb(247,247,247)', 'rgb(238,244,246)', 'rgb(250,241,241)'], 'top-bar, cards, sheets, toasts'),
  P('surface2', ['rgb(33,33,33)', 'rgb(236,236,236)', 'rgb(223,232,235)', 'rgb(240,228,227)'], 'icon-btn, search, hover'),
  P('surface3', ['rgb(45,45,45)', 'rgb(222,222,222)', 'rgb(205,218,222)', 'rgb(227,211,210)'], 'card rings, dividers, selected row'),
  P('border', ['rgb(58,58,58)', 'rgb(207,207,207)', 'rgb(183,199,204)', 'rgb(210,191,190)'], 'rings'),
  P('divider', ['rgb(129,129,129)', 'rgb(154,154,154)', 'rgb(124,142,148)', 'rgb(156,134,134)'], 'handle, slider, timer bar; not text'),
  P('fg', ['rgb(254,254,241)', 'rgb(28,28,28)', 'rgb(11,23,27)', 'rgb(28,18,18)'], 'main text, icons'),
  P('strong-muted', ['rgb(213,213,201)', 'rgb(61,61,61)', 'rgb(46,60,64)', 'rgb(67,53,53)'], 'location, secondary text, mascot label'),
  P('muted-fg', ['rgb(180,178,171)', 'rgb(97,97,97)', 'rgb(79,95,101)', 'rgb(104,88,87)'], 'captions, statuses, disabled text'),
  P('accent-blue', ['rgb(39,200,247)', 'rgb(31,156,234)', 'rgb(31,156,234)', 'rgb(31,156,234)'], 'active tab, links, aberration'),
  P('accent-green', ['rgb(84,251,67)', 'rgb(54,179,102)', 'rgb(54,179,102)', 'rgb(54,179,102)'], 'connected, selected control (segment, chip, radio, checkbox, theme swatch, row check, active tab and rail icon), success, aberration'),
  P('accent-yellow', ['rgb(255,196,61)', 'rgb(237,185,53)', 'rgb(201,131,0)', 'rgb(237,185,53)'], 'warning — ring, icon, toast bar, scale; connecting; warning words — warning-fg'),
  P('warning-fg', ['rgb(255,196,61)', 'rgb(119,88,11)', 'rgb(130,84,0)', 'rgb(119,88,11)'], 'warning text and yellow colour codes (ping 151–500, wg and awg, warn level, connecting, checks not all): the line under a field, the unencrypted mark, urgent subscription meta, a warning in content; dark uses accent-yellow, light themes a darker shade of the same hue, from 4.5:1 on bg, surface, surface2, surface3 and accent-bg-yellow'),
  P('focus', ['rgb(213,213,201)', 'rgb(61,61,61)', 'rgb(46,60,64)', 'rgb(67,53,53)'], 'keyboard and D-pad focus ring: the F1 ring, the F4 visor ring, sheet, drawer, field and menu rings, TV rings; each theme uses strong-muted, a step lighter than fg (the person, 17.11.2026); on the visor the bg halo holds it (F4). Rejected accent-blue-fg: it merged with the blue visor frame and blue fills'),
  P('accent-blue-fg', ['rgb(39,200,247)', 'rgb(14,96,147)', 'rgb(14,96,147)', 'rgb(14,96,147)'], 'text and icon in accent-blue: a link, TLS, the info level, a direct outcome; dark uses accent-blue, light themes a darker shade, from 4.5:1 on bg, surface, surface2, surface3 and accent-bg-*; the same icons and rings from 3:1'),
  P('accent-green-fg', ['rgb(84,251,67)', 'rgb(32,105,60)', 'rgb(32,105,60)', 'rgb(32,105,60)'], 'text, icon and ring in accent-green: a selected control, check, radio, ping up to 150, connected; dark uses accent-green, light themes a darker shade, from 4.5:1 on bg, surface, surface2, surface3 and accent-bg-*'),
  P('accent-pink-fg', ['rgb(249,65,164)', 'rgb(182,3,84)', 'rgb(182,3,84)', 'rgb(182,3,84)'], 'text in accent-pink: a reject outcome, a danger button; dark uses accent-pink, light themes a darker shade, from 4.5:1 on bg, surface, surface2, surface3 and accent-bg-*'),
  P('warning-mark', ['rgb(255,196,61)', 'rgb(151,112,13)', 'rgb(151,112,13)', 'rgb(151,112,13)'], 'warning ring and icon where accent-yellow is under 3:1 (K12 protocol column, field ring, block ring, warning icon); dark uses accent-yellow, light themes from 3:1 on bg, surface, surface2, surface3 and accent-bg-yellow'),
  P('accent-pink', ['rgb(249,65,164)', 'rgb(200,30,111)', 'rgb(207,3,96)', 'rgb(207,3,96)'], 'error, exit, aberration'),
  P('danger', ['rgb(209,46,111)', 'rgb(184,30,90)', 'rgb(189,0,82)', 'rgb(189,0,82)'], 'danger hover, high ping, visor frame on error'),
  P('danger-fg', ['rgb(255,86,153)', 'rgb(184,30,90)', 'rgb(184,0,80)', 'rgb(184,0,80)'], 'text in danger: an error message, ping n/a and above 500, the error level, an urgent expiry; dark is the same hue, lighter than danger, light themes from 4.5:1 on bg, surface, surface2, surface3 and accent-bg-*'),
  P('accent-bg-blue', ['rgb(44,48,53)', 'rgb(209,243,255)', 'rgb(209,243,255)', 'rgb(209,243,255)'], 'info fill, mascot idle'),
  P('accent-bg-green', ['rgb(46,53,44)', 'rgb(219,245,219)', 'rgb(219,245,219)', 'rgb(219,245,219)'], 'fill for success and a selected control (segment, chip), ✓ in rename, lens when connected'),
  P('accent-bg-yellow', ['rgb(50,50,45)', 'rgb(248,243,232)', 'rgb(248,243,232)', 'rgb(248,243,232)'], 'mascot while connecting'),
  P('accent-bg-pink', ['rgb(53,44,52)', 'rgb(255,225,233)', 'rgb(255,225,233)', 'rgb(255,225,233)'], 'error fill, mascot on error'),
  P('mascot-active', ['rgb(254,254,241)', 'rgb(247,247,247)', 'rgb(238,244,246)', 'rgb(250,241,241)'], 'mascot, active — unused in F4'),
  P('mascot-inactive', ['rgb(45,45,45)', 'rgb(207,207,207)', 'rgb(183,199,204)', 'rgb(210,191,190)'], 'mascot, inactive — unused in F4'),
  P('overlay', ['#08080880', '#08080859', '#08080859', '#08080859'], 'scrim of sheets, drawers and dialogs: darkens every theme'),
  P('overlay-inv', ['#3c3c3c40', '#08080859', '#08080859', '#08080859'], 'shadows: bottom nav, toasts'),
  P('brand ×4', ['rgb(39,200,247)', 'rgb(84,251,67)', 'rgb(249,65,164)', 'rgb(255,196,61)'], 'blue · green · pink · gold, the same in every theme: logo, visor frame, mascot loader'),
  P('main-dark-theme', ['rgb(45,45,45)', 'rgb(45,45,45)', 'rgb(45,45,45)', 'rgb(45,45,45)'], 'dark theme swatch in theme choice, a constant'),
  P('main-light-theme', ['rgb(222,222,222)', 'rgb(222,222,222)', 'rgb(222,222,222)', 'rgb(222,222,222)'], 'light theme swatch in theme choice, a constant'),
  P('main-rose-theme', ['rgb(227,211,210)', 'rgb(227,211,210)', 'rgb(227,211,210)', 'rgb(227,211,210)'], 'Light Rose swatch in theme choice, a constant'),
  P('main-cyan-theme', ['rgb(205,218,222)', 'rgb(205,218,222)', 'rgb(205,218,222)', 'rgb(205,218,222)'], 'Light Cyan swatch in theme choice, a constant'),
];

UIKIT.cards.S1 = () => (
  <div style={{ width: 1000, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 0, fontFamily: "'Fira Sans',sans-serif", color: 'var(--fg)' }}>
    <div style={{ display: 'grid', gridTemplateColumns: '120px repeat(4,152px) minmax(0,1fr)', gap: 12, paddingBottom: 8, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>
      <span>ROLE</span>
      <span>DARK · :ROOT</span>
      <span>LIGHT NEUTRAL</span>
      <span>LIGHT CYAN</span>
      <span>LIGHT ROSE</span>
      <span>WHERE</span>
    </div>
    {palette.map((p, index) => (
      <React.Fragment key={index}>
        <div style={{ display: 'grid', gridTemplateColumns: '120px repeat(4,152px) minmax(0,1fr)', gap: 12, alignItems: 'center', padding: '8px 0', borderTop: '1px solid var(--surface3)' }}>
          <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace" }}>{p.role}</span>
          {p.vals.map((v, index) => (
            <React.Fragment key={index}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <div style={{ width: 32, height: 24, borderRadius: 4, background: v, boxShadow: 'inset 0 0 0 1px var(--border)', flexShrink: '0' }} />
                <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)', whiteSpace: 'nowrap' }}>{v}</span>
              </div>
            </React.Fragment>
          ))}
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>{p.use}</span>
        </div>
      </React.Fragment>
    ))}
    <div style={{ paddingTop: 12, borderTop: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>overlay in the three light themes is rgba(8,8,8,0.35), deliberately not Figma’s white veil (#ffffff59 and its neighbours): that lightens the page, and the scrim must darken it, as in the dark theme. The canonical value is the system’s; Figma is no longer updated.</div>
  </div>
);
