# B-0491: TV Bro cannot open an HTTPS page through mihomo's AmneziaWG exit on the stick

Domain: vpn, platform
Kind: defect
Weight: blocks a release (until shown not to come from the core)
Found: 2026-11-17, qa walking B-0246 on core v0.2.23 (app 8d3a7461)
Related: B-0246, B-0481, B-0468, B-0469

## What happens
On the TV stick, connected through the AmneziaWG server on mihomo, every HTTPS page TV Bro opens ends in
`ERR_CONNECTION_CLOSED`: youtube, wikipedia, example.org, over five minutes. Plain HTTP through the same
tunnel works, apart from example.com, which closed empty.

## What should happen
TV Bro opens HTTPS pages through the tunnel, as it did on core v0.2.22 in the slice 2 walk (B-0469,
*Slice 2 walked on the stick*: «TV Bro loads wikipedia and example.com»).

## How to see it
Stick 26919800005961273 (Android TV 10, armeabi-v7a), the debug build of 8d3a7461 with the Marionette
entrypoint. Connect the awg server, open any https address in TV Bro.

## Evidence
- Chromium in logcat, every try: `ssl_client_socket_impl.cc:915 handshake failed; returned -1, SSL error
  code 1, net_error -100`. -100 is a connection closed during the handshake: the TUN accepted it and
  the connection then closed, not a refusal.
- Through the same tunnel at the same time: HTTP HEAD through `nc` to wikipedia, bbc, github, ycombinator
  and debian answered 301/302; 11.6 MB downloads over HTTP ran at 2.4–2.7 MiB/s; example.com over HTTP
  closed with no bytes in about 0.2 s.
- `nc -6` to an IPv6 literal was refused in about 100 ms; mihomo logged `dial tcp [v6]:443: network is
  unreachable`.
- The phone on the same core and the same awg exit: Chrome loaded every page, `curl -6 https://example.com`
  was refused (rc 7).
- The stick's Wi-Fi driver panicked minutes later and in a loop after (CLAUDE.local.md, the stick).

## Notes
A connection that opens and closes is B-0481's symptom: an IPv6 flow accepted and then dropped, so the
browser does not fall back to IPv4. The literal was refused, so the suspect is an IPv6 flow to a name
(mihomo's fake-ip, or a sniffed domain) that bypasses the refusal; why the phone does not show it is
open. Between v0.2.22 and v0.2.23 mihomo's TUN on Android moved from the fork's glitch.3 to glitch.5:
fixed TCP buffers (send 256 KiB, receive 20 KiB) and the packet handlers set before the NIC reads.
Not yet compared: TV Bro with the VPN off, and the same walk on a v0.2.22 build. The Wi-Fi driver
failing at the time is not ruled out either. Needs the stick back on a network.
