# B-0537: Restoring the UI during a connect shows «connected» before the engine is up

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-23, the review of B-0534 (read in the plugin v0.2.35, not run)
Related: B-0534

## What happens

The plugin's `initialize()` (`lib/glitch_vpn_core.dart:946-950` at v0.2.35) shows «connected» whenever
`activeEngine()` is non-empty, and the core counts a start still in flight there; so a UI restored during a
connect (the app reopened, the window shown) reads «connected» before the engine is up.

## What should happen

A restore during a connect reads «connecting» until the core reports Connected (after B-0534 the core's
replay reports Connected only for an engine that is up).

## How to see it

Reopen the app while a connect is still starting (a slow server), and read the status before it comes up.

2026-11-23, on the phone (oss 2bd74c39, debug): not reproduced in one try. A debug restore takes about
5 s and a connect 0.1–0.5 s, so the restored screen always arrived after Connected; seeing it needs a
connect that stays in Connecting for seconds, or a release build's faster restore. The opposite showed
once (xray): restoring the activity while connected (Back, then `am start`, same process) drew «Не
подключено» with ПОДКЛЮЧИТЬ for 0.47 s, then «Подключено» with no timer for 0.29 s, then the timer —
not the collecting state B-0373 decided on. Not compared with an older build.
