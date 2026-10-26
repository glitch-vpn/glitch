# B-0259: A selected server that vanishes on a refresh falls back to its provider's Auto

Domain: data, app-ui
Kind: decision
Weight: gets in the way
Found: 2026-10-26, the person's answers (q34)
Related: B-0250, B-0117

## What happens

When a refresh removes the server the user had selected, the selection is dropped.

## What should happen

Decided by the person on 2026-10-26: the app remembers the choice — a server, a provider's Auto, or Auto
across all providers — and a selected server that a refresh removes falls back to Auto within the same
provider.

## Done

a6c97e9, 213e25c: a refresh that removes the selected server moves the stored selection to the provider's Auto in the same transaction; `ConfigRepository.selectionMoves` tells the home controller, so a background refresh moves the home state too.
