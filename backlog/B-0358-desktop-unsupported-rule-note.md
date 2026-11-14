# B-0358: On the desktop a rule its engine ignores is dimmed with no word

Domain: app-ui, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the B-0126 build of advanced routing
Related: B-0021, B-0126
Milestone: B-0401 (M9)

## What happens

Advanced routing dims a rule the session's engine does not honour, but only Android gets a note («Not
supported on Android»); on the desktop the row is dimmed with no word, so the user cannot tell why.

## What should happen

The row says which engine ignores it, in the copy's words, on every shell (K16's rule for engine limits).

## Done

The rebased 6b0b16f9: `ruleSupportProvider` reports the engine each rule was judged on, and a rule the
engine does not carry says `Not supported by <engine>` on every shell; Android's own note stays for its
case. A route rule whose target the engine cannot carry now says so too, Android included.
