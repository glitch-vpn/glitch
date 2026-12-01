// Area: tv | TV104, TV105 · Android TV, the focus at the main column's edges (K32, B-0592): the first and the last tile of
// a long shelf focused where the column ends, the ring flush and whole and the tile at 1.04 — the person asked to see
// that no edge cuts it.

// TV104 ten subscriptions and more, the D-pad on Auto, the first tile, at the main column's left edge: the tile grows
// 3.4 and its ring 2 into the gutter, inside the shelf's 6 of room; Auto's pool below, as TV13.
XP.screens.TV104 = () => React.cloneElement(XP.screens.TV13(), { tiles: TV_MANY_TILES });

// TV105 the same shelf at its end, the D-pad on Add, the last tile, its right edge on the main column's: the row has
// stopped, and its clip runs on to the screen's edge, so the ring stands whole; the tile opened last keeps its servers
// below, as TV35.
XP.screens.TV105 = () => React.cloneElement(XP.screens.TV35(), { tileFocus: 'add' });
