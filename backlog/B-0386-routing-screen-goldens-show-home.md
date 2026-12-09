# B-0386: The phone's routing screen goldens draw the settings home

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-11, the B-0379 build
Related: B-0130
Milestone: B-0401 (M9)

## What happens

`settings_routing_screen_mobile_*` in `test/golden/settings_golden_test.dart` show the settings home, not the
Routing screen: the test's tap does not navigate, so the images guard nothing of that screen.

## What should happen

The golden opens the phone's Routing screen and draws it.

## Done

Already true on oss when M9 took it: the goldens draw the Routing screen (`settings_routing_screen_mobile_*`,
last touched in 82721a47, 02599ded, 5633c686).
