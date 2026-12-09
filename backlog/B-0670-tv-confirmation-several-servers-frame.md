# B-0670: The TV's confirmation has no frame for a transfer holding several servers

Domain: design, app-ui
Kind: idea
Weight: cosmetic
Found: 2026-12-06, the review of B-0648's code, `lib/features/home/presentation/link_confirm.dart` ~55-58
Related: B-0648, B-0574

## What happens
When what arrives on the TV (by Send to TV, or a link from outside) holds several servers, the shared confirmation
shows the count as a bare line. No frame draws that state; TV152–TV154 and TV85/TV86 draw one server or a subscription.

## What should happen
The pages draw the state (what the TV shows for several servers, with no secret on screen), the person approves it, and
the code follows.

## How to see it
Send to TV a server whose link text holds two links; the TV's confirmation shows the count.

## Notes
Rare: K38 sends one config at a time; several servers arrive only when one config's text holds several links.

## Drawn and approved, 2026-12-06
TV155 (seven servers arrived: the count on top, each server's name, protocol and address, no secret; Add in focus adds
them all) and TV156 (the D-pad on the last row, the count pinned), merged as proposals in `014bdda09`; the person
approved them on 6 Dec 2026 (q122). Next: the code follows them in the shared confirmation.

## Card
Goal: when what arrives on the TV holds several servers, the shared confirmation shows TV155/TV156: the count overline
(`serverSelection.serverCount`), each server as an F19 row (name over its protocol line, the unencrypted mark on socks
and http, host:port at the right), each row a reading stop for the D-pad, the count pinned while the list scrolls, a fade
at the foot while more rows follow; Add in focus at the right of the band adds them all. No key, UUID, password or link
text on screen or in the accessibility tree.
Domains: app-ui (TV) — `lib/features/home/presentation/link_confirm.dart` and the TV confirmation B-0648 and B-0574 built.
Design: TV155, TV156 (approved 2026-12-06, q122); the B-0670 bullet of `design/cross-platform/cards/K34-tv-link.rules.md`.
Copy: none new.
Done when: a test pumps several servers and walks the D-pad to the last row and checks no secret is in the tree; goldens for
TV155 and TV156, looked at; `flutter analyze` clean; areas `--check` and the named tests pass;
`dart run tool/merge_task.dart <branch> --dry-run --no-tests` passes.
Base: oss at c1dbe2457

## Done
`b47960432..751113db1` (five commits), merged with the whole suite and the goldens. When what arrives on the TV holds
several servers, the confirmation lists them as TV155/TV156 draw: the count pinned, each server's name, protocol line and
address, each row a stop for the D-pad, the fade while more rows follow, Add adding all; no secret on screen or in the
accessibility tree. On the way the protocol line got one rule from the parser: a Trojan link's transport now shows as
K8 says («trojan ws»), on new and refreshed rows alike (a subscription update carries the transport). Not walked live: a
transfer of several servers needs a config whose text holds several links.

## Cost
fullstack (GPT-6.2 Sol in Cursor), three rounds; domain-reviewer (Claude Opus), review about 134k tokens and 35 calls,
recheck about 150k and 12 calls.
