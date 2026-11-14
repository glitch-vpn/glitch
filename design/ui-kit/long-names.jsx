// F7 — long names: a device and a server, cut to one line.

const { NL, cell, card, fieldBase, GridCard } = UIKIT.grid;

const longNames = { w: '760px', cols: '340px 340px', cells: [
  card({ hasIcon: true, icon: 'smartphone', text: 'Телефон мамы', hasSub: true, sub: 'Samsung Galaxy S24 Ultra Enterprise Edition, Android 14', hasTrail: true, trail: 'more_vert', ts: '16', tc: 'var(--fg)', mh2: '56px', hasCap: true, cap: 'device · модель обрезается', mh: '80px' }),
  card({ hasFlag: true, flag: NL, text: 'Нидерланды', hasSub: true, sub: 'Amsterdam-Premium-XHTTP-Reality-Node-04', fw: 400, hasTrail: true, trail: 'arrow_forward_ios', mh2: '56px', hasCap: true, cap: 'select-server · имя сервера обрезается', mh: '80px' }),
  cell(Object.assign({}, fieldBase, { text: 'Рабочий ноутб', tc: 'var(--fg)', pr: '4px', actions: true, help: '13/13 — дальше ввод не принимается', hc: 'var(--warning-fg)', sh: 'inset 0 0 0 1px var(--warning-mark)', ol: '2px solid var(--accent-blue-fg)', mh: '56px', hasCap: true, cap: 'rename · лимит 13' })),
  card({ text: 'Amsterdam-Premium-XHTTP-Reality-Node-04', ff: "'Fira Sans',sans-serif", hasTrail: true, trail: 'check', ts: '16', tc: 'var(--accent-green-fg)', bg: 'var(--surface3)', bd: 'transparent', hasCap: true, cap: 'server-row в списке · выбранная', mh: '64px' }),
], stage: true, rcols: '1fr 1fr', rules: [
  { t: 'Устройство', items: ['Имя — максимум 13 символов (ограничение бэкенда); счётчик в режиме редактирования.', 'Модель и платформа — одна строка с многоточием; полный текст в title при наведении.', 'Теги «Основное» / «Текущее» не сжимаются, меню ⋮ всегда видно.'] },
  { t: 'Сервер', items: ['Название страны и сервера — одна строка с многоточием; пинг и стрелка не сжимаются (flex-shrink 0).', 'Под маскотом локация — максимум 2 строки, дальше многоточие.', 'В поиске совпадение ищется по полному имени, не по видимой части.'] } ] };

UIKIT.cards.F7 = () => <GridCard {...longNames} />;
