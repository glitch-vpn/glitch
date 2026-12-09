# B-0203: A .conf carrying only AmneziaWG's I1-I5 is read as WireGuard

Domain: data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, B-0080's conformance suite, `lib/data/sources/wireguard_config.dart` (`_amneziaOnlyKeys`)
Related: B-0176, B-0080
Milestone: B-0067 (M1)
Size: S

## What happens

`subscription.md` says a raw `.conf` is AmneziaWG when it carries any of Jc, Jmin, Jmax, S1-S4, H1-H4
or I1-I5. `_amneziaOnlyKeys` holds jc, jmin, jmax, s1-s4, h1-h4 and itime but no i1-i5, so a config
whose only AmneziaWG keys are I1-I5 loads as WireGuard and connects without them.

## What should happen

Any of I1-I5 marks the config as AmneziaWG.

## How to see it

`flutter test test/conformance --run-skipped`: «a raw .conf is recognised as AmneziaWG by I1» to «by I5»
fail; their `skip:` names this card.

## Done

5590fac: I1-I5 alone mark a .conf as AmneziaWG; the conformance skips are gone.
