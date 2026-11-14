# B-0414: The Inspector's share preview numbers drift when an entry wraps

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's walk on the phone (oss 3f58f518)
Related: B-0399, B-0339
Milestone: B-0401 (M9)

## What happens

Info → Routing Inspector → Share: when an entry wraps at a hyphen or inside a long token, the gutter's numbers
slide off their entries — number 3 stands beside the end of entry 2. The Logs preview and the config editor
number correctly.

## What should happen

One number per entry, at its first line; a wrapped line gets no number (F2's rule).

## How to see it

Connect, make traffic, Info → Routing Inspector → Share.

## Done

The rebased 4d3a58a2: the shared gutter measured the text 1 px narrower than the editable lays it out (the
caret keeps `1 + cursorWidth`), so an entry whose last word just fit wrapped once more in the field than in
the gutter; the Inspector's long hyphenated hosts hit that edge most.
