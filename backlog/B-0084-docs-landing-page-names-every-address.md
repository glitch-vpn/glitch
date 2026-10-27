# B-0084: The docs' landing page names every address the app dials

Domain: data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0086
Milestone: B-0067 (M1)
Depends on: nothing
Size: S
Lands in: glitch-vpn/docs

## What happens

The published `index.md` says the app connects only to servers, subscriptions and geo. It also dials the
`autorouting` address, the in-tunnel echo and, on a run the user starts, the diagnostics' check
addresses.

## What should happen

The page names each of them. The update check runs only on a tap (B-0149), so it is not traffic the app
starts on its own. The wording is public, so the person approves it.

## Notes, 2026-10-26

Written in glitch-vpn/docs (local main, d536614 to ea819bb), `mkdocs build --strict` green; not published until the person approves the wording and the push.

## Decision, 2026-10-26

The person pushes glitch-vpn/docs at the very end, before the release; development is not open yet. The page corrections stay local commits until then.

## Done

docs f052f7f (local, the person pushes): the landing page also names the user-started diagnostics run and GitHub Releases on «Check for updates».
