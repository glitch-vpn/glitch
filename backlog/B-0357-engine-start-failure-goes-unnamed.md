# B-0357: A connect the engine refuses leaves no trace of why

Domain: vpn, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-11-05, the B-0356 investigation on d3c7fce1
Related: B-0356, B-0064

## What happens

A start the core refuses (an invalid engine config, for one) arrives only on the plugin's status stream
as `VpnStatus.error` with a reason; `ServiceConnect` has already returned Ok, so no `ConnectFailure`
carries it, nothing logs the reason, and the home shows «Ошибка» alone. B-0356 took a temporary probe on
the status and log streams to find a one-line cause. Separately, `vpn_service.dart` `connect` ends in a
bare `catch (_) { return Err(TunnelSetupFailed()) }`, which hides the cause of any throw that is not a
`PlatformException`.

## What should happen

An engine's refusal reaches the app as a failure it can name — logged by kind and a redacted reason (no
link, no address, `docs/map/data.md` *The encrypted database*) and kept for the diagnostics report — and
the connect's catch names what it caught.
