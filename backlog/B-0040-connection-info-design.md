# B-0040: Connection info has no frames on the pages yet

Domain: design, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the design work on «Cross-platform app»
Related: B-0012

## What happens

«Cross-platform app» carries Add Config, server selection and settings, each as a section of frames in
the simple, advanced and phone rows. Connection info — the top strip, the logs, the Routing Inspector
and its detail panel — has none, so it cannot be built against the pages.

## What should happen

The coordinator builds the section from the Figma redesign's connection-info screens, as the other
three were built, with the K cards it needs. The detail panel carries the note that the matched rule is
not supported by the current engine.
