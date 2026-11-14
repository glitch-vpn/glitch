# B-0429: The Routing Inspector filters its records by outcome

Domain: app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-14, the person
Milestone: B-0401 (M9)

## What happens

The Routing Inspector (K24) lists every connection; there is no quick way to see only what went direct, through
the proxy or was rejected.

## What should happen

The person, 2026-11-14: switcher tabs «all; direct; proxy; reject» filter the records by their outcome. The
pages draw it first (K24's toolbar, desktop and phone, and how a named server/group/chain outcome falls under
the tabs), then the code. The outcome words are the engine's (kept as the field writes them).

## Done

b3845538 adds `inspector.noConnections` in six locales; 34084ad7 filters the records by outcome (`InspectorFilter`:
All, direct, proxy, reject; All through the rules filter's key, the engine words as it writes them), with the
empty line under the kept head, Share handing over what the tab and search show, and the tab back at All on
reopen; 360e3270 writes All capitalised on the pages. In review, 95180d9d holds both Info toolbars' controls to
one `infoToolbarControlHeight` (the logs and the inspector each had their own 32), and 66652ff3 makes the
pages' `outcomeOf` leave the core's plumbing (dns-out, exitecho) under All only, as the app already did,
drawn strong-muted.
