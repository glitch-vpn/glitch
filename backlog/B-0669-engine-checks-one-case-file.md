# B-0669: The app's engine checks and the core's parsers drift apart with no shared cases

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-12-06, the build and review of B-0666
Related: B-0666, B-0305, B-0667, B-0668

## What happens
`lib/data/vpn/engine_support.dart` is a second copy of what the core's parsers refuse, so `auto` and the pools leave
out what an engine would refuse. Each core change has to be mirrored by hand, and B-0666's builder found older
differences still standing: on xray the header and skip-verification guards, Trojan's security default, VLESS's DNS and
encryption checks; on mihomo VLESS encryption and VMess outside xhttp. One refused link fails a whole pool, so each
difference is a pool that fails instead of leaving a link out.

## What should happen
One case file both sides run: raw links with the verdict per engine, read by a Go test in the core (its parsers) and a
Dart test in the app (`xrayCarries`, `mihomoCarries`), so a change on either side that disagrees fails a test. The
differences above are settled case by case against the core.

## How to see it
B-0666's reviewer ran the core's own functions and the app's code over 107 raw queries (`cases.json` with a Go and a
Dart runner, session scratchpad `b0666-review/`): the shape of the shared test.

2026-12-06, the review of B-0662's app step: the core lets a VLESS link through without TLS when its `encryption` is
anything but none (VLESS encryption; `internal/xrayconfig/xrayconfig.go` ~277 at v0.2.40), and the app never reads
`encryption`, so such a link to a public address stays off xray. The app is stricter there, which is safe.

## Notes
The core is a pinned dependency: the case file lives in the core, and the app reads it at the pinned version, or each
side keeps a copy checked against the other's tag; decide when the card is taken.
