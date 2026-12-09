// F7 — long names: a device and a server, cut to one line.

const { NL, cell, card, fieldBase, GridCard } = UIKIT.grid;

const longNames = { w: '760px', cols: '340px 340px', cells: [
  card({ hasIcon: true, icon: 'smartphone', text: 'Mom’s phone', hasSub: true, sub: 'Samsung Galaxy S24 Ultra Enterprise Edition, Android 14', hasTrail: true, trail: 'more_vert', ts: '16', tc: 'var(--fg)', mh2: '56px', hasCap: true, cap: 'device · the model is cut', mh: '80px' }),
  card({ hasFlag: true, flag: NL, text: 'Netherlands', hasSub: true, sub: 'Amsterdam-Premium-XHTTP-Reality-Node-04', fw: 400, hasTrail: true, trail: 'arrow_forward_ios', mh2: '56px', hasCap: true, cap: 'select-server · the server name is cut', mh: '80px' }),
  cell(Object.assign({}, fieldBase, { text: 'Office laptop', tc: 'var(--fg)', pr: '4px', actions: true, help: '13/13 — no further input', hc: 'var(--warning-fg)', sh: 'inset 0 0 0 1px var(--warning-mark)', ol: '2px solid var(--focus)', mh: '56px', hasCap: true, cap: 'rename · limit 13' })),
  card({ text: 'Amsterdam-Premium-XHTTP-Reality-Node-04', ff: "'Fira Sans',sans-serif", hasTrail: true, trail: 'check', ts: '16', tc: 'var(--accent-green-fg)', bg: 'var(--surface3)', bd: 'transparent', hasCap: true, cap: 'server-row in the list · selected', mh: '64px' }),
], stage: true, rcols: '1fr 1fr', rules: [
  { t: 'Device', items: ['The name is 13 characters at most (a backend limit); the counter shows while editing.', 'Model and platform stay one line with an ellipsis; the full text is in the title on hover.', 'The Primary and Current tags do not shrink; the ⋮ menu stays visible.'] },
  { t: 'Server', items: ['Country and server names stay one line with an ellipsis; ping and the arrow do not shrink (flex-shrink 0).', 'The location under the mascot is 2 lines at most, then an ellipsis.', 'Search matches the full name, not the visible part.'] } ] };

UIKIT.cards.F7 = () => <GridCard {...longNames} />;
