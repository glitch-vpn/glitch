# B-0515: A diagnostics run stopped before any server finished reads «0 of 0 servers»

Domain: app-ui, copy
Kind: defect
Weight: cosmetic
Found: 2026-11-18, qa on the TV stick (B-0469 slice 9), oss 508a4e51
Related: B-0469

## What happens

Stop a diagnostics run before its first server is checked: the result's summary reads «Доступно 0 из 0
серверов» while the line under it says «Остановлено: 0 из 1 сервера», so the summary counts the servers
checked where the stop line counts the servers planned. Seen on the TV; the phone and the desktop share
the summary.

## What should happen

The summary says what a stopped run found without a «0 of 0»: either it counts what was planned, or a
run stopped before any answer says only that it stopped.

## How to see it

Settings › About › Collect diagnostics, Run, Stop at once (TV28; the same on the phone's K28 step 3).

## Evidence

qa, 2026-11-18, the stick with one server in «Мои серверы».

## Notes

The wording is the copywriter's; which count the summary takes is the decision.
