# B-0503: Every engine brings up the same adapter on Windows

Domain: vpn
Kind: debt
Weight: gets in the way
Found: 2026-11-17, the person during B-0496's walk; `libglitchcore` `internal/core/engine_mihomo.go:300`, `internal/core/xray_tun.go:22`
Related: B-0496, B-0486, B-0502

## What happens
On Windows xray's TUN is the adapter «GlitchVPN» and mihomo's is «GlitchVPNMeta», a name kept from the
Linux desktop of the core's first release. Each name derives its own GUID in the fork, so Windows keeps two
networks for one VPN: two profiles, each with its own category and firewall profile, and two ifIndexes the
hotspot (B-0486) has to re-share between on an engine switch. Both adapters are described «Meta Tunnel», and
the WFP filters sing-tun installs say «Meta»: mihomo's `listener/sing_tun` `init` sets sing-tun's global
`TunnelType` to its own `InterfaceName`, for every adapter the process creates.

## What should happen
One adapter on Windows for every engine and variant: named «GlitchVPN» (xray's, so the identity Windows
already knows stays), described «Glitch VPN Tunnel» (`TunnelType` «Glitch VPN»), the same in the WFP
filters' display data.

## How to see it
Connect on an xray server, then on a mihomo server: `Get-NetAdapter | ? InterfaceDescription -like '*Tunnel*'`
and `Get-NetConnectionProfile` name two adapters and two networks.

## Evidence
2026-11-17, on the person's PC, core v0.2.25 (debug build, fork v0.4.28-glitch.6): the network profile log
(`Microsoft-Windows-NetworkProfile/Operational`, event 10000) shows 24 xray connects, all on the network
«GlitchVPN 718», and 11 mihomo connects on «GlitchVPNMeta». The network list holds 840 networks named
«GlitchVPN», «GlitchVPN 1» … «GlitchVPN 839», left by older builds whose adapter took a new GUID each
connect; the last three were made on 21 Oct, 27 Oct and 5 Nov. The current core adds none (B-0502). On a
machine without that history the network is «GlitchVPN».

## Card
Goal: On Windows every engine brings up one adapter, «GlitchVPN», described «Glitch VPN Tunnel», so Windows
sees one network for the VPN whichever engine carries it.
Out of scope: clearing the stale network profiles older builds left (this PC only; the person's call);
keeping the adapter across a server switch (B-0486).
Domains: vpn (the core `glitch-vpn/libglitchcore`; then the plugin's and the app's pins).
Contract: the existing mechanism is the core's desktop TUN through the fork's sing-tun; xray's TUN, mihomo's
TUN and the tun2socks variant are three users of one adapter identity, and differ in nothing it carries.
Runs:
1. Core: one constant names the desktop adapter, used by xray's TUN, mihomo's TUN inbound
   (`mihomoDesktopAdapterName` goes) and the tun2socks bridge (`configureTunV3`, `cleanupTun`), and the
   tests; the core sets sing-tun's `TunnelType` to «Glitch VPN» after mihomo's `init` has run (package init
   order), in every composition, with a test that reads it. The trap: an engine switch (an xray server to a
   mihomo server) must close the old adapter before the new one is created under the same name and GUID;
   read how a start treats the other engine's live session and measure it, rather than assume.
Flows: the elevated Windows walk: connect on xray, switch live to a mihomo server and back, disconnect; one
adapter «GlitchVPN» with one GUID throughout, Windows names one network.
Done when: the core's gate and CI green on every composition; released, the plugin and the app pins bumped;
the walk passes.
Base: the core at ea80649 (v0.2.25).

## Decided, 2026-11-17 (the person)

The walk is done by hand together with the hotspot's (B-0486), which is taken next: the release goes out
once the review and CI pass, and the card waits on that walk.

## Released, 2026-11-18

Core v0.2.26 (f827812): one constant names the desktop adapter «GlitchVPN» for xray's TUN, mihomo's TUN and
the tun2socks bridge; sing-tun's `TunnelType` is «Glitch VPN» in every composition (set after mihomo's
`init`); the bridge's Wintun takes the same name-derived GUID; and `desktopAdapterGate` holds a start that
creates the adapter until the previous one's close has returned, since a stop gives up waiting after five
seconds while the close carries on. A start is already refused while the other engine's stop runs; the
gate covers the late close. Plugin v0.2.28 (67f6413), app pin f28ee3d7. CI's race job failed once on a test
B-0503 did not touch (B-0504) and passed on the rerun.

Waits on: the person's walk with the hotspot's (connect on xray, switch live to a mihomo server and back,
disconnect: one adapter «GlitchVPN», one network).

- Cost: domain-dev (Sonnet), about 294k tokens, 55 calls, 26 minutes over two rounds; review (Opus, high)
  about 316k, 72 calls, 21 minutes over two rounds, one blocking finding (gofmt) in the second.

## Done, 2026-11-18

The person switched engines on the hotspot's walks and saw one adapter («seems so»); Windows' network
profile log for the day holds nine connects, every one to a network named «GlitchVPN» and none numbered.
