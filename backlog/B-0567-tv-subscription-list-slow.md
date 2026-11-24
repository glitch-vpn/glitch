# B-0567: Moving through a subscription of 18 servers on the TV is slow

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

On the stick, arrow navigation through a subscription with 18 servers responds slowly, while Favourites with 3 servers moves quickly. The stick is weak (Mali-450, 1 GB), but the slowdown follows the list's size.

## What should happen

Navigation through a subscription's list keeps up with the remote. The cause is found by profiling on the stick, not guessed.

## How to see it

The stick: Home › the GlitchVPN subscription (18 servers) › hold arrow down; compare with Favourites.
