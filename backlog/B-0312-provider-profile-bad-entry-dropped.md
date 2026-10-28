# B-0312: A provider's routing profile with one bad entry is refused whole

Domain: data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0082
Milestone: B-0067 (M1)

## What happens

One unusable matcher (a bad regexp, a `geoip`/`geosite` code the files lack) refuses the whole provider profile, which also drops the provider's blocks. It contradicts the rule that one bad entry never discards a good batch (`docs/map/data.md`, *Failures*).

## What should happen

Only the bad entry is dropped; the rest of the profile applies, and the subscription's status line says how many entries were left out. The published pages say so.
