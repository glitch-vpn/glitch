// Area: tv | TV104, TV105 · Android TV, the focus at the main column's edges (K32, B-0592): flow T's row of the edge frames and
// their labels, drawn by screens/T-tv-focus.jsx. The strings are the design's documentation, in Russian.

const labels = {
  104: 'Фокус у левого края main — десять подписок, D-pad на Auto, первой плитке: кольцо 2 вплотную, плитка выросла до 1.04 и вышла в зазор к lead на 5.4 из 6 запаса ряда — кольцо целое. Под полкой пул Auto, как в TV13. D-pad: ← маскот; → Favourites; ↓ строка Auto',
  105: 'Фокус у правого края main — та же полка у конца, D-pad на Add, последней плитке: ряд остановился, правый край Add — на краю main, клип ряда уходит дальше к краю экрана, кольцо целое. Под полкой — серверы плитки, открытой последней, как в TV35. D-pad: ← Northern Lights Secure Network; OK — способы добавить (TV18); ↑ навигация',
};

const status = { TV104: 'approved 2026-12-01 B-0592', TV105: 'approved 2026-12-01 B-0592' };

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · фокус у краёв колонки', size: '960 × 540', note: 'K32: кольцо вплотную и плитка 1.04 на первой и последней плитке у краёв main — кольцо не срезается.', w: '960px', h: '540px', r: '0px', frames: [104, 105].map(frame) },
);
