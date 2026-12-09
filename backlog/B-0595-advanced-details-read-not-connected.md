# B-0595: The advanced Home's details read «Not connected» while connecting and on an error

Domain: design, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-30, the designer drawing K40's Reduce motion frames, `design/cross-platform/system/servers-homes.jsx:73`
Related: B-0579, B-0120

## What happens

On the desktop's advanced Home, `AdvancedServerHome` passes only `connected` to `AdvancedDetails`, so
the K5 details under Connect show the disconnected rows («Not connected») while the button connects and
after an error. SP15 (connecting) and SP17 (error) show it beside the Reduce motion power button, and
the mascot's advanced frames of the same states draw it the same way.

The app does the same: its details column reads the VPN status stream, not the connection phase, so the
Reduce motion goldens `reduce_motion_home_advanced_{connecting,error}_*` (B-0579 part 4) show «Not
connected» under a connecting or failed button.

## What should happen

The details say what the status under the button says: connecting while it connects, the error after
one, in the frames of every state and in the app.

## How to see it

The design pages, SP15 and SP17, next to SP14 and SP16.

## The person, 2026-11-30

Not a design question: the details show the same status as the status line under the button, in its
words (`connectionInfo.state.connecting` / `.error`). 15ec83c2 fixed the design page's wiring the same
way.

## Done

fb990387, bd597ab0. The details say the status line's own words in every state, collecting included,
through one `connectionStatusWord` (`lib/core/l10n/connection_status_text.dart`) that the status line,
the TV hero and K22 read too, with K5's dot colour per state. A review also found the advanced Home's
Connect pressable while collecting, unlike the other homes and K40: it now rests until the core has
answered (bd597ab0). The whole suite passed at the merge (7197 tests).

## Cost

A designer run, three builder runs (one stopped overnight and finished by another) and one review.
