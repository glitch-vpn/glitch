# B-0481: Through a server with no IPv6 exit, browsers fail on most sites

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-11-16, the TV stick walk of B-0468 (qa), the awg server, mihomo, core v0.2.20; the same on an x86_64 emulator
Related: B-0229, B-0101, B-0482

## What happens

The tunnel takes IPv6 (`fdfe:dcba:9876::2/128` on tun0), but the awg server has no IPv6 exit. An IPv6 flow
is accepted and then closed: the core logs `dial tcp [2607:…]:443: network is unreachable`. A browser sees
`ERR_CONNECTION_CLOSED` rather than a refusal, so it does not fall back to IPv4.
- TV Bro failed on youtube.com, example.com, wikipedia, google and cloudflare.
- From the shell, `nc -6` got 0 bytes every time, and `nc -4` about 95 KB.
- Info shows IPv6 «Не удалось определить». The tunnel down, the same sites load.

## What should happen

When the exit has no IPv6, an IPv6 flow is refused before it is accepted (a reset or an ICMP unreachable,
so Happy Eyeballs falls back at once), or the session stops offering IPv6 in the tunnel. The session's
own IPv6 echo already tells the core whether the exit has IPv6. «Disable IPv6» stays the user's switch
on top.

## Notes

This is the walk B-0229 left undone: IPv6 through a server with no IPv6 egress. It lands in libglitchcore
and needs a walk on the phone and the stick after the fix.

## Decided, 2026-11-16

The person: IPv6 is not given up, since some sites are IPv6-only. The fix works per flow, on the fly. An
IPv6 flow whose outbound dial fails is refused before the handshake completes, so a dual-stack site falls
back to IPv4 and an IPv6-only site works whenever the exit carries IPv6. Neither cutting AAAA answers nor
switching IPv6 off for the session.

## Review, 2026-11-16

A domain-reviewer (Opus) read the forks and the core. The forks can be pushed. The core went back for
one round:
- a server change during an echo round kept the old exit's result;
- «absent» is now recorded for transport failures only;
- ULA LAN addresses are exempt;
- per-connection balancers never record «absent»;
- the unknown window shortens: the first probe right after start, each family recorded as it answers,
  and an IPv6 SYN dropped without an answer while the state is unknown;
- the production wiring is tested;
- the first naming of a balancer's selection no longer asks IPv6 twice.
The decision is made per exit from the echo, as a stand-in for per-flow: for VLESS, Trojan and SS the
client's dial succeeds before the server dials the destination, so only WireGuard and AmneziaWG
outbounds could see a per-flow failure. The person, 2026-11-16: a per-connection balancer (round-robin, random,
consistent-hashing) refuses no IPv6, the one echo a session stands, and B-0481 stays for such pools,
which the user picks by hand. Direct-routed IPv6 is B-0484.
