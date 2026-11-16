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
