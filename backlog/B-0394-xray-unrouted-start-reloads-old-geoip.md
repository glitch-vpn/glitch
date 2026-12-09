# B-0394: An xray start with no routing reloads the GeoIP matchers of the session before it

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-13, M8's walk on the phone (diagnostics run on oss bcc7eeb4, core v0.2.17)
Related: B-0074
Lands in: libglitchcore

## What happens

After a routed xray session (advanced routing, geoip rules) ends, a new xray session started with no
routing and no `geoAssetsDir` fails: the core logs `reloading GeoIP data for 13 IP matcher(s)` and then
refuses the start with `[Xray] Failed to start: reset geoip lists for "<files dir>/glitch_vpn_core":
common/geodata: failed to open geoip.dat … no such file or directory`. The matchers of the previous
session's config are still registered process-wide and are reloaded for a config that has none.

## What should happen

A start reads only what its own config names: a config with no geo rules opens no geo file, whatever
the session before it used.

## How to see it

On the phone: connect on an xray server with Advanced routing holding a geoip rule, then start a session
on another xray link with no routing and an empty `geoAssetsDir` (a diagnostics run did exactly this
before the app passed the geo folder to it).

## Evidence

The diagnostics run's report on the phone: every xray server `engineRefused/startFailed` with the reason
above; the user's own connect on the same servers worked.

## Notes

The app now passes the geo folder to every session, so the failure no longer shows; the leak of matchers
between sessions is the core's to fix.
