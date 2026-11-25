# B-0576: A step along the TV's shelf still rebuilds the whole Home page

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-25, the domain review of B-0567
Related: B-0567, B-0575, B-0578

## What happens

B-0567 made a step inside the server list rebuild only the two rows it moves between. Each tile on the
shelf is still a place of its own in `_onFocusMoved` (`lib/features/home/presentation/tv/tv_home.dart`),
so a step along the shelf rebuilds the whole page, the list included. Not measured on the stick.

## What should happen

A step along the shelf rebuilds only the two tiles it moves between, as the list's rows do now.

## How to see it

The rebuild counter in `test/features/home/tv/tv_home_rebuild_test.dart`, stepping along the shelf.
