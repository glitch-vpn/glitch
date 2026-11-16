# B-0479: The connect button reads RETRY after an error, as the pages draw it

Domain: copy, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-16, the copywriter's review of flows T and B
Related: B-0469

## What happens

After a failed connect the mascot's button reads «ERROR» (`connect.error`). The pages draw «RETRY»
(`design/cross-platform/system.jsx`, the connect button's error state), and pressing it retries.

## What should happen

The button reads «RETRY», «ПОВТОРИТЬ» in Russian, in all six locales. The person approves the English and
the Russian (CLAUDE.md, *Every string is in six locales*), and the goldens of the error state are redrawn.
