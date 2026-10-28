# B-0302: Tab walks every control in one flat line instead of by group

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-10-28, the person, after B-0288 and B-0299
Related: B-0288, B-0299, B-0295
Milestone: after B-0072 (M6)

## What happens

Only the drawer and the sheet set a traversal order (body, footer, header; `OrderedTraversalPolicy`).
Everywhere else Tab walks every control in one line: the top bar, the rail, each row of the servers
table and its ⋮, every segment of a segmented control, every theme swatch and scale stop, every rule
row in Settings — 49 presses through Settings alone.

## What should happen

Tab moves between groups and arrows move within one, as desktop settings interfaces do: the top bar, the
rail and the page are groups (F6 or Ctrl+F6 cycles them if the platform expects it); a segmented
control, a set of swatches or scale stops, and a radio-like list are one Tab stop whose arrows move the
choice; a list of rows (servers, providers, rules) is one stop whose arrows move between rows, with the
row's own buttons (⋮) reached by Tab inside the focused row or by a key the pages name. The design names
the grouping and the keys first (`FocusTraversalGroup`, `DirectionalFocus`); the ring rule of B-0287
holds throughout.
