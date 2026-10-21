# B-0210: A non-ASCII host or an ss link over IPv6 never matches the host the core reports

Domain: data, vpn
Kind: defect
Weight: cosmetic
Found: 2026-10-21, the review of B-0079, `lib/data/sources/link_parser.dart:61-84, 117-123`
Related: B-0079, B-0209
Milestone: B-0067 (M1)
Size: S

## What happens

Measured against the core's `serverinfo.FromLink` (core v0.1.2): `Uri` percent-encodes a non-ASCII host
in vless, trojan and hysteria2 (`%D0%BF…`) where the core reports `пример.рф`; the hand parser for ss
keeps an IPv6 host's brackets where the core drops them. Such a live row always shows under the core's
name and, after a relaunch, is not protected from a delete or a refresh. A legacy base64 ss link over
IPv6 is misread by the core itself (host `[2001`, port 0).

## What should happen

The stored host is compared in the core's spelling: IDN decoded, brackets stripped. The legacy ss
misread is the core's: it lands in `libglitchcore` and comes back as a new plugin ref.
