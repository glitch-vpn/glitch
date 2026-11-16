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

To be checked against the pages (flow A, the add-config steps, and K9): most likely the first server
added is selected at once. If the pages say otherwise, the card closes as intended.
