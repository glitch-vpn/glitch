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

## Done

116ba483, 3c477c40, fdcd219c, fd7f060f: a saved host takes the core's spelling (`hostInCoreSpelling`:
escapes decoded, brackets off, punycode as written) for every scheme the core reads as a URL, and the
live match puts only the saved side in it, so older rows match too. A link whose host escapes an ASCII
byte (other than `%25`) is refused, as Go's `url.Parse` refuses it; a legacy base64 ss payload's host is
kept as the payload wrote it, since the core takes it verbatim. Security-reviewed: no decision is less
safe than before. The core's legacy ss over IPv6 misread is B-0293; display of invisible characters is
B-0294. Whole suite green (2730).
