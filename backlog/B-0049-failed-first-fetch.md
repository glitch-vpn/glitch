# B-0049: A subscription whose first fetch fails is still shown as added

Domain: app-ui, design
Kind: decision
Weight: cosmetic
Found: 2026-09-04, the add-config work (backlog 53b)
Milestone: B-0070 (M4)
Size: S

## What happens

The add flow's last step reads «Subscription Added» even when the first fetch failed: the group exists,
empty, its card carries a refresh, and the shell shows a toast. The design draws no error step, so this
was a call made where it is silent.

## What should happen

The person decides whether a failed first fetch gets a step of its own, or the call stands; the pages
then draw it.
