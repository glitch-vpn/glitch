# B-0219: A fake-ip filter entry with a partial wildcard fails the whole start on mihomo

Domain: vpn, data
Kind: defect
Weight: gets in the way
Found: 2026-10-21, core lane A
Related: B-0196
Milestone: B-0068 (M2)
Size: S
Lands in: libglitchcore

## What happens

Reported by the review of the mihomo bump to v1.19.32, not tested: a fake-ip filter entry with a partial
wildcard (`a*b`, `*foo.com`) fails the whole start instead of being taken literally.

## What should happen

Measure it; the core refuses such an entry with a clear error at validation, or translates it, and the
app's DNS editor never sends one.

## Evidence

2026-10-21, the review of the mihomo bump: v1.19.32 validates fake-ip-filter, hosts and nameserver-policy domains with `trie.ValidAndSplitDomain`; a partial wildcard (`*a.x`, `a*b`) or a misplaced `+` fails a mihomo start for fake-ip-filter (a warning for hosts). The core's `dnsconfig.NormalizedFilter` (`internal/dnsconfig/dnsconfig.go:57`) passes entries through unchecked; the plugin exposes `fakeIpFilter`, which the app does not send today.
