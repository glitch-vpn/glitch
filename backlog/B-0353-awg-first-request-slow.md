# B-0353: The first HTTPS request after an AmneziaWG connect takes 5–8 s

Domain: vpn
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the phone walk of B-0349 (d3c7fce1, core v0.2.13, the AWG test server on mihomo)
Related: B-0349, B-0337

## What happens

After each fresh connect to an AmneziaWG server, now on mihomo, the first HTTPS request took 5 s (a
timeout) once and 7.6 s once; requests after it took about 0.35 s.

## What should happen

The first request after a connect is about as fast as the later ones, or the connect reads as connected only
once the tunnel carries traffic.

## Notes

Could be the AmneziaWG handshake (junk packets, the first handshake's retry), mihomo warming up its
outbound, or the MTU (B-0337: the config asks 1280, the tunnel registers 1420). Measure with the handshake
logged and the MTU fixed.
