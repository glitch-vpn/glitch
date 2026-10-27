# B-0283: Russian says «0 сервера» for an empty group, and a provider's name is not declined

Domain: copy
Kind: defect
Weight: cosmetic
Found: 2026-10-27, the M4 QA walk (Windows and d3c7fce1)
Related: B-0115
Milestone: B-0071 (M5)

## What happens

- An empty group reads «0 сервера» («Мои серверы 0 сервера», «127.0.0.1 0 сервера»): slang's `ru` resolver
  maps 0 to `zero ?? other`, and `ru.i18n.json` `serverCount` has no `zero`, so it takes `other`, the few
  form.
- A provider's name is put into a phrase that needs its case: «Мин. задержка у Мои серверы», «Поиск в Мои
  серверы» (phone picker).

## What should happen

Every Russian plural gives `zero` (and `other` the form a non-integer takes); the phrases that carry a
provider's name are worded so any name reads (a colon or a dash, e.g. «Поиск: Мои серверы»), approved by
the person with B-0115's copy.
