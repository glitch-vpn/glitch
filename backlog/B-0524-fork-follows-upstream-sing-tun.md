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

## Done (fork side)

2026-11-23: upstream `v0.4.29` merged into `glitch` without conflict (2a15527); none of the fork's 27
commits was covered by upstream — upstream's IPv6 fixes are Linux rules (`setRules`, a kernel without
IPv6), the fork's are Windows firewall filters — so none was dropped. Upstream's unreleased `1e2ce55`
(the `enforceBind` IPv6 listen address) cherry-picked with `-x`. The lint base moved to `v0.4.29`, and
upstream's `v0.4.29` tag pushed to the fork so CI resolves it (as `v0.4.28` was). README rewritten for
the fork as it stands. CI green on every job; tagged `v0.4.29-glitch.1` (e509713). The core's tests ran
against the merge with a local `replace` and pass; the core takes the tag (and `metacubex/sing` v0.5.9)
in its next release, with the core fixes now under review.

## Done

The core took the fork's `v0.4.29-glitch.1` in libglitchcore v0.2.34 (`replace github.com/metacubex/sing-tun`),
which the plugin v0.2.37 pins and the app runs since its pin moved to v0.2.37. Every later fork release
starts with upstream's newest tag, as the task skill's release chain says.

## Cost

One merge in the fork, one core release.
