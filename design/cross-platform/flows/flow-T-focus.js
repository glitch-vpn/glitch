// Area: tv | TV104, TV105 · Android TV, the focus at the main column's edges (K32, B-0592): flow T's row of the edge frames and
// their labels, drawn by screens/T-tv-focus.jsx. The strings are the design's documentation.

const labels = {
  104: 'Focus at the left edge of main — ten subscriptions, D-pad on Auto, the first tile: ring 2 flush, the tile grew to 1.04 and entered the gap toward the lead by 5.4 of the row’s 6 of spare — the ring is whole. Under the shelf, the Auto pool, as in TV13. D-pad: ← the mascot; → Favourites; ↓ the Auto row',
  105: 'Focus at the right edge of main — the same shelf at its end, D-pad on Add, the last tile: the row has stopped, Add’s right edge is on main’s edge, the row’s clip runs on to the screen edge, the ring is whole. Under the shelf, the servers of the tile opened last, as in TV35. D-pad: ← Northern Lights Secure Network; OK — ways to add (TV18); ↑ navigation',
};

const status = { TV104: 'approved 2026-12-01 B-0592', TV105: 'approved 2026-12-01 B-0592' };

const frame = (n) => ({ id: 'TV' + n, label: labels[n], status: status['TV' + n] });

XP.flows.T.rows.push(
  { name: 'Android TV · focus at the column’s edges', size: '960 × 540', note: 'K32: the ring flush, and the tile at 1.04, on the first and last tile at main’s edges — the ring is not clipped.', w: '960px', h: '540px', r: '0px', frames: [104, 105].map(frame) },
);
