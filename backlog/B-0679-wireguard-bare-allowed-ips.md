# B-0679: A WireGuard peer whose AllowedIPs names a bare address works, as wg(8) reads it

Domain: vpn
Kind: idea
Weight: cosmetic
Found: 2026-12-07, the B-0669 core review (Claude, round 2), `internal/mihomoconfig/mihomoconfig.go` `readWireGuardPeer`
Related: B-0669

## What happens
A WireGuard or AmneziaWG config with several peers whose `AllowedIPs` names an address without a prefix length
(`AllowedIPs = 10.0.0.1`) is refused by the core (`netip.ParsePrefix`), and before B-0669 it failed when mihomo dialled.
It has never worked on mihomo.

## What should happen
The core reads a bare IPv4 address as /32 and a bare IPv6 address as /128, as wg(8) and wg-quick do, so such a config
starts.

## How to see it
Check or start a two-peer WireGuard INI with `AllowedIPs = 10.0.0.1` on one peer, on mihomo: refused.

## Evidence
The reviewer's note in the B-0669 round-2 review (session scratchpad `b0669/review-claude-2.md`).

## Notes
Inline `#` comments are stripped for `PersistentKeepalive` only; whether other keys should strip them too, as wg(8)
does, belongs here as well.

2026-12-07, the round-3 review: an INI whose section reads `[interface]` in lower case answers `protocol` on both
engines, so nothing carries it, where wg(8) compares section names without regard to case. The same wg(8) reading
belongs here.
