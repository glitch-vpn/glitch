# B-0338: The server search placeholder names no count

Domain: app-ui, copy
Kind: idea
Weight: cosmetic
Found: 2026-11-04, the fields audit (B-0333), SM3
Related: B-0333

## What happens

The search field over every server reads «Search 1000 servers by name, protocol or country»; in
Russian with 1000+ servers it needs 313 of the phone field's 310, and the count repeats what the list
already shows.

## What should happen

The placeholder is «Search by name, protocol or country» (ru «Поиск по имени, протоколу или стране»),
approved by the person on 2026-11-04, with no count and no plural forms.

## Card
Goal: the search over all servers says what it searches by, not how many servers there are.
Out of scope: «Search in $provider», which names no count.
Domains: copy — `serverSelection.search.all` becomes one string in six locales; app-ui — the servers
table and the selection panel pass no count.
Contract: none
Design: SM3, SS3, K10, K5/K12 tables on «Cross-platform app» — already redrawn with the new text.
Copy: `serverSelection.search.all`, en «Search by name, protocol or country», ru «Поиск по имени,
протоколу или стране» (approved); tr, zh, es, de say the same.
Flows: none — a placeholder.
Done when: `dart run slang` leaves the tree unchanged; `flutter analyze` clean; the home tests and
`test/core/l10n` pass; goldens that show the placeholder redrawn and looked at.
Base: oss at 37bab701

## Done
f54ac0b0 — the placeholder in six locales, both call sites, two tests, 18 goldens redrawn and looked at
(server selection, left out, advanced home). analyze clean; test/features/home, test/core/l10n and the
parity test pass.

## Cost
copywriter (Sonnet, medium): 59k tokens, 4 tool calls, under a minute. style-reviewer: no findings.
The call sites, tests and goldens were done by the coordinator.
