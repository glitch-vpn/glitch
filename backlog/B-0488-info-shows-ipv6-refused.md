# B-0488: Info cannot say that the exit has no IPv6

Domain: vpn, app-ui, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-16, qa's walk of B-0481 on the phone
Related: B-0481

## What happens

When the exit carries no IPv6, Info › IPv6 reads «Не удалось определить», the same text as for an echo
that failed for any other reason. The plugin's `VpnExternalIp` carries only `ipv6` and `ipv6Error`, and
the app reduces every error to `ExternalAddressFailed`. The user cannot tell an exit without IPv6, whose
IPv6 the core refuses, from an echo that simply failed.

## What should happen

Info names an exit without IPv6 as such, in the field's standard words, distinct from a failed echo. The
core's verdict crosses the plugin as part of the external address event.

## Notes

Needs the core's verdict in the event (libglitchcore and the plugin), the app's state for it, and one
string in six locales.

## Card
Goal: Info's IPv6 row says the exit has no IPv6 when the core judges it absent, in place of «Could not be
checked», which stays for an echo that failed for any other reason.
Out of scope: how the core judges absence (vpn.md, *IPv6 through an exit without it*); the TV's Info
beyond the same row.
Domains: app-ui and copy — `lib/data/vpn/vpn_service.dart`: `ExternalAddress` gains a state for an exit
without IPv6 (one sealed case beside `ExternalAddressFailed`), set in `ExternalAddresses.from` when
`VpnExternalIp.ipv6Verdict` is `VpnIpv6Verdict.absent` and no IPv6 is reported; `failure_text.dart` and
Info's row read it; one string `connectionInfo.address.absent` in six locales, written by the copywriter
(the person approves EN and RU).
Contract: glitch_vpn_core v0.2.40's `VpnExternalIp.ipv6Verdict` (pinned, 13e2cbe79).
Design: Info's IPv6 row as drawn (K22); no new frame.
Copy: one string, the copywriter's first: «Not available» / «Недоступно» (the person, q78, 2026-12-03).
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests show «absent» only for the verdict with no address, «failed» otherwise, and the row's
text in each; `flutter analyze` clean; areas `--check` and the named tests outside `test/golden` pass;
`dart run tool/merge_task.dart <branch> --dry-run` passes.
Base: oss at the commit this card lands on

## Done
4f58f88c6 (copy, six locales), f635a9966 — `ExternalAddressAbsent` beside `ExternalAddressFailed`, set when the core's verdict is absent and no IPv6 is reported; Info's IPv6 row reads «Not available» / «Недоступно».

## Cost
- copywriter, Sonnet: 73k tokens, 16 tool calls, 2 min.
- fullstack, Sonnet: 93k tokens, 25 tool calls, 10 min; no review findings.
