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

## Walked on the phone, 2026-11-16

qa walked core v0.2.21 (app pin v0.2.23) on the phone, through the awg server whose exit has no IPv6 and
a vless server whose exit has it. Once the core has its verdict, it holds:
- through the awg exit, an IPv6 connect is refused in 5–60 ms, IPv4 works, and Chrome draws youtube,
  wikipedia and example.com in 1–3.5 s;
- through the vless exit, IPv6 carries (a 5 MB download in 1.6 s) and Info shows the exit's IPv6;
- after a switch from one to the other the behaviour follows within about 5 s.

Two windows still let IPv6 be accepted and then broken, which is the fault this card is about:
- **The session's start.** The first echo waits for link-up, and on awg link-up came about 11 s after the
  start (the liveness probe's first DNS went out before the awg handshake, timed out after 5 s and was
  retried 5 s later, B-0487). The 12 s pending window had run out by then, so for a few seconds IPv6 was
  admitted and broke (`curl -6`: accepted, then TLS failed) until the verdict at about +14 s.
- **An echo that fails before the transport.** One session's first echo failed with `no ip address`: the
  DNS cache served an empty answer for `api6.ipify.org` whose expiry had already passed. That is not
  recorded as «absent», so IPv6 was admitted and broke for about 56 s, until the core's own liveness
  probe met an `EOF` (likely over that same IPv6 path), the link went down and back, and a new echo round
  found the exit unreachable.

## Card (core, round 2)

Goal: from the connect until the core's first IPv6 verdict, no IPv6 flow through the tunnel is accepted
and then broken, whatever the order of DNS, handshake and link-up, and whatever the echo's first failure.
Out of scope: the order of the first DNS and the awg handshake (B-0487); Info's wording (B-0488).
Domains: vpn (libglitchcore: the exit IPv6 state, the echo, the liveness probe, the DNS cache).
Contract: none new; the plugin and the app pin follow as a release.
Done when: a test reproduces each window (a verdict later than the pending window measured from the
start; an echo that fails at resolution) and passes after the fix; the expired empty DNS answer is
explained and no longer served, or shown not to be ours; the core's own liveness probe never decides the
link over an IPv6 path the verdict has not carried; one echo round dials once per address it resolves
and a transport failure ends it (B-0482); the repository's gate is green; a separate reviewer reads it.
Then the release chain to the app's pin, and a walk on the phone through the same two servers.

## Round 2: built and reviewed, 2026-11-16

A domain-dev fixed the four cases on `b0481/round2` (unpushed): pending until the first verdict, a
retried resolution failure, an IPv4 probe until IPv6 carries, and one dial per address. A separate
reviewer (Opus, xhigh) sent it back with two blocking findings:
- the probe's IPv4 pin resolved the ping host through mihomo's global resolver, from the device in every
  mode but proxy-all; it now pins only the outbounds that resolve names themselves, through their own
  tunnel;
- a url-test or fallback pool's first round could leave IPv6 admitted through the link-up round.
Also: the true cause of `no ip address` (mihomo's 100 ms AAAA wait), tests that fail when the fix is
removed, and the echo bound to the session. Back with the same agent.
