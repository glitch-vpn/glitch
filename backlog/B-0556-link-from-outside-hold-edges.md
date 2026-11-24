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
