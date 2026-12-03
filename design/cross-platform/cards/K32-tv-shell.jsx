// Area: tv | K32 · Android TV, the shell and the focus language: the lead column's head, a page and a screen with their band
// and the way up, the long name's marquee, and the card's specimens, with the focus choice's record from
// K32-tv-focus.jsx under them. Its rules: K32-tv-shell.rules.md.

// ── K32: the shell ──

// The navigation is the F5 pill under the logo, in the lead column, on the mascot's axis: Home, Info, Settings. It
// never scrolls away, so the main column keeps the whole height of the safe area. In the lead it names one item at a
// time (F5's `labelFollowsFocus`): the active one at rest, the one the D-pad holds while the D-pad is in the pill,
// with the ring (F5's `focus`); the active one then keeps its blue fill and its glyph. ↑ from the shelf or from the
// first row of a page's main column reaches the pill on its active item. The pill is F5's compact size, 40: under
// the visor's height, so the navigation never outweighs the mascot, the screen's one main action.
function TvLeadHead({ active = 'home', focus = null, dot = null }) {
  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: TV_LEAD_LOGO_GAP, flexShrink: 0 }}>
      <LogoText />
      <BottomNav active={active} focus={focus} dot={dot} labelFollowsFocus size="compact" />
    </div>
  );
}

