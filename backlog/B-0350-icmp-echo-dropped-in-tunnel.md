# B-0350: An echo request inside the tunnel goes unanswered

Domain: vpn
Kind: decision
Weight: gets in the way
Found: 2026-11-05, the person, after the ping investigation
Related: B-0246, B-0164

## What happens

Inside the tunnel the TUN stack answers every ICMP echo request itself, in about 1 ms, from any address —
one that does not exist (192.0.2.1) or that a block rule covers included. No real network does that, so
one ping tells an app on the device that a local tunnel captures its traffic. The tun2socks bridge (xray,
mihomo on Windows) does it today, and mihomo's native TUN since core v0.2.12.

## What should happen

The person, 2026-11-05: blackhole ICMP. An echo request entering the tunnel is dropped without a reply, on
every engine and platform, as a network whose firewall drops ICMP looks. No proxy protocol the app speaks
carries ICMP, so nothing is sent on.

## Notes

- mihomo's native TUN: the `glitch-vpn/sing-tun` fork's ICMP forwarders answer an echo when the handler
  declines it (`PrepareConnection` returns nil with `DisableICMPForwarding`); the fork drops it instead,
  in every stack, then the core bumps its `replace`.
- The tun2socks bridge (today xray, and mihomo on Windows; after B-0246 the build variant that keeps it)
  answers in `core/icmp.go`: the core sets an ICMP handler that drops (`engine.SetICMPHandler`), since the
  variant stays. With B-0246's default layer, xray's flows meet the same sing-tun drop.

## Done

sing-tun fork v0.4.28-glitch.2 (a declined echo is dropped in every stack), tun2socks fork v2.7.5 (ICMPv6 reaches
the handler), core v0.2.13 (the bridge's dropper set before every start), app pin 1082c22b..3dbaf5e1. Walked on
the phone on mihomo: 1.1.1.1, 192.0.2.1 and an IPv6 echo get no reply, no ICMP socket of the app's uid. Not
walked: an xray session and Windows.
