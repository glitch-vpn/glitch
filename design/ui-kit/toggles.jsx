// F3 — the toggler, the checkbox and the radio in their states.

const { cell, rowc, GridCard } = UIKIT.grid;

// No hue: off is a muted-fg ring and knob on no fill, on an fg track with a bg knob; hover lifts the ring, or
// the on track, one step to strong-muted.
const tgInk = (on, st) => (st === 'hover' ? 'var(--strong-muted)' : on ? 'var(--fg)' : 'var(--muted-fg)');
const tg = (on, st) => cell({ isToggle: true, track: on ? tgInk(on, st) : 'transparent', ring: on ? '' : tgInk(on, st), knob: on ? 'var(--bg)' : tgInk(on, st), j: on ? 'flex-end' : 'flex-start', ol: st === 'focus' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '48px' });
const ck = (on, st) => cell({ isCheck: true, bg: 'transparent', ring: on ? 'var(--accent-green-fg)' : 'var(--fg)', icon: 'check', ic: on ? 'var(--accent-green)' : 'transparent', ol: st === 'focus' ? '2px solid var(--focus)' : 'none', op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '40px' });
// As Radio in cross-platform/system/F3-toggles.jsx draws it: a 16 circle with no fill, off a 1px fg ring, on the ring
// and a dot 8 in accent-green; hover changes nothing, as on the checkbox.
const radioDot = (on, st) => (
  <div style={{ width: 16, height: 16, boxSizing: 'border-box', borderRadius: '50%', boxShadow: `inset 0 0 0 1px ${on ? 'var(--accent-green-fg)' : 'var(--fg)'}`, outline: st === 'focus' ? '2px solid var(--focus)' : 'none', outlineOffset: 2, display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
    {on && <span style={{ width: 8, height: 8, borderRadius: '50%', background: 'var(--accent-green)' }} />}
  </div>
);
const rd = (on, st) => cell({ isNode: true, node: radioDot(on, st), op: st === 'disabled' ? 0.4 : 1, hasCap: true, cap: (on ? 'on · ' : 'off · ') + st, mh: '40px' });
const tStates = ['calm', 'hover', 'focus', 'disabled'];
const toggleCells = [rowc('toggler'), ...tStates.map((s) => tg(false, s)), rowc(''), ...tStates.map((s) => tg(true, s)), rowc('checkbox'), ...tStates.map((s) => ck(false, s)), rowc(''), ...tStates.map((s) => ck(true, s)), rowc('radio'), ...tStates.map((s) => rd(false, s)), rowc(''), ...tStates.map((s) => rd(true, s))];

const toggles = { w: '620px', cols: '88px repeat(4,1fr)', cells: toggleCells, rcols: '1fr', rules: [{ t: 'Поведение', items: ['Тоглер 36×20, радиус full, кружок 16 с отступом 2, без цвета: выкл — без заливки, обводка 1px muted-fg, кружок muted-fg слева; вкл — трек fg, кружок bg справа. Тоглеры стоят стопкой в настройках и маршрутизации — низкий и монохромный, он не перетягивает внимание со строк.', 'hover — обводка выкл и трек вкл на шаг: strong-muted. focus — кольцо 2px focus (strong-muted) с отступом 2: у включённого тоглера трек fg, кольцо на тон легче, и между ними зазор 2 цвета фона. disabled — 0.4.', 'Чекбокс 16, радиус 4, без заливки: выкл — обводка 1px fg; вкл — обводка и галочка accent-green.', 'Радио 16, круг без заливки — один выбор из набора: выкл — обводка 1px fg; вкл — обводка accent-green и точка 8 accent-green по центру. Стоит первым в строке выбора (K10 choice, K16 ChoiceRow), поэтому выбор, который ещё никто не сделал, читается как нажимаемый. focus и disabled — как у чекбокса.', 'Переключение по клику на всю строку настройки, не только на тоглер.', 'Анимация нажатия и переключения — F16.','Белый и чёрный списки взаимоисключающие: включение одного выключает другой.', '2FA: включение открывает вкладку настройки, выключение — шторку с полем кода (F15).'] }] };

UIKIT.cards.F3 = () => <GridCard {...toggles} />;
