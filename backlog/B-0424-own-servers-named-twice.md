# B-0424: The user's own servers are named one way on the home and another in «Applies to»

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-14, M9's second walk on Windows (the person's data)
Related: B-0398
Milestone: B-0401 (M9)

## What happens

The home and the servers table show the user's own group as «Мои сервера» (the name stored for it), while «Applies
to» names it with `t.serverSelection.myOwnServers` («Мои серверы»).

## What should happen

One name everywhere: find where the home takes the group's name (stored or translated) and make «Applies to», the
groups list's second line and «What applies» take it the same way.

## Done

The rebased c66808fb: routing names a server group through `providerDisplayName`, as the home does — the stored
name unless it is the seeded default, which reads translated.
