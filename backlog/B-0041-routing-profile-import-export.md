# B-0041: Import and export of a routing profile is undecided

Domain: app-ui, data
Kind: decision
Weight: cosmetic
Found: 2026-09-04, the settings pass

## What happens

The Figma settings drew Import / Export controls for a routing profile and for DNS, which did nothing;
they were removed from both pages of the app rather than left dead. The import format exists — the
published `docs/providers/routing.md` — and an export has no shape at all.

## What should happen

The person decides whether the user can import and export their own rules, and in which format. Built
against the published page if yes.
