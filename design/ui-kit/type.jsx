// S2 — typography, geometry and icons: the one type scale with its notes, the geometry scales
// (KitGeometry, in ui-kit/geometry.jsx), and the GlitchIcons set.

const TEK = "'Tektur',sans-serif", FIRA = "'Fira Sans',sans-serif", MONO = "'JetBrains Mono',monospace";
const T = (n, f, w, s, lh, spec, use, sample, o) => Object.assign({ n, f, w, s: s + 'px', lh: lh + 'px', spec, use, sample, ls: '0', tt: 'none', c: 'var(--fg)' }, o || {});
const types = [
  T('display', TEK, 500, 20, 28, 'Tektur 500 · 20/28', 'заголовок экрана', 'Настройки'),
  T('headline', TEK, 400, 20, 28, 'Tektur 400 · 20/28', 'заголовок пустого состояния, крупный заголовок раздела', 'Серверов пока нет'),
  T('title', TEK, 400, 16, 24, 'Tektur 400 · 16/24', 'заголовок контейнера (sheet, drawer, dialog), карточки и top-bar; локация под маскотом', 'Выйти из аккаунта?'),
  T('label', TEK, 500, 14, 20, 'Tektur 500 · 14/20', 'кнопки, вкладки, заголовок карточки-секции', 'Начать пробный период'),
  T('row-title', FIRA, 500, 14, 20, 'Fira Sans 500 · 14/20', 'заголовок строки: группа настроек F19, строки списков', 'Подключаться при запуске'),
  T('label-s', TEK, 500, 12, 16, 'Tektur 500 · 12/16', 'статусы, маленький сегмент, компактные чипы на Tektur, подпись активной вкладки', 'Подключено', { c: 'var(--accent-green)' }),
  T('overline', TEK, 500, 12, 16, 'Tektur 500 · 12/16 · +8% · капс', 'подписи секций, шапки таблиц, подписи групп чипов', 'Подключение', { ls: '0.08em', tt: 'uppercase', c: 'var(--muted-fg)' }),
  T('body', FIRA, 400, 14, 20, 'Fira Sans 400 · 14/20', 'текст по умолчанию, текст в полях', 'Оформите подписку, чтобы продолжить пользоваться премиум-функциями.', { c: 'var(--strong-muted)' }),
  T('body-s', FIRA, 400, 12, 16, 'Fira Sans 400 · 12/16', 'подписи, мета, подсказки, помощь и ошибка под полем', 'Пробный период до 15.10.2026', { c: 'var(--muted-fg)' }),
  T('code', MONO, 400, 14, 20, 'JetBrains Mono 400 · 14/20 · +3%', 'конфиги, ссылки, коды, поля кода и конфига', 'vless://8f3ac91e@spellbox.io:443', { ls: '0.03em' }),
  T('code-s', MONO, 400, 12, 16, 'JetBrains Mono 400 · 12/16', 'пинг, чипы, инлайн-значения, таймеры', '87ms · 01:42:17 · K7Q2M9'),
  T('micro', FIRA, 500, 10, 12, 'Fira Sans 500 · 10/12', 'только бейджи', '9+', { c: 'var(--accent-green)' }),
  T('code-l', MONO, 500, 20, 28, 'JetBrains Mono 500 · 20/28', 'исключение: только цифры поля кода (F15) — уникальный тип поля, цифре нужна своя ячейка 16 × 28', '4829 1057'),
];

const typeNotes = [
  { t: 'Перевод старых кеглей', items: ['24 → display (20/28). 22 и 20 → headline. 18 → title, или headline, если это настоящий заголовок.', 'Tektur: 16 и 15 → title; 14 → label, 14 капсом → overline; 12 → label-s; 11 и 10.5 капсом → overline.', 'Fira Sans: 13 и 14 → body; 12 → body-s; 11 и 10 → body-s, в бейджах → micro.', 'JetBrains Mono: 14 → code; 12, 11 и 10 → code-s.', 'Межстрочный — только из таблицы. Одно исключение в шкале — code-l, цифры поля кода F15. Своё начертание вне шкалы — только у лого и подписи маскота.'] },
  { t: 'Поля ввода — один стиль на поле', items: ['Плейсхолдер и значение — одним стилем: у поля не бывает двух кеглей.', 'app-input, search, rename — body 14/20, Fira Sans. Поиск больше не на Tektur 12.', 'code и config — code 14/20, JetBrains Mono, плейсхолдер тоже: «Paste config or subscription link» моноширинный.', 'Сообщение под полем — body-s, одна строка в зарезервированной строке 16; статус внутри поля не пишется. Многострочный config растёт строками по 20px.'] },
  { t: 'Разделители', items: ['В интерфейсе продукта нет знаков-разделителей: ни «•», ни «·», ни «|», ни « — » между данными.', 'Разные данные — в разных слотах. Пинг стоит в своей колонке или слоте, трафик — шкала и её значение, статус — цвет или одна фраза.', 'Одно значение из частей различается цветом или весом, через обычный пробел или gap: «vless xhttp».', 'Фраза пишется словами: «Search by name, protocol or country», «Least ping across all providers».'] },
  { t: 'Начертания, капс, минимум', items: ['400 — весь текст по умолчанию: headline, title, body, code.', '500 — интерактивное, статус и заголовок экрана: display, label, label-s, overline, row-title, micro; и code-l в поле кода.', '600 в шкале нет: заголовок экрана — display 500 20/28.', 'Капс — только overline и подпись маскота; акцент — цветом, не весом.', 'Минимум — 12px; 10 — только micro в бейджах. Контраст текста 4.5:1 (WCAG 2.2), цель клика от 24×24 — на телефоне 48 (icon-btn 32 с зоной 48, кнопки 40), на десктопе 28 и 32.'] },
  { t: 'Переносы', items: ['Заголовки шторок, дроверов и диалогов переносятся, до 2 строк, не обрезаются; бюджет символов — в F6, F12, F13.', 'Имена серверов, стран, устройств, моделей — одна строка, многоточие (F7).', 'Локация под маскотом — до 2 строк.', 'Тексты сообщений и шторок переносятся свободно. Числа и коды — моноширинные, не переносятся.'] },
];

