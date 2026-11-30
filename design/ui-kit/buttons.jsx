// F1 — buttons: every type in every state, the copied state, the compact size, and the desktop's sizes
// on its 32 grid. The icon-btn is ghost by default; the tonal one is a plate for a control over content.

const { ab, cell, head, rowc, GridCard } = UIKIT.grid;

const btnBase = { isBtn: true, h: '40px', w: '144px', pad: '0', r: '8px', bg: 'transparent', sh: 'none', ol: 'none', col: 'var(--fg)', ic: 'inherit', isLoader: false, bar1: 'block', hasIcon: false, icon: '', hasLabel: true, hasTrail: false, gap: '8px', ff: "'Tektur',sans-serif", fw: 500, fs: '14px', lh: '20px', td: 'none' };
const states = ['calm', 'hover', 'pressed', 'focus', 'loading', 'disabled'];
const btnDefs = {
  primary: (st) => ({ text: 'Подключить', bg: st === 'hover' ? 'var(--surface2)' : 'var(--bg)', sh: ab(st === 'calm' || st === 'focus' ? 3 : st === 'hover' ? 5 : 1), col: st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  secondary: (st) => ({ text: 'Скопировать', hasIcon: true, icon: 'copy', bg: st === 'hover' ? 'var(--surface)' : st === 'pressed' ? 'var(--surface2)' : 'transparent', sh: st === 'hover' ? '1px 0 0 0 var(--accent-pink),-1px 0 0 0 var(--accent-green),0 1px 0 0 var(--accent-blue),0 -1px 0 0 var(--accent-yellow)' : 'inset 0 0 0 1px var(--border)', col: st === 'pressed' || st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  'secondary-icon': (st) => Object.assign(btnDefs.secondary(st), { w: '40px', h: '40px', hasLabel: false, icon: 'qr_scan' }),
  danger: (st) => ({ text: 'Выйти', hasIcon: true, icon: 'logout', bg: st === 'hover' || st === 'pressed' ? 'var(--danger)' : 'var(--surface)', sh: st === 'pressed' ? 'inset 0 0 0 2px var(--bg)' : `0 0 0 1px ${st === 'hover' ? 'var(--danger)' : 'var(--accent-pink)'}`, col: st === 'hover' || st === 'pressed' ? 'var(--on-danger)' : st === 'disabled' ? 'var(--muted-fg)' : 'var(--accent-pink)' }),
  'icon-btn': (st) => ({ w: '32px', h: '32px', hasLabel: false, hasIcon: true, icon: 'copy', bg: st === 'hover' ? 'var(--surface2)' : st === 'pressed' ? 'var(--surface3)' : 'transparent', sh: 'none' }),
  // A two-position action, a server's favourite: the glyph is the position, outline off and fill on; colour does not
  // carry it. Off is muted-fg and turns fg under the pointer, pressed and in focus; on is fg.
  'icon-btn · toggle, off': (st) => Object.assign(btnDefs['icon-btn'](st), { icon: 'star_outline', ic: st === 'calm' || st === 'disabled' ? 'var(--muted-fg)' : 'var(--fg)' }),
  'icon-btn · toggle, on': (st) => Object.assign(btnDefs['icon-btn'](st), { icon: 'star', ic: 'var(--fg)' }),
  'icon-btn · tonal': (st) => ({ w: '32px', h: '32px', hasLabel: false, hasIcon: true, icon: 'close', bg: st === 'hover' ? 'var(--surface3)' : st === 'pressed' ? 'var(--border)' : 'var(--surface2)', sh: 'none' }),
  link: (st) => ({ text: 'Смотреть тарифы', hasTrail: true, gap: '4px', ff: "'Fira Sans',sans-serif", fw: 400, fs: '12px', lh: '16px', w: 'auto', h: '24px', td: 'underline', col: st === 'hover' ? 'var(--fg)' : st === 'pressed' ? 'var(--muted-fg)' : 'var(--accent-blue)' }),
};
const btnStates = [...states, 'скопировано'];
const btnCells = [head(''), ...btnStates.map(head)];
const compact = { h: '32px', w: '136px', pad: '0 12px', fs: '12px', lh: '16px' };
// The desktop, on its 32 grid: primary, secondary and danger 32 with padding 0 12, compact 24 with 0 8,
// secondary-icon 32, the ghost icon-btn 28, and 24 inside a table row or a field.
const desktop = { h: '32px', w: '136px', pad: '0 12px' };
const desktopCompact = { h: '24px', w: '120px', pad: '0 8px', fs: '12px', lh: '16px' };
const btnRows = Object.keys(btnDefs).map((k) => [k, k, {}]);
btnRows.splice(btnRows.findIndex(([k]) => k === 'link') + 1, 0, ['link · icon', 'link', { hasIcon: true, icon: 'telegram', isz: '12', hasTrail: false, text: 'Пробный период' }], ['link · code', 'link', { hasTrail: false, text: '127.0.0.1:10808', ff: "'JetBrains Mono',monospace" }]);
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · compact', k, compact]));
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · десктоп 32', k, desktop]));
btnRows.push(['secondary-icon · десктоп 32', 'secondary-icon', { w: '32px', h: '32px' }]);
btnRows.push(...['primary', 'secondary', 'danger'].map((k) => [k + ' · compact · десктоп 24', k, desktopCompact]));
btnRows.push(['icon-btn · десктоп 28', 'icon-btn', { w: '28px', h: '28px' }]);
btnRows.push(['icon-btn · в таблице и поле 24', 'icon-btn', { w: '24px', h: '24px' }]);
const COPY_ROWS = ['icon-btn', 'secondary-icon', 'icon-btn · десктоп 28', 'icon-btn · в таблице и поле 24', 'secondary-icon · десктоп 32'];
btnRows.forEach(([name, k, extra]) => {
  btnCells.push(rowc(name));
  btnStates.forEach((st) => {
    if (st === 'скопировано') {
      if (name === 'secondary · compact' || name === 'secondary · compact · десктоп 24') { btnCells.push(cell(Object.assign({}, btnBase, btnDefs[k]('calm'), extra, { icon: 'check', ic: 'var(--accent-green-fg)', op: 1, mh: '48px' }))); return; }
      if (!COPY_ROWS.includes(name)) { btnCells.push(cell({ mh: '48px' })); return; }
      btnCells.push(cell(Object.assign({}, btnBase, btnDefs[k]('calm'), extra, { icon: 'check', col: 'var(--accent-green-fg)', op: 1, mh: '48px' })));
      return;
    }
    const o = Object.assign({}, btnBase, btnDefs[k](st), extra);
    if (st === 'focus') o.ol = '2px solid var(--focus)';
    if (st === 'loading') { if (k === 'link') { o.text = '—'; o.hasTrail = false; o.hasIcon = false; } else { o.isLoader = true; o.hasIcon = false; o.hasLabel = false; if (k === 'primary') o.sh = ab(1); if (k.startsWith('icon-btn') || k === 'secondary-icon') o.bar1 = 'none'; } }
    btnCells.push(cell(Object.assign(o, { op: st === 'disabled' ? 0.4 : 1, mh: '48px' })));
  });
});

const buttons = { w: '1320px', cols: '128px repeat(7,148px)', cells: btnCells, rcols: 'repeat(3,1fr)', rules: [
  { t: 'Когда какая', items: ['primary — одно главное действие на экране: подключиться, активировать триал, принять условия. Aberration-тень 3px: accent-green / accent-blue / accent-pink.', 'secondary — второстепенные: «Я сохранил код», «Скопировать все», «Отмена».', 'secondary-icon — квадратная secondary в высоту контрола (40 на телефоне, 32 на десктопе): кнопка-иконка рядом с кнопкой той же высоты (QR рядом с Paste в приложении).', 'В шторках (F6) и дроверах (F12) приложения кнопка действия — secondary на всю ширину (Add, Done); отдельного «большого» варианта нет.', 'danger — необратимое: выход, удаление устройства. Только внутри диалога подтверждения (F13).', 'icon-btn — ghost по умолчанию: без заливки до hover и нажатия, кольца нет никогда, только кольцо фокуса. Копировать, показать код, меню, закрыть; каждое действие шапки — шапки окна, телефона и экрана, ← и × шторки и дровера — ghost.', 'icon-btn · toggle — действие с двумя положениями: избранное сервера (K11, K12, K33, K36). Положение — сам глиф: контур star_outline — выкл, заливка star — вкл; цвет его не несёт, поэтому читается и без цвета, и с трёх метров. Вкл — fg. Выкл — muted-fg, чтобы столбец кнопок в списке стоял тише имён, и fg, когда строка подсвечена (под указателем, в фокусе клавиатуры и D-pad), под указателем на самой кнопке и в её фокусе. Нажатие переключает сразу, без тоста. Отвергнуто: одна звезда, окрашенная в accent-yellow для вкл (цвет — единственный признак, жёлтый уже значит предупреждение и пинг 151–500); заливка кнопки во вкл (плашка — это pressed и tonal, не положение).', 'icon-btn · tonal — подложка surface2 без кольца, 32: только для контрола поверх контента или картинки (× баннера) или для одиночного отдельного действия.', 'Кольцо — только у текстовых кнопок (secondary, danger), не у icon-btn.', 'link — высота 24, body-s в accent-blue, подчёркивание 1px с отступом 3 — линия проходит под выносными элементами, не по ним. Две формы. Внешняя — arrow_outward 12 через 4, открывает браузер (тарифы). Действие в приложении (например «Browse…») — без стрелки. Ссылка ведёт куда-то; то, что переключает режим на месте («Edit» / «Done»), — кнопка, не ссылка.', 'link · icon — иконка 12 перед текстом, по размеру текста body-s и по его оптическому центру, gap 4, без стрелки; иконка в цвете текста и меняется с состоянием.', 'link · code — ссылка, чей текст — значение: адрес, число, код. Шрифт code-s (JetBrains Mono 12/16), всё остальное как у link: 24, accent-blue, подчёркивание 1px с отступом 3, без стрелки — действие в приложении. Например адрес прокси в статусе главной (K9) открывает дровер или шторку с адресом и учётными данными (K22).', 'compact — те же primary, secondary и danger высотой 32 с текстом label-s; для CTA в тостах и инбоксе (F8).'] },
  { t: 'Состояния', items: ['hover: primary тень 3→5px и фон surface2; secondary — фон surface и 4-цветная 1px обводка accent; danger заливается danger, текст on-danger; icon-btn — заливка surface2 (tonal — surface3).', 'pressed: тень 1px (primary), фон surface2/border; icon-btn — surface3 (tonal — border); текст secondary — muted-fg; danger — заливка danger, кольцо 2px bg внутри, текст on-danger.', 'Текст на заливке danger — --on-danger, светлый в каждой теме: fg в тёмной, bg в светлых. Чёрный на красном не читается ни в одной теме. Переменная объявлена по [data-theme] рядом с токенами, как у маскота: производная от токенов, не новый токен.', 'focus (Tab): кольцо 2px focus — токен со значением strong-muted в каждой теме, — отступ 2px. Мышь кольцо не показывает. strong-muted, а не fg: кольцо на тон легче текста кнопки и не спорит с ним (решение человека, 17.11.2026), а на bg и поверхностях до surface3 оно не ниже 8:1 в каждой теме. Отвергнуто accent-blue-fg: синее кольцо терялось у синих заливок (aberration primary, активная вкладка, сегмент direct) и у синей рамки визора; нейтральное кольцо отделено от любой акцентной заливки.', 'loading: лоадер из 4 полос (accent-yellow / pink / blue / green) вместо текста, ширина кнопки не меняется, клики блокируются. В квадратных icon-btn и secondary-icon — 3 полосы (pink / blue / green): четыре упираются в края.', 'disabled: opacity 0.4, текст muted-fg, курсор not-allowed, без hover.', 'скопировано — у icon-btn и secondary-icon с copy: после копирования иконка на 1s сменяется check accent-green, затем возвращается. У secondary compact с подписью и copy («Copy JSON») так же сменяется только иконка, подпись остаётся. Тоста нет.'] },
  { t: 'Размеры и текст', items: ['Телефон и попап: высота 40, padding 0 16; compact — 32, padding 0 12, текст label-s (Tektur 500 12/16). Радиус 8, иконка 16, gap 8.', 'Десктоп — сетка 32: primary, secondary и danger 32, padding 0 12; compact 24, padding 0 8; secondary-icon 32. Токены --control, --control-compact, --control-pad (S2, «По платформе»).', 'icon-btn: на телефоне 32 видимых с зоной нажатия 48 — соседние стоят через 16, зоны смыкаются; на десктопе 28, в строке таблицы или в поле 24; tonal — 32 везде.', 'Текст — label: Tektur 500 14/20; link — body-s с подчёркиванием. Без капса, без точки в конце.', 'Кнопка на всю ширину попапа минус 16 + 4 px (место под тень 3px).', 'Переход состояний 200ms ease.'] } ] };

UIKIT.cards.F1 = () => <GridCard {...buttons} />;
