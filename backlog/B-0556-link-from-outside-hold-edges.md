# B-0556: Three edges of a device link from outside: a busy add stepper, a slow sheet, the code's dash

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the security re-check of B-0473 part 3a-ii (run B at 0d0bb2d8)
Related: B-0473

## What happens

1. `routeDeviceLink` (`lib/features/home/application/device_link_steps.dart`) ignores an outside
   `glitchvpn://link/…` link while a Send to TV or Receive from TV step is touched, but it does not look
   at the add stepper itself. A from-listener link that arrives while Add configuration is fetching a
   subscription or confirming an import opens Receive from TV over it. The new step is held and nothing
   connects.
2. The input hold on a step opened from outside (`ExternalInputHold`, `sheetIn` plus
   `GlitchContainerMotion.externalInputGuard`, 800 ms) runs on a timer from the link's arrival, not from
   the end of the sheet's transition. On a device that takes longer than 800 ms to bring the sheet in,
   the hold ends while the sheet still moves.
3. A code filled from a link reads `AGBYW6` in the Code field, while the TV shows `AGB-YW6` and a typed
   code takes the dash (the QA walk of part 3a-ii, 2026-11-24).

## What should happen

1. A busy add stepper counts as a touched step, so the link is ignored, as it is over a busy Send to TV
   or Receive from TV.
2. The hold ends 500 ms after the transition has actually ended.
3. A filled code reads as the TV shows it, as a typed one does.

## How to see it

The re-check's probes, `flow2_probe_test.dart` (scratchpad `probe`), with the add stepper fetching.

## Done

1. `routeDeviceLink` takes `addStepperInUse`, which the router reads from `AddConfigFlow.isInUse`: busy (`isBusy`:
   confirming, submitting, fetching, storing, a failure or an added subscription), asking before closing (a pasted
   subscription: its Discard dialog would rise over the link) or with its own scanner connecting (AM34). A link
   over it is ignored, and so is a routing profile, whose drawer would close the stepper. The top bar's scanner
   sheet is visible to the router as `QrScanHost.topBarScan`, and while it is connecting every link from outside
   is ignored. One predicate, `QrScanFlow.isConnecting`, serves the stepper's scanner, the sheet and the steps'
   `scanConnecting`. Tests: `test/features/home/device_link_route_test.dart`, `isBusy` and `isInUse` in
   `add_config_flow_test.dart`, and `test/app/link_from_outside_hold_test.dart` (both directions over both
   scanners, and over a pasted subscription).
2. `ExternalInputHold` holds until the container reports its transition ended
   (`GlitchPanelContent.onInputTransitionEnded`, fired when the route's animation and the sheet's body swap have both
   ended: `GlitchBodySwaps`) and for `externalInputGuard` after that; `GlitchContainerMotion.externalInputHold` is
   gone. Tests: `test/core/ui/external_input_hold_test.dart` brings the sheet in a second after the link;
   `test/app/link_from_outside_hold_test.dart` taps every 20 ms over a step swapped into an open sheet, a Send to TV
   filled 0 to 250 ms after it opened and a confirmation over a pasted link, and nothing passes before the step's
   transition plus the guard.
3. `LinkFormController.fill` writes the code with `displayLinkCode`. Test: `test/core/ui/link_form_test.dart`;
   `os_link_listener_test.dart` expects `K7Q-M2X` after a fill.
