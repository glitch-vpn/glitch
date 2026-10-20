# B-0027: The geo card shows the built-in address as though a provider set it

Domain: app-ui, design
Kind: decision
Weight: cosmetic
Found: 2026-08-17, backlog "geo card advertises a default"
Milestone: B-0072 (M6)
Depends on: B-0126
Size: S

## What happens

With an emptied address the settings card draws the built-in address and offers to fetch it again.
The connect path resolves the same empty field to the same default (`0bb26ec`), so the two agree, but
the card reads as if the provider had set an address when it is the fallback.

## What should happen

The design says how a fallback address reads on the card; then the card follows.
