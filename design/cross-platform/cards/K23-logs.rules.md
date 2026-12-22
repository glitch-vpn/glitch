# K23 · Logs — rules under the card

## Level and toolbar

- The toolbar is one strip of 48, padding 0 16, a border line along the bottom; every control is 32, on one axis, 12 apart: «Log level», label
  muted-fg, and Segmented K14 «Off | Errors | Info | Debug» at a height of 32, an F2 compact search «Search logs» on all the width
  left, a ghost icon-btn pause in a box of 32, F1 secondary 32 «Clear» with delete_forever, a ghost icon-btn share in a box of 32.
- The levels are setLogsVerbosity: Off −1 (the default: no logs), Errors 0, Info 1 (with warnings), Debug 2. The selected one
  is K14 green, and the options have no colours of their own. There is no separate logs switch — Off does that job.
- Pause holds the stream, and the icon changes to play_arrow; Clear clears the list with no dialog; Share opens K31 — a preview
  of what will go, «Hide app names», Copy and Share. Search narrows the rows by component and message; the search has no errors and no
  warnings.

## Table

- A header of 24, overline muted-fg, a border line along the bottom: Time 88 · Level 56 · Component 136 · Message — the rest; gap 24,
  padding 0 8, as the rows. The table is inset 16, the page's: a row's fill stands under the toolbar's controls, edge to edge,
  and its text 8 inside it, as in the servers table (K12). On TV there is no Component column (K35, TV32): the message needs the width, and the component goes with «Send».
- A row of 32, padding 0 8, radius 12, code-s, each value one line with an ellipsis: the time muted-fg, the level as
  the core writes it, in lowercase and in its own colour — error danger, warning accent-yellow, info accent-blue, debug
  strong-muted; the component strong-muted, the message fg.
- The rows sit one under another with no gap, on bg, no zebra; hover is surface; the selected one is a surface3 fill with no ring, and under
  the pointer it does not change, and the height does not change. The list scrolls under the header, and nothing moves sideways.

## Phone

- The Logs screen is its own, with a ← header (K21); pause, Clear (delete_forever) and Share are icon-btn 32, 8 apart, at the header's right edge.
  The toolbar is two lines, 12 apart: «Log level» and the level on all the width left; under them an F2 compact search on its own
  line, the full column (F2, «Width and wrap»: no more than one icon-btn beside a field). A border line under the toolbar,
  and the list scrolls under it.
- A row of 48, padding 8 12, radius 12, two lines of code-s: the time muted-fg and the level in its colour, 8 apart, and under them
  the message, fg, one line with an ellipsis. The component and the whole message are in the details sheet (K25).
