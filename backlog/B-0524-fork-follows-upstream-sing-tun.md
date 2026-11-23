# B-0524: The sing-tun fork has not taken upstream's changes since v0.4.28

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-23, the person (upstream sing-tun carries IPv6 fixes, perhaps some the fork made itself)
Related: B-0492, B-0493

## What happens

The fork's `glitch` branch sits on upstream's `v0.4.28` with 26 of the fork's own commits on top
(B-0492's review). Upstream has moved on since, with IPv6 fixes among its changes; where one fixes what
a fork commit fixed, the fork carries a second copy, and each later merge grows harder.

## What should happen

Upstream's newest release is merged into `glitch`; each fork commit upstream now covers is dropped in
favour of upstream's; what remains is the fork's own; the core takes the new fork tag after its tests
and the walk (`task` skill, §8a). The task skill's release chain now starts every fork release this way.

## How to see it

In the fork: `git log --oneline v0.4.28..<upstream's newest tag>` against `git log --oneline
v0.4.28..glitch`, IPv6 first.

## Notes

Take it after B-0492's CI is on `glitch`, so the merge runs under it.
