# B-0668: A VLESS link with type splithttp dials plain TCP on mihomo

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-12-06, the review of B-0666, libglitchcore v0.2.39 `internal/mihomoconfig/mihomoconfig.go:1059-1071`
Related: B-0667, B-0224

## What happens
The core passes a VLESS link's lowercased `type`, `splithttp` (xhttp's older name), to mihomo as its `network`. With TLS
or no security nothing refuses it and no transport options are added, and mihomo v1.19.33 takes an unknown network as
TCP (`adapter/outbound/vless.go:258-261`, `:341-348`): it dials raw VLESS over TCP or TLS to an xhttp server. The
connection fails; nothing leaks. On xray the same link is xhttp.

## What should happen
The core maps `splithttp` to `xhttp` on mihomo, as xray does, or refuses it there with its reason; the app's
`mihomoCarries` says the same.

## How to see it
Build a mihomo config from a VLESS link with `type=splithttp&security=tls` and read its `network`: `splithttp`, no
`xhttp-opts`.

## Evidence
The review of B-0666, claim 2, read against mihomo v1.19.33's source.

## Notes
The REALITY list (`mihomoconfig.go:1092-1096`) already refuses it; only TLS and none get through. Same class as
B-0224, done on xray.

## Core landed, 2026-12-06
In libglitchcore v0.2.41 with B-0667: `splithttp` is xhttp on mihomo, as on xray. Reaches the app with B-0669's pin.

## Done
In the app with B-0669's pin (plugin v0.2.43 over core v0.2.42, oss `e8fbf88db`, 2026-12-07). Built with B-0667; its
cost is that card's.
