# B-0519: Routing's New group from file says nothing for a file that does not read

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-18, the review of B-0469 slice 10
Related: B-0469, B-0518

## What happens

Settings › Routing › New group › From file: a file over the ceiling or not UTF-8 closes the picker and
nothing happens. `ProfileFiles.pick` collapses `pickTextFile`'s sealed result to `String?`, so the
screen cannot tell «nothing picked» from «picked, unreadable». The TV's add flow says it in its field.

## What should happen

A picked file that does not read says so, as a paste of the same text would.

## How to see it

Routing › New group › From file, pick a binary file.

## Notes

Carry `PickedUnreadable` through `ProfileFiles.pick` to the screen; the words exist for a paste.
