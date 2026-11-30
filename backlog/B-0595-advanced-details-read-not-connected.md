# B-0595: The advanced Home's details read «Not connected» while connecting and on an error

Domain: design
Kind: defect
Weight: cosmetic
Found: 2026-11-30, the designer drawing K40's Reduce motion frames, `design/cross-platform/system/servers-homes.jsx:73`
Related: B-0579, B-0120

## What happens

On the desktop's advanced Home, `AdvancedServerHome` passes only `connected` to `AdvancedDetails`, so
the K5 details under Connect show the disconnected rows («Not connected») while the button connects and
after an error. SP15 (connecting) and SP17 (error) show it beside the Reduce motion power button, and
the mascot's advanced frames of the same states draw it the same way.

## What should happen

The details say what the status under the button says: connecting while it connects, the error after
one. The frames of every state show the matching rows; whether the app's own details already follow
the state is to be checked against them.

## How to see it

The design pages, SP15 and SP17, next to SP14 and SP16.
