# B-0114: A link from outside opens a confirmation that shows what it adds

Domain: app-ui, data, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0022, B-0198
Milestone: B-0070 (M4)
Depends on: B-0022, B-0150, B-0112, B-0198
Size: M

## What happens

Nothing shows a link that arrives from outside the app.

## What should happen

A sheet stores nothing until the user accepts and shows the decoded target (the host, the profile),
never the raw link; then the stepper. A `routing/add` link opens a drawer instead: a table of the
profile's rules, geo addresses, resolvers and domain strategy against the user's own group, each conflict set to the link's side,
with a choice per row (B-0022). The pages do not draw either yet (B-0198).

2026-10-26, B-0150: a `glitchvpn://routing/add` link from outside lands in the add stepper and shows its unreadable message, as a paste of it does, until this drawer exists.

## Decisions, 2026-10-26

The person: the confirmation drops «Opened from another app» (it says nothing a user understands); a subscription shows its address masked with the host visible, with show and copy, as the details do; a link with one server shows «Server: name, protocol»; the step that follows (step 3) shows the same masked address, never the raw link. A routing link opens B-0249's naming drawer instead.

## Copy and decisions, 2026-10-27 (round four, approved)

«Subscription · Server · Name · Address · Security · SNI · Path · Connection · TLS fingerprint · Add» /
«Подписка · Сервер · Название · Адрес · Защита · SNI · Путь · Подключение · TLS-отпечаток · Добавить»;
a one-server link shows its host and port whole (q49); the subscription's address stays masked past
the host; keys, passwords and the link itself are never shown.

## Decided, 2026-10-27 (round five)

- q50: a routing profile from outside opens the import drawer showing every rule as a list, the rules
  that send traffic outside the VPN (`direct`, `app`, `process`, wide CIDRs) marked; the group lands
  switched on. The pages draw the list first (AS9/AM11).
- q51: a subscription from outside over http, or at an address on the user's network, is accepted;
  the confirmation shows the same warning a pasted one gets (step 2.3).
- q52: a link from outside carrying several servers opens the add stepper with them read, as a paste
  (B-0278).
The person was told that with q50 the guard is the user reading the marked list, and with q51 a
request with the HWID still reaches a local address once they tap Add.

Copy approved 2026-10-27 (т43): «1 rule sends traffic outside the VPN» / «$n rules send traffic outside the
VPN»; «1 правило пускает трафик мимо VPN» / «$n правила пускают трафик мимо VPN» / «$n правил пускают
трафик мимо VPN».
The person confirmed on 2026-10-27 that the marked list (q50) and the warning (q51) are enough.

## Done

The confirmation (AM10, AS14, AM16, AS15/AM17, AS17/AP12/AM20): nothing stored before Add; the
subscription masked past the host, with step 2.3's warning for http or a local address; a server's rows
clamped; a second link ignored while one is dealt with; the routing import lists every rule with those
leaving the VPN marked and counted (lazy past 12 rows, B-0280). tr/zh/es/de of the new strings await the
copywriter.
