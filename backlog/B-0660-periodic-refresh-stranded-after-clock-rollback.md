# B-0660: The periodic background refresh can stand hours away after the clock is moved back

Domain: platform
Kind: defect
Weight: cosmetic
Found: 2026-12-05, B-0659's investigation (Cursor, GPT-6.2 Sol)
Related: B-0659, B-0652

## What happens
WorkManager keeps a periodic work's enqueue time. If the device's clock was ahead when the work was enqueued and is
then set back, the next run stands that far in the future (about 16 hours was seen), and enqueueing again with policy
UPDATE keeps it. Until then the subscriptions refresh only in the foreground.

## What should happen
When the app schedules the work, it notices a next run later than one period plus its flex, and replaces the work.

## Notes
The investigation's notes propose detecting and replacing only stranded work, leaving a healthy schedule alone
(the session scratchpad's `b0659-run-now/scheduling-findings.md`). A user moving the clock back by hours is rare.

## Done, 2026-12-05
1150214d: scheduling replaces periodic work whose next run stands later than one period plus the flex, and keeps a
healthy schedule; a failed read keeps the schedule. Built by Cursor (GPT-6.2 Sol), reviewed by Gemini.
