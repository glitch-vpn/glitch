// F5 — cards, list rows, the navigation and a message. One cue per container: a card is a fill and no ring;
// a list row has no ring and no fill until the pointer, and the selected row is a neutral fill a step above
// the hover, with no ring and no hue.

const { NL, cell, card, GridCard } = UIKIT.grid;

// The bottom navigation's tabs with [active] lit; the page's tabs() draws the same bar for S3.
function tabs(active) {
  return [['home', 'home', 'Главная'], ['servers', 'hard_drive', 'Серверы'], ['settings', 'settings', 'Настройки'], ['profile', 'account_circle', 'Профиль']].map(([k, icon, label]) => ({ icon, label, active: k === active, bg: k === active ? 'var(--accent-blue-fg)' : 'transparent', ic: k === active ? 'var(--bg)' : 'var(--fg)' }));
}
// A message in the content: bg is its fill, col its ring and icon, tc its words.
const msgc = (bg, col, tc, icon, text) => cell({ isMsg: true, bg, col, tc, icon, text, mh: '40px' });

const cards = { w: '760px', cols: '340px 340px', cells: [
  card({ hasFlag: true, flag: NL, text: 'Нидерланды', hasSub: true, sub: 'Amsterdam 2', fw: 400, hasTrail: true, trail: 'arrow_forward_ios', mh2: '56px', hasCap: true, cap: 'select-server-btn · телефон · радиус 12', mh: '72px' }),
  card({ hasFlag: true, flag: NL, text: 'Amsterdam 1', fw: 400, fs: '16px', lh: '24px', tg: '0px', ff: "'Tektur',sans-serif", hasSub: true, hasLead: true, sub: 'Glitch VPN', hasPing: true, ping: '1200', pc: 'var(--danger)', pr: '12px', hasBtn: true, btn: 'Change', r: '8px', mh2: '56px', hasCap: true, cap: 'select-server-btn · desktop · Auto · радиус 8, Change 32', mh: '72px' }),
  cell({ isNav: true, tabs: tabs('home'), hasCap: true, cap: 'top-bar 48 · статус-точка 24 · app-bar 56', mh: '140px' }),
  card({ hasIcon: true, icon: 'public', text: 'Автоматически', bg: 'var(--surface3)', bd: 'transparent', hasTrail: true, trail: 'check', ts: '16', tc: 'var(--accent-green-fg)', hasCap: true, cap: 'строка списка · selected — заливка surface3, без кольца', mh: '64px' }),
  card({ hasIcon: true, icon: 'bolt', text: 'Подключаться при запуске', hasToggle: true, bd: 'transparent', hasCap: true, cap: 'карточка — заливка surface, без кольца', mh: '64px' }),
  card({ hasFlag: true, flag: 'assets/images/flags/us.png', text: 'США', op2: 0.5, bg: 'transparent', bd: 'transparent', hasTrail: true, trail: 'lock', ts: '16', tc: 'var(--accent-yellow)', hasCap: true, cap: 'строка списка · premium', mh: '64px' }),
  card({ hasIcon: true, icon: 'devices', text: 'Мои устройства', bg: 'transparent', bd: 'transparent', hasTrail: true, trail: 'arrow_forward_ios', hasCap: true, cap: 'строка списка · без кольца и заливки', mh: '64px' }),
  card({ hasIcon: true, icon: 'devices', text: 'Мои устройства', bg: 'var(--surface2)', bd: 'transparent', hasTrail: true, trail: 'arrow_forward_ios', hasCap: true, cap: 'строка списка · hover — заливка surface2', mh: '64px' }),
  msgc('var(--accent-bg-yellow)', 'var(--accent-yellow)', 'var(--warning-fg)', 'warning', 'Без 2FA аккаунт будет менее защищён.'),
], stage: true, rcols: '1fr 1fr', rules: [{ t: 'Карточки и строки', items: ['Один признак на контейнер: карточка или группа — заливка или кольцо, никогда оба. Карточка — заливка surface без кольца, радиус 12 на телефоне и 8 на десктопе.', 'Строка списка — без кольца и без заливки; hover — заливка surface2, pressed — surface3. Выбранная — нейтральная заливка на ступень выше hover: surface3 в списке на surface (hover surface2) и в таблице на bg (hover surface: surface2 в тёмной теме от него не отличить); без кольца и без цвета, под курсором не меняется. Чекбокс, радио и check выбора остаются как есть. Премиум без доступа — 0.5 + lock.', 'min-height 40 (с подписью 56), padding 8 4 8 12, gap 12, флаг 24×16. Заголовок строки — row-title, Fira Sans 500 14/20; Tektur — у кнопок, вкладок и заголовков.', 'select-server-btn в приложении — карточка: заливка surface без кольца, 56, padding 8 12: флаг 24×16, сервер в title 16/24 Tektur, под ним только провайдер body-s muted; если сервер выбрал Auto, перед именем провайдера vpn_lock 12 muted-fg через 4. Пинг — в своём слоте справа от текста, перед «Change» или шевроном: code-s в цвете K8 (до 150 green, до 500 yellow, выше и n/a — danger), «ms» muted, как в строках списков. desktop — справа F1 secondary «Change» 32 и радиус 8, mobile — шеврон 12 в 32 и радиус 12; в остальном одинаково.'] }, { t: 'Навигация и сообщения', items: ['Плавающая «таблетка» снизу, отступ 16: фон bg, обводка 1px border, тень overlay-inv. Активная вкладка — accent-blue, иконка и подпись bg; остальные — только иконка fg.', 'Анимация переключения вкладок — F17.', 'Предупреждение в контенте — accent-bg-yellow + обводка и иконка accent-yellow, текст warning-fg, padding 12, иконка 16 (шторка D5).', 'Пояснение в контенте — простой текст body muted-fg, без подложки, обводки и иконки.', 'Копирование подтверждается самой кнопкой: состояние «скопировано» F1, без тоста.', 'Остальные сообщения — тосты F8 трёх видов: успех accent-green, предупреждение accent-yellow, ошибка danger.'] }] };

UIKIT.cards.F5 = () => <GridCard {...cards} />;
