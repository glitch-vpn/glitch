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
Goal: Info › IPv6 says the exit has no IPv6 when the core has judged it so, and keeps «could not be
determined» for an echo that failed for any other reason.
Out of scope: how the core judges absence (vpn.md, *IPv6 through an exit without it*, unchanged).
Domains: vpn — the core (`libglitchcore`): the external-IP event (`externalIPState`) carries the exit's
IPv6 verdict as the core already holds it (absent, carried, unknown); the plugin's `VpnExternalIp`
carries it. Then app-ui and copy on a card of their own after the release: `ExternalAddresses` keeps the
verdict, Info's IPv6 row reads it, one string in six locales (the copywriter; the person approves EN/RU).
Contract: `VpnExternalIp.ipv6Verdict` (or the name the core's event takes), released with B-0616's core.
Design: Info's IPv6 row as drawn; none new.
Copy: one string, later.
Flows: the core's CI; Info on the phone.
Done when: the core's gate passes with a test that the event carries «absent» exactly when the IPv6
decision reads absent, and «unknown» otherwise; the plugin's tests pass with its parse; both are
committed on their branches for the coordinator's release chain, beside B-0616's.
Base: libglitchcore main at fa02395 (v0.2.36), plugin main at 2243f12 (v0.2.39)
