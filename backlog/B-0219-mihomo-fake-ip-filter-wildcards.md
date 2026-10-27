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

2026-10-26: core a665e85 (branch, not yet tagged) refuses a partial wildcard, a misplaced `+`, a
trailing dot and an empty label at validation (`dnsconfig.Config.Validate`); mihomo has no partial-label
glob to translate to. The app sends no `fakeIpFilter` at all, so nothing to mirror until a filter
editor is built (`docs/map/vpn.md`, *DNS, by engine*). Closes with the core tag.

2026-10-26: on libglitchcore main (2fe0446, eef5a54, 8e10f7d), three security reviews; released with the next core tag.

## Done

Released in core v0.2.3, plugin v0.2.3, pinned by the app.
