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

## Copy, approved 2026-10-27 (т50–т52)

`zero` for the five Russian plurals that lack it — `home.deleteServer.countdown` «…через $n секунд»,
`subscription.expiresIn` «осталось $n дней», `serverSelection.search.all` «Поиск по $n серверам: имя,
протокол, страна», `serverSelection.serverCount` «$n серверов», `routingImport.outsideVpn` «$n правил
пускают трафик мимо VPN»; `serverSelection.search.inProvider` «Поиск: $provider» and
`serverSelection.auto.strategyInProvider` «$strategy: $provider». English unchanged.

## Done

29d9937b: the five Russian plurals take a `zero` («0 серверов»), and the two phrases that carried a
provider's name in a case read «Поиск: $provider» and «$strategy: $provider»; the other locales keep the
name in the nominative already. Tests in `plural_resolvers_test.dart`.
