# B-0201: A subscription's details, when it is added and from the provider's menu

Domain: app-ui, data, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-21, the person, on what a user sees of the addresses a provider names
Related: B-0200, B-0202, B-0112, B-0133, B-0043
Milestone: B-0070 (M4)
Depends on: B-0200, B-0202, B-0069
Size: M

## What happens

A user cannot see which addresses a subscription makes the app dial, nor set anything for one
provider alone.

## What should happen

The details B-0200 draws: in the add stepper after the check (B-0112), and from «Details» in the
provider's menu. The subscription's address masked until revealed, the routing address the last
response named, the profile's geo addresses and resolvers, and the provider's own TLS fingerprint,
which overrides the one in Settings (B-0133). Its strings go with flow A's copy (B-0110).

## Copy, 2026-10-27 (round four, approved)

Title «Subscription details» / «Подробности подписки» (q46); the provider menu's «Details» reads
«Подробнее» in Russian (the person's comment on q46). Sections «Subscription · Updates · Routing profile ·
DNS · Connection» / «Подписка · Обновления · Профиль маршрутизации · DNS · Подключение». Rows «Address ·
Servers · Updated · Interval · Geoip.dat · Geosite.dat · Through VPN · Bypass VPN · TLS fingerprint» /
«Адрес · Серверы · Обновлено · Интервал · Geoip.dat · Geosite.dat · Через VPN · В обход VPN ·
TLS-отпечаток» — «Interval» replaces the pages' «Refresh» (q44); choices «Auto · 1 h · 4 h · 12 h · 24 h»
/ «Авто · 1 ч …»; «From the settings» / «Из настроек»; icon labels «Show address · Hide address» /
«Показать адрес · Скрыть адрес». The pages take «Interval».

## Done

4b9a90b..1c54fc0: a subscription's details (AS12, AP10, AM14) from the provider menu's «Details» and
under step 4 (without Servers): the address masked past the host, read from the store only to show or
copy; Servers; Updated with refresh now (gone from the menu and K11's summary, which gains the server
count); Interval (`setRefreshInterval`); the routing profile and its resolvers; the provider's TLS
fingerprint (storage and the connect read already existed, B-0202). One section caption widget
(`GlitchSection`) for settings, the details and the footer. Whole suite green (2532). Not walked live.
