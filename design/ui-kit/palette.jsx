// S1 — the palette: every colour role's value in the four themes, and where the role is used.

const P = (role, vals, use) => ({ role, vals, use });
const palette = [
  P('bg', ['rgb(0,0,0)', 'rgb(255,255,255)', 'rgb(249,252,254)', 'rgb(255,250,250)'], 'фон попапа, кнопки primary, текст на accent'),
  P('surface', ['rgb(28,28,28)', 'rgb(247,247,247)', 'rgb(238,244,246)', 'rgb(250,241,241)'], 'top-bar, карточки, шторки, тосты'),
  P('surface2', ['rgb(33,33,33)', 'rgb(236,236,236)', 'rgb(223,232,235)', 'rgb(240,228,227)'], 'icon-btn, поиск, hover'),
  P('surface3', ['rgb(45,45,45)', 'rgb(222,222,222)', 'rgb(205,218,222)', 'rgb(227,211,210)'], 'обводка карточек, разделители, выбранная строка'),
  P('border', ['rgb(58,58,58)', 'rgb(207,207,207)', 'rgb(183,199,204)', 'rgb(210,191,190)'], 'обводки'),
  P('divider', ['rgb(129,129,129)', 'rgb(154,154,154)', 'rgb(124,142,148)', 'rgb(156,134,134)'], 'ручка, ползунок, полоса таймера; не текст'),
  P('fg', ['rgb(254,254,241)', 'rgb(28,28,28)', 'rgb(11,23,27)', 'rgb(28,18,18)'], 'основной текст, иконки'),
  P('strong-muted', ['rgb(213,213,201)', 'rgb(61,61,61)', 'rgb(46,60,64)', 'rgb(67,53,53)'], 'локация, вторичный текст, подпись маскота'),
  P('muted-fg', ['rgb(180,178,171)', 'rgb(97,97,97)', 'rgb(79,95,101)', 'rgb(104,88,87)'], 'подписи, статусы, disabled-текст'),
  P('accent-blue', ['rgb(39,200,247)', 'rgb(31,156,234)', 'rgb(31,156,234)', 'rgb(31,156,234)'], 'активная вкладка, ссылки, aberration'),
  P('accent-green', ['rgb(84,251,67)', 'rgb(54,179,102)', 'rgb(54,179,102)', 'rgb(54,179,102)'], 'подключено, выбранный контрол (сегмент, чип, радио, чекбокс, свотч темы, check в строке, иконка активной вкладки и рейла), успех, aberration'),
  P('accent-yellow', ['rgb(255,196,61)', 'rgb(237,185,53)', 'rgb(201,131,0)', 'rgb(237,185,53)'], 'предупреждение — обводка, иконка, полоса тоста, шкала; подключение; слова предупреждения — warning-fg'),
  P('warning-fg', ['rgb(255,196,61)', 'rgb(119,88,11)', 'rgb(130,84,0)', 'rgb(119,88,11)'], 'текст предупреждения и жёлтого кода цвета (пинг 151–500, wg и awg, уровень warn, подключение, проверки не все): строка под полем, метка unencrypted, срочная мета подписки, предупреждение в контенте; в тёмной — значение accent-yellow, в светлых — тёмный оттенок того же тона, от 4.5:1 на bg, surface, surface2, surface3 и accent-bg-yellow'),
  P('focus', ['rgb(213,213,201)', 'rgb(61,61,61)', 'rgb(46,60,64)', 'rgb(67,53,53)'], 'кольцо фокуса клавиатуры и D-pad: кольцо F1, кольцо по визору F4, кольца шторки, дровера, поля и меню, кольца TV; в каждой теме — значение strong-muted: на тон легче fg (решение человека, 17.11.2026), у визора его держит пояс bg (F4). Отвергнуто accent-blue-fg: сливалось с синей рамкой визора и синими заливками'),
  P('accent-blue-fg', ['rgb(39,200,247)', 'rgb(14,96,147)', 'rgb(14,96,147)', 'rgb(14,96,147)'], 'текст и значок цвета accent-blue: ссылка, протокол TLS, уровень info, исход direct; в тёмной — значение accent-blue, в светлых — тёмный оттенок, от 4.5:1 на bg, surface, surface2, surface3 и accent-bg-*; те же значки и обводки от 3:1'),
  P('accent-green-fg', ['rgb(84,251,67)', 'rgb(32,105,60)', 'rgb(32,105,60)', 'rgb(32,105,60)'], 'текст, значок и обводка цвета accent-green: выбранный контрол, check, радио, пинг до 150, подключено; в тёмной — значение accent-green, в светлых — тёмный оттенок, от 4.5:1 на bg, surface, surface2, surface3 и accent-bg-*'),
  P('accent-pink-fg', ['rgb(249,65,164)', 'rgb(182,3,84)', 'rgb(182,3,84)', 'rgb(182,3,84)'], 'текст цвета accent-pink: исход reject, кнопка danger; в тёмной — значение accent-pink, в светлых — тёмный оттенок, от 4.5:1 на bg, surface, surface2, surface3 и accent-bg-*'),
  P('warning-mark', ['rgb(255,196,61)', 'rgb(151,112,13)', 'rgb(151,112,13)', 'rgb(151,112,13)'], 'обводка и значок предупреждения, где accent-yellow ниже 3:1 (колонка протокола K12, обводка поля, кольцо блока, значок warning); в тёмной — значение accent-yellow, в светлых — от 3:1 на bg, surface, surface2, surface3 и accent-bg-yellow'),
  P('accent-pink', ['rgb(249,65,164)', 'rgb(200,30,111)', 'rgb(207,3,96)', 'rgb(207,3,96)'], 'ошибка, выход, aberration'),
  P('danger', ['rgb(209,46,111)', 'rgb(184,30,90)', 'rgb(189,0,82)', 'rgb(189,0,82)'], 'hover danger, высокий пинг, рамка визора при ошибке'),
  P('danger-fg', ['rgb(255,86,153)', 'rgb(184,30,90)', 'rgb(184,0,80)', 'rgb(184,0,80)'], 'текст цвета danger: сообщение об ошибке, пинг n/a и выше 500, уровень error, срочный срок; в тёмной — тот же тон, светлее danger, в светлых — от 4.5:1 на bg, surface, surface2, surface3 и accent-bg-*'),
  P('accent-bg-blue', ['rgb(44,48,53)', 'rgb(209,243,255)', 'rgb(209,243,255)', 'rgb(209,243,255)'], 'подложка инфо, маскот в ожидании'),
  P('accent-bg-green', ['rgb(46,53,44)', 'rgb(219,245,219)', 'rgb(219,245,219)', 'rgb(219,245,219)'], 'подложка успеха и выбранного контрола (сегмент, чип), ✓ в rename, линза при подключении'),
  P('accent-bg-yellow', ['rgb(50,50,45)', 'rgb(248,243,232)', 'rgb(248,243,232)', 'rgb(248,243,232)'], 'маскот при подключении'),
  P('accent-bg-pink', ['rgb(53,44,52)', 'rgb(255,225,233)', 'rgb(255,225,233)', 'rgb(255,225,233)'], 'подложка ошибки, маскот при ошибке'),
  P('mascot-active', ['rgb(254,254,241)', 'rgb(247,247,247)', 'rgb(238,244,246)', 'rgb(250,241,241)'], 'маскот, active — в F4 не используется'),
  P('mascot-inactive', ['rgb(45,45,45)', 'rgb(207,207,207)', 'rgb(183,199,204)', 'rgb(210,191,190)'], 'маскот, inactive — в F4 не используется'),
  P('overlay', ['#08080880', '#08080859', '#08080859', '#08080859'], 'скрим шторок, дроверов и диалогов: затемняет во всех темах'),
  P('overlay-inv', ['#3c3c3c40', '#08080859', '#08080859', '#08080859'], 'тени: нижняя навигация, тосты'),
  P('brand ×4', ['rgb(39,200,247)', 'rgb(84,251,67)', 'rgb(249,65,164)', 'rgb(255,196,61)'], 'blue · green · pink · gold, одинаковы во всех темах: лого, рамка визора, лоадер маскота'),
  P('main-dark-theme', ['rgb(45,45,45)', 'rgb(45,45,45)', 'rgb(45,45,45)', 'rgb(45,45,45)'], 'свотч тёмной темы в выборе темы, константа'),
  P('main-light-theme', ['rgb(222,222,222)', 'rgb(222,222,222)', 'rgb(222,222,222)', 'rgb(222,222,222)'], 'свотч светлой темы в выборе темы, константа'),
  P('main-rose-theme', ['rgb(227,211,210)', 'rgb(227,211,210)', 'rgb(227,211,210)', 'rgb(227,211,210)'], 'свотч темы Light Rose в выборе темы, константа'),
  P('main-cyan-theme', ['rgb(205,218,222)', 'rgb(205,218,222)', 'rgb(205,218,222)', 'rgb(205,218,222)'], 'свотч темы Light Cyan в выборе темы, константа'),
];

UIKIT.cards.S1 = () => (
  <div style={{ width: 1000, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 0, fontFamily: "'Fira Sans',sans-serif", color: 'var(--fg)' }}>
    <div style={{ display: 'grid', gridTemplateColumns: '120px repeat(4,152px) minmax(0,1fr)', gap: 12, paddingBottom: 8, font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>
      <span>ROLE</span>
      <span>DARK · :ROOT</span>
      <span>LIGHT NEUTRAL</span>
      <span>LIGHT CYAN</span>
      <span>LIGHT ROSE</span>
      <span>ГДЕ</span>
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
    <div style={{ paddingTop: 12, borderTop: '1px solid var(--surface3)', font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--muted-fg)' }}>overlay в трёх светлых темах — rgba(8,8,8,0.35), намеренно не белая вуаль из Figma (#ffffff59 и соседние): та осветляет страницу, а скрим должен затемнять, как в тёмной теме. Каноническое значение — системное; Figma больше не обновляется.</div>
  </div>
);
