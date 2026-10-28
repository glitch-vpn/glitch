# B-0293: The core misreads a legacy base64 ss link to an IPv6 server

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-27, B-0210 (by reading `ssLegacyHostPort` in core v0.2.4)
Related: B-0210
Milestone: B-0068 (M2)
Lands in: libglitchcore, then glitch_vpn_core_plugin, then this app

## What happens

A legacy ss link whose whole body is base64, `ss://` + base64(`aes-256-gcm:pass@[2001:db8::1]:8388`),
is split at the first colon after the `@` by `ssLegacyHostPort` (`strings.Cut`), so the core reports
host `[2001` and port 0. The app reads the same link as `2001:db8::1`, 8388, so the live row never
matches it.

## What should happen

The core splits host and port at the last colon and honours brackets (`net.SplitHostPort`), reporting
`2001:db8::1` and 8388; a test with this input runs it.

## Done in the core, 2026-10-28 (unreleased)

libglitchcore 7cac7a1 (local main, not pushed): `serverinfo`, the xray and the mihomo builders split a
legacy payload's host and port with `net.SplitHostPort`; tests with the IPv6 and an IPv4 payload. Comes
to the app with the next core and plugin release.

## Done

Released in core v0.2.5, plugin v0.2.5; the app pins it (85f24710).
