# B-0551: A TV with no network address reads «Connection closed» on the device link

Domain: app-ui, design, copy
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the walk of B-0473 phone to stick; again 2026-11-24 at oss 453a6e0b
Related: B-0473

## What happens

When the TV has no LAN address (its Wi-Fi dropped, or it is on Ethernet that is down), Receive from
phone or computer (TV19) and Send to phone or computer (TV36, after diagnostics, logs or the Inspector)
go straight to TV22 with «Connection closed». The person is not told that the TV has no network, which
is the one thing they can fix. `TvLinkScreen._reasonOf` (`lib/core/ui/tv_link_screen.dart`) maps
`LinkCannotListen` to `deviceLink.closed`, beside `LinkClosed`, `LinkWrongCode` and `LinkPeerNotReached`.

## What should happen

A TV that cannot listen says it has no network, with its own glyph and words, and New code tries again
once it has one. The pages have no frame for it yet: a designer draws it, the copywriter writes the
string.

## How to see it

On the stick: switch Wi-Fi off (`adb -s <stick> shell svc wifi disable`), then Settings › Receive from
phone or computer, or Send on a diagnostics result. Switch it back on after.

## Evidence

2026-11-24: wlan0 had no IPv4 mid-walk, and TV36's Send showed «Соединение закрыто» at once. After
`svc wifi disable` and `enable`, New code listened normally.

## Done

2026-11-24, `a00688a8` (the `wifi_off` glyph, from Material Symbols Rounded filled, in the icon font and the design
pages' copy), `4d0c583a` (the card), `025c56fa` (TV69 and TV70 goldens, four themes). `LinkCannotListen` shows TV22's card
with the glyph, `deviceLink.noNetwork` and `noNetworkHint`, New code in focus, on the receiving and every sending screen.
Checked by `tv_receive_config_test.dart` and `tv_link_send_test.dart`, and by looking at the goldens beside the design's renders.
