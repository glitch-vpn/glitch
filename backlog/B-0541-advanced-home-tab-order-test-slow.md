# B-0541: The advanced home's tab-order test takes about two minutes for two tests

Domain: app-ui, repo
Kind: debt
Weight: costs a little
Found: 2026-11-23, building B-0473 part 3a-i
Related: B-0431

## What happens

`test/features/home/advanced_home_tab_order_test.dart` runs about two minutes for its two tests, so every
run of `test/features/home` waits on it.

## What should happen

It runs in seconds, like its neighbours.

## Evidence

2026-11-26: alone on this machine the file took 4 min 56 s at oss ed9b8cb6 and 5 min 33 s on B-0577's run 1; an agent's run beside two other agents gave up on it after about 15 minutes as a hang.

## Notes

Not looked into: profile which pump or settle dominates before changing it.
