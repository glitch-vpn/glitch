# B-0223: A VLESS or Trojan link with allowInsecure fails to start on xray

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-10-21, core lane A2
Related: B-0173
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

`internal/xrayconfig/xrayconfig.go:331` sets `tls.AllowInsecure = true`; xray v1.260327.0 refuses
`allowInsecure` after 2026-06-01 (`infra/conf/transport_internet.go:709-716`), so such a link fails the
start with xray's own error. Confirmed with a temporary test.

## What should happen

Decide: refuse it with a clear message (a pin through `pcs` is the supported way), or hand such links to
mihomo, which still takes skip-verification. The app's engine choice follows (`engine_support.dart`).

## Evidence

2026-10-21, the review of lane A2: confirmed independently; VLESS and Trojan on xray still pass `allowInsecure`.

## Done

core main b90f1d4: On xray a VLESS or Trojan link that skips certificate checks is refused, naming `pcs`; the pin is honoured on VLESS and Trojan; mihomo carries skip-verification, pins and names on VLESS and Trojan (92cc981). Reviewed with the core's style and safety briefs.
