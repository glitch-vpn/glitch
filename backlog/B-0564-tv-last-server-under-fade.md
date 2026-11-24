# B-0564: The last server in the TV's list sits under the bottom fade when focused

Domain: app-ui, design
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

With the focus on the very last server of the TV's list, the row stays at the bottom edge and is covered by the list's bottom fade.

## What should happen

A focused row is never under the fade: the list scrolls it clear or the fade gives way at the end. Decided with the design, with B-0565.

## How to see it

The stick: Home › a long subscription › arrow down to its last server.