const iconSet = ['account_circle', 'action_key', 'add', 'add_card', 'android', 'arrow_back', 'arrow_back_ios', 'arrow_downward', 'arrow_forward', 'arrow_forward_ios', 'arrow_outward', 'arrow_upward', 'attach_money', 'avg_time', 'bitcoin', 'block', 'bolt', 'bookmark', 'box', 'build', 'burger', 'cart', 'category_search', 'celebration', 'chart', 'check', 'check_circle', 'clarify', 'close', 'content_paste', 'copy', 'credit_card', 'credit_card_heart', 'currency_exchange', 'currency_ruble', 'dark_mode', 'data_object', 'delete_forever', 'description', 'design_services', 'devices', 'dns', 'download', 'drag_indicator', 'edit_note', 'extension', 'favorite', 'flag', 'gift', 'glitch_icon', 'globe', 'globe_2_question', 'grid_view', 'group', 'group_add', 'group_remove', 'groups', 'hard_drive', 'help_center', 'home', 'info', 'keep', 'key', 'keyboard_arrow_down', 'keyboard_arrow_up', 'lan', 'language', 'light_mode', 'lock', 'logout', 'loyalty', 'mail', 'mark_all_as_read', 'mobiledata_arrows', 'more_vert', 'notifications', 'notifications_unread', 'palette', 'pause', 'pencil', 'person_alert', 'phone_cancel', 'play_arrow', 'playlist_add_check', 'playlist_remove', 'power_settings_circle', 'power_settings_new', 'public', 'pulse', 'qr_code', 'qr_scan', 'queue_play_next', 'receipt_long', 'redeem', 'remove', 'reset', 'reviews', 'route', 'rows_view', 'search', 'send', 'settings', 'share', 'shield_lock', 'smartphone', 'speed', 'star', 'star_outline', 'stop', 'support_agent', 'telegram', 'timer_off', 'tune', 'upload', 'visibility', 'visibility_off', 'vpn_lock', 'warning', 'wifi_off', 'wifi_tethering', 'workspace_premium', 'zoom_out'];

UIKIT.cards.S2 = () => (
  <div style={{ width: 1000, borderRadius: 12, boxShadow: '0 0 0 1px var(--border)', background: 'var(--surface)', padding: 24, display: 'flex', flexDirection: 'column', gap: 24, color: 'var(--fg)' }}>
    <div style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Типографика — одна шкала для расширения и приложения · Tektur · Fira Sans · JetBrains Mono</div>
    <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr) 88px 232px 248px', gap: '12px 24px', alignItems: 'baseline' }}>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Образец</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Роль</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Шрифт · кегль/строка</span>
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Где</span>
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
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>glitch-art · своё начертание</span>
      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>только лого: top-bar попапа, шапка окна</span>
      <span style={{ font: "500 18.6px/24px 'JetBrains Mono',monospace", letterSpacing: '-0.02em', textTransform: 'uppercase', color: 'var(--strong-muted)' }}>Подключить</span>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>mascot</span>
      <span style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--muted-fg)' }}>JetBrains Mono 500 · капс · −2% · 24·D/217</span>
      <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)' }}>подпись в визоре маскота, D — ширина пса: 18.6 при 168, 24 при 217, 16.8 при 151.9 (F4)</span>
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
      <span style={{ font: "500 12px/16px 'Tektur',sans-serif", letterSpacing: '0.08em', textTransform: 'uppercase', color: 'var(--muted-fg)' }}>Иконки — свой шрифт GlitchIcons · 122 глиф · 12 / 16 / 24 / 32</span>
      <div style={{ display: 'grid', gridTemplateColumns: 'minmax(0,1fr) 232px', gap: 24, alignItems: 'center' }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>
            {'Все иконки — '}
            <code style={{ font: "400 12px/16px 'JetBrains Mono',monospace", color: 'var(--fg)' }}>{'<glitch-icon name size>'}</code>
            {' из glitch-icons.js: шрифт приложения GlitchIcons.otf, собранный из векторов иконок. Имя — имя файла вектора в snake_case.'}
          </span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>size — длина самой длинной стороны рисунка, как меряет дизайн: иконка 16 по длинной стороне ровно 16. Шрифт вписывает эту сторону в часть em-бокса, поэтому глиф ставится кеглем size × 240/169 — это GlitchMetrics.iconEmScale приложения. Бокс элемента — size × size, глиф по центру.</span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Поэтому иконки крупнее, чем были с Material Symbols, — так и задумано. Размеры — только 12 / 16 / 24 / 32 (геометрия ниже); пунктир справа — бокс size × size.</span>
          <span style={{ font: "400 12px/16px 'Fira Sans',sans-serif", color: 'var(--strong-muted)', textWrap: 'pretty' }}>Имени нет в наборе — элемент рисует его Material Symbols Rounded и получает атрибут data-missing: дыра видна на странице и не ломает её.</span>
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
