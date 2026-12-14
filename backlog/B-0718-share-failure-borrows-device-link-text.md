# B-0718: Share's failure reads the device link's «Data can't be read»

Domain: copy, app-ui
Kind: debt
Weight: cosmetic
Found: 2026-12-14, B-0705's security review, `lib/features/connection_info/presentation/record_share.dart:45`
Related: B-0705

## What happens
When the worker that prepares the Logs' or the Inspector's lines for Share fails, Share shows the failure with
`deviceLink.unreadableData`, «Data can't be read», a string written for a device link transfer, borrowed across
features.

## What should happen
Share's own failure line, worded by the copywriter in six locales and approved by the person, read from Share's own key.

## Notes
Rare: the worker fails only on an error in the redactor itself. Waiting on the person for the English and the Russian.
