# B-0199: The published pages say a routing link merges into the user's rules, and `name` only labels

Domain: data
Kind: debt
Weight: blocks a release
Found: 2026-10-21, the person's answers on B-0022 and B-0026
Related: B-0022, B-0025, B-0026, B-0202
Milestone: B-0067 (M1)
Depends on: nothing
Size: S
Lands in: glitch-vpn/docs

## What happens

`deep-links.md` says `glitchvpn://routing/add/<base64>` attaches a routing profile, and `routing.md`
makes a profile's `name` the key by which a later profile replaces it (its lines 19 and 75).

## What should happen

`deep-links.md`: a `routing/add` link offers its rules, geo addresses, resolvers and
domain strategy to the user's own rules, and
the user chooses, row by row, where they conflict; it never attaches to a subscription. `routing.md`: a
subscription carries one profile, `name` is the label of the provider's group, and any profile the
subscription delivers later replaces the one it carries, and an `autorouting` address is kept to be
shown to the user, never fetched from (B-0202). `subscription.md`'s `fallback-url` row says the address
is kept to try on a failure and never replaces the subscription's own (B-0025, 38l). Contract changes the person decided.

## Also, from the conformance suites, 2026-10-21

`routing.md`: `name` is optional, and a profile without one is labelled with the provider's name
(B-0026). `geo.md`: the client keeps the raw file to slice it again at each connect, rather than «never
keeps a .dat whole»; the ceiling is 40 MiB. The skipped tests holding these follow the corrected text.

## Notes, 2026-10-26

Written in glitch-vpn/docs (local main, d536614 to ea819bb), `mkdocs build --strict` green; not published until the person approves the wording and the push.

## Decision, 2026-10-26

The person pushes glitch-vpn/docs at the very end, before the release; development is not open yet. The page corrections stay local commits until then.

## Done

docs c80bdc2 (local): a routing link becomes a group of the user's own, named by the user, every rule listed and those leaving the VPN marked and counted; `name` suggests the group's name.
