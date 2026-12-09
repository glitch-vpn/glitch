# B-0302: Tab jumps across the screen to an unrelated control instead of finishing its group

Domain: app-ui
Kind: idea
Weight: gets in the way
Found: 2026-10-28, the person, after B-0288 and B-0299
Related: B-0288, B-0299, B-0295
Milestone: B-0401 (M9)

## What happens

Only the drawer and the sheet set a traversal order (body, footer, header; `OrderedTraversalPolicy`).
Everywhere else Tab follows Flutter's default reading order over the whole screen, which picks the next
control by position: from a control in one column or card it can jump to the other end of the screen —
the rail, the top bar, a card beside it — before the rest of its own group is done.

## What should happen

Tab keeps going through every control, one at a time, but it finishes a group before it leaves it: the
top bar, the rail, the page, and on the page each card, section, table and list (a server row and its
⋮, a provider's rows, a routing group's rules) are `FocusTraversalGroup`s, so Tab walks a group's
controls in order and only then moves to the next group, in the order the screen reads. Shift+Tab walks
back the same way. Arrows are not part of this. The ring rule of B-0287 holds; walk each shell with
real Tab presses and record the order.

## Done

141561c0, b39befb9, c1049ac1: `GlitchFocusGroup` and the shell's ordered policy (top bar, rail, page, status
bar; the phone's bar after the page); sections, settings groups and cards are groups; the advanced home's
table and details, the routing columns and the Info columns traverse group by group.
