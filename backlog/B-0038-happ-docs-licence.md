# B-0038: Happ's own documentation is tracked here without a known licence

Domain: data, release
Kind: decision
Weight: blocks a release
Found: 2026-10-20, the restructure inventory, `docs/happ/`
Milestone: B-0076 (M10)
Size: S

## What happens

`docs/happ/{app-management,flags-and-smilings,links,routing}.md` are Happ's own pages, kept beside the
parsers for reference. Their licence is unknown, and the repository goes public.

## What should happen

Their licence is checked. If it allows redistribution, it is noted beside them; if not, they go, and
the parsers' tests keep what they need as made-up fixtures.

## Done

The person decided on 2026-12-01 to remove the pages rather than check the licence. `docs/happ/` is
deleted, with its area entry and its line in `docs/map/data.md`. The routing delivery test's
`happ://routing/onadd/` case now carries a made-up legacy-shape payload (`example-legacy`), so it still
proves the link's peel and the legacy keys' parse.

## Cost

One commit, no code change outside a test fixture. The legacy shape is now documented only by the
parser and its tests, not by a copy of Happ's page.