// A page with the navigation: the lead (its head, then the page's `lead`) and the main column beside it from the
// top. Home draws its own lead (the hero), Settings and Info use this one. `navDot`: the item with the unread dot (K46).
function TvPage({ active, navFocus = null, navDot = null, lead, children, overlay }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', gap: TV_GUTTER }}>
        <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', flexDirection: 'column', gap: TV_LEAD_HEAD_GAP, minHeight: 0 }}>
          <TvLeadHead active={active} focus={navFocus} dot={navDot} />
          {lead}
        </div>
        <div style={{ flex: 1, minWidth: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>{children}</div>
      </div>
    </TvStage>
  );
}

// The way up from a screen: an F1 secondary with arrow_back and the name of the page Back returns to, standing in the
// band where a page has its logo. It is a button the D-pad lands on — ↑ from the top of the screen's content, ← from
// the band's first action — and it does what the remote's Back does; the screen opens with the focus on its content,
// not here. The name is the parent's short name, about 16 Cyrillic characters, so the button stays inside the lead
// column.
function TvBack({ to, focus = false }) {
  return <BtnSecondary label={to} icon="arrow_back" state={focus ? 'focus' : 'calm'} style={{ maxWidth: TV_LEAD }} />;
}

// A screen opened from a page (adding a config, the link, the logs, a setting's choice, the diagnostics): no
// navigation; its band keeps the page's places — the way up (TvBack) where the logo stands, the title in the
// display role where the navigation stands, the screen's own actions at the band's right end — so going down a
// level changes what the band says, not where it says it. The band does not scroll away: it is the only thing that
// tells the user where they are. `main` sets the content in the main column, under the title, for a list that
// would leave the screen's right half empty; without it the content takes the safe area's width.
function TvScreen({ back, backFocus = false, title, actions, main = false, children, overlay }) {
  return (
    <TvStage overlay={overlay}>
      <div style={{ height: '100%', display: 'flex', flexDirection: 'column', gap: TV_BAND_GAP }}>
        <TvScreenBand back={back} backFocus={backFocus} title={title} actions={actions} />
        <div style={{ flex: 1, minHeight: 0, display: 'flex', gap: TV_GUTTER, padding: FOCUS_ROOM, margin: -FOCUS_ROOM, overflow: 'hidden' }}>
          {main ? <div style={{ marginLeft: TV_LEAD + TV_GUTTER, width: TV_MAIN, flexShrink: 0, minHeight: 0, display: 'flex', flexDirection: 'column', gap: 16 }}>{children}</div> : children}
        </div>
      </div>
    </TvStage>
  );
}

// Two display lines are the band's own height (2 × 28 = TV_BAND), so a title that wraps never grows the band.
const TV_TITLE_LINES = 2;

// A screen's band: the way up in the lead column, the title in the main column's place, the actions at its end.
// The title always starts at the main column's edge. Every title the app ships fits there on one line in every
// locale; one that does not — a name from data, a provider's or a licence's — wraps to a second line in the same
// place. A word with no space breaks at any character; only past the second line is the title cut (K32, «Длинный
// заголовок полосы»).
function TvScreenBand({ back, backFocus = false, title, actions }) {
  return (
    <div style={{ height: TV_BAND, display: 'flex', alignItems: 'center', gap: TV_GUTTER, flexShrink: 0 }}>
      <div style={{ width: TV_LEAD, flexShrink: 0, display: 'flex', alignItems: 'center' }}>
        <TvBack to={back} focus={backFocus} />
      </div>
      <span style={{ ...T.display, flex: 1, minWidth: 0, display: '-webkit-box', WebkitBoxOrient: 'vertical', WebkitLineClamp: TV_TITLE_LINES, overflow: 'hidden', overflowWrap: 'anywhere' }}>{title}</span>
      {actions}
    </div>
  );
}

// The band at the safe area's true width with the main column's edge marked, for the card's specimens: the dashed
// line is an annotation, not product.
function TvBandSpecimen(props) {
  return (
    <div style={{ position: 'relative' }}>
      <TvScreenBand {...props} />
      <span aria-hidden="true" style={{ position: 'absolute', top: -6, bottom: -6, left: TV_LEAD + TV_GUTTER - 1, borderLeft: '1px dashed var(--accent-blue-fg)' }} />
    </div>
  );
}

// ── K32: the long name's marquee ──

// A name its row or tile cuts runs while the D-pad stands on it (K32, «Длинное имя»). A frame of the run: `run` 'mid'
// the name halfway, its hidden start and end faded over 12 into the fill under it; 'end' the pause at its end, only
// the start faded. `mark` is the pages' marker of motion, an annotation and not product: a dashed accent-blue-fg line
// under the name, its arrow the way the text moves.
const MARQUEE_FADE = 12;

function MarqueeMark() {
  return (
    <span aria-hidden="true" style={{ position: 'absolute', left: 0, right: 0, bottom: -3, borderTop: '1px dashed var(--accent-blue-fg)' }}>
      <span style={{ position: 'absolute', left: -2, top: -4, width: 0, height: 0, borderTop: '3.5px solid transparent', borderBottom: '3.5px solid transparent', borderRight: '6px solid var(--accent-blue-fg)' }} />
    </span>
  );
}

function TvMarquee({ text, run = 'mid', mark = false, style, textStyle }) {
  const box = React.useRef(null);
  const [shift, setShift] = React.useState(0);
  React.useLayoutEffect(() => {
    const measure = () => {
      const el = box.current;
      if (!el) return;
      const over = Math.max(0, el.scrollWidth - el.clientWidth);
      setShift(run === 'end' ? over : Math.round(over / 2));
    };
    measure();
    if (document.fonts) document.fonts.ready.then(measure);
  }, [text, run]);
  const edge = (hidden) => (hidden ? 'transparent' : '#000');
  const mask = `linear-gradient(to right, ${edge(shift > 0)}, #000 ${MARQUEE_FADE}px, #000 calc(100% - ${MARQUEE_FADE}px), ${edge(run !== 'end')})`;
  return (
    <span style={{ position: 'relative', display: 'block', minWidth: 0, ...style }}>
      <span ref={box} style={{ ...ROW_TEXT, ...textStyle, display: 'block', textOverflow: 'clip', WebkitMaskImage: mask, maskImage: mask }}>
        <span style={{ display: 'inline-block', transform: `translateX(${-shift}px)` }}>{text}</span>
      </span>
      {mark && <MarqueeMark />}
    </span>
  );
}

// ── K32: the specimens ──

const tvCell = (label, node, width = 380) => ({ label, cells: [<TvZoom width={width}><div style={{ padding: 8 }}>{node}</div></TvZoom>] });

function TvCanvasDiagram() {
  const half = 0.5;
  return (
    <div style={{ position: 'relative', width: TV_CANVAS.width * half, height: TV_CANVAS.height * half, background: 'var(--bg)', boxShadow: '0 0 0 1px var(--border)', borderRadius: 4 }}>
      <div style={{ position: 'absolute', left: TV_SAFE.x * half, top: TV_SAFE.y * half, right: TV_SAFE.x * half, bottom: TV_SAFE.y * half, border: '1px dashed var(--accent-blue-fg)', display: 'flex' }}>
        <div style={{ width: (TV_LEAD * TV_SCALE) * half, borderRight: '1px dashed var(--border)', display: 'flex', flexDirection: 'column' }}>
          <div style={{ height: (40 + TV_LEAD_LOGO_GAP + NAV_SIZE.compact.height) * TV_SCALE * half, borderBottom: '1px dashed var(--border)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>логотип{'\n'}навигация F5</span>
          </div>
          <div style={{ flex: 1, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
            <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>lead 244{'\n'}маскот, разделы</span>
          </div>
        </div>
        <div style={{ flex: 1, marginLeft: TV_GUTTER * TV_SCALE * half, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
          <span style={{ ...SPEC_CAPTION, textAlign: 'center', whiteSpace: 'pre-line' }}>main ≈ 423{'\n'}с верха безопасной зоны</span>
        </div>
      </div>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: 4, top: 2 }}>48</span>
      <span style={{ ...SPEC_CAPTION, position: 'absolute', left: TV_CANVAS.width * half * 0.5 - 8, top: 2 }}>27</span>
    </div>
  );
}

XP.specs.K32 = () => (
  <Spec>
    <div style={{ display: 'flex', gap: 48, alignItems: 'flex-start', flexWrap: 'wrap' }}>
      <Specimen caption="холст 960 × 540 dp, вполовину; сетка: lead 244 (логотип, навигация и маскот на одной оси) и main с верха">
        <TvCanvasDiagram />
      </Specimen>
      <SpecGrid
        columns={['фокус · TV, ×1.25']}
        labelWidth={150}
        rows={[
          { label: 'маскот · focus: ожидание, подключено, ошибка', cells: [<TvZoom><div style={{ display: 'flex', gap: 16 }}><ConnectBtn width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /><ConnectBtn state="connected" width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /><ConnectBtn state="error" width={TV_MASCOT} focus focusWidth={TV_FOCUS_PX} focusHover /></div></TvZoom>] },
          { label: 'навигация в lead · покой, focus, Settings', cells: [<TvZoom><div style={{ padding: 8, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 12, width: TV_LEAD }}><BottomNav active="home" labelFollowsFocus size="compact" /><BottomNav active="home" focus="settings" labelFollowsFocus size="compact" /><BottomNav active="settings" labelFollowsFocus size="compact" /></div></TvZoom>] },
          tvCell('плитка · rest, focus, open', <div style={{ display: 'flex', gap: 12 }}><TvTile tile={TV_TILES[3]} /><TvTile tile={TV_TILES[2]} look="focused" selected /><TvTile tile={TV_TILES[2]} look="open" selected /></div>, 480),
          tvCell('строка · rest', <TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite />),
          tvCell('строка · focus', <TvServerRow flag="nl" name="Amsterdam 2" protocol={{ transport: 'vless', network: 'xhttp' }} ping={94} favourite focus="row" />),
          tvCell('строка · focus на ★', <TvServerRow flag="nl" name="Amsterdam 3" protocol={{ transport: 'vless', network: 'xhttp' }} ping={112} focus="star" />),
          tvCell('строка · выбрано и подключено', <TvServerRow flag="nl" name="Amsterdam 1" protocol={{ transport: 'vless', network: 'xhttp' }} ping={87} selected connected />),
          tvCell('длинное имя · покой, бег, пауза в конце', <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}><TvServerRow {...TV_LONG_OWN} /><TvServerRow {...TV_LONG_OWN} focus="row" run="mid" mark /><TvServerRow {...TV_LONG_OWN} focus="row" run="end" /></div>),
          tvCell('длинное имя · под маскотом, бег', <TvHeroStatus state="connected" hero={{ ...TV_HERO.connected, name: TV_LONG_OWN.name, flag: TV_LONG_OWN.flag }} run="mid" mark />, TV_LEAD + 16),
          tvCell('длинное имя · плитка, бег', <TvTile tile={TV_MANY_TILES[9]} look="focused" run="mid" mark />),
          tvCell('кнопка · focus', <div style={{ display: 'flex', gap: 16 }}><BtnSecondary label="Ping all" icon="pulse" state="focus" /><BtnPrimary label="Add configuration" state="focus" /></div>),
          tvCell('полоса экрана · назад, покой', <TvScreenBand back="Info" title="Logs" actions={<BtnSecondary label="Send" icon="send" />} />, TV_BOX.width + 16),
          tvCell('полоса экрана · назад, focus', <TvScreenBand back="Settings" backFocus title="Split tunneling" />, TV_BOX.width + 16),
          tvCell('длинный заголовок · TV36 ru: 289 из 342', <TvBandSpecimen back="Инфо" title="Инспектор маршрутов" actions={<BtnSecondary label="Отправить" icon="send" />} />, TV_BOX.width + 16),
          tvCell('длинный заголовок · TV36 de: 227 из 375', <TvBandSpecimen back="Info" title="Routing-Inspektor" actions={<BtnSecondary label="Senden" icon="send" />} />, TV_BOX.width + 16),
          tvCell('самый длинный · как TV33, отправка из Inspector, ru: 422 из 529', <TvBandSpecimen back="Инспектор маршрутов" title="Отправить на другое устройство" />, TV_BOX.width + 16),
          tvCell('самый длинный · TV19 de: 385 из 529', <TvBandSpecimen back="Hinzufügen" title="Von anderem Gerät empfangen" />, TV_BOX.width + 16),
          tvCell('имя длиннее места · TV41, две строки', <TvBandSpecimen back="Лицензии" title="flutter_local_notifications_platform_interface" />, TV_BOX.width + 16),
          tvCell('имя длиннее двух строк · TV63, многоточие после второй', <TvBandSpecimen back="Главная" title="SpeedyVPN Premium Europe, Asia and the Americas for every device in the family, unlimited" />, TV_BOX.width + 16),
        ]}
      />
    </div>
    <TvFocusRecord />
    <SpecRules columns={4} rules={rulesFrom('cards/K32-tv-shell.rules.md')} />
  </Spec>
);

Object.assign(window, {
  TvLeadHead,
  TvPage,
  TvScreen,
  TvMarquee,
});
