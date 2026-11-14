# B-0418: The servers table's search field sits between the groups in the Tab order

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-14, M9's walk on Windows (oss 3f58f518)
Related: B-0302, B-0406
Milestone: B-0401 (M9)

## What happens

On the advanced home, Tab from the rail goes to Auto and skips the table's search field, which Tab reaches only
after the last row; Shift+Tab from the last row lands on the search field between the two provider groups.

## What should happen

The search field is the table's first stop, before Auto, in both directions.

## Done

The rebased b6f410fa: the table's group was ordered by position, so rows scrolled above the search field sorted
before it; the search block is now the group's first stop and the body its second.
