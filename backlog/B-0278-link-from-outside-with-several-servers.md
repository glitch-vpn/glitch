# B-0278: A link from outside that carries several servers is refused

Domain: design, app-ui, copy
Kind: decision
Weight: gets in the way
Found: 2026-10-27, B-0114
Related: B-0114, B-0022
Milestone: B-0070 (M4)

## What happens

A `glitchvpn://` link whose payload holds more than one server is refused as «This link could not be
read»: the pages draw the confirmation for a subscription and for one server only. The same payload
pasted into the add stepper is read.

## What should happen

The person decides: a confirmation that lists the servers (their names, the count, no addresses beyond
host:port), or the add stepper opened with the servers read as a paste would read them. The pages draw
it, the copywriter names it.

## Decided, 2026-10-27

q52: the add stepper opens with the servers read, as after a paste.
