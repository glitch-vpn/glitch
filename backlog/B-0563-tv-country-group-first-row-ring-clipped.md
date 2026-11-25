# B-0563: The first server of a country group on the TV has its focus ring cut

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the person, testing on the Mi TV Stick and the phone
Related: B-0469, B-0473

## What happens

In the TV's server list, the first server under a country group's header draws its focus ring cut along one edge.

## What should happen

The ring is drawn whole on every row, the first of a group included.

## How to see it

The stick: Home › a subscription with country groups › arrow down onto a group's first server.

## Done

`a98f3abd`, with the tests in `test/features/home/tv/tv_server_list_edges_test.dart` and the goldens TV73, TV74 and TV75 (`test/golden/tv_home_golden_test.dart`) beside the redrawn Home goldens. A server row draws its ring in the overlay (`GlitchFocusRing.above`), over the pinned head, so the head-to-row gap stays the pages' 8.
