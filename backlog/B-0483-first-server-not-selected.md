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

## Done

ccc1c8e0. `ConfigRepository.selectionInputChanges` fires after a server is added or restored as well as
after the store moves the selection, and `HomeController` settles Auto across every provider once the
stored selection has been read and any server exists, again when the chosen server or provider goes,
and before Connect. Tests reproduce the defect on the unfixed code: the first server added selects
Auto, Connect works with no pick made, and deleting the selected server falls back to Auto.

## Cost

fullstack, Sonnet, effort medium: about 152k tokens of context at its close, 153 tool calls, 60 minutes
over two rounds. The coordinator's read of the branch had no blocking finding; its style points
(a name, one announce path, a flattened method, a split test) went back once.
