# B-0284: The details and the confirmation mask an address differently, and the ⋮ menus have no label

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-10-27, the M4 QA walk
Related: B-0201, B-0114, B-0268
Milestone: B-0070 (M4)

## What happens

- The details mask a subscription's address without its port («http://127.0.0.1/********»), the
  confirmation from outside with it («http://127.0.0.1:18765/********»).
- The ⋮ buttons of servers and providers carry no label: a screen reader reads nothing, Marionette lists
  an empty `InkWell` (Windows and the phone).

## What should happen

One mask, `maskedSubscriptionAddress`, used by both, keeping the port; each ⋮ named («More options» or the
existing key the menus use) through the shared semantics wrapper (`SelectableButtonSemantics` or a plain
`Semantics(button, label)`).

## Copy, approved 2026-10-28 (т53)

`accessibility.moreOptions` «More options» / «Ещё», the label of every ⋮ (`GlitchOptionsMenu`'s
trigger); the mask half is done (a572e8d5, 173dc0e0).
