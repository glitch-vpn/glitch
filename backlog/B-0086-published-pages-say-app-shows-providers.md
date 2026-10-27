# B-0086: The published pages say the app shows a provider's announcement

Domain: data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0084
Milestone: B-0067 (M1)
Depends on: B-0085
Size: S
Lands in: glitch-vpn/docs

## What happens

The published `index.md` and the page that lists the parameters the app ignores describe a client that
shows no provider text.

## What should happen

Both say what the app does: `announce` appears in the notification centre as plain text, marked as the
provider's, at most 200 characters, links live only to the provider's own hosts, and the user can turn a
provider's notices off. A contract change the person asked for.

## Notes, 2026-10-26

Written in glitch-vpn/docs (local main, d536614 to ea819bb), `mkdocs build --strict` green; not published until the person approves the wording and the push.

## Decision, 2026-10-26

The person pushes glitch-vpn/docs at the very end, before the release; development is not open yet. The page corrections stay local commits until then.

## Done

The pages already say what the app does (the announcement, 200 characters, plain text, marked, switchable); no change needed.
