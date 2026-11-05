# B-0348: On native mihomo a process-direct app skips the blocks of later groups

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the B-0246 spike, read from libglitchcore `buildRules` (not run)
Related: B-0331, B-0342, B-0246, B-0190

## What happens

Where mihomo runs its own TUN on a desktop (Linux today; Windows once B-0246 lands), `process:` rules
become `PROCESS-NAME` rules read in tier order, so a process-direct app goes direct before the blocks of
later groups — unlike the bridge, where B-0331 made it meet every block.

## What should happen

A process-direct app meets every block first, on every engine and platform (or as B-0342 settles the
order).

## Notes

mihomoconfig would write the process rules as a blocks-first sub-rule. Folds into B-0342's mihomo half.
