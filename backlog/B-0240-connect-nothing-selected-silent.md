# B-0240: Connect with nothing selected does nothing and says nothing

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk of B-0087
Related: none
Milestone: B-0401 (M9)

## What happens

With servers present but none selected, «Connect» returns `NothingSelected` and the home shows nothing:
no message, no change.

## What should happen

The pages decide: either the first usable choice is selected for the user, or the button tells them
what to pick. It goes to the design first.

## Evidence

2026-11-06, the person's walk of the phone build, and the code: `pressConnect` (`connect_press.dart`)
no longer does nothing. With servers saved and `home.selection == null` it shows a warning toast
«Not selected» (`connectionInfo.notSelected`), which `home_screen_test.dart` pins («connect with servers
but none picked asks for one»).

The person's answer to the question above: a press on Connect with servers present and none selected
opens the server selection (the sheet on the phone, the drawer on the simple desktop) instead of
showing a message. It holds for the phone in Standard and in Advanced and for the simple desktop. The
advanced desktop keeps its table on screen and is not named. The test above changes with it.

## Done

The rebased 6977a496: Connect with servers saved and none chosen opens the server selection (sheet on the
phone, drawer on the desktop); with no servers it opens the add flow as before.
