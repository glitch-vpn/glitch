# B-0483: After the first server is added, Home says no server is selected

Domain: app-ui, data
Kind: defect
Weight: gets in the way
Found: 2026-11-16, the TV stick walk of B-0468 (qa); the same on an x86_64 emulator
Related: none

## What happens

On a fresh install, adding the first server leaves Home reading «Сервер не выбран» until the server is
picked from «Мои серверы».

## What should happen

The person, 2026-11-16: the default selection is Auto across all providers. With no choice made, Home
selects Auto (all providers) as soon as any server exists, and never reads «Сервер не выбран» while one
does.
